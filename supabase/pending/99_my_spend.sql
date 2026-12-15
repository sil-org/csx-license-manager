-- My Subscriptions lists what someone has, but never said what any of it
-- costs them in total — SuiteKey Charges and My Team each show a spend
-- summary, but only for a SuiteKey owner or a manager. An individual with no
-- reports and no SuiteKey of their own (the common case) had no way to see
-- "how much am I costing SIL" in one number, regardless of whether that's
-- billed to a SuiteKey, a Ministry ID, or paid by GTIS.
--
-- get_my_spend() is get_team_spend() (88_team_spend_estimated_count.sql)
-- with its `team` CTE narrowed to just the caller — same actual/projected
-- split, same billing_type categories, same estimated_count flag for a
-- price nobody recorded. Kept as its own function (not get_team_spend()
-- with reports filtered out client-side) so a caller with no reports still
-- gets a real answer via RLS-free security-definer logic, same reasoning as
-- every other get_*_spend() RPC here.
create or replace function get_my_spend(p_fiscal_year int)
returns table(billing_type text, actual numeric, projected numeric, estimated_count int)
language sql stable security definer as $$
  with eligible_subs as (
    select s.*, l.price as license_price, s.billing_type::text as billing_type_text
    from subscriptions s
    join licenses l on l.id = s.license_id
    where lower(s.user_email) = lower(current_profile_email())
      and s.billing_type in ('suite_key', 'ministry', 'gtis')
  ),
  actual_totals as (
    select billing_type_text, sum(subscription_actual_fy_amount(id, p_fiscal_year)) as amount
    from eligible_subs
    group by billing_type_text
  ),
  projected_amounts as (
    select billing_type_text,
      sum(license_price * 1.10 * fy_boundary_months(coalesce(nullif(renewal_month, 0), 10)) / 12.0) as amount
    from eligible_subs es
    where es.status = 'active'
      and es.billing_cycle = 'annual'
      and es.renewal_reminder = true
      and es.billing_type_text != 'gtis'
      and es.start_date < make_date(
            case when coalesce(nullif(es.renewal_month, 0), 10) >= 10
                 then p_fiscal_year - 1 else p_fiscal_year end,
            coalesce(nullif(es.renewal_month, 0), 10), 1)
      and not exists (
        select 1 from renewals r
        where r.subscription_id = es.id
          and r.fiscal_year = p_fiscal_year
          and r.decision in ('opted_in', 'opted_out')
      )
    group by billing_type_text
  ),
  estimated as (
    select es.billing_type_text, count(*)::int as n
    from eligible_subs es
    where es.price_at_signup is null
      and es.status <> 'declined'
      and es.billing_type_text <> 'gtis'
      and (
        es.billing_cycle = 'monthly'
        or (es.billing_cycle = 'annual' and (
              case when extract(month from es.start_date) >= 10
                   then extract(year from es.start_date)::int + 1
                   else extract(year from es.start_date)::int end
            ) in (p_fiscal_year, p_fiscal_year - 1))
      )
      and subscription_actual_fy_amount(es.id, p_fiscal_year) > 0
    group by es.billing_type_text
  ),
  categories as (
    select unnest(array['suite_key', 'ministry', 'gtis']) as billing_type_text
  )
  select
    c.billing_type_text,
    coalesce((select amount from actual_totals att where att.billing_type_text = c.billing_type_text), 0) as actual,
    coalesce((select amount from projected_amounts pa where pa.billing_type_text = c.billing_type_text), 0) as projected,
    coalesce((select n from estimated e where e.billing_type_text = c.billing_type_text), 0) as estimated_count
  from categories c;
$$;

revoke execute on function get_my_spend(int) from public, anon;
grant execute on function get_my_spend(int) to authenticated, service_role;

-- Sanity check after applying, as a signed-in user (impersonation or the app):
--   select * from get_my_spend(2027);
