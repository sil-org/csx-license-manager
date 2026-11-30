-- Feature: admin "View As" — lets an admin see exactly what another user's
-- Action Center shows, read-only. Motivated directly by the Dan/ILVOrgDev-U_MXB
-- ticket (see 91_case_insensitive_suite_key_owner_match.sql): there was no way
-- to check "what does this specific person's Action Center look like" short of
-- asking them to screen-share, so a case-sensitivity bug like that one could
-- only be diagnosed by reading SQL by hand.
--
-- Deliberately NOT full session impersonation — an admin never acts *as*
-- another user, only reads what they'd see. So this doesn't touch
-- current_profile_email()/RLS/the write RPCs (approve_subscription,
-- confirm_sk_ownership, etc.) at all: those still only ever act as the
-- real caller. Instead:
--   1. The four ownership/authority helpers each gain an optional p_email
--      param (default null = current_profile_email(), today's behavior
--      unchanged for every existing call site).
--   2. Four admin-gated "_for" RPCs mirror the four get_my_pending_*()
--      reads, substituting the target email in place of the caller's.
--
-- Postgres allows CREATE OR REPLACE to add trailing default-valued
-- parameters without dropping/recreating the function or creating a second
-- overload (see migration 81's note on overload ambiguity — this avoids
-- that class of bug entirely by construction).

create or replace function is_suite_key_owner(p_suite_key text, p_email text default null)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from suite_keys sk
    where sk.suite_key = p_suite_key
      and (
        lower(sk.owner_email) = lower(coalesce(p_email, current_profile_email()))
        or (
          sk.owner_group_email is not null
          and exists(
            select 1 from group_memberships gm
            where gm.group_email = sk.owner_group_email
              and lower(gm.member_email) = lower(coalesce(p_email, current_profile_email()))
          )
        )
      )
  )
$$;

create or replace function is_suite_key_owner_any(p_email text default null)
returns boolean language sql stable security definer as $$
  select exists(select 1 from suite_keys where lower(owner_email) = lower(coalesce(p_email, current_profile_email())))
$$;

-- Also lower()s service_manager_emails for the comparison, same bug class as
-- 91's suite-key fix: service_manager_emails is stored trim()'d but not
-- lower()'d (save_license(), schema_licenses.sql), so this was already a
-- latent case-sensitivity gap, just not the one reported. Strictly a safe
-- widening — lower(a) = lower(b) can only turn an incorrect false into a
-- correct true, never the reverse — and it needs to be right here anyway so
-- admin_pending_provisioning_for() (below) doesn't inherit the same bug.
create or replace function is_service_manager_for(p_license_id uuid, p_email text default null)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from licenses, unnest(service_manager_emails) as sme(email)
    where licenses.id = p_license_id and lower(sme.email) = lower(coalesce(p_email, current_profile_email()))
  )
$$;

create or replace function can_approve_renewal_for_key(p_suite_key text, p_email text default null)
returns boolean language sql stable security definer as $$
  select p_suite_key is not null and (
    is_suite_key_owner(p_suite_key, p_email)
    or exists (
      select 1 from suite_keys sk
      where sk.suite_key = p_suite_key
        and sk.owner_email is null and sk.owner_group_email is null
        and (
          lower(sk.pending_owner_email) = lower(coalesce(p_email, current_profile_email()))
          or (sk.pending_owner_is_group and exists (
            select 1 from group_memberships gm
            where gm.group_email = sk.pending_owner_email
              and lower(gm.member_email) = lower(coalesce(p_email, current_profile_email()))
          ))
        )
    )
  )
$$;

-- ─── RPCs: admin-only, read-only "view as" for the Action Center ──────────────
-- Each mirrors its get_my_pending_*() counterpart exactly, with the target
-- email substituted for the caller's. is_admin()-gated and raises for
-- anyone else, same convention as every other admin_* RPC in this file.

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
      and (is_suite_key_owner(s.suite_key, v_target) or lower(s.pending_approver_email) = v_target)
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
      and is_service_manager_for(s.license_id, v_target)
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
      and can_approve_renewal_for_key(s.suite_key, v_target)
    order by r.reminder_sent_at nulls last;
end;
$$;

revoke execute on function admin_pending_sk_verifications_for(text) from public, anon;
grant execute on function admin_pending_sk_verifications_for(text) to authenticated, service_role;
revoke execute on function admin_pending_approvals_for(text) from public, anon;
grant execute on function admin_pending_approvals_for(text) to authenticated, service_role;
revoke execute on function admin_pending_provisioning_for(text) from public, anon;
grant execute on function admin_pending_provisioning_for(text) to authenticated, service_role;
revoke execute on function admin_pending_renewal_approvals_for(text) from public, anon;
grant execute on function admin_pending_renewal_approvals_for(text) to authenticated, service_role;
