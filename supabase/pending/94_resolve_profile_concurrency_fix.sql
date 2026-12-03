-- AuthContext.jsx's effect fires loadProfile() from both the initial
-- getSession().then() and the onAuthStateChange subscription, so a brand-new
-- session (first sign-in with a given auth identity, any provider) calls
-- resolve_profile() twice, concurrently, with the same v_uid. Both calls
-- agree on the same target profile, but only one insert can win
-- linked_accounts' supabase_user_id primary key (case 2 and case 3) — the
-- loser raised a duplicate-key exception, which the frontend showed as "We
-- couldn't load your profile." Reproduced 2026-12-03 for michael_buchanan@
-- sil.org's first SSO sign-in (existing Google-linked profile, same race
-- would've hit a first Google sign-in too — SSO's rollout just produced a
-- burst of first-time logins at once). john_ross and kate_brenner did the
-- identical Google-then-SSO relink minutes/days apart and won the race both
-- times, which is why this wasn't caught sooner.
--
-- Fix: make every linked_accounts/profiles insert here conflict-safe and
-- re-select afterward, so a losing concurrent call converges on the winner's
-- row instead of throwing. Only change from the body in schema.sql (keep
-- both in sync) is the three `on conflict` additions and their re-selects.
--
-- schema.sql is shared with the helpdesk app's repo — copy this over there too.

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
