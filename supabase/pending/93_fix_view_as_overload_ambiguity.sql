-- Fix for the overload ambiguity introduced by migration 92
-- (92_admin_view_as_action_center.sql).
--
-- That migration added an optional trailing p_email parameter to
-- is_suite_key_owner(text), is_suite_key_owner_any(), is_service_manager_for(uuid),
-- and can_approve_renewal_for_key(text) via `create or replace function ...
-- (..., p_email text default null)`. Contrary to that migration's own
-- comment, CREATE OR REPLACE only replaces a function with the exact same
-- argument types -- adding a trailing parameter (even with a default)
-- creates a SECOND overload instead, leaving the original alongside it.
-- Every existing 1-arg (or 0-arg) call site became ambiguous:
--   function is_suite_key_owner(text) is not unique
--   function is_service_manager_for(uuid) is not unique
-- (reported live: Devon on SuiteKey Charges; Kate marking a Claude license
-- provisioned on Admin > All Subscriptions).
--
-- An earlier draft of this migration tried to just drop the original 1-arg
-- overloads. That fails outright: RLS policies on suite_keys, renewals,
-- audit_log, and subscriptions bind directly to is_suite_key_owner(text) by
-- OID (`DETAIL: policy ... depends on function is_suite_key_owner(text)`),
-- and CASCADE would drop (and require hand-reconstructing) those policies --
-- too risky to do blind against prod. Nothing from that draft applied; the
-- first statement errored and aborted the whole batch.
--
-- Actual fix: leave the original helpers completely alone (their signatures
-- go back to exactly what they were before migration 92), and give View As
-- its own distinctly-named admin_* helpers instead of overloading the
-- shared ones.

-- 1. Dedicated admin "view as" helpers (always given an explicit target
--    email -- no default, no fallback to current_profile_email()).
create or replace function admin_is_suite_key_owner(p_suite_key text, p_target_email text)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from suite_keys sk
    where sk.suite_key = p_suite_key
      and (
        lower(sk.owner_email) = lower(p_target_email)
        or (
          sk.owner_group_email is not null
          and exists(
            select 1 from group_memberships gm
            where gm.group_email = sk.owner_group_email
              and lower(gm.member_email) = lower(p_target_email)
          )
        )
      )
  )
$$;

create or replace function admin_is_suite_key_owner_any(p_target_email text)
returns boolean language sql stable security definer as $$
  select exists(select 1 from suite_keys where lower(owner_email) = lower(p_target_email))
$$;

create or replace function admin_is_service_manager_for(p_license_id uuid, p_target_email text)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from licenses, unnest(service_manager_emails) as sme(email)
    where licenses.id = p_license_id and lower(sme.email) = lower(p_target_email)
  )
$$;

create or replace function admin_can_approve_renewal_for_key(p_suite_key text, p_target_email text)
returns boolean language sql stable security definer as $$
  select p_suite_key is not null and (
    admin_is_suite_key_owner(p_suite_key, p_target_email)
    or exists (
      select 1 from suite_keys sk
      where sk.suite_key = p_suite_key
        and sk.owner_email is null and sk.owner_group_email is null
        and (
          lower(sk.pending_owner_email) = lower(p_target_email)
          or (sk.pending_owner_is_group and exists (
            select 1 from group_memberships gm
            where gm.group_email = sk.pending_owner_email
              and lower(gm.member_email) = lower(p_target_email)
          ))
        )
    )
  )
$$;

-- These accept an arbitrary target email and answer ownership/authority
-- questions about *someone else*, bypassing the is_admin() gate if called
-- directly -- unlike the original helpers, which only ever answer about the
-- caller. Lock them down; the admin_pending_*_for RPCs below still reach
-- them fine (they run security definer, as their owner).
revoke execute on function admin_is_suite_key_owner(text, text) from public, anon, authenticated;
revoke execute on function admin_is_suite_key_owner_any(text) from public, anon, authenticated;
revoke execute on function admin_is_service_manager_for(uuid, text) from public, anon, authenticated;
revoke execute on function admin_can_approve_renewal_for_key(text, text) from public, anon, authenticated;

-- 2. Point the four admin_pending_*_for RPCs (added in migration 92) at the
--    new dedicated helpers instead of the shared ones. Same signature as
--    before, so this is a true replace, not another overload.
create or replace function admin_pending_sk_verifications_for(p_target_email text)
returns table(id uuid, user_email text, suite_key text, license_name text)
language plpgsql stable security definer as $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name
    from subscriptions s join licenses l on l.id = s.license_id
    where s.status = 'pending_sk_verification'
      and (
        lower(s.pending_approver_email) = v_target
        or (s.pending_approver_is_group and exists (
          select 1 from group_memberships gm
          where gm.group_email = s.pending_approver_email and lower(gm.member_email) = v_target
        ))
      )
    order by s.created_at;
end;
$$;

create or replace function admin_pending_approvals_for(p_target_email text)
returns table(id uuid, user_email text, suite_key text, license_name text)
language plpgsql stable security definer as $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name
    from subscriptions s join licenses l on l.id = s.license_id
    where s.status = 'pending'
      and (admin_is_suite_key_owner(s.suite_key, v_target) or lower(s.pending_approver_email) = v_target)
    order by s.created_at;
end;
$$;

create or replace function admin_pending_provisioning_for(p_target_email text)
returns table(id uuid, user_email text, suite_key text, license_name text)
language plpgsql stable security definer as $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name
    from subscriptions s join licenses l on l.id = s.license_id
    where s.status = 'approved'
      and admin_is_service_manager_for(s.license_id, v_target)
    order by s.created_at;
end;
$$;

create or replace function admin_pending_renewal_approvals_for(p_target_email text)
returns table(id uuid, user_email text, suite_key text, license_name text, fiscal_year int)
language plpgsql stable security definer as $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name, r.fiscal_year
    from renewals r
    join subscriptions s on s.id = r.subscription_id and s.open_renewal_fy = r.fiscal_year
    join licenses l on l.id = s.license_id
    where r.awaiting_owner_approval
      and admin_can_approve_renewal_for_key(s.suite_key, v_target)
    order by r.reminder_sent_at nulls last;
end;
$$;

-- 3. Now safe to drop the stale 2-arg (or 1-arg, for is_suite_key_owner_any)
--    overloads migration 92 introduced -- nothing references them anymore.
--    The original is_suite_key_owner(text)/is_suite_key_owner_any()/
--    is_service_manager_for(uuid)/can_approve_renewal_for_key(text) are
--    untouched by this migration and remain exactly as they were, so every
--    RLS policy and existing call site resolves unambiguously again.
drop function if exists is_suite_key_owner(text, text);
drop function if exists is_suite_key_owner_any(text);
drop function if exists is_service_manager_for(uuid, text);
drop function if exists can_approve_renewal_for_key(text, text);
