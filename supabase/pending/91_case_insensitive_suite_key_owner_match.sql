-- Bug: Dan (SuiteKey owner for ILVOrgDev-U_MXB) got the "approval needed"
-- email for Stuart's request on behalf of andrea_jeronimo@sil.org, but his
-- Action Center showed nothing to approve.
--
-- Root cause: the same case-sensitivity gap migration 31 fixed inside
-- request_subscription() was never fixed in the *shared* ownership-check
-- helpers, which gate both RLS and the Action Center RPCs. Every write path
-- lowercases suite_keys.owner_email and subscriptions.pending_approver_email
-- before storing them (request_subscription(), admin_update_suite_key_owner(),
-- 64's admin fix), but is_suite_key_owner()/is_suite_key_owner_any() compare
-- that lowercase value against current_profile_email() verbatim — and
-- current_profile_email() returns profiles.primary_email exactly as Google's
-- OAuth handed it back at signup, never normalized. The notification email
-- (get_suite_key_owner(), used by src/lib/subscriptions.js) just mails
-- whatever's in owner_email as a "To" address, so delivery doesn't care about
-- case — only the identity *comparison* does. Net effect: Dan's inbox is
-- fine, but is_suite_key_owner() silently returns false for him everywhere,
-- including get_my_pending_approvals() (Action Center) and the authorization
-- check inside approve_subscription()/decline_subscription() themselves, so
-- even a direct call would have raised "not authorized".
--
-- Fix: lowercase both sides of every comparison against current_profile_email()
-- in the suite-key-ownership helpers and the two call sites that duplicate
-- the pending_approver_email check inline, matching the convention already
-- used elsewhere in this file (can_approve_renewal_for_key, request_subscription).
-- Also normalize primary_email at profile-creation time (resolve_profile(),
-- schema.sql) so this class of mismatch can't recur for a new sign-in, and
-- backfill existing profiles so Dan's current row stops tripping it today.

update profiles set primary_email = lower(primary_email) where primary_email <> lower(primary_email);

create or replace function resolve_profile(
  p_token uuid,
  p_supabase_user_id uuid,
  p_email text,
  p_display_name text
)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_email text;
  v_confirmed_at timestamptz;
  v_display_name text;
  v_profile_id uuid;
begin
  if v_uid is null then raise exception 'not authenticated' using errcode = '28000'; end if;

  select u.email, u.email_confirmed_at,
         coalesce(nullif(u.raw_user_meta_data->>'full_name', ''), nullif(u.raw_user_meta_data->>'name', ''), u.email)
    into v_email, v_confirmed_at, v_display_name
  from auth.users u where u.id = v_uid;
  if v_email is null then raise exception 'signed-in account has no email address'; end if;
  v_email := lower(v_email);

  -- case 1: already linked
  select profile_id into v_profile_id
  from linked_accounts where supabase_user_id = v_uid;
  if v_profile_id is not null then
    return v_profile_id;
  end if;

  -- case 2: valid link token — links this account to the token's profile
  -- regardless of email domain (the token itself is the proof). Locked so
  -- two concurrent sign-ins can't both redeem the same token.
  if p_token is not null then
    select profile_id into v_profile_id
    from profile_link_tokens
    where token = p_token and used_at is null and expires_at > now()
    for update;

    if v_profile_id is not null then
      insert into linked_accounts (supabase_user_id, profile_id, email)
      values (v_uid, v_profile_id, v_email);
      update profile_link_tokens set used_at = now() where token = p_token;
      return v_profile_id;
    end if;
  end if;

  -- case 3: new person, or first sign-in for a pre-created placeholder profile.
  if not is_eligible_staff_email(v_email) then
    raise exception 'Access restricted to SIL staff.';
  end if;
  if v_confirmed_at is null then
    raise exception 'email address not confirmed';
  end if;

  select id into v_profile_id from profiles where lower(primary_email) = lower(v_email);
  if v_profile_id is not null then
    update profiles set display_name = v_display_name where id = v_profile_id;
  else
    insert into profiles (display_name, primary_email)
    values (v_display_name, v_email)
    returning id into v_profile_id;
  end if;

  insert into linked_accounts (supabase_user_id, profile_id, email)
  values (v_uid, v_profile_id, v_email);

  return v_profile_id;
end;
$$;

create or replace function is_suite_key_owner(p_suite_key text)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from suite_keys sk
    where sk.suite_key = p_suite_key
      and (
        lower(sk.owner_email) = lower(current_profile_email())
        or (
          sk.owner_group_email is not null
          and exists(
            select 1 from group_memberships gm
            where gm.group_email = sk.owner_group_email
              and lower(gm.member_email) = lower(current_profile_email())
          )
        )
      )
  )
$$;

create or replace function is_suite_key_owner_any()
returns boolean language sql stable security definer as $$
  select exists(select 1 from suite_keys where lower(owner_email) = lower(current_profile_email()))
$$;

create or replace function get_my_pending_sk_verifications()
returns table(id uuid, user_email text, suite_key text, license_name text)
language sql stable security definer as $$
  select s.id, s.user_email, s.suite_key, l.name
  from subscriptions s join licenses l on l.id = s.license_id
  where s.status = 'pending_sk_verification'
    and (
      lower(s.pending_approver_email) = lower(current_profile_email())
      or (s.pending_approver_is_group and exists (
        select 1 from group_memberships gm
        where gm.group_email = s.pending_approver_email and lower(gm.member_email) = lower(current_profile_email())
      ))
    )
  order by s.created_at
$$;

create or replace function get_my_pending_approvals()
returns table(id uuid, user_email text, suite_key text, license_name text)
language sql stable security definer as $$
  select s.id, s.user_email, s.suite_key, l.name
  from subscriptions s join licenses l on l.id = s.license_id
  where s.status = 'pending'
    and (is_suite_key_owner(s.suite_key) or lower(s.pending_approver_email) = lower(current_profile_email()))
  order by s.created_at
$$;

create or replace function approve_subscription(p_subscription_id uuid)
returns void language plpgsql security definer as $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license licenses%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status != 'pending' then raise exception 'subscription is not pending approval'; end if;
  if not coalesce((is_admin() or is_suite_key_owner(v_sub.suite_key) or lower(v_sub.pending_approver_email) = lower(v_email)), false) then
    raise exception 'not authorized to approve this subscription';
  end if;

  select * into v_license from licenses where id = v_sub.license_id;

  -- Owner approval only clears the SuiteKey-ownership (or, for
  -- department-gated licenses, department-approver) gate — it never skips
  -- provisioning. No license is auto-provisioned today, so this always lands
  -- on 'approved' and relies on buildProvisioningNotifications() (see
  -- src/lib/subscriptions.js) firing off the "someone needs to provision
  -- this" email, same as request_subscription()'s auto-approved paths.
  update subscriptions set status = 'approved' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
  values ('approved', p_subscription_id, v_license.name, v_sub.user_email, v_sub.suite_key, v_email, current_client_ip());
end;
$$;

create or replace function decline_subscription(p_subscription_id uuid, p_notes text default null)
returns void language plpgsql security definer as $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status not in ('pending', 'pending_sk_verification') then
    raise exception 'subscription is not awaiting approval';
  end if;
  if not coalesce((
    is_admin()
    or (v_sub.suite_key is not null and is_suite_key_owner(v_sub.suite_key))
    or lower(v_sub.pending_approver_email) = lower(v_email)
  ), false) then
    raise exception 'not authorized to decline this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'declined' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('declined', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, p_notes, current_client_ip());
end;
$$;
