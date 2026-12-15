-- Admin -> All Subscriptions' "Copy subscription counts" button: a quick
-- per-license headcount for pasting into a report, without the admin having
-- to hand-write SQL in the Supabase SQL Editor each time they need one.
--
-- active_subscriptions = status = 'active' only (seat actually provisioned).
-- in_use_subscriptions is wider: pending + approved + active, i.e. every
-- status that represents a real claim on the license rather than one that
-- never went anywhere (declined/revoked/cancelled) or is still stuck on a
-- SuiteKey-ownership question (pending_sk_verification).
create or replace function admin_active_subscription_counts()
returns table(license_name text, active_subscriptions bigint, in_use_subscriptions bigint)
language plpgsql stable security definer as $$
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select
      l.name,
      count(s.id) filter (where s.status = 'active'),
      count(s.id) filter (where s.status in ('pending', 'approved', 'active'))
    from licenses l
    left join subscriptions s on s.license_id = l.id
    where l.active = true
    group by l.id, l.name
    order by 2 desc, l.name;
end;
$$;

revoke execute on function admin_active_subscription_counts() from public, anon;
grant execute on function admin_active_subscription_counts() to authenticated, service_role;
