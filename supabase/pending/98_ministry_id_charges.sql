-- SuiteKey Charges (owners) and My Team (managers) each give someone a place
-- to see every charge against something they're responsible for — but a
-- Ministry ID has no "owner" at all (it's self-owned billing, approval-free
-- by design — see ministry_ids' table comment), so nobody sharing one could
-- see anything beyond their own row in My Subscriptions. That's a real gap:
-- the same ministry/support account number is routinely shared by more than
-- one person (e.g. spouses — see 96_allow_shared_ministry_id.sql), so one of
-- them had no way to see what the other's subscriptions were charging to the
-- ID they both use.
--
-- Mirrors is_suite_key_owner()/get_my_suite_keys()/the SuiteKey clause in
-- subscriptions' RLS policy, substituting "holds this Ministry ID" (has a
-- ministry_ids row for it) for "owns this SuiteKey". Deliberately read-only:
-- unlike a SuiteKey owner, a Ministry ID holder has no approval authority
-- over anyone else's subscription (ministry billing skips approval
-- entirely), so this doesn't touch revoke_subscription() or any other write
-- RPC's authorization — just what can be read back.

create or replace function is_ministry_id_holder(p_ministry_id text, p_email text default null)
returns boolean language sql stable security definer as $$
  select exists(
    select 1 from ministry_ids mi
    where mi.ministry_id = p_ministry_id
      and lower(mi.email) = lower(coalesce(p_email, current_profile_email()))
  )
$$;

create or replace function get_my_ministry_ids()
returns setof text language sql stable security definer as $$
  select ministry_id from ministry_ids where email = current_profile_email()
$$;

drop policy if exists "subscriptions: read own or authority" on subscriptions;
create policy "subscriptions: read own or authority" on subscriptions for select
  using (
    user_email = current_profile_email()
    or is_admin()
    or (suite_key is not null and is_suite_key_owner(suite_key))
    or (ministry_id is not null and is_ministry_id_holder(ministry_id))
    or is_service_manager_for(license_id)
    or lower(user_email) in (select get_report_emails())
    -- Lets the actor who requested a license for someone else read back the
    -- row they just created via the security-definer request_subscription()
    -- RPC, even when the recipient isn't their direct report. Without this,
    -- requestSubscription()'s post-insert re-select (subscriptions.js) hits
    -- 0 rows under RLS and .single() throws PGRST116, even though the
    -- subscription itself was created successfully.
    or requested_by = current_profile_id()
    -- Lets a department approver (pending_approver_email — see
    -- department_gated licenses, pending/40) read back a row they just
    -- acted on. approve_subscription()/decline_subscription() already
    -- authorize the write via this same field; without the matching read
    -- clause, the client-side re-select in approveSubscription()/
    -- declineSubscription() (src/lib/approvals.js) that builds the
    -- notification email hits 0 rows under RLS and .single() throws
    -- PGRST116 "cannot coerce the result to a single JSON object" — see
    -- pending/69_department_approver_readback.sql.
    or pending_approver_email = current_profile_email()
  );

revoke execute on function is_ministry_id_holder(text, text) from public, anon;
grant execute on function is_ministry_id_holder(text, text) to authenticated, service_role;
revoke execute on function get_my_ministry_ids() from public, anon;
grant execute on function get_my_ministry_ids() to authenticated, service_role;
