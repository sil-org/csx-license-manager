-- Alert service owners when someone who has left still holds a license.
-- Run after 96. Nothing is emailed and no subscription changes until
-- offboarding_settings.alerts_enabled is set to true:
--   update offboarding_settings set alerts_enabled = true;

create table if not exists offboarding_settings (
  id boolean primary key default true check (id),
  alerts_enabled boolean not null default false
);
insert into offboarding_settings (id) values (true) on conflict do nothing;

-- One row per departure in the nightly feed. action_code is from the HR report
-- and is never shown to service owners.
create table if not exists departures (
  staff_id    text not null,
  end_date    date not null,
  sil_email   text,
  work_email  text,
  action_code text not null,
  is_backlog  boolean not null default false,
  first_seen  timestamptz not null default now(),
  primary key (staff_id, end_date)
);

create table if not exists offboarding_tasks (
  id               uuid primary key default gen_random_uuid(),
  subscription_id  uuid not null unique references subscriptions(id) on delete cascade,
  end_date         date not null,
  status           text not null default 'open' check (status in ('open','held','removed','not_needed')),
  held_reason      text check (held_reason in ('backup','review','backlog')),
  created_at       timestamptz not null default now(),
  notified_at      timestamptz,
  last_reminded_at timestamptz,
  completed_at     timestamptz,
  completed_by     text
);

-- No policies: reachable only through the functions below and the service role.
alter table offboarding_settings enable row level security;
alter table departures enable row level security;
alter table offboarding_tasks enable row level security;

-- Licenses that must outlive affiliation (kept until the account is removed).
alter table licenses add column if not exists hold_until_account_removed boolean not null default false;
update licenses set hold_until_account_removed = true
 where provisioning_adapter = 'cubebackup' or name ilike '%google backup%';

-- A subscription ended some other way: close its task so nobody keeps being reminded.
create or replace function close_offboarding_task()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  update offboarding_tasks set status = 'removed', completed_at = now()
   where subscription_id = new.id and status in ('open','held');
  return new;
end;
$$;
drop trigger if exists subscriptions_close_offboarding_task on subscriptions;
create trigger subscriptions_close_offboarding_task
  after update of status on subscriptions
  for each row when (new.status in ('cancelled','revoked','declined'))
  execute function close_offboarding_task();

-- ─── ingest_departures: called by the ingest-departures Edge Function ─────────
create or replace function ingest_departures(p_rows jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_first boolean;
  v_new int;
  v_tasks int;
  v_cancelled int := 0;
begin
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) = 0 then
    raise exception 'feed is empty';
  end if;
  lock table departures in share row exclusive mode;
  v_first := not exists (select 1 from departures);

  create temp table _feed on commit drop as
  select distinct on (staff_id, end_date) * from (
    select nullif(trim(r->>'staff_id'), '') as staff_id,
           (r->>'end_date')::date as end_date,
           nullif(lower(trim(r->>'sil_email')), '') as sil_email,
           nullif(lower(trim(r->>'work_email')), '') as work_email,
           upper(trim(r->>'action_code')) as action_code
    from jsonb_array_elements(p_rows) r
    where r->>'end_date' ~ '^\d{4}-\d\d-\d\d$'
  ) x
  -- C (no decommissioning) and blank codes are ignored.
  where staff_id is not null and action_code in ('A','B','D','E') and end_date <= current_date;

  select count(*) into v_new from _feed f
   where not exists (select 1 from departures d where d.staff_id = f.staff_id and d.end_date = f.end_date);
  if not v_first and v_new > 200 then
    raise exception 'feed has % new departures; refusing as unusual', v_new;
  end if;

  insert into departures (staff_id, end_date, sil_email, work_email, action_code, is_backlog)
  select staff_id, end_date, sil_email, work_email, action_code, v_first from _feed
  on conflict (staff_id, end_date) do update
    set sil_email = excluded.sil_email, work_email = excluded.work_email, action_code = excluded.action_code;

  update profiles p set affiliation_end_date = d.end_date
  from (select staff_id, sil_email, work_email, max(end_date) as end_date from _feed
         where action_code in ('A','B','D') group by 1,2,3) d
  where lower(p.primary_email) in (d.sil_email, d.work_email)
    and p.affiliation_end_date is distinct from d.end_date;

  -- Only subscriptions that began on or before the end date: a later one means
  -- the person came back (or was re-requested) and is left alone.
  -- Every address each departure can be matched on, as a plain list so the
  -- join below stays fast with thousands of departures.
  create temp table _who on commit drop as
  select d.staff_id, d.end_date, d.action_code, d.is_backlog, e.email
  from departures d cross join lateral (values (d.sil_email), (d.work_email)) e(email)
  where e.email is not null
  union
  select d.staff_id, d.end_date, d.action_code, d.is_backlog, lower(p.primary_email)
  from departures d join profiles p on p.staff_id = d.staff_id;

  create temp table _match on commit drop as
  select distinct on (s.id) s.id as subscription_id, s.status, s.user_email, s.suite_key,
         w.end_date, w.action_code, w.is_backlog, l.name as license_name, l.hold_until_account_removed as hold
  from _who w
  join subscriptions s on lower(s.user_email) = w.email
  join licenses l on l.id = s.license_id
  where s.start_date <= w.end_date
    and s.status in ('active','approved','pending','pending_sk_verification')
  order by s.id, w.end_date desc;

  insert into offboarding_tasks (subscription_id, end_date, status, held_reason)
  select subscription_id, end_date,
         case when hold or action_code in ('A','E') or is_backlog then 'held' else 'open' end,
         case when hold then 'backup'
              when action_code in ('A','E') then 'review'
              when is_backlog then 'backlog' end
  from _match where status = 'active'
  on conflict (subscription_id) do nothing;
  get diagnostics v_tasks = row_count;

  -- Requests that never started are cancelled, once alerts are live.
  if (select alerts_enabled from offboarding_settings) then
    with gone as (
      update subscriptions s set status = 'cancelled'
      from _match m
      where s.id = m.subscription_id and s.status in ('approved','pending','pending_sk_verification')
        and m.action_code in ('B','D') and not m.is_backlog and not m.hold
      returning s.id, m.license_name, s.user_email, s.suite_key
    )
    insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes)
    select 'cancelled', id, license_name, user_email, suite_key, 'system', 'Affiliation ended' from gone;
    get diagnostics v_cancelled = row_count;
  end if;

  return jsonb_build_object('first_run', v_first, 'new_departures', v_new,
                            'new_tasks', v_tasks, 'requests_cancelled', v_cancelled);
end;
$$;

-- ─── What the signed-in person can see ────────────────────────────────────────
create or replace function get_my_offboarding_tasks()
returns table(task_id uuid, subscription_id uuid, license_id uuid, license_name text, user_email text,
              user_name text, end_date date, status text, held_reason text, notified_at timestamptz)
language sql stable security definer set search_path = public as $$
  select t.id, s.id, l.id, l.name, s.user_email, p.display_name, t.end_date, t.status,
         case when is_admin() then t.held_reason end, t.notified_at
  from offboarding_tasks t
  join subscriptions s on s.id = t.subscription_id
  join licenses l on l.id = s.license_id
  left join profiles p on lower(p.primary_email) = lower(s.user_email)
  where (is_admin() and t.status in ('open','held'))
     or (t.status = 'open' and is_service_manager_for(l.id))
  order by t.status desc, t.end_date desc, s.user_email
$$;

create or replace function complete_offboarding_task(p_task_id uuid, p_outcome text)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_email text := require_profile_email();
  v_task offboarding_tasks%rowtype;
  v_sub subscriptions%rowtype;
  v_license text;
begin
  if p_outcome not in ('removed','not_needed') then raise exception 'unknown outcome'; end if;
  select * into v_task from offboarding_tasks where id = p_task_id for update;
  if v_task.id is null then raise exception 'task not found'; end if;
  select * into v_sub from subscriptions where id = v_task.subscription_id;
  if not coalesce((is_admin() or (v_task.status = 'open' and is_service_manager_for(v_sub.license_id))), false) then
    raise exception 'not authorized';
  end if;
  if v_task.status not in ('open','held') then raise exception 'task is already closed'; end if;

  update offboarding_tasks set status = p_outcome, completed_at = now(), completed_by = v_email where id = p_task_id;

  if p_outcome = 'removed' and v_sub.status in ('active','approved') then
    update subscriptions set status = 'cancelled' where id = v_sub.id;
    select name into v_license from licenses where id = v_sub.license_id;
    insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
    values ('cancelled', v_sub.id, v_license, v_sub.user_email, v_sub.suite_key, v_email,
            'Affiliation ended', current_client_ip());
  end if;
end;
$$;

-- Admin sends held tasks (backlog, reviewed cases, backups) to their owners.
create or replace function release_offboarding_tasks(p_task_ids uuid[])
returns int language plpgsql security definer set search_path = public as $$
declare v_count int;
begin
  if not coalesce(is_admin(), false) then raise exception 'admin only'; end if;
  update offboarding_tasks set status = 'open', held_reason = null
   where id = any(p_task_ids) and status = 'held';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke execute on function ingest_departures(jsonb) from public, anon, authenticated;
grant execute on function ingest_departures(jsonb) to service_role;
revoke execute on function get_my_offboarding_tasks(), complete_offboarding_task(uuid, text),
  release_offboarding_tasks(uuid[]) from public, anon;
grant execute on function get_my_offboarding_tasks(), complete_offboarding_task(uuid, text),
  release_offboarding_tasks(uuid[]) to authenticated, service_role;
