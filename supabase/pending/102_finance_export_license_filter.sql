-- Finance Export has no way to look at just one or a few licenses — every
-- run exports every billable license mixed together. Adds an optional
-- p_license_ids filter (array of licenses.id) so the admin can include or
-- exclude specific licenses; null or empty means "all licenses", same as
-- today's behavior, so this is backward compatible with the existing call
-- in src/lib/admin.js's getFinanceExport() until the UI is updated to pass it.

drop function if exists get_finance_export(date, date);

create function get_finance_export(p_start_date date, p_end_date date, p_license_ids uuid[] default null)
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
    and (p_license_ids is null or array_length(p_license_ids, 1) is null or s.license_id = any(p_license_ids))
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

grant execute on function get_finance_export(date, date, uuid[]) to authenticated, service_role;

-- Sanity check after applying:
--   select * from get_finance_export('2026-12-01', '2026-12-15', array['<some license id>']::uuid[]);
-- should return only that license's rows; omitting p_license_ids (or passing
-- null/empty) should return the same rows as before this migration.
