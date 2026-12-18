-- get_finance_export() (100_finance_export_exclude_gtis.sql) still showed
-- every 'active' subscription on every run, regardless of the date range —
-- a subscription that started years ago, with no billing event anywhere
-- near the selected window, showed up right alongside rows that actually
-- belong in that period's report.
--
-- Now a row is included only if a real billing event landed inside
-- [p_start_date, p_end_date]: the original signup (start_date), or a
-- renewal opt-in (renewals.opt_in_date) — same two events
-- subscription_actual_fy_amount() already treats as the only things that
-- generate an actual charge. Status stays limited to active/approved, same
-- as before (declined/cancelled/revoked were never included and still
-- aren't).
--
-- 'cost' now prefers the actual recorded price_at_signup over the
-- calc_prorated_cost() estimate — the estimate is a formula, price_at_signup
-- is what was actually charged (or hand-corrected via
-- update_subscription_details()). Falls back to the formula only when
-- price_at_signup is null (legacy imports with no recorded price — same
-- fallback the rest of the app's spend math already uses for those).
--
-- NOTE: a row included because of a renewal event still shows price_at_signup
-- (the *original* signup price), not that renewal's own price. Renewals
-- bill at the license's current full price (see start_renewal_period()'s
-- comment on renewal_price) — distinguishing the two would need
-- renewals.renewal_price, which (like subscription_actual_fy_amount() and
-- get_team_spend()/get_suite_key_spend() that depend on it) isn't folded
-- into schema_licenses.sql yet, a pre-existing gap. Revisit if finance finds
-- a renewed-in-window row's cost misleading.

drop function if exists get_finance_export(date, date);

create or replace function get_finance_export(p_start_date date, p_end_date date)
returns table(
  user_email text, license_name text, billing_label text, receiving_suite_key text, cost numeric, price_paid numeric,
  product_key text, invoice_number text, start_date date, renewed_date date, status text, notes text
) language sql stable as $$
  select
    s.user_email,
    l.name,
    case
      when s.billing_type = 'ministry' then 'Ministry ID ' || s.ministry_id
      when s.billing_type = 'free' then 'Free'
      else s.suite_key
    end,
    l.receiving_suite_key,
    coalesce(s.price_at_signup, calc_prorated_cost(l.price, l.billing_cycle, l.renewal_month, l.pro_rated, s.start_date)),
    s.price_at_signup,
    s.product_key,
    s.invoice_number,
    s.start_date,
    (select max(r.opt_in_date) from renewals r where r.subscription_id = s.id),
    s.status::text,
    concat_ws(
      '; ',
      s.notes,
      case when s.extra_field_value is not null
        then coalesce(l.extra_field_label, 'Extra field') || ': ' || s.extra_field_value
      end
    )
  from subscriptions s
  join licenses l on l.id = s.license_id
  where s.billing_type <> 'gtis'
    and s.status in ('active', 'approved')
    and (
      (s.start_date >= p_start_date and s.start_date <= p_end_date)
      or exists (
        select 1 from renewals r
        where r.subscription_id = s.id
          and r.opt_in_date >= p_start_date and r.opt_in_date <= p_end_date
      )
    )
  order by s.start_date;
$$;

-- Sanity check after applying: a subscription active for years with no
-- renewal event inside the window should no longer appear —
--   select * from get_finance_export('2026-12-01', '2026-12-15');
-- should return only rows that started, or had a renewal opt-in, in that window.
