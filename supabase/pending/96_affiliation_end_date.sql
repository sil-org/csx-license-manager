-- Date the person's SIL affiliation ended (null = not known to have left).
-- Date only: reasons for leaving are deliberately not stored.
alter table profiles add column if not exists affiliation_end_date date;

-- Only administrators may change it (or staff_id, which departures can be matched on).
create or replace function profiles_block_self_escalation()
returns trigger language plpgsql set search_path = public as $$
declare
  k text;
begin
  if current_user not in ('authenticated', 'anon') then
    return new;
  end if;
  foreach k in array array['id', 'primary_email', 'role', 'manager_email', 'sco', 'job_title', 'department', 'staff_id', 'affiliation_end_date'] loop
    if (to_jsonb(new) -> k) is distinct from (to_jsonb(old) -> k) then
      raise exception 'profiles.% can only be changed by an administrator', k using errcode = '42501';
    end if;
  end loop;
  return new;
end;
$$;
