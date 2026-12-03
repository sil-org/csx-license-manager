-- Fixes a regression introduced by 94_resolve_profile_concurrency_fix.sql.
--
-- 94 was written against the local schema.sql's copy of resolve_profile(),
-- which had never been updated after migration 91
-- (91_case_insensitive_suite_key_owner_match.sql) ran against production.
-- 91 added `v_email := lower(v_email);` right after the "no email address"
-- check, so every new profile/linked_accounts row stores a lowercased email
-- consistently with the rest of the case-insensitivity fix in that
-- migration. 94's create-or-replace silently dropped that line again, since
-- it was built from a copy that didn't have it yet.
--
-- This is the same resolve_profile() body as 94 (conflict-safe inserts),
-- with 91's `v_email := lower(v_email);` restored. No other change.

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
      values (v_uid, v_profile_id, v_email)
      on conflict (supabase_user_id) do nothing;
      update profile_link_tokens set used_at = now() where token = p_token;
      select profile_id into v_profile_id from linked_accounts where supabase_user_id = v_uid;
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
    on conflict ((lower(primary_email))) do nothing
    returning id into v_profile_id;
    if v_profile_id is null then
      select id into v_profile_id from profiles where lower(primary_email) = lower(v_email);
    end if;
  end if;

  insert into linked_accounts (supabase_user_id, profile_id, email)
  values (v_uid, v_profile_id, v_email)
  on conflict (supabase_user_id) do nothing;
  select profile_id into v_profile_id from linked_accounts where supabase_user_id = v_uid;

  return v_profile_id;
end;
$$;
