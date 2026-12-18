-- ─── LICENSE MANAGER — DISASTER-RECOVERY RESTORE ─────────────────────────────
-- GENERATED from the live database by .github/workflows/dr-schema-snapshot.yml.
-- Do not edit by hand — changes are overwritten on the next snapshot. For the
-- reasoning behind any of this, see schema.sql / schema_licenses.sql and
-- pending/*.sql (comments don't survive the dump).
--
-- Restores SCHEMA ONLY (tables, functions, RLS, grants, cron jobs) onto a
-- FRESH Supabase project. Data comes from Supabase's backups, not this file.
-- Not safe to re-run against a database that already has the schema.
--
-- Run it with psql (the file is too large to paste comfortably into the SQL
-- Editor):
--   psql "<new project's Session pooler URI>" -v ON_ERROR_STOP=1 -f supabase/dr/restore.sql
--
-- Things this file does NOT restore — redo by hand on a new project:
--   - Vault secret 'cron_secret' (the cron jobs below read it by name), and
--     the matching CRON_SECRET Edge Function secret plus every other
--     `supabase secrets set` value
--   - Edge Functions themselves (deploy.yml redeploys them on push)
--   - Auth settings: Google provider, redirect URLs, allowed domains
--   - The project ref baked into the cron job URLs and the frontend's
--     Supabase URL/key (Amplify env vars) and customHttp.yml's CSP
--     connect-src — all point at the old project if it changed




SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "pg_catalog";






CREATE SCHEMA IF NOT EXISTS "dashboard";


ALTER SCHEMA "dashboard" OWNER TO "postgres";


CREATE SCHEMA IF NOT EXISTS "finance";


ALTER SCHEMA "finance" OWNER TO "postgres";


CREATE SCHEMA IF NOT EXISTS "helpdesk";


ALTER SCHEMA "helpdesk" OWNER TO "postgres";


CREATE EXTENSION IF NOT EXISTS "pg_net" WITH SCHEMA "finance";






COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "citext" WITH SCHEMA "public";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "vector" WITH SCHEMA "public";






CREATE TYPE "finance"."event_action" AS ENUM (
    'submit',
    'approve',
    'request_edit',
    'admin_request_edit',
    'resubmit',
    'duplicate',
    'reject',
    'cancel',
    'execute',
    'add_attachment',
    'delete_attachment',
    'add_comment',
    'add_watcher',
    'remove_watcher',
    'view'
);


ALTER TYPE "finance"."event_action" OWNER TO "postgres";


CREATE TYPE "finance"."finance_role" AS ENUM (
    'admin',
    'requestor'
);


ALTER TYPE "finance"."finance_role" OWNER TO "postgres";


CREATE TYPE "finance"."request_status" AS ENUM (
    'pending_approver1',
    'pending_approver2',
    'pending_processor',
    'pending_finance_approver',
    'edit_requested',
    'approved',
    'executed',
    'rejected',
    'cancelled'
);


ALTER TYPE "finance"."request_status" OWNER TO "postgres";


CREATE TYPE "finance"."next_step_result" AS (
	"new_status" "finance"."request_status",
	"next_approver_email" "public"."citext",
	"next_step" smallint,
	"edit_return_to_step" smallint
);


ALTER TYPE "finance"."next_step_result" OWNER TO "postgres";


CREATE TYPE "finance"."notification_recipient" AS (
	"email" "public"."citext",
	"subject" "text",
	"html_body" "text",
	"urgent" boolean
);


ALTER TYPE "finance"."notification_recipient" OWNER TO "postgres";


CREATE TYPE "finance"."notification_status" AS ENUM (
    'pending',
    'sending',
    'sent',
    'failed',
    'dead'
);


ALTER TYPE "finance"."notification_status" OWNER TO "postgres";


CREATE TYPE "finance"."request_type" AS ENUM (
    'check_ach',
    'transfer_ou',
    'non_us_vendor',
    'reimbursement',
    'transfer_member',
    'grant',
    'project_funding',
    'advance'
);


ALTER TYPE "finance"."request_type" OWNER TO "postgres";


CREATE TYPE "helpdesk"."ticket_status" AS ENUM (
    'new',
    'open',
    'waiting',
    'paused',
    'resolved',
    'closed',
    'deleted'
);


ALTER TYPE "helpdesk"."ticket_status" OWNER TO "postgres";


CREATE TYPE "public"."audit_action" AS ENUM (
    'requested',
    'auto_approved',
    'approved',
    'declined',
    'activated',
    'revoked',
    'cancelled',
    'sk_verified',
    'imported',
    'sk_merged',
    'suite_key_updated'
);


ALTER TYPE "public"."audit_action" OWNER TO "postgres";


CREATE TYPE "public"."billing_cycle" AS ENUM (
    'annual',
    'monthly',
    'one_time'
);


ALTER TYPE "public"."billing_cycle" OWNER TO "postgres";


CREATE TYPE "public"."contract_binding" AS ENUM (
    'non_binding',
    'partly_binding',
    'binding'
);


ALTER TYPE "public"."contract_binding" OWNER TO "postgres";


CREATE TYPE "public"."contract_doc_role" AS ENUM (
    'original',
    'amendment',
    'exhibit',
    'correspondence',
    'other',
    'msa'
);


ALTER TYPE "public"."contract_doc_role" OWNER TO "postgres";


CREATE TYPE "public"."contract_renewal_type" AS ENUM (
    'none',
    'automatic',
    'option_to_renew',
    'manual'
);


ALTER TYPE "public"."contract_renewal_type" OWNER TO "postgres";


CREATE TYPE "public"."contract_role" AS ENUM (
    'viewer',
    'contributor',
    'auditor',
    'admin'
);


ALTER TYPE "public"."contract_role" OWNER TO "postgres";


CREATE TYPE "public"."contract_sensitivity" AS ENUM (
    'standard',
    'restricted'
);


ALTER TYPE "public"."contract_sensitivity" OWNER TO "postgres";


CREATE TYPE "public"."contract_status" AS ENUM (
    'draft',
    'active',
    'expired',
    'terminated',
    'superseded',
    'completed'
);


ALTER TYPE "public"."contract_status" OWNER TO "postgres";


CREATE TYPE "public"."identity_provider" AS ENUM (
    'google_oauth',
    'workspace',
    'external'
);


ALTER TYPE "public"."identity_provider" OWNER TO "postgres";


CREATE TYPE "public"."profile_status" AS ENUM (
    'active',
    'pending',
    'disabled'
);


ALTER TYPE "public"."profile_status" OWNER TO "postgres";


CREATE TYPE "public"."renewal_status" AS ENUM (
    'none',
    'opted_in',
    'opted_out'
);


ALTER TYPE "public"."renewal_status" OWNER TO "postgres";


CREATE TYPE "public"."subscription_billing_type" AS ENUM (
    'suite_key',
    'gtis',
    'ministry',
    'free'
);


ALTER TYPE "public"."subscription_billing_type" OWNER TO "postgres";


CREATE TYPE "public"."subscription_status" AS ENUM (
    'pending_sk_verification',
    'pending',
    'approved',
    'active',
    'declined',
    'revoked',
    'cancelled'
);


ALTER TYPE "public"."subscription_status" OWNER TO "postgres";


CREATE TYPE "public"."user_role" AS ENUM (
    'member',
    'admin'
);


ALTER TYPE "public"."user_role" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."backfill_licenses"("p_from" "date", "p_to" "date" DEFAULT CURRENT_DATE) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'dashboard', 'public'
    AS $$
begin
  delete from dashboard.license_daily where as_of between p_from and p_to;
  insert into dashboard.license_daily (as_of, license_id, license_name, ou_code, active_count)
  with ev as (
    select subscription_id,
           min(created_at::date) filter (where action in ('activated','imported')) as first_on,
           max(created_at::date) filter (where action in ('revoked','cancelled'))  as last_off
    from public.audit_log where subscription_id is not null group by subscription_id
  ),
  iv as (
    select s.license_id,
           coalesce(sk.ou_code, skc.ou_code, '') as ou_code,
           coalesce(s.activated_at, ev.first_on, s.start_date) as start_d,
           case when s.status = 'active' then null else ev.last_off end as end_d
    from public.subscriptions s
    left join ev on ev.subscription_id = s.id
    left join public.suite_keys sk on sk.suite_key = s.suite_key
    left join public.suite_keys_current skc on skc.suite_key = s.suite_key
    where s.status = 'active'
       or (s.status in ('revoked','cancelled') and ev.last_off is not null)
  )
  select d::date, l.id, l.name, iv.ou_code, count(*)
  from generate_series(p_from, p_to, interval '1 day') d
  join iv on iv.start_d <= d::date and (iv.end_d is null or d::date < iv.end_d)
  join public.licenses l on l.id = iv.license_id
  group by d::date, l.id, l.name, iv.ou_code;
end $$;


ALTER FUNCTION "dashboard"."backfill_licenses"("p_from" "date", "p_to" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."helpdesk_by_desk"("p_to" "date", "p_ous" "text"[] DEFAULT NULL::"text"[]) RETURNS TABLE("desk_slug" "text", "status" "text", "ticket_count" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  select x.desk_slug, x.status, sum(x.ticket_count)::bigint
  from dashboard.helpdesk_daily x
  where x.as_of = (select max(y.as_of) from dashboard.helpdesk_daily y where y.as_of <= p_to)
    and (p_ous is null or x.requester_sco = any(p_ous))
  group by x.desk_slug, x.status;
$$;


ALTER FUNCTION "dashboard"."helpdesk_by_desk"("p_to" "date", "p_ous" "text"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."helpdesk_series"("p_from" "date", "p_to" "date", "p_ous" "text"[] DEFAULT NULL::"text"[]) RETURNS TABLE("as_of" "date", "status" "text", "ticket_count" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  select x.as_of, x.status, sum(x.ticket_count)::bigint
  from dashboard.helpdesk_daily x
  where x.as_of between p_from and p_to
    and (p_ous is null or x.requester_sco = any(p_ous))
  group by x.as_of, x.status
  order by x.as_of;
$$;


ALTER FUNCTION "dashboard"."helpdesk_series"("p_from" "date", "p_to" "date", "p_ous" "text"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."is_viewer"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'dashboard', 'public'
    AS $$
  select exists (
    select 1 from dashboard.viewers v
    where lower(v.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;


ALTER FUNCTION "dashboard"."is_viewer"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."license_latest"("p_to" "date", "p_ous" "text"[] DEFAULT NULL::"text"[]) RETURNS TABLE("license_name" "text", "active_count" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  select x.license_name, sum(x.active_count)::bigint
  from dashboard.license_daily x
  where x.as_of = (select max(y.as_of) from dashboard.license_daily y where y.as_of <= p_to)
    and (p_ous is null or x.ou_code = any(p_ous))
  group by x.license_name
  order by 2 desc;
$$;


ALTER FUNCTION "dashboard"."license_latest"("p_to" "date", "p_ous" "text"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."license_series"("p_from" "date", "p_to" "date", "p_ous" "text"[] DEFAULT NULL::"text"[], "p_top" integer DEFAULT 8) RETURNS TABLE("as_of" "date", "license_name" "text", "active_count" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  with latest as (select max(x.as_of) as d from dashboard.license_daily x where x.as_of <= p_to),
  top_l as (
    select x.license_id from dashboard.license_daily x, latest
    where x.as_of = latest.d and (p_ous is null or x.ou_code = any(p_ous))
    group by x.license_id order by sum(x.active_count) desc limit p_top)
  select x.as_of, x.license_name, sum(x.active_count)::bigint
  from dashboard.license_daily x
  where x.as_of between p_from and p_to
    and x.license_id in (select license_id from top_l)
    and (p_ous is null or x.ou_code = any(p_ous))
  group by x.as_of, x.license_name
  order by x.as_of;
$$;


ALTER FUNCTION "dashboard"."license_series"("p_from" "date", "p_to" "date", "p_ous" "text"[], "p_top" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."snapshot_helpdesk"("p_day" "date" DEFAULT CURRENT_DATE) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'dashboard', 'public'
    AS $$
begin
  delete from dashboard.helpdesk_daily where as_of = p_day;
  insert into dashboard.helpdesk_daily (as_of, desk_slug, requester_sco, status, ticket_count)
  select p_day, coalesce(d.slug, ''), coalesce(p.sco, ''), t.status::text, count(*)
  from helpdesk.tickets t
  left join helpdesk.desks d on d.id = t.current_desk_id
  left join helpdesk.requesters r on r.id = t.requester_id
  left join public.profiles p on p.id = r.profile_id
  where t.deleted_at is null
  group by coalesce(d.slug, ''), coalesce(p.sco, ''), t.status::text;
end $$;


ALTER FUNCTION "dashboard"."snapshot_helpdesk"("p_day" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "dashboard"."snapshot_licenses"("p_day" "date" DEFAULT CURRENT_DATE) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'dashboard', 'public'
    AS $$
begin
  delete from dashboard.license_daily where as_of = p_day;
  insert into dashboard.license_daily (as_of, license_id, license_name, ou_code, active_count)
  select p_day, l.id, l.name, coalesce(sk.ou_code, skc.ou_code, ''), count(*)
  from public.subscriptions s
  join public.licenses l on l.id = s.license_id
  left join public.suite_keys sk on sk.suite_key = s.suite_key
  left join public.suite_keys_current skc on skc.suite_key = s.suite_key
  where s.status = 'active'
  group by l.id, l.name, coalesce(sk.ou_code, skc.ou_code, '');
end $$;


ALTER FUNCTION "dashboard"."snapshot_licenses"("p_day" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_append_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_metadata" "jsonb" DEFAULT '{}'::"jsonb") RETURNS bigint
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_prev bytea; v_now timestamptz := clock_timestamp(); v_hash bytea; v_id bigint;
begin
  select audit_chain_head into v_prev from requests where id = p_request_id;

  v_hash := extensions.digest(convert_to(_canonical_event_text(p_request_id, p_actor_email, p_action,
              p_from_status, p_to_status, p_step_number, p_comments, v_now, v_prev), 'UTF8'), 'sha256');

  insert into request_events (
    request_id, actor_email, actor_name, action, from_status, to_status,
    step_number, comments, metadata, occurred_at, prev_hash, row_hash
  ) values (
    p_request_id, p_actor_email, p_actor_name, p_action, p_from_status, p_to_status,
    p_step_number, p_comments, p_metadata, v_now, v_prev, v_hash
  ) returning id into v_id;

  update requests set audit_chain_head = v_hash where id = p_request_id;
  return v_id;
end;
$$;


ALTER FUNCTION "finance"."_append_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_metadata" "jsonb") OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "finance"."request_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "finance"."request_id_seq" OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "finance"."requests" (
    "id" "text" DEFAULT ('REQ-'::"text" || "lpad"(("nextval"('"finance"."request_id_seq"'::"regclass"))::"text", 4, '0'::"text")) NOT NULL,
    "request_type" "finance"."request_type" NOT NULL,
    "status" "finance"."request_status" NOT NULL,
    "sco_code" "text" NOT NULL,
    "requestor_email" "public"."citext" NOT NULL,
    "requestor_name" "text",
    "submitted_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "summary" "text" NOT NULL,
    "description" "text",
    "usd_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "local_currency_amount" numeric(14,2),
    "currency_name" "text",
    "gl_code" "text",
    "suite_key" "text",
    "suite_key_fees" "text",
    "transfer_method" "text",
    "pay_to" "text",
    "recipient_acct_name" "text",
    "recipient_acct_number" "text",
    "recipient_address" "text",
    "recipient_city" "text",
    "recipient_country" "text",
    "bank_name" "text",
    "swift_aba_routing" "text",
    "bank_address" "text",
    "iban_clabe" "text",
    "intl_routing_code" "text",
    "ach_routing_number" "text",
    "intermediary_bank" "text",
    "note_to_recipient" "text",
    "contact_name" "text",
    "contact_phone" "text",
    "approver1_email" "public"."citext",
    "approver1_name" "text",
    "approver2_email" "public"."citext",
    "approver2_name" "text",
    "requires_approver2" boolean DEFAULT false NOT NULL,
    "requires_finance_approver" boolean DEFAULT true NOT NULL,
    "current_approver_email" "public"."citext",
    "current_step" smallint NOT NULL,
    "edit_return_to_step" smallint,
    "cancelled_at" timestamp with time zone,
    "cancelled_by" "public"."citext",
    "audit_chain_head" "bytea",
    "bank_city" "text",
    "bank_country" "text",
    CONSTRAINT "requests_current_step_check" CHECK ((("current_step" >= 1) AND ("current_step" <= 6)))
);


ALTER TABLE "finance"."requests" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_approver_still_eligible"("r" "finance"."requests") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select r.status not in ('pending_approver1', 'pending_approver2')
    or exists (
      select 1 from sco_approvers a
      where a.sco_code = r.sco_code and a.email = r.current_approver_email
    )
$$;


ALTER FUNCTION "finance"."_approver_still_eligible"("r" "finance"."requests") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_build_notification"("r" "finance"."requests", "p_app_name" "text", "p_app_url" "text", "p_email" "public"."citext", "p_subject" "text", "p_heading" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_assignee_name" "text", "p_footer" "text", "p_urgent" boolean) RETURNS "finance"."notification_recipient"
    LANGUAGE "sql" STABLE
    AS $$
  select p_email, p_subject,
    build_email_body(p_app_name, p_heading, r.summary, r.id, r.request_type, r.usd_amount,
      r.local_currency_amount, r.currency_name, r.sco_code, r.requestor_name,
      p_assignee_name, p_status_line, p_reason, p_reason_author, p_app_url, p_footer),
    p_urgent
$$;


ALTER FUNCTION "finance"."_build_notification"("r" "finance"."requests", "p_app_name" "text", "p_app_url" "text", "p_email" "public"."citext", "p_subject" "text", "p_heading" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_assignee_name" "text", "p_footer" "text", "p_urgent" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_can_view_request"("r" "finance"."requests", "p_email" "public"."citext") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select has_role('admin')
    or p_email = r.requestor_email
    or p_email = r.approver1_email
    or (r.approver2_email is not null and p_email = r.approver2_email)
    or is_ap_clerk_for_sco(p_email, r.sco_code)
    or is_finance_approver_for_sco(p_email, r.sco_code)
    or p_email = any(get_watcher_emails(r.id))
$$;


ALTER FUNCTION "finance"."_can_view_request"("r" "finance"."requests", "p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_canonical_event_text"("p_request_id" "text", "p_actor_email" "public"."citext", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_prev_hash" "bytea") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select p_request_id || '|' || p_actor_email || '|' || p_action::text || '|'
    || coalesce(p_from_status::text, '') || '|' || coalesce(p_to_status::text, '') || '|'
    || coalesce(p_step_number::text, '') || '|' || coalesce(p_comments, '') || '|'
    || extract(epoch from p_occurred_at)::text || '|' || coalesce(encode(p_prev_hash, 'hex'), '')
$$;


ALTER FUNCTION "finance"."_canonical_event_text"("p_request_id" "text", "p_actor_email" "public"."citext", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_prev_hash" "bytea") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_check_gl_lines_sum"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_sum numeric; v_type request_type; v_amt numeric;
begin
  select request_type, usd_amount into v_type, v_amt
    from requests where id = coalesce(new.request_id, old.request_id);

  if v_type is distinct from 'check_ach' then
    return coalesce(new, old);
  end if;

  select coalesce(sum(amount), 0) into v_sum
    from request_gl_lines where request_id = coalesce(new.request_id, old.request_id);

  if round(v_sum, 2) <> round(v_amt, 2) then
    raise exception 'GL lines (sum=%) must equal USD amount (%)', v_sum, v_amt;
  end if;

  return coalesce(new, old);
end;
$$;


ALTER FUNCTION "finance"."_check_gl_lines_sum"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_display_name"("p_email" "public"."citext", "p_sco_code" "text" DEFAULT NULL::"text") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(
    (select display_name from user_sco_assignments
       where email = p_email and sco_code = p_sco_code
       and display_name is not null and btrim(display_name) <> '' limit 1),
    (select name from sco_approvers where email = p_email and sco_code = p_sco_code limit 1),
    (select p.display_name from profiles p where lower(p.primary_email) = lower(p_email::text)),
    split_part(p_email::text, '@', 1)
  )
$$;


ALTER FUNCTION "finance"."_display_name"("p_email" "public"."citext", "p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_enforce_wycliffe_guard"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_sco_name text;
begin
  select sco_name into v_sco_name from sco_config where sco_code = new.sco_code;
  if v_sco_name ~* 'wycliffe' and new.request_type <> 'transfer_ou' then
    raise exception 'Wycliffe SCOs may only submit Transfer to SIL OU/Alliance requests.';
  end if;
  return new;
end;
$$;


ALTER FUNCTION "finance"."_enforce_wycliffe_guard"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_enqueue_notifications"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  insert into notification_outbox (
    request_id, action, actor_email, actor_name, comments, previous_status,
    recipient_email, subject, html_body, urgent
  )
  select r.id, p_action, p_actor_email, p_actor_name, p_comments, p_previous_status,
    n.email, n.subject, n.html_body, n.urgent
  from compute_recipients(r, p_action, p_actor_email, p_actor_name, p_comments, p_previous_status) n
  where n.email is not null;
end;
$$;


ALTER FUNCTION "finance"."_enqueue_notifications"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_is_current_approver"("r" "finance"."requests", "p_email" "public"."citext") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = r.current_approver_email
    or (r.status = 'pending_processor' and is_ap_clerk_for_sco(p_email, r.sco_code))
    or (r.status = 'pending_finance_approver' and is_finance_approver_for_sco(p_email, r.sco_code))
$$;


ALTER FUNCTION "finance"."_is_current_approver"("r" "finance"."requests", "p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_mask_value"("v" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case
    when v is null or v = '' then v
    when length(v) > 4 then '••••' || right(v, 4)
    else '••••'
  end
$$;


ALTER FUNCTION "finance"."_mask_value"("v" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_request_to_jsonb"("r" "finance"."requests", "p_email" "public"."citext") RETURNS "jsonb"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare result jsonb;
begin
  result := to_jsonb(r) - 'audit_chain_head'
    || jsonb_build_object(
      'current_assignee_name', get_current_assignee_name(r),
      'wasDuplicated', exists (
        select 1 from request_events e where e.request_id = r.id and e.action = 'duplicate'
      ),
      'viewer_is_ap_clerk', is_ap_clerk_for_sco(p_email, r.sco_code),
      'viewer_is_finance_approver', is_finance_approver_for_sco(p_email, r.sco_code)
    );

  if not _unmask_allowed(r, p_email) then
    result := result || jsonb_build_object(
      'recipient_acct_number', _mask_value(r.recipient_acct_number),
      'swift_aba_routing',     _mask_value(r.swift_aba_routing),
      'iban_clabe',            _mask_value(r.iban_clabe),
      'intl_routing_code',     _mask_value(r.intl_routing_code),
      'ach_routing_number',    _mask_value(r.ach_routing_number),
      'sensitiveFieldsMasked', jsonb_build_array(
        'recipient_acct_number', 'swift_aba_routing', 'iban_clabe',
        'intl_routing_code', 'ach_routing_number'
      )
    );
  else
    result := result || jsonb_build_object('sensitiveFieldsMasked', '[]'::jsonb);
  end if;

  return result;
end;
$$;


ALTER FUNCTION "finance"."_request_to_jsonb"("r" "finance"."requests", "p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."_unmask_allowed"("r" "finance"."requests", "p_email" "public"."citext") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = r.requestor_email
    or is_ap_clerk_for_sco(p_email, r.sco_code)
    or is_finance_approver_for_sco(p_email, r.sco_code)
$$;


ALTER FUNCTION "finance"."_unmask_allowed"("r" "finance"."requests", "p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."add_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_is_proof_of_payment" boolean DEFAULT false) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email(); v_id uuid;
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;

  if p_is_proof_of_payment then
    if not (is_ap_clerk_for_sco(me, r.sco_code) or has_role('admin')) then
      raise exception 'Only the AP Clerk or an admin may add a post-execution attachment.';
    end if;
  else
    if not (me = r.requestor_email or has_role('admin')) then
      raise exception 'Only the requestor or an admin may add attachments.';
    end if;
    if r.status not in ('pending_approver1', 'pending_approver2', 'pending_processor', 'edit_requested') then
      raise exception 'Attachments can only be added before the request reaches the Finance Approver.';
    end if;
  end if;

  insert into attachments (request_id, storage_path, original_filename, content_type, size_bytes, uploaded_by, is_proof_of_payment)
    values (p_request_id, p_storage_path, p_original_filename, p_content_type, p_size_bytes, me, p_is_proof_of_payment)
    returning id into v_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'add_attachment',
    r.status, r.status, r.current_step, 'Added attachment: ' || p_original_filename, '{}'::jsonb);

  return jsonb_build_object('ok', true, 'attachmentId', v_id);
end;
$$;


ALTER FUNCTION "finance"."add_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_is_proof_of_payment" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."add_comment"("p_request_id" "text", "p_text" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email();
begin
  if p_text is null or btrim(p_text) = '' then raise exception 'Comment text is required.'; end if;
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not _can_view_request(r, me) then raise exception 'You do not have permission to comment on this request.'; end if;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'add_comment', r.status, r.status, r.current_step, p_text, '{}'::jsonb);
  perform _enqueue_notifications(r, 'add_comment', me, _display_name(me, r.sco_code), p_text, r.status);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."add_comment"("p_request_id" "text", "p_text" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."add_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email(); v_named boolean;
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;

  v_named := me = r.requestor_email or me = r.approver1_email
    or (r.approver2_email is not null and me = r.approver2_email)
    or is_ap_clerk_for_sco(me, r.sco_code) or is_finance_approver_for_sco(me, r.sco_code);
  if not (v_named or has_role('admin')) then
    raise exception 'Only a named party on this request or an admin may add a watcher.';
  end if;

  if exists (select 1 from watchers where request_id = p_request_id and email = p_watcher_email) then
    return jsonb_build_object('ok', true, 'alreadyWatching', true);
  end if;

  insert into watchers (request_id, email, added_by) values (p_request_id, p_watcher_email, me);
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'add_watcher', r.status, r.status, r.current_step,
    'Added watcher: ' || p_watcher_email, '{}'::jsonb);

  return jsonb_build_object('ok', true, 'alreadyWatching', false);
end;
$$;


ALTER FUNCTION "finance"."add_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_activate_profile"("p_email" "public"."citext") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not finance.has_role('admin') then raise exception 'Admin access required.'; end if;
  update profiles set status = 'active' where lower(primary_email) = lower(p_email::text);
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_activate_profile"("p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_add_org_watcher"("p_sco_code" "text", "p_email" "public"."citext", "p_name" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  insert into org_watchers (sco_code, email, name, added_by) values (p_sco_code, p_email, p_name, current_email())
    on conflict (sco_code, email) do update set name = excluded.name;
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_add_org_watcher"("p_sco_code" "text", "p_email" "public"."citext", "p_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_bulk_import_gl_codes"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  v_row jsonb; v_idx int := 0; v_line int;
  v_errors text[] := '{}';
  v_code text;
  v_created int := 0; v_updated int := 0;
  v_existed boolean;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_rows is null or jsonb_array_length(p_rows) = 0 then raise exception 'No rows provided.'; end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_idx := v_idx + 1; v_line := v_idx + 1;
    if coalesce(btrim(v_row->>'glCode'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': GL Code is required.');
    end if;
  end loop;
  if array_length(v_errors, 1) > 0 then
    raise exception '%', array_to_string(v_errors, E'\n');
  end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_code := btrim(v_row->>'glCode');
    v_existed := exists (select 1 from gl_codes where gl_code = v_code);
    insert into gl_codes (gl_code, description) values (v_code, v_row->>'description')
      on conflict (gl_code) do update set description = excluded.description, updated_at = now();
    if v_existed then v_updated := v_updated + 1; else v_created := v_created + 1; end if;
  end loop;

  return jsonb_build_object('ok', true, 'created', v_created, 'updated', v_updated, 'total', v_created + v_updated);
end;
$$;


ALTER FUNCTION "finance"."admin_bulk_import_gl_codes"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_bulk_import_sco_approvers"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $_$
declare
  v_row jsonb; v_idx int := 0; v_line int;
  v_errors text[] := '{}';
  v_code text; v_email text;
  v_sco_map jsonb := '{}'::jsonb; v_sco jsonb;
  v_created int := 0; v_updated int := 0;
  v_existed boolean;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_rows is null or jsonb_array_length(p_rows) = 0 then raise exception 'No rows provided.'; end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_idx := v_idx + 1; v_line := v_idx + 1;
    if coalesce(btrim(v_row->>'scoCode'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': SCO Code is required.');
    end if;
    if coalesce(btrim(v_row->>'scoName'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': SCO Name is required.');
    end if;
    if coalesce(btrim(v_row->>'approverEmail'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': Approver Email is required.');
    elsif (v_row->>'approverEmail') !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
      v_errors := v_errors || ('Row ' || v_line || ': Approver Email "' || (v_row->>'approverEmail') || '" is not valid.');
    end if;
  end loop;
  if array_length(v_errors, 1) > 0 then
    raise exception '%', array_to_string(v_errors, E'\n');
  end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_code := btrim(v_row->>'scoCode');
    v_email := lower(btrim(v_row->>'approverEmail'));
    v_sco := v_sco_map->v_code;
    if v_sco is null then
      v_sco := jsonb_build_object('scoName', btrim(v_row->>'scoName'), 'approvers', '[]'::jsonb);
    end if;
    if not exists (
      select 1 from jsonb_array_elements(v_sco->'approvers') a where lower(a->>'email') = v_email
    ) then
      v_sco := jsonb_set(v_sco, '{approvers}', (v_sco->'approvers') || jsonb_build_object(
        'email', v_email, 'name', coalesce(nullif(btrim(v_row->>'approverName'), ''), split_part(v_email, '@', 1))
      ));
    end if;
    v_sco_map := jsonb_set(v_sco_map, array[v_code], v_sco);
  end loop;

  for v_code in select jsonb_object_keys(v_sco_map) loop
    v_sco := v_sco_map->v_code;
    v_existed := exists (select 1 from sco_config where sco_code = v_code);
    perform admin_save_sco(v_code, v_sco->>'scoName', v_sco->'approvers');
    if v_existed then v_updated := v_updated + 1; else v_created := v_created + 1; end if;
  end loop;

  return jsonb_build_object('ok', true, 'created', v_created, 'updated', v_updated, 'total', v_created + v_updated);
end;
$_$;


ALTER FUNCTION "finance"."admin_bulk_import_sco_approvers"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_bulk_import_user_assignments"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $_$
declare
  v_row jsonb; v_idx int := 0; v_line int;
  v_errors text[] := '{}';
  v_email citext; v_code text;
  v_created int := 0; v_updated int := 0;
  v_existed boolean;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_rows is null or jsonb_array_length(p_rows) = 0 then raise exception 'No rows provided.'; end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_idx := v_idx + 1; v_line := v_idx + 1;
    if coalesce(btrim(v_row->>'email'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': Email is required.');
    elsif (v_row->>'email') !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
      v_errors := v_errors || ('Row ' || v_line || ': Email "' || (v_row->>'email') || '" is not valid.');
    end if;
    if coalesce(btrim(v_row->>'scoCode'), '') = '' then
      v_errors := v_errors || ('Row ' || v_line || ': SCO Code is required.');
    elsif not exists (select 1 from sco_config where sco_code = btrim(v_row->>'scoCode')) then
      v_errors := v_errors || ('Row ' || v_line || ': Unknown SCO code "' || (v_row->>'scoCode') || '".');
    end if;
  end loop;
  if array_length(v_errors, 1) > 0 then
    raise exception '%', array_to_string(v_errors, E'\n');
  end if;

  for v_row in select * from jsonb_array_elements(p_rows) loop
    v_email := (v_row->>'email')::citext;
    v_code := btrim(v_row->>'scoCode');
    v_existed := exists (select 1 from user_sco_assignments where email = v_email and sco_code = v_code);
    perform admin_save_user_assignment(v_email, v_code, nullif(btrim(v_row->>'name'), ''));
    if v_existed then v_updated := v_updated + 1; else v_created := v_created + 1; end if;
  end loop;

  return jsonb_build_object('ok', true, 'created', v_created, 'updated', v_updated, 'total', v_created + v_updated);
end;
$_$;


ALTER FUNCTION "finance"."admin_bulk_import_user_assignments"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_delete_gl_code"("p_gl_code" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  delete from gl_codes where gl_code = p_gl_code;
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_delete_gl_code"("p_gl_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_delete_sco"("p_sco_code" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_request_count int;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;

  select count(*) into v_request_count from requests where sco_code = p_sco_code;
  if v_request_count > 0 then
    raise exception 'Cannot delete SCO %: % request(s) still reference it.', p_sco_code, v_request_count;
  end if;

  delete from sco_config where sco_code = p_sco_code;
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_delete_sco"("p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_delete_user_assignment"("p_email" "public"."citext", "p_sco_code" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  delete from user_sco_assignments where email = p_email and sco_code = p_sco_code;
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_delete_user_assignment"("p_email" "public"."citext", "p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_audit_log"("p_limit" integer DEFAULT 500, "p_request_id" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'eventId', e.id, 'requestId', e.request_id, 'actorEmail', e.actor_email,
      'actorName', e.actor_name, 'action', e.action, 'fromStatus', e.from_status,
      'toStatus', e.to_status, 'stepNumber', e.step_number, 'comments', e.comments,
      'occurredAt', e.occurred_at
    ) order by e.occurred_at desc), '[]'::jsonb)
    from (
      select * from request_events e
      where p_request_id is null or e.request_id = p_request_id
      order by e.occurred_at desc limit p_limit
    ) e
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_audit_log"("p_limit" integer, "p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_gl_codes"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object('glCode', gl_code, 'description', description) order by gl_code), '[]'::jsonb)
    from gl_codes
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_gl_codes"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_notification_queue_status"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return jsonb_build_object(
    'pending', (select count(*) from notification_outbox where status in ('pending', 'failed')),
    'sending', (select count(*) from notification_outbox where status = 'sending'),
    'sent', (select count(*) from notification_outbox where status = 'sent'),
    'dead', (select count(*) from notification_outbox where status = 'dead'),
    'total', (select count(*) from notification_outbox)
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_notification_queue_status"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_org_watchers"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', id, 'scoCode', sco_code, 'email', email, 'name', name, 'addedBy', added_by, 'addedAt', added_at
    ) order by sco_code, email), '[]'::jsonb)
    from org_watchers
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_org_watchers"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_pending_roles"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not finance.has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', id, 'email', email,
      'roles', array_remove(array[
        case when is_admin then 'admin' end,
        case when is_requestor then 'requestor' end
      ], null),
      'invitedBy', invited_by, 'createdAt', created_at
    ) order by email), '[]'::jsonb)
    from finance.finance_pending_permissions
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_pending_roles"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_profiles"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not finance.has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'profileId', p.id, 'displayName', p.display_name, 'email', p.primary_email,
      'roles', array_remove(array[
        case when coalesce(fp.is_admin, false) then 'admin' end,
        case when coalesce(fp.is_requestor, false) then 'requestor' end
      ], null),
      'status', p.status, 'provider', p.provider, 'createdAt', p.created_at
    ) order by p.primary_email), '[]'::jsonb)
    from profiles p
    left join finance.finance_permissions fp on fp.profile_id = p.id
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_profiles"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_purge_log"("p_limit" integer DEFAULT 200) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', id, 'purgedAt', purged_at, 'requestId', request_id, 'requestType', request_type,
      'requestorEmail', requestor_email, 'submittedAt', submitted_at, 'finalStatus', final_status,
      'finalDate', final_date, 'attachmentsDeleted', attachments_deleted, 'reason', reason,
      'initiatedBy', initiated_by, 'eventsRetained', events_retained
    ) order by purged_at desc), '[]'::jsonb)
    from (select * from purge_log order by purged_at desc limit p_limit) p
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_purge_log"("p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_sco_config"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'scoCode', c.sco_code, 'scoName', c.sco_name,
      'eligibleApprovers', (
        select coalesce(jsonb_agg(jsonb_build_object('email', a.email, 'name', a.name) order by a.sort_order), '[]'::jsonb)
        from sco_approvers a where a.sco_code = c.sco_code
      )
    ) order by c.sco_code), '[]'::jsonb)
    from sco_config c
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_sco_config"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_settings"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (select coalesce(jsonb_object_agg(key, value), '{}'::jsonb) from settings);
end;
$$;


ALTER FUNCTION "finance"."admin_get_settings"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_get_user_assignments"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'email', email, 'scoCode', sco_code, 'displayName', display_name
    ) order by email, sco_code), '[]'::jsonb)
    from user_sco_assignments
  );
end;
$$;


ALTER FUNCTION "finance"."admin_get_user_assignments"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_import_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_uploaded_by" "public"."citext", "p_uploaded_at" timestamp with time zone) RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_id uuid;
begin
  if not (has_role('admin') or auth.role() = 'service_role') then raise exception 'Admin access required.'; end if;
  insert into attachments (request_id, storage_path, original_filename, content_type, size_bytes, uploaded_by, uploaded_at)
    values (p_request_id, p_storage_path, p_original_filename, p_content_type, p_size_bytes, p_uploaded_by, p_uploaded_at)
    returning id into v_id;
  return v_id;
end;
$$;


ALTER FUNCTION "finance"."admin_import_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_uploaded_by" "public"."citext", "p_uploaded_at" timestamp with time zone) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_import_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_metadata" "jsonb" DEFAULT '{}'::"jsonb") RETURNS bigint
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_prev bytea; v_hash bytea; v_id bigint;
begin
  if not (has_role('admin') or auth.role() = 'service_role') then raise exception 'Admin access required.'; end if;

  select audit_chain_head into v_prev from requests where id = p_request_id;

  v_hash := extensions.digest(convert_to(_canonical_event_text(p_request_id, p_actor_email, p_action,
              p_from_status, p_to_status, p_step_number, p_comments, p_occurred_at, v_prev), 'UTF8'), 'sha256');

  insert into request_events (
    request_id, actor_email, actor_name, action, from_status, to_status,
    step_number, comments, metadata, occurred_at, prev_hash, row_hash
  ) values (
    p_request_id, p_actor_email, p_actor_name, p_action, p_from_status, p_to_status,
    p_step_number, p_comments, p_metadata, p_occurred_at, v_prev, v_hash
  ) returning id into v_id;

  update requests set audit_chain_head = v_hash where id = p_request_id;
  return v_id;
end;
$$;


ALTER FUNCTION "finance"."admin_import_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_metadata" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_import_request"("p_id" "text", "p_fields" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_line jsonb; v_line_no int := 0;
begin
  if not (has_role('admin') or auth.role() = 'service_role') then raise exception 'Admin access required.'; end if;
  if exists (select 1 from requests where id = p_id) then
    raise exception 'Request % already imported.', p_id;
  end if;

  insert into requests (
    id, request_type, status, sco_code, requestor_email, requestor_name, submitted_at, updated_at,
    summary, description, usd_amount, local_currency_amount, currency_name, gl_code, suite_key,
    suite_key_fees, transfer_method, pay_to, recipient_acct_name, recipient_acct_number,
    recipient_address, recipient_city, recipient_country, bank_name, swift_aba_routing,
    bank_address_country, iban_clabe, intl_routing_code, ach_routing_number, intermediary_bank,
    note_to_recipient, contact_name, contact_phone, approver1_email, approver1_name,
    approver2_email, approver2_name, requires_approver2, requires_finance_approver,
    current_approver_email, current_step, edit_return_to_step, cancelled_at, cancelled_by
  ) values (
    p_id, (p_fields->>'requestType')::request_type, (p_fields->>'status')::request_status,
    p_fields->>'scoCode', p_fields->>'requestorEmail', p_fields->>'requestorName',
    (p_fields->>'submittedAt')::timestamptz, (p_fields->>'updatedAt')::timestamptz,
    p_fields->>'summary', p_fields->>'description',
    coalesce((p_fields->>'usdAmount')::numeric, 0), (p_fields->>'localCurrencyAmount')::numeric,
    p_fields->>'currencyName', p_fields->>'glCode', p_fields->>'suiteKey', p_fields->>'suiteKeyFees',
    p_fields->>'transferMethod', p_fields->>'payTo', p_fields->>'recipientAcctName',
    p_fields->>'recipientAcctNumber', p_fields->>'recipientAddress', p_fields->>'recipientCity',
    p_fields->>'recipientCountry', p_fields->>'bankName', p_fields->>'swiftAbaRouting',
    p_fields->>'bankAddressCountry', p_fields->>'ibanClabe', p_fields->>'intlRoutingCode',
    p_fields->>'achRoutingNumber', p_fields->>'intermediaryBank', p_fields->>'noteToRecipient',
    p_fields->>'contactName', p_fields->>'contactPhone',
    (p_fields->>'approver1Email')::citext, p_fields->>'approver1Name',
    (p_fields->>'approver2Email')::citext, p_fields->>'approver2Name',
    coalesce((p_fields->>'requiresApprover2')::boolean, false),
    coalesce((p_fields->>'requiresFinanceApprover')::boolean, true),
    (p_fields->>'currentApproverEmail')::citext, (p_fields->>'currentStep')::smallint,
    (p_fields->>'editReturnToStep')::smallint,
    (p_fields->>'cancelledAt')::timestamptz, (p_fields->>'cancelledBy')::citext
  );

  if p_fields ? 'glLines' then
    for v_line in select * from jsonb_array_elements(p_fields->'glLines') loop
      v_line_no := v_line_no + 1;
      insert into request_gl_lines (request_id, line_no, gl_code, suite_key, description, amount)
        values (p_id, v_line_no, v_line->>'glCode', v_line->>'suiteKey', v_line->>'description', (v_line->>'amount')::numeric);
    end loop;
  end if;

  return jsonb_build_object('ok', true, 'requestId', p_id);
end;
$$;


ALTER FUNCTION "finance"."admin_import_request"("p_id" "text", "p_fields" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_import_watcher"("p_request_id" "text", "p_email" "public"."citext", "p_added_by" "public"."citext") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not (has_role('admin') or auth.role() = 'service_role') then raise exception 'Admin access required.'; end if;
  insert into watchers (request_id, email, added_by) values (p_request_id, p_email, p_added_by)
    on conflict (request_id, email) do nothing;
end;
$$;


ALTER FUNCTION "finance"."admin_import_watcher"("p_request_id" "text", "p_email" "public"."citext", "p_added_by" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_remove_org_watcher"("p_id" "uuid") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  delete from org_watchers where id = p_id;
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_remove_org_watcher"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_request_edit"("p_request_id" "text", "p_reason" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  r requests%rowtype; me citext := current_email(); v_from request_status; v_from_step smallint;
  step next_step_result;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_reason is null or btrim(p_reason) = '' then raise exception 'A reason is required.'; end if;

  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if r.status not in ('pending_approver1', 'pending_approver2') then
    raise exception 'Send Back for Edit is only available for requests pending Approver 1 or Approver 2.';
  end if;

  v_from := r.status; v_from_step := r.current_step;
  step := determine_next_step(r, 'edit');

  update requests set status = 'edit_requested', updated_at = now(),
    current_approver_email = step.next_approver_email,
    current_step = r.current_step, edit_return_to_step = step.edit_return_to_step
  where id = p_request_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'admin_request_edit', v_from, 'edit_requested',
    v_from_step, p_reason, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'request_edit', me, _display_name(me, r.sco_code), p_reason, v_from);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."admin_request_edit"("p_request_id" "text", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_run_purge"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_count int;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  v_count := purge_eligible_requests(current_email());
  return jsonb_build_object('ok', true, 'purgedCount', v_count);
end;
$$;


ALTER FUNCTION "finance"."admin_run_purge"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_save_gl_code"("p_gl_code" "text", "p_description" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_gl_code is null or btrim(p_gl_code) = '' then raise exception 'GL Code is required.'; end if;
  insert into gl_codes (gl_code, description) values (btrim(p_gl_code), p_description)
    on conflict (gl_code) do update set description = excluded.description, updated_at = now();
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_save_gl_code"("p_gl_code" "text", "p_description" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_save_sco"("p_sco_code" "text", "p_sco_name" "text", "p_approvers" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_elem jsonb; v_idx int := 0;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_sco_code is null or btrim(p_sco_code) = '' then raise exception 'SCO Code is required.'; end if;
  if p_sco_name is null or btrim(p_sco_name) = '' then raise exception 'SCO Name is required.'; end if;

  insert into sco_config (sco_code, sco_name)
    values (p_sco_code, p_sco_name)
    on conflict (sco_code) do update
      set sco_name = excluded.sco_name,
          updated_at = now();

  delete from sco_approvers where sco_code = p_sco_code;
  for v_elem in select * from jsonb_array_elements(coalesce(p_approvers, '[]'::jsonb)) loop
    if v_elem->>'email' is null or btrim(v_elem->>'email') = '' then continue; end if;
    insert into sco_approvers (sco_code, email, name, sort_order)
      values (p_sco_code, (v_elem->>'email')::citext,
              coalesce(v_elem->>'name', split_part(v_elem->>'email', '@', 1)), v_idx);
    v_idx := v_idx + 1;
  end loop;

  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_save_sco"("p_sco_code" "text", "p_sco_name" "text", "p_approvers" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_save_setting"("p_key" "text", "p_value" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  insert into settings (key, value, updated_at, updated_by)
    values (p_key, p_value, now(), current_email())
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = current_email();
  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_save_setting"("p_key" "text", "p_value" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_save_user_assignment"("p_email" "public"."citext", "p_sco_code" "text", "p_display_name" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $_$
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;
  if p_email is null or btrim(p_email::text) = '' then raise exception 'Email is required.'; end if;
  if p_sco_code is null or btrim(p_sco_code) = '' then raise exception 'SCO Code is required.'; end if;
  if p_email::text !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Invalid email format: %', p_email; end if;

  insert into user_sco_assignments (email, sco_code, display_name, added_by)
    values (p_email, p_sco_code, p_display_name, current_email())
    on conflict (email, sco_code) do update set display_name = excluded.display_name;

  return jsonb_build_object('ok', true);
end;
$_$;


ALTER FUNCTION "finance"."admin_save_user_assignment"("p_email" "public"."citext", "p_sco_code" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_set_request_id_seq"("p_value" bigint) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
begin
  if not (has_role('admin') or auth.role() = 'service_role') then raise exception 'Admin access required.'; end if;
  perform setval('request_id_seq', p_value);
end;
$$;


ALTER FUNCTION "finance"."admin_set_request_id_seq"("p_value" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."admin_set_roles"("p_email" "public"."citext", "p_roles" "finance"."finance_role"[]) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_profile_id uuid; v_is_admin boolean; v_is_requestor boolean;
begin
  if not finance.has_role('admin') then
    raise exception 'Admin access required.';
  end if;

  v_is_admin := 'admin' = any(p_roles);
  v_is_requestor := 'requestor' = any(p_roles);

  select id into v_profile_id from profiles where lower(primary_email) = lower(p_email::text);

  if v_profile_id is not null then
    insert into finance.finance_permissions (profile_id, is_admin, is_requestor, updated_by)
    values (v_profile_id, v_is_admin, v_is_requestor, current_profile_id())
    on conflict (profile_id) do update
      set is_admin = excluded.is_admin, is_requestor = excluded.is_requestor,
          updated_at = now(), updated_by = excluded.updated_by;
  else
    insert into finance.finance_pending_permissions (email, is_admin, is_requestor, invited_by)
    values (p_email, v_is_admin, v_is_requestor, finance.current_email())
    on conflict (email) do update
      set is_admin = excluded.is_admin, is_requestor = excluded.is_requestor, invited_by = excluded.invited_by;
  end if;

  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."admin_set_roles"("p_email" "public"."citext", "p_roles" "finance"."finance_role"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."approve_request"("p_request_id" "text", "p_comments" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  r requests%rowtype; me citext := current_email(); v_from request_status; v_from_step smallint;
  step next_step_result;
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if r.status in ('executed', 'rejected', 'cancelled') then raise exception 'This request is already %.', r.status; end if;
  if r.status = 'edit_requested' then raise exception 'This request is awaiting resubmission and cannot be approved.'; end if;
  if r.status = 'approved' then raise exception 'This request has already been approved.'; end if;
  if not _is_current_approver(r, me) then raise exception 'You are not the current approver for this request.'; end if;
  if not _approver_still_eligible(r) then
    raise exception 'The assigned approver is no longer an eligible approver for SCO code %. An admin must send this request back for edit so a valid approver can be selected.', r.sco_code;
  end if;

  v_from := r.status; v_from_step := r.current_step;
  step := determine_next_step(r, 'approve');

  update requests set status = step.new_status, updated_at = now(),
    current_approver_email = step.next_approver_email, current_step = step.next_step,
    edit_return_to_step = null
  where id = p_request_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'approve', v_from, step.new_status,
    v_from_step, p_comments, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'approve', me, _display_name(me, r.sco_code), p_comments, v_from);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."approve_request"("p_request_id" "text", "p_comments" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."authorize_attachment_upload"("p_request_id" "text", "p_filename" "text", "p_content_type" "text", "p_is_proof_of_payment" boolean DEFAULT false) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  r requests%rowtype; me citext := current_email();
  v_allowed_types text[] := array[
    'application/pdf', 'image/png', 'image/jpeg', 'image/gif', 'image/webp',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'text/csv', 'text/plain'
  ];
  v_safe_name text;
  v_path text;
begin
  select * into r from requests where id = p_request_id;
  if not found then raise exception 'Request not found: %', p_request_id; end if;

  if p_is_proof_of_payment then
    if not (is_ap_clerk(me) or has_role('admin')) then
      raise exception 'Only the AP Clerk or an admin may add a post-execution attachment.';
    end if;
  else
    if not (me = r.requestor_email or has_role('admin')) then
      raise exception 'Only the requestor or an admin may add attachments.';
    end if;
    if r.status not in ('pending_approver1', 'pending_approver2', 'pending_processor', 'edit_requested') then
      raise exception 'Attachments can only be added before the request reaches the Finance Approver.';
    end if;
  end if;

  if p_content_type is null or not (p_content_type = any(v_allowed_types)) then
    raise exception 'File type % is not allowed.', p_content_type;
  end if;

  v_safe_name := regexp_replace(coalesce(p_filename, 'file'), '[^A-Za-z0-9_.-]', '_', 'g');
  v_path := p_request_id || '/' || gen_random_uuid()::text || '-' || v_safe_name;

  return jsonb_build_object('bucket', 'attachments', 'path', v_path);
end;
$$;


ALTER FUNCTION "finance"."authorize_attachment_upload"("p_request_id" "text", "p_filename" "text", "p_content_type" "text", "p_is_proof_of_payment" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."build_email_body"("p_app_name" "text", "p_heading" "text", "p_summary" "text", "p_request_id" "text", "p_request_type" "finance"."request_type", "p_usd_amount" numeric, "p_local_currency_amount" numeric, "p_currency_name" "text", "p_sco_code" "text", "p_requestor_name" "text", "p_current_assignee_name" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_app_url" "text", "p_footer_note" "text") RETURNS "text"
    LANGUAGE "plpgsql" IMMUTABLE
    AS $_$
declare
  v_cta_url text :=
    (case
      when p_app_url is null or btrim(p_app_url) = '' then ''
      when p_app_url ~* '^https?://' then rtrim(p_app_url, '/')
      else 'https://' || rtrim(p_app_url, '/')
    end) || '/requests/' || p_request_id;
  v_usd text := case when p_usd_amount is not null and p_usd_amount <> 0
                  then to_char(p_usd_amount, 'FM$999,999,990.00') else null end;
  v_local text := case when p_local_currency_amount is not null and p_local_currency_amount <> 0
                  then to_char(p_local_currency_amount, 'FM999,999,990.00') else null end;
  v_esc_heading text := replace(replace(coalesce(p_heading, ''), '&', '&amp;'), '<', '&lt;');
  v_esc_summary text := replace(replace(coalesce(p_summary, ''), '&', '&amp;'), '<', '&lt;');
  v_esc_requestor_name text := replace(replace(coalesce(p_requestor_name, ''), '&', '&amp;'), '<', '&lt;');
  v_esc_assignee_name text := replace(replace(p_current_assignee_name, '&', '&amp;'), '<', '&lt;');
  v_esc_status_line text := replace(replace(p_status_line, '&', '&amp;'), '<', '&lt;');
  -- Same escaping as every other display-name-derived field (035_escape_
  -- email_display_names.sql) — the author's name traces back to the same
  -- attacker-influenceable profiles.display_name.
  v_note_label text := case
    when p_reason_author is not null and btrim(p_reason_author) <> ''
      then 'Note from ' || replace(replace(p_reason_author, '&', '&amp;'), '<', '&lt;')
    else 'Note'
  end;
begin
  return
    '<!DOCTYPE html><html><head><meta charset="UTF-8">' ||
    '<meta name="viewport" content="width=device-width"></head>' ||
    '<body style="margin:0;padding:0;font-family:Roboto,Arial,sans-serif;background:#f8f9fa;">' ||
    '<table width="100%" cellpadding="0" cellspacing="0" style="background:#f8f9fa;padding:24px 0;"><tr><td align="center">' ||
    '<table width="600" cellpadding="0" cellspacing="0" style="background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 3px rgba(0,0,0,.12);">' ||
    '<tr><td style="background:#1a73e8;padding:20px 32px;">' ||
    '<p style="margin:0;color:#fff;font-size:12px;font-weight:500;letter-spacing:.5px;text-transform:uppercase;">' || coalesce(p_app_name, '') || '</p>' ||
    '<p style="margin:6px 0 0;color:#fff;font-size:20px;font-weight:600;">' || v_esc_heading || '</p>' ||
    '</td></tr>' ||
    '<tr><td style="padding:24px 32px 0;">' ||
    '<table width="100%" cellpadding="8" cellspacing="0" style="border:1px solid #e8eaed;border-radius:6px;font-size:13px;">' ||
    '<tr><td style="color:#5f6368;width:140px;">Request ID</td><td style="font-weight:500;">' || p_request_id || '</td></tr>' ||
    '<tr style="background:#f8f9fa;"><td style="color:#5f6368;">Type</td><td>' || type_label(p_request_type) || '</td></tr>' ||
    '<tr><td style="color:#5f6368;">Summary</td><td>' || v_esc_summary || '</td></tr>' ||
    coalesce('<tr style="background:#f8f9fa;"><td style="color:#5f6368;">USD Amount</td><td style="font-weight:600;">' || v_usd || '</td></tr>', '') ||
    coalesce('<tr><td style="color:#5f6368;">Local Currency Amount</td><td style="font-weight:600;">' || v_local || '</td></tr>', '') ||
    '<tr style="background:#f8f9fa;"><td style="color:#5f6368;">Currency</td><td>' || coalesce(p_currency_name, '') || '</td></tr>' ||
    '<tr><td style="color:#5f6368;">SCO Code</td><td>' || coalesce(p_sco_code, '') || '</td></tr>' ||
    '<tr style="background:#f8f9fa;"><td style="color:#5f6368;">Requested by</td><td>' || v_esc_requestor_name || '</td></tr>' ||
    coalesce('<tr><td style="color:#5f6368;">Assigned to</td><td style="font-weight:500;">' || v_esc_assignee_name || '</td></tr>', '') ||
    coalesce('<tr style="background:#f8f9fa;"><td style="color:#5f6368;">Status</td><td>' || v_esc_status_line || '</td></tr>', '') ||
    '</table></td></tr>' ||
    coalesce(
      '<tr><td style="padding:16px 32px 0;">' ||
      '<div style="background:#fce8b2;border-left:4px solid #b06000;border-radius:4px;padding:12px 16px;">' ||
      '<p style="margin:0 0 4px;font-size:12px;font-weight:600;color:#b06000;text-transform:uppercase;">' || v_note_label || '</p>' ||
      '<p style="margin:0;font-size:13px;color:#3c4043;">' || replace(replace(p_reason, '&', '&amp;'), '<', '&lt;') || '</p>' ||
      '</div></td></tr>', ''
    ) ||
    '<tr><td style="padding:24px 32px;">' ||
    '<a href="' || v_cta_url || '" style="display:inline-block;background:#1a73e8;color:#fff;text-decoration:none;font-size:14px;font-weight:600;padding:10px 24px;border-radius:4px;">View Request</a>' ||
    '</td></tr>' ||
    '<tr><td style="border-top:1px solid #e8eaed;padding:16px 32px;background:#f8f9fa;">' ||
    '<p style="margin:0;font-size:11px;color:#9aa0a6;">' || coalesce(p_footer_note, 'You received this email because you are involved in this request.') || '</p>' ||
    '</td></tr>' ||
    '</table></td></tr></table></body></html>';
end;
$_$;


ALTER FUNCTION "finance"."build_email_body"("p_app_name" "text", "p_heading" "text", "p_summary" "text", "p_request_id" "text", "p_request_type" "finance"."request_type", "p_usd_amount" numeric, "p_local_currency_amount" numeric, "p_currency_name" "text", "p_sco_code" "text", "p_requestor_name" "text", "p_current_assignee_name" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_app_url" "text", "p_footer_note" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."cancel_request"("p_request_id" "text", "p_reason" "text" DEFAULT NULL::"text", "p_silent" boolean DEFAULT false) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  r requests%rowtype; me citext := current_email(); v_from request_status;
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if r.status in ('executed', 'rejected', 'cancelled') then raise exception 'This request is already %.', r.status; end if;
  if r.status = 'approved' and me = r.requestor_email then
    raise exception 'You cannot cancel your own request once it has been approved.';
  end if;

  if not (me = r.requestor_email or has_role('admin')) then
    raise exception 'Only the requestor or an admin may cancel this request.';
  end if;

  v_from := r.status;
  update requests set status = 'cancelled', updated_at = now(), cancelled_at = now(), cancelled_by = me
    where id = p_request_id;
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'cancel', v_from, 'cancelled', r.current_step, p_reason, '{}'::jsonb);

  if not p_silent then
    select * into r from requests where id = p_request_id;
    perform _enqueue_notifications(r, 'cancel', me, _display_name(me, r.sco_code), p_reason, v_from);
  end if;

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."cancel_request"("p_request_id" "text", "p_reason" "text", "p_silent" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."compute_recipients"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") RETURNS SETOF "finance"."notification_recipient"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  v_app_name text := get_setting('app_name');
  v_app_url text := get_setting('web_app_url');
  v_ap_clerk citext := get_ap_clerk_email_for_sco(r.sco_code);
  v_fin_appr citext := get_finance_approver_email_for_sco(r.sco_code);
  v_no_notify citext[] := array[v_ap_clerk, v_fin_appr];
  v_reason text := coalesce(nullif(btrim(p_comments), ''), get_latest_comment(r.id));
  v_reason_author text := case
    when nullif(btrim(p_comments), '') is not null then p_actor_name
    else get_latest_comment_author(r.id)
  end;
  v_final boolean;
begin
  if p_action = 'submit' then
    return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
      '[Submitted] ' || r.id || ': ' || r.summary, 'Your request has been submitted',
      'Pending Approver 1', v_reason, v_reason_author, r.approver1_name, null, false);
    if r.approver1_email is not null and not (r.approver1_email = any(v_no_notify)) then
      return next _build_notification(r, v_app_name, v_app_url, r.approver1_email,
        '[Action Required] ' || r.id || ': ' || r.summary, 'A new request needs your approval',
        'Pending your review', v_reason, v_reason_author, r.approver1_name,
        'You are the designated Approver 1 for SCO code ' || r.sco_code || '.', true);
    end if;
    if r.requires_approver2 and r.approver2_email is not null then
      return next _build_notification(r, v_app_name, v_app_url, r.approver2_email,
        '[Heads Up] ' || r.id || ': ' || r.summary,
        'A request will need your approval after Approver 1', 'Pending Approver 1 first',
        v_reason, v_reason_author, r.approver2_name, null, false);
    end if;
    return;
  end if;

  if p_action = 'approve' then
    v_final := r.status = 'approved';

    if r.requestor_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
        (case when v_final then '[Approved] ' else '[Update] ' end) || r.id || ': ' || r.summary,
        case when v_final then 'Your request has been approved' else 'Your request has moved to the next review stage' end,
        status_label(r.status), v_reason, v_reason_author, get_current_assignee_name(r), null, false);
    end if;

    if p_previous_status = 'pending_approver1' then
      if r.status = 'pending_approver2' and r.approver2_email is not null and r.approver2_email <> p_actor_email then
        return next _build_notification(r, v_app_name, v_app_url, r.approver2_email,
          '[Action Required] ' || r.id || ': ' || r.summary, 'A request needs your approval',
          status_label(r.status), v_reason, v_reason_author, get_current_assignee_name(r), null, true);
      end if;
    elsif p_previous_status in ('pending_processor', 'pending_finance_approver') then
      if r.approver1_email is not null and r.approver1_email <> p_actor_email then
        return next _build_notification(r, v_app_name, v_app_url, r.approver1_email,
          (case when v_final then '[Approved] ' else '[Update] ' end) || r.id || ': ' || r.summary,
          case when v_final then 'A request you approved has been fully approved' else 'A request you approved has moved to the next review stage' end,
          status_label(r.status), v_reason, v_reason_author, get_current_assignee_name(r), null, false);
      end if;
      if r.approver2_email is not null and r.approver2_email <> p_actor_email then
        return next _build_notification(r, v_app_name, v_app_url, r.approver2_email,
          (case when v_final then '[Approved] ' else '[Update] ' end) || r.id || ': ' || r.summary,
          case when v_final then 'A request you approved has been fully approved' else 'A request you approved has moved to the next review stage' end,
          status_label(r.status), v_reason, v_reason_author, get_current_assignee_name(r), null, false);
      end if;
    end if;
    return;
  end if;

  if p_action = 'request_edit' then
    if r.current_approver_email = r.requestor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
        '[Action Required] ' || r.id || ': ' || r.summary,
        'An approver has requested changes to your submission', 'Edit requested by ' || p_actor_name,
        v_reason, v_reason_author, r.requestor_name, 'Open the request and click "Edit & Resubmit" to make changes.', true);
    else
      return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
        '[Update] ' || r.id || ': ' || r.summary,
        'Changes were requested on your submission', 'Edit requested by ' || p_actor_name,
        v_reason, v_reason_author, r.requestor_name, 'The AP Clerk is handling this — no action needed from you right now.', false);
    end if;
    return;
  end if;

  if p_action = 'resubmit' then
    return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
      '[Update] ' || r.id || ': ' || r.summary, 'Your resubmission is on its way',
      status_label(r.status), v_reason, v_reason_author, get_current_assignee_name(r), null, false);
    if r.current_approver_email is not null and not (r.current_approver_email = any(v_no_notify))
       and r.current_approver_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.current_approver_email,
        '[Action Required] ' || r.id || ': ' || r.summary,
        'A resubmitted request is ready for your review', status_label(r.status), v_reason,
        v_reason_author, get_current_assignee_name(r), null, true);
    end if;
    return;
  end if;

  if p_action = 'execute' then
    if r.requestor_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
        '[Executed] ' || r.id || ': ' || r.summary, 'Your request has been executed',
        'Executed', v_reason, v_reason_author, null, null, false);
    end if;
    if r.approver1_email is not null and r.approver1_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.approver1_email,
        '[Executed] ' || r.id || ': ' || r.summary, 'A request you approved has been executed',
        'Executed', v_reason, v_reason_author, null, null, false);
    end if;
    if r.approver2_email is not null and r.approver2_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.approver2_email,
        '[Executed] ' || r.id || ': ' || r.summary, 'A request you approved has been executed',
        'Executed', v_reason, v_reason_author, null, null, false);
    end if;
    return;
  end if;

  if p_action = 'reject' then
    if r.requestor_email <> p_actor_email then
      return next _build_notification(r, v_app_name, v_app_url, r.requestor_email,
        '[Rejected] ' || r.id || ': ' || r.summary, 'Your request has been rejected',
        'Rejected', v_reason, v_reason_author, null, null, false);
    end if;
    return;
  end if;

  return;
end;
$$;


ALTER FUNCTION "finance"."compute_recipients"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."current_display_name"() RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select _display_name(current_email())
$$;


ALTER FUNCTION "finance"."current_display_name"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."current_email"() RETURNS "public"."citext"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p.primary_email from profiles p where p.id = current_profile_id()
$$;


ALTER FUNCTION "finance"."current_email"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."delete_attachment"("p_request_id" "text", "p_attachment_id" "uuid") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; a attachments%rowtype; me citext := current_email();
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not (me = r.requestor_email or has_role('admin')) then
    raise exception 'Only the requestor or an admin may delete attachments.';
  end if;
  if r.status not in ('pending_approver1', 'pending_approver2', 'edit_requested') then
    raise exception 'Attachments can only be deleted before the request reaches the AP Clerk.';
  end if;

  select * into a from attachments where id = p_attachment_id and request_id = p_request_id;
  if not found then raise exception 'Attachment not found on this request.'; end if;

  insert into storage_purge_queue (bucket, object_path, request_id) values ('attachments', a.storage_path, p_request_id);
  delete from attachments where id = p_attachment_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'delete_attachment', r.status, r.status,
    r.current_step, 'Deleted attachment: ' || a.original_filename, '{}'::jsonb);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."delete_attachment"("p_request_id" "text", "p_attachment_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."determine_next_step"("r" "finance"."requests", "p_action" "text") RETURNS "finance"."next_step_result"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  v_ap_clerk citext := get_ap_clerk_email_for_sco(r.sco_code);
  v_fin_appr citext := get_finance_approver_email_for_sco(r.sco_code);
begin
  if p_action = 'approve' then
    if r.current_step = 2 then
      return case when r.requires_approver2
        then row('pending_approver2', r.approver2_email, 3, null)::next_step_result
        else row('pending_processor', v_ap_clerk, 4, null)::next_step_result end;
    elsif r.current_step = 3 then
      return row('pending_processor', v_ap_clerk, 4, null)::next_step_result;
    elsif r.current_step = 4 then
      return case when r.requires_finance_approver
        then row('pending_finance_approver', v_fin_appr, 5, null)::next_step_result
        else row('approved', v_ap_clerk, 4, null)::next_step_result end;
    elsif r.current_step = 5 then
      return row('approved', v_ap_clerk, 4, null)::next_step_result;
    else
      raise exception 'Cannot approve: unexpected step %', r.current_step;
    end if;
  end if;

  if p_action = 'edit' then
    if r.current_step = 5 then
      return row('edit_requested', v_ap_clerk, r.current_step, 4)::next_step_result;
    end if;
    return row('edit_requested', r.requestor_email, r.current_step, r.current_step)::next_step_result;
  end if;

  if p_action = 'resubmit' then
    case r.edit_return_to_step
      when 2 then return row('pending_approver1', r.approver1_email, 2, null)::next_step_result;
      when 3 then return row('pending_approver2', r.approver2_email, 3, null)::next_step_result;
      when 4 then
        if r.current_step = 5 then
          return row('pending_finance_approver', v_fin_appr, 5, null)::next_step_result;
        end if;
        return row('pending_processor', v_ap_clerk, 4, null)::next_step_result;
      when 5 then return row('pending_finance_approver', v_fin_appr, 5, null)::next_step_result;
      else return row('pending_approver1', r.approver1_email, 2, null)::next_step_result;
    end case;
  end if;

  raise exception 'Unknown action: %', p_action;
end;
$$;


ALTER FUNCTION "finance"."determine_next_step"("r" "finance"."requests", "p_action" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."drain_notification_outbox"() RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare rec record;
begin
  for rec in
    update notification_outbox
    set status = 'sending', attempt_count = attempt_count + 1
    where id in (
      select id from notification_outbox
      where status in ('pending', 'failed') and next_attempt_at <= now() and attempt_count < max_attempts
      order by queued_at limit 50 for update skip locked
    )
    returning *
  loop
    perform net.http_post(
      url := finance.get_app_config('edge_base_url') || '/finance-send-email',
      headers := jsonb_build_object(
        'Authorization', 'Bearer ' || finance.get_app_config('service_role_key'),
        'Content-Type', 'application/json'
      ),
      body := jsonb_build_object(
        'outbox_id', rec.id, 'to', rec.recipient_email, 'subject', rec.subject,
        'html', rec.html_body, 'urgent', rec.urgent
      )
    );
  end loop;
end;
$$;


ALTER FUNCTION "finance"."drain_notification_outbox"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."drain_storage_purge_queue"() RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare rec record;
begin
  for rec in
    update storage_purge_queue set status = 'sending', attempt_count = attempt_count + 1
    where id in (
      select id from storage_purge_queue
      where status in ('pending', 'failed') and attempt_count < 5
      order by queued_at limit 50 for update skip locked
    )
    returning *
  loop
    perform net.http_post(
      url := finance.get_app_config('edge_base_url') || '/delete-storage-object',
      headers := jsonb_build_object(
        'Authorization', 'Bearer ' || finance.get_app_config('service_role_key'),
        'Content-Type', 'application/json'
      ),
      body := jsonb_build_object('id', rec.id, 'bucket', rec.bucket, 'object_path', rec.object_path)
    );
  end loop;
end;
$$;


ALTER FUNCTION "finance"."drain_storage_purge_queue"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."duplicate_request"("p_request_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare src requests%rowtype; me citext := current_email(); v_new requests%rowtype; v_line record;
begin
  select * into src from requests where id = p_request_id;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not (me = src.requestor_email or has_role('admin')) then
    raise exception 'Only the requestor or an admin may duplicate this request.';
  end if;

  insert into requests (
    request_type, status, sco_code, requestor_email, requestor_name, summary, description,
    usd_amount, local_currency_amount, currency_name, gl_code, suite_key, suite_key_fees,
    transfer_method, pay_to, recipient_acct_name, recipient_acct_number, recipient_address,
    recipient_city, recipient_country, bank_name, swift_aba_routing, bank_address, bank_city, bank_country,
    iban_clabe, intl_routing_code, ach_routing_number, intermediary_bank, note_to_recipient,
    contact_name, contact_phone, approver1_email, approver1_name, approver2_email, approver2_name,
    requires_approver2, requires_finance_approver, current_approver_email, current_step,
    edit_return_to_step
  ) values (
    src.request_type, 'edit_requested', src.sco_code, src.requestor_email, src.requestor_name,
    src.summary, src.description, src.usd_amount, src.local_currency_amount, src.currency_name,
    src.gl_code, src.suite_key, src.suite_key_fees, src.transfer_method, src.pay_to,
    src.recipient_acct_name, src.recipient_acct_number, src.recipient_address, src.recipient_city,
    src.recipient_country, src.bank_name, src.swift_aba_routing, src.bank_address, src.bank_city, src.bank_country,
    src.iban_clabe, src.intl_routing_code, src.ach_routing_number, src.intermediary_bank,
    src.note_to_recipient, src.contact_name, src.contact_phone, src.approver1_email, src.approver1_name,
    src.approver2_email, src.approver2_name, src.requires_approver2, src.requires_finance_approver,
    me, 2, 2
  ) returning * into v_new;

  for v_line in select * from request_gl_lines where request_id = src.id loop
    insert into request_gl_lines (request_id, line_no, gl_code, suite_key, description, amount)
      values (v_new.id, v_line.line_no, v_line.gl_code, v_line.suite_key, v_line.description, v_line.amount);
  end loop;

  perform _append_event(v_new.id, me, _display_name(me, v_new.sco_code), 'duplicate', null, 'edit_requested', 1::smallint,
    'Duplicated from ' || src.id, '{}'::jsonb);
  perform seed_watchers(v_new.id, array_remove(array[src.approver1_email, src.approver2_email,
    nullif(get_ap_clerk_email_for_sco(v_new.sco_code), '')::citext,
    nullif(get_finance_approver_email_for_sco(v_new.sco_code), '')::citext], null), me);

  return get_request(v_new.id);
end;
$$;


ALTER FUNCTION "finance"."duplicate_request"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."execute_request"("p_request_id" "text", "p_execution_notes" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email(); v_from request_status;
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not is_ap_clerk_for_sco(me, r.sco_code) then raise exception 'Only the AP Clerk may execute a request.'; end if;
  if r.status <> 'approved' then raise exception 'Only approved requests can be executed.'; end if;

  v_from := r.status;
  update requests set status = 'executed', updated_at = now() where id = p_request_id;
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'execute', v_from, 'executed', 6::smallint, p_execution_notes, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'execute', me, _display_name(me, r.sco_code), p_execution_notes, v_from);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."execute_request"("p_request_id" "text", "p_execution_notes" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."finance_apply_pending_permissions"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare rec finance.finance_pending_permissions%rowtype;
begin
  select * into rec from finance.finance_pending_permissions where email = new.primary_email limit 1;
  if found then
    insert into finance.finance_permissions (profile_id, is_admin, is_requestor, updated_by)
    values (new.id, rec.is_admin, rec.is_requestor, null)
    on conflict (profile_id) do update
      set is_admin = finance.finance_permissions.is_admin or excluded.is_admin,
          is_requestor = finance.finance_permissions.is_requestor or excluded.is_requestor;
    delete from finance.finance_pending_permissions where id = rec.id;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "finance"."finance_apply_pending_permissions"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_all_requests"("p_status" "finance"."request_status" DEFAULT NULL::"finance"."request_status", "p_request_type" "finance"."request_type" DEFAULT NULL::"finance"."request_type", "p_sco_code" "text" DEFAULT NULL::"text", "p_email_contains" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare me citext := current_email();
begin
  if not (has_role('admin') or is_ap_clerk(me) or is_finance_approver(me)) then
    raise exception 'You do not have permission to view all requests.';
  end if;
  return (
    select coalesce(jsonb_agg(_request_to_jsonb(r, me) order by r.submitted_at desc), '[]'::jsonb)
    from requests r
    where (p_status is null or r.status = p_status)
      and (p_request_type is null or r.request_type = p_request_type)
      and (p_sco_code is null or r.sco_code = p_sco_code)
      and (p_email_contains is null or r.requestor_email ilike '%' || p_email_contains || '%')
      and _can_view_request(r, me)
  );
end;
$$;


ALTER FUNCTION "finance"."get_all_requests"("p_status" "finance"."request_status", "p_request_type" "finance"."request_type", "p_sco_code" "text", "p_email_contains" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_ap_clerk_email_for_sco"("p_sco_code" "text") RETURNS "public"."citext"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(
    case when upper(p_sco_code) = 'USS' then nullif(get_setting('uss_ap_clerk_email'), '') end,
    get_setting('ap_clerk_email')
  )::citext
$$;


ALTER FUNCTION "finance"."get_ap_clerk_email_for_sco"("p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_app_config"("p_key" "text") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select value from finance.app_config where key = p_key
$$;


ALTER FUNCTION "finance"."get_app_config"("p_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_attachment_url"("p_attachment_id" "uuid") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare a attachments%rowtype; r requests%rowtype; me citext := current_email();
begin
  select * into a from attachments where id = p_attachment_id;
  if not found then raise exception 'Attachment not found.'; end if;
  select * into r from requests where id = a.request_id;
  if not _can_view_request(r, me) then raise exception 'You do not have permission to view this attachment.'; end if;

  return jsonb_build_object('bucket', 'attachments', 'path', a.storage_path, 'filename', a.original_filename);
end;
$$;


ALTER FUNCTION "finance"."get_attachment_url"("p_attachment_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_bootstrap"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_profile profiles%rowtype; me citext;
begin
  select * into v_profile from profiles where id = current_profile_id();
  if not found then raise exception 'No profile found for this session.'; end if;
  me := v_profile.primary_email;

  return jsonb_build_object(
    'profileId', v_profile.id,
    'displayName', v_profile.display_name,
    'email', v_profile.primary_email,
    'status', v_profile.status,
    'isAdmin', finance.has_role('admin'),
    'isRequestor', finance.has_role('requestor'),
    'isApClerk', is_ap_clerk(me),
    'isFinanceApprover', is_finance_approver(me),
    'apClerkName', get_profile_display_name(get_setting('ap_clerk_email')::citext),
    'financeApproverName', get_profile_display_name(get_setting('finance_approver_email')::citext),
    'appName', get_setting('app_name'),
    'userSCOs', to_jsonb(get_user_scos(me)),
    'pendingCount', case when v_profile.status = 'active' then get_pending_count() else 0 end
  );
end;
$$;


ALTER FUNCTION "finance"."get_bootstrap"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_current_assignee_name"("r" "finance"."requests") RETURNS "text"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_ap_clerk_name text := get_profile_display_name(get_ap_clerk_email_for_sco(r.sco_code));
declare v_fin_appr_name text := get_profile_display_name(get_finance_approver_email_for_sco(r.sco_code));
begin
  if r.status = 'pending_approver1' then return r.approver1_name;
  elsif r.status = 'pending_approver2' then return r.approver2_name;
  elsif r.status in ('pending_processor', 'approved') then return v_ap_clerk_name;
  elsif r.status = 'pending_finance_approver' then return v_fin_appr_name;
  elsif r.status = 'edit_requested' then
    if r.current_approver_email = r.requestor_email then return r.requestor_name;
    elsif r.current_approver_email = r.approver1_email then return r.approver1_name;
    elsif r.current_approver_email = r.approver2_email then return r.approver2_name;
    else return v_ap_clerk_name;
    end if;
  else return null;
  end if;
end;
$$;


ALTER FUNCTION "finance"."get_current_assignee_name"("r" "finance"."requests") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_finance_approver_email_for_sco"("p_sco_code" "text") RETURNS "public"."citext"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(
    case when upper(p_sco_code) = 'USS' then nullif(get_setting('uss_finance_approver_email'), '') end,
    get_setting('finance_approver_email')
  )::citext
$$;


ALTER FUNCTION "finance"."get_finance_approver_email_for_sco"("p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_latest_comment"("p_request_id" "text") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select comments from request_events
  where request_id = p_request_id and comments is not null and btrim(comments) <> ''
  order by occurred_at desc, id desc
  limit 1
$$;


ALTER FUNCTION "finance"."get_latest_comment"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_latest_comment_author"("p_request_id" "text") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select actor_name from request_events
  where request_id = p_request_id and comments is not null and btrim(comments) <> ''
  order by occurred_at desc, id desc
  limit 1
$$;


ALTER FUNCTION "finance"."get_latest_comment_author"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_my_profile"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_profile profiles%rowtype;
begin
  select * into v_profile from profiles where id = current_profile_id();
  if not found then
    raise exception 'No profile found for this session.';
  end if;
  return jsonb_build_object(
    'profileId', v_profile.id,
    'displayName', v_profile.display_name,
    'email', v_profile.primary_email,
    'status', v_profile.status,
    'isAdmin', finance.has_role('admin'),
    'isRequestor', finance.has_role('requestor')
  );
end;
$$;


ALTER FUNCTION "finance"."get_my_profile"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_my_requests"("p_status" "finance"."request_status" DEFAULT NULL::"finance"."request_status", "p_request_type" "finance"."request_type" DEFAULT NULL::"finance"."request_type") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare me citext := current_email();
begin
  return (
    select coalesce(jsonb_agg(_request_to_jsonb(r, me) order by r.submitted_at desc), '[]'::jsonb)
    from requests r
    where r.requestor_email = me
      and (p_status is null or r.status = p_status)
      and (p_request_type is null or r.request_type = p_request_type)
  );
end;
$$;


ALTER FUNCTION "finance"."get_my_requests"("p_status" "finance"."request_status", "p_request_type" "finance"."request_type") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_pending_count"() RETURNS integer
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select jsonb_array_length(get_pending_for_me())
$$;


ALTER FUNCTION "finance"."get_pending_count"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_pending_for_me"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare me citext := current_email();
begin
  return (
    select coalesce(jsonb_agg(_request_to_jsonb(r, me) order by r.submitted_at asc), '[]'::jsonb)
    from requests r
    where r.status not in ('executed', 'rejected', 'cancelled')
      and (
        r.current_approver_email = me
        or (r.status = 'pending_processor' and is_ap_clerk_for_sco(me, r.sco_code))
        or (r.status = 'pending_finance_approver' and is_finance_approver_for_sco(me, r.sco_code))
      )
  );
end;
$$;


ALTER FUNCTION "finance"."get_pending_for_me"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_profile_display_name"("p_email" "public"."citext") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(
    (select display_name from profiles where lower(primary_email) = lower(p_email::text)),
    split_part(p_email::text, '@', 1)
  )
$$;


ALTER FUNCTION "finance"."get_profile_display_name"("p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_request"("p_request_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email();
begin
  select * into r from requests where id = p_request_id;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not _can_view_request(r, me) then raise exception 'You do not have permission to view this request.'; end if;

  return _request_to_jsonb(r, me) || jsonb_build_object(
    'glLines', (select coalesce(jsonb_agg(jsonb_build_object(
        'lineNo', g.line_no, 'glCode', g.gl_code, 'suiteKey', g.suite_key,
        'description', g.description, 'amount', g.amount
      ) order by g.line_no), '[]'::jsonb) from request_gl_lines g where g.request_id = r.id),
    'watchers', (select coalesce(jsonb_agg(w.email), '[]'::jsonb) from watchers w where w.request_id = r.id),
    'orgWatchers', (select coalesce(jsonb_agg(ow.email), '[]'::jsonb) from org_watchers ow where ow.sco_code = r.sco_code),
    'attachments', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', a.id, 'originalFilename', a.original_filename, 'contentType', a.content_type,
        'sizeBytes', a.size_bytes, 'uploadedBy', a.uploaded_by, 'uploadedAt', a.uploaded_at,
        'isProofOfPayment', a.is_proof_of_payment
      ) order by a.uploaded_at), '[]'::jsonb) from attachments a where a.request_id = r.id),
    'steps', (select coalesce(jsonb_agg(jsonb_build_object(
        'eventId', e.id, 'actorEmail', e.actor_email, 'actorName', e.actor_name, 'action', e.action,
        'fromStatus', e.from_status, 'toStatus', e.to_status, 'stepNumber', e.step_number,
        'comments', e.comments, 'occurredAt', e.occurred_at
      ) order by e.occurred_at), '[]'::jsonb) from request_events e where e.request_id = r.id)
  );
end;
$$;


ALTER FUNCTION "finance"."get_request"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_request_only_watcher_emails"("p_request_id" "text") RETURNS "public"."citext"[]
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(array_agg(email), '{}') from watchers where request_id = p_request_id
$$;


ALTER FUNCTION "finance"."get_request_only_watcher_emails"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_setting"("p_key" "text") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select value from settings where key = p_key
$$;


ALTER FUNCTION "finance"."get_setting"("p_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_user_scos"("p_email" "public"."citext") RETURNS "text"[]
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(array_agg(sco_code order by sco_code), '{}')
  from user_sco_assignments where email = p_email
$$;


ALTER FUNCTION "finance"."get_user_scos"("p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_watched_requests"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare me citext := current_email();
begin
  return (
    select coalesce(jsonb_agg(_request_to_jsonb(r, me) order by r.updated_at desc), '[]'::jsonb)
    from requests r
    where r.id in (
      select w.request_id from watchers w where w.email = me
      union
      select r2.id from requests r2 join org_watchers ow on ow.sco_code = r2.sco_code where ow.email = me
    )
  );
end;
$$;


ALTER FUNCTION "finance"."get_watched_requests"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."get_watcher_emails"("p_request_id" "text") RETURNS "public"."citext"[]
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(array_agg(distinct email), '{}')
  from (
    select w.email from watchers w where w.request_id = p_request_id
    union
    select ow.email from org_watchers ow
      join requests r on r.sco_code = ow.sco_code where r.id = p_request_id
  ) x
$$;


ALTER FUNCTION "finance"."get_watcher_emails"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."has_role"("r" "finance"."finance_role") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select case r
    when 'admin'     then coalesce((select is_admin     from finance.finance_permissions where profile_id = current_profile_id()), false)
    when 'requestor' then coalesce((select is_requestor from finance.finance_permissions where profile_id = current_profile_id()), false)
  end
$$;


ALTER FUNCTION "finance"."has_role"("r" "finance"."finance_role") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."is_ap_clerk"("p_email" "public"."citext") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = get_setting('ap_clerk_email')::citext
      or coalesce(p_email = nullif(get_setting('uss_ap_clerk_email'), '')::citext, false)
$$;


ALTER FUNCTION "finance"."is_ap_clerk"("p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."is_ap_clerk_for_sco"("p_email" "public"."citext", "p_sco_code" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = get_ap_clerk_email_for_sco(p_sco_code)
$$;


ALTER FUNCTION "finance"."is_ap_clerk_for_sco"("p_email" "public"."citext", "p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."is_finance_approver"("p_email" "public"."citext") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = get_setting('finance_approver_email')::citext
      or coalesce(p_email = nullif(get_setting('uss_finance_approver_email'), '')::citext, false)
$$;


ALTER FUNCTION "finance"."is_finance_approver"("p_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."is_finance_approver_for_sco"("p_email" "public"."citext", "p_sco_code" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select p_email = get_finance_approver_email_for_sco(p_sco_code)
$$;


ALTER FUNCTION "finance"."is_finance_approver_for_sco"("p_email" "public"."citext", "p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."log_request_view"("p_request_id" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email();
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not _can_view_request(r, me) then raise exception 'You do not have permission to view this request.'; end if;
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'view', r.status, r.status, r.current_step, null, '{}'::jsonb);
end;
$$;


ALTER FUNCTION "finance"."log_request_view"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."lookup_gl_codes"() RETURNS "jsonb"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(jsonb_agg(jsonb_build_object('glCode', gl_code, 'description', description) order by gl_code), '[]'::jsonb)
  from gl_codes
$$;


ALTER FUNCTION "finance"."lookup_gl_codes"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."lookup_my_scos"() RETURNS "jsonb"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(jsonb_agg(jsonb_build_object('code', c.sco_code, 'name', c.sco_name) order by c.sco_code), '[]'::jsonb)
    from sco_config c where c.sco_code = any(get_user_scos(current_email()))
$$;


ALTER FUNCTION "finance"."lookup_my_scos"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."lookup_sco_approvers"("p_sco_code" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_my_scos text[];
begin
  v_my_scos := get_user_scos(current_email());
  if not has_role('admin') and not (p_sco_code = any(v_my_scos)) then
    raise exception 'You are not assigned to SCO code %.', p_sco_code;
  end if;
  return jsonb_build_object(
    'eligibleApprovers', (
      select coalesce(jsonb_agg(jsonb_build_object('email', a.email, 'name', a.name) order by a.sort_order), '[]'::jsonb)
      from sco_approvers a where a.sco_code = p_sco_code
    )
  );
end;
$$;


ALTER FUNCTION "finance"."lookup_sco_approvers"("p_sco_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."lookup_suite_keys"() RETURNS "jsonb"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  select coalesce(
    jsonb_agg(jsonb_build_object('suite_key', suite_key, 'description', description) order by suite_key),
    '[]'::jsonb
  )
  from suite_keys
$$;


ALTER FUNCTION "finance"."lookup_suite_keys"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."mark_notification_failed"("p_outbox_id" "uuid", "p_error" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_attempt_count int; v_max int;
begin
  select attempt_count, max_attempts into v_attempt_count, v_max
    from notification_outbox where id = p_outbox_id;

  update notification_outbox set
    status = (case when v_attempt_count >= v_max then 'dead' else 'pending' end)::notification_status,
    last_error = p_error,
    next_attempt_at = now() + (power(2, v_attempt_count) || ' minutes')::interval
  where id = p_outbox_id;
end;
$$;


ALTER FUNCTION "finance"."mark_notification_failed"("p_outbox_id" "uuid", "p_error" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."mark_notification_sent"("p_outbox_id" "uuid", "p_resend_id" "text") RETURNS "void"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  update notification_outbox
    set status = 'sent', resend_id = p_resend_id, sent_at = now()
    where id = p_outbox_id
$$;


ALTER FUNCTION "finance"."mark_notification_sent"("p_outbox_id" "uuid", "p_resend_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."preview_notifications"("p_request_id" "text", "p_action" "finance"."event_action", "p_comments" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; v_from request_status; step next_step_result;
begin
  select * into r from requests where id = p_request_id;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not _can_view_request(r, current_email()) then
    raise exception 'You do not have permission to view this request.';
  end if;

  v_from := r.status;

  if p_action = 'approve' then
    step := determine_next_step(r, 'approve');
    r.status := step.new_status;
    r.current_approver_email := step.next_approver_email;
    r.current_step := step.next_step;
  elsif p_action = 'request_edit' then
    step := determine_next_step(r, 'edit');
    r.status := 'edit_requested';
    r.current_approver_email := step.next_approver_email;
  elsif p_action = 'resubmit' then
    step := determine_next_step(r, 'resubmit');
    r.status := step.new_status;
    r.current_approver_email := step.next_approver_email;
    r.current_step := step.next_step;
  end if;

  return (
    select coalesce(jsonb_agg(n.email), '[]'::jsonb)
    from compute_recipients(r, p_action, current_email(), current_display_name(), p_comments, v_from) n
  );
end;
$$;


ALTER FUNCTION "finance"."preview_notifications"("p_request_id" "text", "p_action" "finance"."event_action", "p_comments" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."purge_eligible_requests"("p_initiated_by" "public"."citext" DEFAULT 'scheduler'::"public"."citext") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare rec record; v_count int := 0; v_events_retained int;
begin
  if p_initiated_by <> 'scheduler' and not has_role('admin') then
    raise exception 'Admin access required.';
  end if;

  for rec in
    select * from requests
    where status in ('cancelled', 'rejected')
       or (status = 'executed' and updated_at < now() - interval '7 years')
    for update skip locked
  loop
    insert into storage_purge_queue (bucket, object_path, request_id, reason)
      select 'attachments', a.storage_path, rec.id, 'purge' from attachments a where a.request_id = rec.id;

    select count(*) into v_events_retained from request_events where request_id = rec.id;

    insert into purge_log (
      request_id, request_type, requestor_email, submitted_at, final_status, final_date,
      attachments_deleted, reason, initiated_by, events_retained
    ) values (
      rec.id, rec.request_type, rec.requestor_email, rec.submitted_at, rec.status, rec.updated_at,
      (select count(*) from attachments where request_id = rec.id),
      case rec.status when 'cancelled' then 'cancelled' when 'rejected' then 'rejected' else 'executed_7yr' end,
      p_initiated_by, v_events_retained
    );

    -- request_events is deliberately NOT deleted here — see header comment.
    delete from watchers          where request_id = rec.id;
    delete from notification_outbox where request_id = rec.id;
    delete from request_gl_lines   where request_id = rec.id;
    delete from attachments        where request_id = rec.id;  -- metadata only; files via the queue above
    delete from requests where id = rec.id;
    v_count := v_count + 1;
  end loop;

  return v_count;
end;
$$;


ALTER FUNCTION "finance"."purge_eligible_requests"("p_initiated_by" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."reap_stuck_notifications"() RETURNS "void"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
  update notification_outbox
  set status = (case when attempt_count >= max_attempts then 'dead' else 'pending' end)::notification_status,
      next_attempt_at = now()
  where status = 'sending' and queued_at < now() - interval '5 minutes'
$$;


ALTER FUNCTION "finance"."reap_stuck_notifications"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."reject_request"("p_request_id" "text", "p_reason" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email(); v_from request_status;
begin
  if p_reason is null or btrim(p_reason) = '' then raise exception 'A reason is required to reject a request.'; end if;
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if r.status in ('executed', 'rejected', 'cancelled') then raise exception 'This request is already %.', r.status; end if;
  if r.status = 'approved' and me = r.requestor_email then
    raise exception 'You cannot reject your own request once it has been approved.';
  end if;
  if not has_role('admin') then
    if not _is_current_approver(r, me) then
      raise exception 'You are not authorized to reject this request.';
    end if;
    if not _approver_still_eligible(r) then
      raise exception 'The assigned approver is no longer an eligible approver for SCO code %. An admin must send this request back for edit so a valid approver can be selected, or reject it directly.', r.sco_code;
    end if;
  end if;

  v_from := r.status;
  update requests set status = 'rejected', updated_at = now() where id = p_request_id;
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'reject', v_from, 'rejected', r.current_step, p_reason, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'reject', me, _display_name(me, r.sco_code), p_reason, v_from);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."reject_request"("p_request_id" "text", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."remove_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare r requests%rowtype; me citext := current_email();
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not (me = p_watcher_email or has_role('admin')) then
    raise exception 'You may only remove yourself as a watcher, unless you are an admin.';
  end if;

  delete from watchers where request_id = p_request_id and email = p_watcher_email;
  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'remove_watcher', r.status, r.status, r.current_step,
    'Removed watcher: ' || p_watcher_email, '{}'::jsonb);

  return jsonb_build_object('ok', true);
end;
$$;


ALTER FUNCTION "finance"."remove_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."request_edit"("p_request_id" "text", "p_reason" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  r requests%rowtype; me citext := current_email(); v_from request_status; v_from_step smallint;
  step next_step_result;
begin
  if p_reason is null or btrim(p_reason) = '' then raise exception 'A reason is required when requesting edits.'; end if;
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if not _is_current_approver(r, me) then raise exception 'You are not the current approver for this request.'; end if;
  if r.status in ('executed', 'rejected', 'cancelled') then raise exception 'This request is already %.', r.status; end if;
  if r.status = 'approved' then raise exception 'This request has already been approved and can no longer be sent back for edit.'; end if;

  v_from := r.status; v_from_step := r.current_step;
  step := determine_next_step(r, 'edit');

  update requests set status = 'edit_requested', updated_at = now(),
    current_approver_email = step.next_approver_email,
    current_step = r.current_step,
    edit_return_to_step = step.edit_return_to_step
  where id = p_request_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'request_edit', v_from, 'edit_requested',
    v_from_step, p_reason, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'request_edit', me, _display_name(me, r.sco_code), p_reason, v_from);

  return get_request(p_request_id);
end;
$$;


ALTER FUNCTION "finance"."request_edit"("p_request_id" "text", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."resolve_profile_finance"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  v_uid uuid := auth.uid();
  v_email citext;
  v_full_name text;
  v_provider identity_provider;
  v_profile_id uuid;
  v_profile profiles%rowtype;
begin
  if v_uid is null then
    raise exception 'Not authenticated';
  end if;

  select la.profile_id into v_profile_id
    from linked_accounts la where la.supabase_user_id = v_uid;

  if v_profile_id is null then
    select u.email,
           coalesce(u.raw_user_meta_data->>'full_name', u.raw_user_meta_data->>'name'),
           case
             when coalesce(u.raw_app_meta_data->>'provider', '') ilike '%external%' then 'external'
             else 'google_oauth'
           end::identity_provider
      into v_email, v_full_name, v_provider
      from auth.users u where u.id = v_uid;

    if v_email is null then
      raise exception 'Could not determine email for this session.';
    end if;

    select p.id into v_profile_id from profiles p where lower(p.primary_email) = lower(v_email::text);

    if v_profile_id is null then
      insert into profiles (display_name, primary_email, status, provider)
      values (
        coalesce(v_full_name, split_part(v_email::text, '@', 1)),
        v_email::text,
        (case when v_provider = 'external' then 'pending' else 'active' end)::profile_status,
        v_provider
      )
      returning id into v_profile_id;
    end if;

    insert into linked_accounts (supabase_user_id, profile_id, email, provider)
    values (v_uid, v_profile_id, v_email::text, v_provider)
    on conflict (supabase_user_id) do nothing;
  end if;

  select * into v_profile from profiles where id = v_profile_id;

  return jsonb_build_object(
    'profileId', v_profile.id,
    'displayName', v_profile.display_name,
    'email', v_profile.primary_email,
    'status', v_profile.status,
    'isAdmin', finance.has_role('admin'),
    'isRequestor', finance.has_role('requestor')
  );
end;
$$;


ALTER FUNCTION "finance"."resolve_profile_finance"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."resubmit_request"("p_request_id" "text", "p_updated_fields" "jsonb" DEFAULT '{}'::"jsonb", "p_comments" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $_$
declare
  r requests%rowtype; me citext := current_email();
  v_from request_status; v_from_step smallint; step next_step_result;
  k text; v_val text; v_line jsonb; v_line_no int := 0;
  allowed_cols text[] := array[
    'summary', 'currency_name', 'gl_code', 'suite_key', 'suite_key_fees',
    'transfer_method', 'pay_to', 'recipient_acct_name', 'recipient_acct_number', 'recipient_address',
    'recipient_city', 'recipient_country', 'bank_name', 'swift_aba_routing',
    'bank_address', 'bank_city', 'bank_country',
    'iban_clabe', 'intl_routing_code', 'ach_routing_number', 'intermediary_bank', 'note_to_recipient',
    'contact_name', 'contact_phone', 'description', 'approver1_email', 'approver1_name',
    'approver2_email', 'approver2_name'
  ];
  sensitive_cols text[] := array[
    'recipient_acct_number', 'swift_aba_routing', 'iban_clabe', 'intl_routing_code', 'ach_routing_number'
  ];
begin
  select * into r from requests where id = p_request_id for update;
  if not found then raise exception 'Request not found: %', p_request_id; end if;
  if r.status <> 'edit_requested' then raise exception 'This request is not awaiting resubmission.'; end if;
  if not (me = r.requestor_email or is_ap_clerk_for_sco(me, r.sco_code)) then
    raise exception 'Only the requestor or the AP Clerk may resubmit this request.';
  end if;

  v_from := r.status; v_from_step := r.current_step;

  foreach k in array allowed_cols loop
    if p_updated_fields ? k then
      v_val := p_updated_fields ->> k;
      if k = any(sensitive_cols) and v_val like '••••%' then continue; end if;
      execute format('update requests set %I = $1 where id = $2', k) using v_val, p_request_id;
    end if;
  end loop;

  if p_updated_fields ? 'usd_amount' then
    if (p_updated_fields->>'usd_amount')::numeric < 0 then
      raise exception 'USD Amount must be greater than zero.';
    end if;
    update requests set usd_amount = (p_updated_fields->>'usd_amount')::numeric where id = p_request_id;
  end if;

  if p_updated_fields ? 'local_currency_amount' then
    if (p_updated_fields->>'local_currency_amount')::numeric is not null
       and (p_updated_fields->>'local_currency_amount')::numeric <= 0 then
      raise exception 'Local Currency Amount must be greater than zero.';
    end if;
    update requests set local_currency_amount = (p_updated_fields->>'local_currency_amount')::numeric where id = p_request_id;
  end if;

  if p_updated_fields ? 'gl_lines' then
    delete from request_gl_lines where request_id = p_request_id;
    for v_line in select * from jsonb_array_elements(p_updated_fields->'gl_lines') loop
      v_line_no := v_line_no + 1;
      if coalesce((v_line->>'amount')::numeric, 0) <= 0 then
        raise exception 'Every GL line needs a positive amount.';
      end if;
      insert into request_gl_lines (request_id, line_no, gl_code, suite_key, description, amount)
        values (p_request_id, v_line_no, v_line->>'glCode', v_line->>'suiteKey', v_line->>'description', (v_line->>'amount')::numeric);
    end loop;
  end if;

  select * into r from requests where id = p_request_id;  -- reload with patched approver fields

  if r.approver1_email is null then raise exception 'Approver 1 is required.'; end if;
  if r.approver1_email = r.requestor_email and not r.requires_approver2 then
    raise exception 'Approver 1 cannot be the requestor.';
  end if;
  if not exists (select 1 from sco_approvers a where a.sco_code = r.sco_code and a.email = r.approver1_email) then
    raise exception 'Approver 1 is not eligible for SCO code %.', r.sco_code;
  end if;
  if r.requires_approver2 then
    if r.approver2_email is null then raise exception 'This request type requires a second approver.'; end if;
    if r.approver2_email = r.approver1_email then raise exception 'Approver 1 and Approver 2 must be different people.'; end if;
    if r.approver2_email = r.requestor_email then raise exception 'Approver 2 cannot be the requestor.'; end if;
    if not exists (select 1 from sco_approvers a where a.sco_code = r.sco_code and a.email = r.approver2_email) then
      raise exception 'Approver 2 is not eligible for SCO code %.', r.sco_code;
    end if;
  end if;

  step := determine_next_step(r, 'resubmit');

  update requests set status = step.new_status, updated_at = now(),
    current_approver_email = step.next_approver_email, current_step = step.next_step,
    edit_return_to_step = null
  where id = p_request_id;

  perform _append_event(p_request_id, me, _display_name(me, r.sco_code), 'resubmit', v_from, step.new_status,
    v_from_step, p_comments, '{}'::jsonb);

  select * into r from requests where id = p_request_id;
  perform _enqueue_notifications(r, 'resubmit', me, _display_name(me, r.sco_code), p_comments, v_from);

  return get_request(p_request_id);
end;
$_$;


ALTER FUNCTION "finance"."resubmit_request"("p_request_id" "text", "p_updated_fields" "jsonb", "p_comments" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."seed_watchers"("p_request_id" "text", "p_emails" "public"."citext"[], "p_added_by" "public"."citext") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare v_email citext;
begin
  foreach v_email in array coalesce(p_emails, '{}') loop
    if v_email is not null then
      insert into watchers (request_id, email, added_by) values (p_request_id, v_email, p_added_by)
        on conflict (request_id, email) do nothing;
    end if;
  end loop;
end;
$$;


ALTER FUNCTION "finance"."seed_watchers"("p_request_id" "text", "p_emails" "public"."citext"[], "p_added_by" "public"."citext") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."status_label"("s" "finance"."request_status") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case s
    when 'pending_approver1'        then 'Pending Approver 1'
    when 'pending_approver2'        then 'Pending Approver 2'
    when 'pending_processor'        then '1st Review by INTL Finance'
    when 'pending_finance_approver' then '2nd Review by INTL Finance'
    when 'edit_requested'           then 'Edit Requested'
    when 'approved'                 then 'Approved'
    when 'executed'                 then 'Executed'
    when 'rejected'                 then 'Rejected'
    when 'cancelled'                then 'Cancelled'
    else s::text
  end
$$;


ALTER FUNCTION "finance"."status_label"("s" "finance"."request_status") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."submit_request"("p_fields" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare
  v_email citext := current_email();
  v_name text;
  v_request_type request_type;
  v_sco_code text;
  v_sco_name text;
  v_summary text;
  v_usd_amount numeric;
  v_local_currency_amount numeric;
  v_approver1_email citext;
  v_approver2_email citext;
  v_needs_a2 boolean;
  v_eligible jsonb;
  v_approver1 jsonb;
  v_approver2 jsonb;
  v_id text;
  v_gl_lines jsonb;
  v_line jsonb;
  v_line_no int := 0;
  v_new requests%rowtype;
begin
  if not (has_role('admin') or has_role('requestor')) then
    raise exception 'You are not authorized to submit requests.';
  end if;

  v_request_type := (p_fields->>'requestType')::request_type;
  v_sco_code := p_fields->>'scoCode';
  v_name := _display_name(v_email, v_sco_code);
  v_summary := p_fields->>'summary';
  v_usd_amount := nullif(p_fields->>'usdAmount', '')::numeric;
  v_local_currency_amount := nullif(p_fields->>'localCurrencyAmount', '')::numeric;
  v_approver1_email := (p_fields->>'approver1Email')::citext;
  v_approver2_email := nullif(p_fields->>'approver2Email', '')::citext;
  v_needs_a2 := v_request_type in ('transfer_member', 'grant', 'project_funding', 'advance');

  if v_summary is null or btrim(v_summary) = '' then
    raise exception 'Summary is required.';
  end if;
  if v_sco_code is null or btrim(v_sco_code) = '' then
    raise exception 'SCO Code is required.';
  end if;
  select sco_name into v_sco_name from sco_config where sco_code = v_sco_code;
  if v_sco_name is null then
    raise exception 'Unknown SCO code: %', v_sco_code;
  end if;
  if v_sco_name ~* 'wycliffe' and v_request_type <> 'transfer_ou' then
    raise exception 'Wycliffe SCOs may only submit Transfer to SIL OU/Alliance requests.';
  end if;
  if v_request_type = 'check_ach' and (v_usd_amount is null or v_usd_amount <= 0) then
    raise exception 'A valid USD amount is required for Check/ACH requests.';
  end if;
  -- Applies to every type (redundant-but-harmless for check_ach, which the
  -- check above already covers first) — catches negative or zero amounts
  -- on the seven request types that were never checked at all.
  if v_usd_amount is not null and v_usd_amount <= 0 then
    raise exception 'USD Amount must be greater than zero.';
  end if;
  if v_local_currency_amount is not null and v_local_currency_amount <= 0 then
    raise exception 'Local Currency Amount must be greater than zero.';
  end if;
  if not (v_sco_code = any(get_user_scos(v_email)) or has_role('admin')) then
    raise exception 'You are not assigned to SCO code %.', v_sco_code;
  end if;

  select coalesce(jsonb_agg(jsonb_build_object('email', a.email, 'name', a.name)), '[]'::jsonb)
    into v_eligible from sco_approvers a where a.sco_code = v_sco_code;
  if jsonb_array_length(v_eligible) = 0 then
    raise exception 'SCO code % has no eligible approvers configured.', v_sco_code;
  end if;

  if v_approver1_email is null then raise exception 'Approver 1 is required.'; end if;
  if v_approver1_email = v_email and not v_needs_a2 then
    raise exception 'Approver 1 cannot be the requestor.';
  end if;
  select e into v_approver1 from jsonb_array_elements(v_eligible) e where (e->>'email')::citext = v_approver1_email;
  if v_approver1 is null then raise exception 'Approver 1 is not eligible for SCO code %.', v_sco_code; end if;

  if v_needs_a2 then
    if v_approver2_email is null then raise exception 'This request type requires a second approver.'; end if;
    if v_approver2_email = v_approver1_email then raise exception 'Approver 1 and Approver 2 must be different people.'; end if;
    if v_approver2_email = v_email then raise exception 'Approver 2 cannot be the requestor.'; end if;
    select e into v_approver2 from jsonb_array_elements(v_eligible) e where (e->>'email')::citext = v_approver2_email;
    if v_approver2 is null then raise exception 'Approver 2 is not eligible for SCO code %.', v_sco_code; end if;
  end if;

  insert into requests (
    request_type, status, sco_code, requestor_email, requestor_name, summary, description,
    usd_amount, local_currency_amount, currency_name, gl_code, suite_key, suite_key_fees,
    transfer_method, pay_to, recipient_acct_name, recipient_acct_number, recipient_address,
    recipient_city, recipient_country, bank_name, swift_aba_routing, bank_address, bank_city, bank_country,
    iban_clabe, intl_routing_code, ach_routing_number, intermediary_bank, note_to_recipient,
    contact_name, contact_phone, approver1_email, approver1_name, approver2_email, approver2_name,
    requires_approver2, requires_finance_approver, current_approver_email, current_step
  ) values (
    v_request_type, 'pending_approver1', v_sco_code, v_email, v_name, v_summary, p_fields->>'description',
    coalesce(v_usd_amount, 0), v_local_currency_amount, p_fields->>'currencyName',
    p_fields->>'glCode', p_fields->>'suiteKey', p_fields->>'suiteKeyFees',
    p_fields->>'transferMethod', p_fields->>'payTo', p_fields->>'recipientAcctName', p_fields->>'recipientAcctNumber',
    p_fields->>'recipientAddress', p_fields->>'recipientCity', p_fields->>'recipientCountry', p_fields->>'bankName',
    p_fields->>'swiftAbaRouting', p_fields->>'bankAddress', p_fields->>'bankCity', p_fields->>'bankCountry',
    p_fields->>'ibanClabe', p_fields->>'intlRoutingCode',
    p_fields->>'achRoutingNumber', p_fields->>'intermediaryBank', p_fields->>'noteToRecipient',
    p_fields->>'contactName', p_fields->>'contactPhone',
    v_approver1_email, v_approver1->>'name', v_approver2_email, v_approver2->>'name',
    v_needs_a2, true, v_approver1_email, 2
  ) returning * into v_new;

  v_gl_lines := coalesce(p_fields->'glLines', '[]'::jsonb);
  if v_request_type = 'check_ach' then
    if jsonb_array_length(v_gl_lines) = 0 then
      raise exception 'At least one GL / Suite Key line is required for Check/ACH requests.';
    end if;
    for v_line in select * from jsonb_array_elements(v_gl_lines) loop
      v_line_no := v_line_no + 1;
      if coalesce((v_line->>'amount')::numeric, 0) <= 0 then
        raise exception 'Every GL line needs a positive amount.';
      end if;
      insert into request_gl_lines (request_id, line_no, gl_code, suite_key, description, amount)
        values (v_new.id, v_line_no, v_line->>'glCode', v_line->>'suiteKey', v_line->>'description', (v_line->>'amount')::numeric);
    end loop;
  end if;

  perform _append_event(v_new.id, v_email, v_name, 'submit', null, 'pending_approver1', 1::smallint, null, '{}'::jsonb);

  perform seed_watchers(v_new.id, array_remove(array[v_approver1_email, v_approver2_email,
    nullif(get_ap_clerk_email_for_sco(v_sco_code), '')::citext,
    nullif(get_finance_approver_email_for_sco(v_sco_code), '')::citext], null), v_email);

  select * into v_new from requests where id = v_new.id;
  perform _enqueue_notifications(v_new, 'submit', v_email, v_name, null, null);

  return jsonb_build_object('ok', true, 'requestId', v_new.id,
    'notified', preview_notifications(v_new.id, 'submit', null));
end;
$$;


ALTER FUNCTION "finance"."submit_request"("p_fields" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."type_label"("t" "finance"."request_type") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case t
    when 'check_ach'       then 'Check/ACH to US Vendor'
    when 'transfer_ou'     then 'Transfer to SIL OU/Alliance'
    when 'non_us_vendor'   then 'Payment to Non-US Vendor'
    when 'reimbursement'   then 'Reimbursement'
    when 'transfer_member' then 'Transfer to Member Account'
    when 'grant'           then 'Grant Payment'
    when 'project_funding' then 'Project Funding'
    when 'advance'         then 'Advance'
    else t::text
  end
$$;


ALTER FUNCTION "finance"."type_label"("t" "finance"."request_type") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "finance"."verify_audit_chain"("p_request_id" "text" DEFAULT NULL::"text") RETURNS TABLE("request_id" "text", "event_id" bigint, "problem" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'finance', 'public'
    AS $$
declare rec record; v_prev bytea; v_expected bytea; v_final_head bytea; v_target_ids text[];
declare v_current_request text;
begin
  if not has_role('admin') then raise exception 'Admin access required.'; end if;

  v_target_ids := case when p_request_id is not null then array[p_request_id]
    else (select array_agg(distinct e.request_id) from request_events e) end;

  foreach v_current_request in array coalesce(v_target_ids, '{}') loop
    v_prev := null;
    for rec in
      select * from request_events e where e.request_id = v_current_request order by e.id asc
    loop
      if rec.prev_hash is distinct from v_prev then
        request_id := rec.request_id; event_id := rec.id;
        problem := 'prev_hash mismatch (possible deleted/reordered event)';
        return next;
      end if;

      v_expected := extensions.digest(convert_to(_canonical_event_text(rec.request_id, rec.actor_email, rec.action,
        rec.from_status, rec.to_status, rec.step_number, rec.comments, rec.occurred_at, rec.prev_hash), 'UTF8'), 'sha256');

      if v_expected is distinct from rec.row_hash then
        request_id := rec.request_id; event_id := rec.id;
        problem := 'row_hash mismatch (event content altered)';
        return next;
      end if;

      v_prev := rec.row_hash;
    end loop;

    select audit_chain_head into v_final_head from requests where id = v_current_request;
    if found and v_final_head is distinct from v_prev then
      request_id := v_current_request; event_id := null;
      problem := 'requests.audit_chain_head does not match recomputed tail (possible truncation)';
      return next;
    end if;
  end loop;
end;
$$;


ALTER FUNCTION "finance"."verify_audit_chain"("p_request_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."add_reporter_comment"("p_ticket_id" "uuid", "p_body" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_body text := trim(coalesce(p_body, ''));
    v_old_status helpdesk.ticket_status;
      v_email text;
        v_message uuid;
        begin
          if not helpdesk.is_ticket_reporter(p_ticket_id) then
              raise exception 'not allowed' using errcode = '42501';
                end if;
                  if v_body = '' then
                      raise exception 'comment is empty' using errcode = '22023';
                        end if;
                          if length(v_body) > 10000 then
                              raise exception 'comment is too long (10,000 characters max)' using errcode = '22023';
                                end if;

                                  select t.status, r.email into v_old_status, v_email
                                    from helpdesk.tickets t join helpdesk.requesters r on r.id = t.requester_id
                                      where t.id = p_ticket_id;

                                        insert into helpdesk.ticket_messages (ticket_id, direction, author_email, profile_id, body)
                                          values (p_ticket_id, 'inbound', v_email, public.current_profile_id(), v_body)
                                            returning id into v_message;

                                              update helpdesk.tickets set last_requester_reply_at = now() where id = p_ticket_id;
                                                if v_old_status in ('waiting', 'paused', 'resolved', 'closed') then
                                                    update helpdesk.tickets set status = 'open' where id = p_ticket_id;
                                                        insert into helpdesk.ticket_events (ticket_id, event_type, from_value, to_value, note)
                                                            values (p_ticket_id, 'reopened', v_old_status::text, 'open', 'reopened by reporter comment in the app');
                                                              end if;
                                                                return v_message;
                                                                end;
                                                                $$;


ALTER FUNCTION "helpdesk"."add_reporter_comment"("p_ticket_id" "uuid", "p_body" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."can_work_ticket"("p_ticket_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select exists (
    select 1 from helpdesk.tickets t
    where t.id = p_ticket_id
      and helpdesk.is_desk_agent(t.current_desk_id)
      and (t.status <> 'deleted' or helpdesk.is_desk_admin(t.current_desk_id))
  )
$$;


ALTER FUNCTION "helpdesk"."can_work_ticket"("p_ticket_id" "uuid") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."corpus_proposals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "kind" "text" NOT NULL,
    "target_entry_ref" "text",
    "proposed_text" "text" NOT NULL,
    "source_ticket_ids" "uuid"[] DEFAULT '{}'::"uuid"[] NOT NULL,
    "origin" "text" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "proposed_by" "uuid",
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "applied_at" timestamp with time zone,
    "comment_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "corpus_proposals_kind_check" CHECK (("kind" = ANY (ARRAY['new'::"text", 'amend'::"text"]))),
    CONSTRAINT "corpus_proposals_origin_check" CHECK (("origin" = ANY (ARRAY['on_resolve_rating'::"text", 'nightly_digest'::"text", 'draft_diff'::"text"]))),
    CONSTRAINT "corpus_proposals_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'rejected'::"text", 'applied'::"text"])))
);


ALTER TABLE "helpdesk"."corpus_proposals" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."decide_corpus_proposal"("p_id" "uuid", "p_status" "text", "p_proposed_text" "text" DEFAULT NULL::"text") RETURNS "helpdesk"."corpus_proposals"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v helpdesk.corpus_proposals;
begin
  select * into v from helpdesk.corpus_proposals where id = p_id;
  if not found or not helpdesk.is_desk_admin(v.desk_id) then
    raise exception 'not allowed' using errcode = '42501';
  end if;

  if p_status not in ('approved', 'rejected', 'applied') then
    raise exception 'p_status must be approved, rejected or applied' using errcode = '22023';
  end if;
  if p_status in ('approved', 'rejected') and v.status <> 'pending' then
    raise exception 'only a pending proposal can be approved or rejected' using errcode = '22023';
  end if;
  if p_status = 'applied' and v.status not in ('pending', 'approved') then
    raise exception 'only a pending or approved proposal can be marked applied' using errcode = '22023';
  end if;

  update helpdesk.corpus_proposals
  set status = p_status,
      proposed_text = coalesce(p_proposed_text, proposed_text),
      reviewed_by = case when p_status in ('approved', 'rejected') then public.current_profile_id() else reviewed_by end,
      reviewed_at = case when p_status in ('approved', 'rejected') then now() else reviewed_at end,
      applied_at = case when p_status = 'applied' then now() else applied_at end
  where id = p_id
  returning * into v;
  return v;
end $$;


ALTER FUNCTION "helpdesk"."decide_corpus_proposal"("p_id" "uuid", "p_status" "text", "p_proposed_text" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."desk_kb_is_shared"("p_desk_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select coalesce((select kb_shared from helpdesk.desk_settings where desk_id = p_desk_id), false)
$$;


ALTER FUNCTION "helpdesk"."desk_kb_is_shared"("p_desk_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."find_profile_by_email"("p_email" "text") RETURNS TABLE("id" "uuid", "display_name" "text", "primary_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select p.id, p.display_name, p.primary_email
  from public.profiles p
  where helpdesk.is_any_agent() and p.primary_email = lower(p_email)
$$;


ALTER FUNCTION "helpdesk"."find_profile_by_email"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."forward_ticket_outside"("p_ticket_id" "uuid", "p_to_email" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $_$
declare
  v_email text := lower(trim(p_to_email));
begin
  if not helpdesk.can_work_ticket(p_ticket_id) then
    raise exception 'not allowed: must be able to work this ticket';
  end if;
  if v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
    raise exception 'invalid email: %', p_to_email;
  end if;

  update helpdesk.tickets
  set status = 'closed', forwarded_to = v_email
  where id = p_ticket_id;
end;
$_$;


ALTER FUNCTION "helpdesk"."forward_ticket_outside"("p_ticket_id" "uuid", "p_to_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."guard_kb_doc_id"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
begin
  if (new.kb_doc_id is distinct from (case when tg_op = 'UPDATE' then old.kb_doc_id end)
      or new.kb_folder_id is distinct from (case when tg_op = 'UPDATE' then old.kb_folder_id end))
     and public.current_profile_id() is not null
     and not helpdesk.is_super_admin() then
    raise exception 'only a super admin can set a desk''s knowledge base Doc or folder' using errcode = '42501';
  end if;
  return new;
end $$;


ALTER FUNCTION "helpdesk"."guard_kb_doc_id"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."ingest_inbound"("p" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_mailbox text := p->>'mailbox';
  v_ext_id text := p->>'gmail_message_id';
  v_from text := lower(p->>'from_email');
  v_requester uuid;
  v_detected_requester uuid;
  v_confidence numeric(3, 2) := nullif(p->>'detected_sender_confidence', '')::numeric;
  v_ticket uuid;
  v_old_status helpdesk.ticket_status;
  v_forwarded_to text;
  v_created boolean := false;
  v_reopened boolean := false;
  v_message uuid;
  v_refs text[];
begin
  select ticket_id, id into v_ticket, v_message
  from helpdesk.ticket_messages where mailbox = v_mailbox and external_message_id = v_ext_id;
  if v_message is not null then
    return jsonb_build_object('status', 'duplicate', 'ticket_id', v_ticket, 'message_id', v_message);
  end if;

  insert into helpdesk.requesters (email, display_name)
  values (v_from, nullif(trim(p->>'from_name'), ''))
  on conflict (email) do update
    set display_name = coalesce(helpdesk.requesters.display_name, excluded.display_name)
  returning id into v_requester;

  -- A detected sender (parsed from a forward's header, or found in a bounce
  -- body — spec section 7, layers 1 and the bounce-handling extension of it)
  -- is always a better starting requester than the literal envelope sender
  -- (a colleague who merely forwarded it, or a bounce's own mailer-daemon).
  -- High confidence (a cleanly-parsed forward: 0.9) assigns it outright and
  -- marks the reporter verified; lower confidence (a bounce's broader body
  -- scan: 0.4) still uses it as requester_id but leaves reporter_verified
  -- false, so an agent still sees the unverified-reporter confirm UI.
  -- detected_sender_name/email on the ticket keep the original guess visible
  -- either way, for an agent who wants to double-check it.
  if p->>'forwarded_sender_email' is not null then
    insert into helpdesk.requesters (email, display_name)
    values (lower(p->>'forwarded_sender_email'), nullif(trim(p->>'forwarded_sender_name'), ''))
    on conflict (email) do update
      set display_name = coalesce(helpdesk.requesters.display_name, excluded.display_name)
    returning id into v_detected_requester;
  end if;

  -- Thread: Gmail thread in this mailbox first, then RFC In-Reply-To/References.
  select m.ticket_id into v_ticket
  from helpdesk.ticket_messages m
  where m.mailbox = v_mailbox and m.gmail_thread_id = p->>'gmail_thread_id'
    and p->>'gmail_thread_id' is not null
  order by m.created_at limit 1;

  if v_ticket is null then
    v_refs := array(select jsonb_array_elements_text(coalesce(p->'references', '[]'::jsonb)));
    if p->>'in_reply_to' is not null then
      v_refs := v_refs || (p->>'in_reply_to');
    end if;
    if array_length(v_refs, 1) > 0 then
      select m.ticket_id into v_ticket
      from helpdesk.ticket_messages m
      where m.rfc_message_id = any (v_refs)
      order by m.created_at limit 1;
    end if;
  end if;

  if v_ticket is null then
    insert into helpdesk.tickets
      (current_desk_id, subject, requester_id, sender_email, source_address,
       reporter_verified, reporter_confidence, detected_sender_name, detected_sender_email,
       last_requester_reply_at)
    values
      ((p->>'desk_id')::uuid, p->>'subject', coalesce(v_detected_requester, v_requester), v_from,
       lower(p->>'source_address'),
       case when v_detected_requester is not null and v_confidence >= 0.8 then true
            when v_detected_requester is not null then false
            else not coalesce((p->>'forwarded')::boolean, false) end,
       case when v_detected_requester is not null then coalesce(v_confidence, 0.5) else null end,
       nullif(p->>'forwarded_sender_name', ''), lower(nullif(p->>'forwarded_sender_email', '')),
       now())
    returning id into v_ticket;
    v_created := true;
  else
    select status, forwarded_to into v_old_status, v_forwarded_to
    from helpdesk.tickets where id = v_ticket;
    update helpdesk.tickets set last_requester_reply_at = now() where id = v_ticket;
    -- A reply reopens anything past "New/Open" except a deleted ticket.
    if v_old_status in ('waiting', 'paused', 'resolved', 'closed') then
      update helpdesk.tickets set status = 'open' where id = v_ticket;
      insert into helpdesk.ticket_events (ticket_id, event_type, from_value, to_value, note)
      values (v_ticket, 'reopened', v_old_status::text, 'open',
              case when v_forwarded_to is not null then 'reopened by external reply (ticket was forwarded to ' || v_forwarded_to || ')'
                   else 'reopened by reply' end);
      v_reopened := true;
    end if;
  end if;

  begin
    insert into helpdesk.ticket_messages
      (ticket_id, direction, author_email, body, raw_headers, mailbox, external_message_id,
       rfc_message_id, in_reply_to, gmail_thread_id)
    values
      (v_ticket, 'inbound', v_from, coalesce(nullif(p->>'body', ''), '(no text body)'), p->'headers',
       v_mailbox, v_ext_id, p->>'rfc_message_id', p->>'in_reply_to', p->>'gmail_thread_id')
    returning id into v_message;
  exception when unique_violation then
    select id into v_message from helpdesk.ticket_messages
    where mailbox = v_mailbox and external_message_id = v_ext_id;
    return jsonb_build_object('status', 'duplicate', 'ticket_id', v_ticket, 'message_id', v_message);
  end;

  if p->>'source_address' is not null then
    update helpdesk.desk_addresses
    set status = 'receiving', first_received_at = coalesce(first_received_at, now())
    where address = lower(p->>'source_address') and status = 'pending';
  end if;

  return jsonb_build_object('status', 'ingested', 'ticket_id', v_ticket, 'message_id', v_message,
                            'created_ticket', v_created, 'reopened', v_reopened);
end;
$$;


ALTER FUNCTION "helpdesk"."ingest_inbound"("p" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_any_agent"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select helpdesk.is_super_admin() or exists (
    select 1 from helpdesk.agent_desks where profile_id = public.current_profile_id()
  )
$$;


ALTER FUNCTION "helpdesk"."is_any_agent"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_desk_admin"("p_desk_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select helpdesk.is_super_admin() or exists (
    select 1 from helpdesk.agent_desks
    where desk_id = p_desk_id and profile_id = public.current_profile_id() and role = 'admin'
  )
$$;


ALTER FUNCTION "helpdesk"."is_desk_admin"("p_desk_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_desk_agent"("p_desk_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select helpdesk.is_desk_member(p_desk_id) or helpdesk.is_super_admin()
$$;


ALTER FUNCTION "helpdesk"."is_desk_agent"("p_desk_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_desk_member"("p_desk_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select exists (
    select 1 from helpdesk.agent_desks
    where desk_id = p_desk_id and profile_id = public.current_profile_id()
  )
$$;


ALTER FUNCTION "helpdesk"."is_desk_member"("p_desk_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_super_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select exists (select 1 from helpdesk.super_admins where profile_id = public.current_profile_id())
$$;


ALTER FUNCTION "helpdesk"."is_super_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_ticket_reporter"("p_ticket_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select exists (
    select 1
    from helpdesk.tickets t
    join helpdesk.requesters r on r.id = t.requester_id
    where t.id = p_ticket_id
      and t.status <> 'deleted'
      and r.profile_id is not null
      and r.profile_id = public.current_profile_id()
  )
$$;


ALTER FUNCTION "helpdesk"."is_ticket_reporter"("p_ticket_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."is_ticket_staff"("p_ticket_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select helpdesk.can_work_ticket(p_ticket_id) or exists (
    select 1
    from helpdesk.ticket_desk_access a
    join helpdesk.tickets t on t.id = a.ticket_id
    where a.ticket_id = p_ticket_id
      and t.status <> 'deleted'
      and helpdesk.is_desk_agent(a.desk_id)
  )
$$;


ALTER FUNCTION "helpdesk"."is_ticket_staff"("p_ticket_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select case p_tier
    when 'public' then true
    when 'internal' then
      public.current_profile_id() is not null
      and (
        helpdesk.is_desk_agent(p_desk_id)
        or coalesce((select kb_internal_audience from helpdesk.desk_settings where desk_id = p_desk_id), 'signed_in') = 'signed_in'
        or exists (
          select 1
          from helpdesk.tickets t
          join helpdesk.requesters r on r.id = t.requester_id
          where t.current_desk_id = p_desk_id
            and t.status <> 'deleted'
            and r.profile_id = public.current_profile_id()
        )
      )
    when 'agents' then helpdesk.is_desk_agent(p_desk_id)
    else false
  end
$$;


ALTER FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."kb_desks"() RETURNS TABLE("id" "uuid", "slug" "text", "name" "text", "logo_url" "text", "theme_primary" "text", "support_address" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select d.id, d.slug, d.name, d.logo_url, d.theme_primary,
    (select a.address from helpdesk.desk_addresses a
      where a.desk_id = d.id
      order by a.is_default_reply desc, (a.status = 'receiving') desc, a.created_at
      limit 1)
  from helpdesk.desks d
  where exists (
    select 1 from helpdesk.kb_articles k
    where k.desk_id = d.id and not k.is_draft and not k.archived
      and helpdesk.kb_can_read_tier(k.desk_id, k.tier)
  )
  order by d.name
$$;


ALTER FUNCTION "helpdesk"."kb_desks"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") RETURNS integer
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select case
    when public.current_profile_id() is not null then 0
    else (
      select count(*)::int from helpdesk.kb_articles k
      where k.tier = 'internal' and not k.is_draft and not k.archived
        and k.search_tsv @@ websearch_to_tsquery('english', coalesce(p_query, ''))
    )
  end
$$;


ALTER FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid" DEFAULT NULL::"uuid", "p_include_unpublished" boolean DEFAULT false) RETURNS TABLE("desk_id" "uuid", "topic" "text", "article_count" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  select a.desk_id, coalesce(a.topic, 'General'), count(*)
  from helpdesk.kb_articles a
  where (p_desk_id is null or a.desk_id = p_desk_id)
    and (p_include_unpublished or (not a.is_draft and not a.archived))
  group by a.desk_id, coalesce(a.topic, 'General')
  order by 2
$$;


ALTER FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid", "p_include_unpublished" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."merge_tickets"("p_ticket_ids" "uuid"[], "p_survivor_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_id uuid;
  v_survivor_number bigint;
begin
  if p_survivor_id is null or not (p_survivor_id = any(p_ticket_ids)) then
    raise exception 'survivor must be one of the selected tickets';
  end if;
  if array_length(p_ticket_ids, 1) < 2 then
    raise exception 'need at least two tickets to merge';
  end if;

  foreach v_id in array p_ticket_ids loop
    if not helpdesk.can_work_ticket(v_id) then
      raise exception 'not allowed: must be able to work every selected ticket';
    end if;
  end loop;

  select ticket_number into v_survivor_number from helpdesk.tickets where id = p_survivor_id;

  foreach v_id in array p_ticket_ids loop
    continue when v_id = p_survivor_id;

    update helpdesk.ticket_messages set ticket_id = p_survivor_id where ticket_id = v_id;
    update helpdesk.ticket_events set ticket_id = p_survivor_id where ticket_id = v_id;

    insert into helpdesk.ticket_participants (ticket_id, email, type, profile_id)
    select p_survivor_id, email, type, profile_id from helpdesk.ticket_participants where ticket_id = v_id
    on conflict (ticket_id, email) do nothing;
    delete from helpdesk.ticket_participants where ticket_id = v_id;

    -- Any existing link to/from a losing ticket now points at the survivor.
    update helpdesk.ticket_links set ticket_id = p_survivor_id
      where ticket_id = v_id and linked_ticket_id <> p_survivor_id;
    update helpdesk.ticket_links set linked_ticket_id = p_survivor_id
      where linked_ticket_id = v_id and ticket_id <> p_survivor_id;
    delete from helpdesk.ticket_links where ticket_id = v_id or linked_ticket_id = v_id;

    update helpdesk.tickets
    set status = 'closed', merged_into_ticket_id = p_survivor_id
    where id = v_id;

    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, to_value, note)
    values (v_id, 'merged', public.current_profile_id(), p_survivor_id::text,
            'merged into #' || v_survivor_number);
  end loop;

  insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, note)
  values (p_survivor_id, 'merge_received', public.current_profile_id(),
          (array_length(p_ticket_ids, 1) - 1) || ' ticket(s) merged into this one');
end;
$$;


ALTER FUNCTION "helpdesk"."merge_tickets"("p_ticket_ids" "uuid"[], "p_survivor_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."notify_new_agent"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public', 'extensions'
    AS $$
begin
  perform net.http_post(
    url := 'https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/notify-agent-added',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-helpdesk-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'helpdesk_notify_secret')
    ),
    body := jsonb_build_object('profile_id', new.profile_id, 'desk_id', new.desk_id)
  );
  return new;
end;
$$;


ALTER FUNCTION "helpdesk"."notify_new_agent"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."reassign_reporter"("p_ticket_id" "uuid", "p_email" "text", "p_display_name" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $_$
declare
  v_email text := lower(trim(p_email));
  v_requester uuid;
begin
  if not helpdesk.can_work_ticket(p_ticket_id) then
    raise exception 'not allowed: must be able to work this ticket';
  end if;
  if v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
    raise exception 'invalid email: %', p_email;
  end if;

  insert into helpdesk.requesters (email, display_name)
  values (v_email, nullif(trim(p_display_name), ''))
  on conflict (email) do update
    set display_name = coalesce(excluded.display_name, helpdesk.requesters.display_name)
  returning id into v_requester;

  update helpdesk.tickets
  set requester_id = v_requester, reporter_verified = true, reporter_confidence = 1.0
  where id = p_ticket_id;
end;
$_$;


ALTER FUNCTION "helpdesk"."reassign_reporter"("p_ticket_id" "uuid", "p_email" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."record_draft_outcome"("p_draft_id" "uuid", "p_message_id" "uuid", "p_used" boolean) RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_draft helpdesk.ticket_drafts;
  v_msg helpdesk.ticket_messages;
  v_outcome text;
begin
  select * into v_draft from helpdesk.ticket_drafts where id = p_draft_id;
  if not found or not helpdesk.can_work_ticket(v_draft.ticket_id) then
    raise exception 'not allowed' using errcode = '42501';
  end if;

  select * into v_msg from helpdesk.ticket_messages where id = p_message_id;
  if not found or v_msg.ticket_id <> v_draft.ticket_id or v_msg.direction <> 'outbound'
     or v_msg.internal or v_msg.created_at < v_draft.created_at then
    raise exception 'that message is not a public reply sent after this draft on the same ticket' using errcode = '22023';
  end if;

  if v_draft.outcome is not null then
    return v_draft.outcome;
  end if;

  v_outcome := case
    when btrim(regexp_replace(v_msg.body, '\s+', ' ', 'g')) = btrim(regexp_replace(v_draft.body, '\s+', ' ', 'g')) then 'as_written'
    when coalesce(p_used, false) then 'edited'
    else 'rewritten'
  end;

  update helpdesk.ticket_drafts
  set sent_message_id = p_message_id,
      used_draft = coalesce(p_used, false),
      outcome = v_outcome,
      outcome_by = public.current_profile_id(),
      outcome_at = now(),
      superseded_at = coalesce(superseded_at, now())
  where id = p_draft_id;
  return v_outcome;
end $$;


ALTER FUNCTION "helpdesk"."record_draft_outcome"("p_draft_id" "uuid", "p_message_id" "uuid", "p_used" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."resolve_profile_sso"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_uid uuid := auth.uid();
  v_email text;
  v_confirmed_at timestamptz;
  v_display_name text;
  v_is_sso boolean;
  v_profile_id uuid;
begin
  if v_uid is null then raise exception 'not authenticated' using errcode = '28000'; end if;

  select u.email, u.email_confirmed_at, u.is_sso_user,
         coalesce(nullif(u.raw_user_meta_data->>'full_name', ''), nullif(u.raw_user_meta_data->>'name', ''), u.email)
    into v_email, v_confirmed_at, v_is_sso, v_display_name
  from auth.users u where u.id = v_uid;
  if v_email is null then raise exception 'signed-in account has no email address'; end if;
  if v_is_sso is not true then raise exception 'SSO sign-in required.'; end if;

  -- case 1: already linked
  select profile_id into v_profile_id
  from public.linked_accounts where supabase_user_id = v_uid;
  if v_profile_id is not null then
    return v_profile_id;
  end if;

  -- case 2: valid link token — links this identity to the token's profile
  -- regardless of email domain (the token itself is the proof). Locked so
  -- two concurrent sign-ins can't both redeem the same token.
  if p_token is not null then
    select profile_id into v_profile_id
    from public.profile_link_tokens
    where token = p_token and used_at is null and expires_at > now()
    for update;

    if v_profile_id is not null then
      insert into public.linked_accounts (supabase_user_id, profile_id, email)
      values (v_uid, v_profile_id, v_email);
      update public.profile_link_tokens set used_at = now() where token = p_token;
      return v_profile_id;
    end if;
  end if;

  -- case 3: new person, or first sign-in for a pre-created placeholder profile.
  if not public.is_eligible_staff_email(v_email) then
    raise exception 'Access restricted to SIL staff.';
  end if;
  if v_confirmed_at is null then
    raise exception 'email address not confirmed';
  end if;

  select id into v_profile_id from public.profiles where lower(primary_email) = lower(v_email);
  if v_profile_id is not null then
    update public.profiles set display_name = v_display_name where id = v_profile_id;
  else
    insert into public.profiles (display_name, primary_email)
    values (v_display_name, v_email)
    returning id into v_profile_id;
  end if;

  insert into public.linked_accounts (supabase_user_id, profile_id, email)
  values (v_uid, v_profile_id, v_email);

  return v_profile_id;
end;
$$;


ALTER FUNCTION "helpdesk"."resolve_profile_sso"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid" DEFAULT NULL::"uuid", "p_include_unpublished" boolean DEFAULT false, "p_limit" integer DEFAULT 20) RETURNS TABLE("id" "uuid", "desk_id" "uuid", "slug" "text", "title" "text", "topic" "text", "tier" "text", "is_draft" boolean, "archived" boolean, "snippet" "text", "rank" real, "drive_modified_at" timestamp with time zone)
    LANGUAGE "sql" STABLE
    AS $$
  with q as (select websearch_to_tsquery('english', coalesce(p_query, '')) as tsq)
  select a.id, a.desk_id, a.slug, a.title, a.topic, a.tier, a.is_draft, a.archived,
         ts_headline('english', a.body, q.tsq,
           'StartSel=⟦, StopSel=⟧, MaxWords=35, MinWords=15, ShortWord=2, MaxFragments=1'),
         ts_rank(a.search_tsv, q.tsq),
         a.drive_modified_at
  from helpdesk.kb_articles a, q
  where a.search_tsv @@ q.tsq
    and (p_desk_id is null or a.desk_id = p_desk_id)
    and (p_include_unpublished or (not a.is_draft and not a.archived))
  order by ts_rank(a.search_tsv, q.tsq) desc, a.title
  limit least(greatest(coalesce(p_limit, 20), 1), 50)
$$;


ALTER FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid", "p_include_unpublished" boolean, "p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."set_desk_role"("p_desk_id" "uuid", "p_profile_id" "uuid", "p_role" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_old text;
  v_admins int;
begin
  if not helpdesk.is_desk_admin(p_desk_id) then
    raise exception 'not allowed: desk admin required';
  end if;
  if p_role not in ('agent', 'admin', 'none') then
    raise exception 'invalid role %', p_role;
  end if;

  select role into v_old from helpdesk.agent_desks
  where desk_id = p_desk_id and profile_id = p_profile_id;

  if v_old = 'admin' and p_role <> 'admin' then
    select count(*) into v_admins from helpdesk.agent_desks
    where desk_id = p_desk_id and role = 'admin';
    if v_admins <= 1 then
      raise exception 'a desk must keep at least one admin';
    end if;
  end if;

  if p_role = 'none' then
    delete from helpdesk.agent_desks where desk_id = p_desk_id and profile_id = p_profile_id;
  else
    insert into helpdesk.agent_desks (profile_id, desk_id, role)
    values (p_profile_id, p_desk_id, p_role)
    on conflict (profile_id, desk_id) do update set role = excluded.role;
  end if;

  if v_old is distinct from (case when p_role = 'none' then null else p_role end) then
    insert into helpdesk.desk_role_events (desk_id, profile_id, from_role, to_role, actor_profile_id)
    values (p_desk_id, p_profile_id, v_old, case when p_role = 'none' then null else p_role end,
            public.current_profile_id());
  end if;
end;
$$;


ALTER FUNCTION "helpdesk"."set_desk_role"("p_desk_id" "uuid", "p_profile_id" "uuid", "p_role" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."set_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
  new.updated_at := now();
  return new;
end;
$$;


ALTER FUNCTION "helpdesk"."set_updated_at"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."shared_kb_desk_ids"() RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select desk_id from helpdesk.desk_settings where kb_shared and helpdesk.is_any_agent()
$$;


ALTER FUNCTION "helpdesk"."shared_kb_desk_ids"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."staff_profiles"("p_ids" "uuid"[]) RETURNS TABLE("id" "uuid", "display_name" "text", "primary_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
  select p.id, p.display_name, p.primary_email
  from public.profiles p
  where helpdesk.is_any_agent() and p.id = any(p_ids)
$$;


ALTER FUNCTION "helpdesk"."staff_profiles"("p_ids" "uuid"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."ticket_messages_after_insert"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
begin
  if new.direction = 'outbound' then
    update helpdesk.tickets
    set last_agent_reply_at = case when new.internal then last_agent_reply_at else now() end,
        status = case when status = 'new' then 'open'::helpdesk.ticket_status else status end
    where id = new.ticket_id;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "helpdesk"."ticket_messages_after_insert"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."tickets_audit"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_actor uuid := public.current_profile_id();
begin
  if tg_op = 'INSERT' then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, to_value)
    values (new.id, 'created', v_actor, new.status::text);
    return new;
  end if;
  if new.status is distinct from old.status then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, from_value, to_value)
    values (new.id, 'status_changed', v_actor, old.status::text, new.status::text);
  end if;
  if new.assignee_profile_id is distinct from old.assignee_profile_id then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, from_value, to_value)
    values (new.id, 'assigned', v_actor, old.assignee_profile_id::text, new.assignee_profile_id::text);
  end if;
  if new.current_desk_id is distinct from old.current_desk_id then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, from_value, to_value)
    values (new.id, 'transferred', v_actor, old.current_desk_id::text, new.current_desk_id::text);
  end if;
  if new.requester_id is distinct from old.requester_id then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, from_value, to_value)
    values (new.id, 'reporter_changed', v_actor, old.requester_id::text, new.requester_id::text);
  end if;
  if new.forwarded_to is distinct from old.forwarded_to then
    insert into helpdesk.ticket_events (ticket_id, event_type, actor_profile_id, from_value, to_value)
    values (new.id, 'forwarded_outside', v_actor, old.forwarded_to, new.forwarded_to);
  end if;
  return new;
end;
$$;


ALTER FUNCTION "helpdesk"."tickets_audit"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."tickets_before_update"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
  if new.status = 'deleted' and old.status <> 'deleted' then
    new.deleted_at := now();
  elsif new.status <> 'deleted' and old.status = 'deleted' then
    new.deleted_at := null;
  end if;
  if new.status = 'new' and old.status = 'new'
     and new.assignee_profile_id is not null
     and new.assignee_profile_id is distinct from old.assignee_profile_id then
    new.status := 'open';
  end if;
  if new.status <> 'paused' then
    new.paused_until := null;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "helpdesk"."tickets_before_update"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "helpdesk"."transfer_ticket"("p_ticket_id" "uuid", "p_desk_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'helpdesk', 'public'
    AS $$
declare
  v_old_desk uuid;
begin
  if not helpdesk.can_work_ticket(p_ticket_id) then
    raise exception 'not allowed: must be able to work this ticket';
  end if;
  if not exists (select 1 from helpdesk.desks where id = p_desk_id and accepts_transfers) then
    raise exception 'target desk does not accept transfers';
  end if;

  select current_desk_id into v_old_desk from helpdesk.tickets where id = p_ticket_id;
  if v_old_desk is null then
    raise exception 'ticket not found';
  end if;
  if v_old_desk = p_desk_id then
    raise exception 'ticket is already on that desk';
  end if;

  insert into helpdesk.ticket_desk_access (ticket_id, desk_id) values (p_ticket_id, v_old_desk)
  on conflict do nothing;

  update helpdesk.tickets
  set current_desk_id = p_desk_id, status = 'new', assignee_profile_id = null
  where id = p_ticket_id;
end;
$$;


ALTER FUNCTION "helpdesk"."transfer_ticket"("p_ticket_id" "uuid", "p_desk_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."activate_subscription"("p_subscription_id" "uuid", "p_price" numeric DEFAULT NULL::numeric) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license licenses%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status != 'approved' then raise exception 'subscription is not approved'; end if;

  select * into v_license from licenses where id = v_sub.license_id;
  if not coalesce((is_admin() or v_email = any(v_license.service_manager_emails)), false) then
    raise exception 'not authorized to activate this subscription';
  end if;

  update subscriptions
  set status = 'active', activated_at = current_date, price_at_signup = coalesce(p_price, price_at_signup)
  where id = p_subscription_id;

  -- Google Group membership (when licenses.google_group_email is set) is
  -- handled asynchronously by sync-provisioning's google_group pass, kicked
  -- from the same UI action that calls this RPC — see
  -- supabase/functions/sync-provisioning/adapters/google-group.ts.
  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
  values ('activated', p_subscription_id, v_license.name, v_sub.user_email, v_sub.suite_key, v_email, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."activate_subscription"("p_subscription_id" "uuid", "p_price" numeric) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_active_subscription_counts"() RETURNS TABLE("license_name" "text", "active_subscriptions" bigint, "in_use_subscriptions" bigint)
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    AS $$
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


ALTER FUNCTION "public"."admin_active_subscription_counts"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_add_area_discount"("p_license_id" "uuid", "p_area" "text", "p_discount_percent" numeric) RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare v_id uuid;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  insert into area_discounts (license_id, area, discount_percent)
  values (p_license_id, trim(p_area), p_discount_percent)
  on conflict (license_id, area) do update set discount_percent = excluded.discount_percent
  returning id into v_id;
  return v_id;
end;
$$;


ALTER FUNCTION "public"."admin_add_area_discount"("p_license_id" "uuid", "p_area" "text", "p_discount_percent" numeric) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_add_department_approval"("p_license_id" "uuid", "p_sco" "text", "p_approver_email" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare v_id uuid;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  insert into department_approvals (license_id, sco, approver_email)
  values (p_license_id, upper(trim(p_sco)), lower(trim(p_approver_email)))
  on conflict (license_id, sco) do update set approver_email = excluded.approver_email
  returning id into v_id;
  return v_id;
end;
$$;


ALTER FUNCTION "public"."admin_add_department_approval"("p_license_id" "uuid", "p_sco" "text", "p_approver_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_can_approve_renewal_for_key"("p_suite_key" "text", "p_target_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select p_suite_key is not null and (
    admin_is_suite_key_owner(p_suite_key, p_target_email)
    or exists (
      select 1 from suite_keys sk
      where sk.suite_key = p_suite_key
        and sk.owner_email is null and sk.owner_group_email is null
        and (
          lower(sk.pending_owner_email) = lower(p_target_email)
          or (sk.pending_owner_is_group and exists (
            select 1 from group_memberships gm
            where gm.group_email = sk.pending_owner_email
              and lower(gm.member_email) = lower(p_target_email)
          ))
        )
    )
  )
$$;


ALTER FUNCTION "public"."admin_can_approve_renewal_for_key"("p_suite_key" "text", "p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_confirm_sk_ownership"("p_suite_key" "text", "p_owner_email" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "license_name" "text", "more_info_url" "text", "price" numeric, "price_unit" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_owner text := nullif(lower(trim(p_owner_email)), '');
  v_admin text := current_profile_email();
  v_is_group boolean;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  p_suite_key := trim(p_suite_key);
  if v_owner is null then raise exception 'owner email is required'; end if;

  select bool_or(pending_approver_is_group) into v_is_group
  from subscriptions
  where suite_key = p_suite_key and status = 'pending_sk_verification' and pending_approver_email = v_owner;

  if v_is_group is null then
    select pending_owner_is_group into v_is_group
    from suite_keys where suite_key = p_suite_key and pending_owner_email = v_owner;
  end if;

  if coalesce(v_is_group, false) then
    update suite_keys set owner_group_email = v_owner, owner_email = null, pending_owner_email = null, pending_owner_is_group = false
    where suite_key = p_suite_key;
  else
    update suite_keys set owner_email = v_owner, owner_group_email = null, pending_owner_email = null, pending_owner_is_group = false
    where suite_key = p_suite_key;
  end if;
  if not found then raise exception 'suite key not found'; end if;

  insert into audit_log (action, suite_key, performed_by, ip_address)
  values ('sk_verified', p_suite_key, v_admin, current_client_ip());

  return query
    update subscriptions s
    set status = 'pending', pending_approver_email = null, pending_approver_is_group = false
    from licenses l
    where s.suite_key = p_suite_key and s.status = 'pending_sk_verification'
      and s.pending_approver_email = v_owner and l.id = s.license_id
    returning s.id, s.user_email, l.name, l.more_info_url, l.price, l.price_unit;
end;
$$;


ALTER FUNCTION "public"."admin_confirm_sk_ownership"("p_suite_key" "text", "p_owner_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_audit_log"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_row jsonb;
  v_results jsonb := '[]'::jsonb;
  v_legacy_id text;
  v_sub_legacy_id text;
  v_sub_id uuid;
  v_notes text;
  v_error text;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_error := null;
      v_legacy_id := nullif(trim(v_row->>'legacy_id'), '');

      if v_legacy_id is not null and exists (select 1 from audit_log where legacy_id = v_legacy_id) then
        v_error := 'Already imported: ' || v_legacy_id;
      end if;

      if v_error is not null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', v_error, 'row', v_row);
        continue;
      end if;

      v_sub_legacy_id := nullif(trim(v_row->>'subscription_legacy_id'), '');
      v_sub_id := null;
      v_notes := nullif(v_row->>'notes', '');
      if v_sub_legacy_id is not null then
        select id into v_sub_id from subscriptions where legacy_id = v_sub_legacy_id;
        if v_sub_id is null then
          v_notes := '[legacy ' || v_sub_legacy_id || '] ' || coalesce(v_notes, '');
        end if;
      end if;

      insert into audit_log (
        legacy_id, created_at, action, subscription_id, license_name, user_email, suite_key, performed_by, notes
      ) values (
        v_legacy_id,
        to_timestamp(v_row->>'timestamp', 'FMMM/FMDD/YYYY FMHH24:MI:SS'),
        (v_row->>'action')::audit_action,
        v_sub_id, nullif(v_row->>'license_name', ''), lower(trim(v_row->>'user_email')),
        nullif(v_row->>'suite_key', ''), lower(trim(v_row->>'performed_by')), v_notes
      );

      v_results := v_results || jsonb_build_object('ok', true, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  return v_results;
end;
$$;


ALTER FUNCTION "public"."admin_import_audit_log"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_licenses"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_row jsonb;
  v_results jsonb := '[]'::jsonb;
  v_legacy_id text;
  v_name text;
  v_billing_cycle billing_cycle;
  v_created_by uuid;
  v_id uuid;
  v_error text;
  v_service_manager_email text;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_error := null;
      v_legacy_id := nullif(trim(v_row->>'legacy_id'), '');
      v_name := trim(v_row->>'name');

      if v_name = '' or v_name is null then
        v_error := 'Missing name';
      elsif exists (
        select 1 from licenses
        where (v_legacy_id is not null and legacy_id = v_legacy_id) or lower(name) = lower(v_name)
      ) then
        v_error := 'Already exists: ' || v_name;
      end if;

      if v_error is not null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', v_error, 'row', v_row);
        continue;
      end if;

      v_billing_cycle := coalesce(nullif(v_row->>'billing_cycle', ''), 'annual')::billing_cycle;

      v_created_by := null;
      if nullif(trim(v_row->>'created_by_email'), '') is not null then
        select id into v_created_by from profiles where lower(primary_email) = lower(trim(v_row->>'created_by_email'));
      end if;

      -- GAS's Licenses sheet only ever had one service-manager address, so a
      -- single-element array (or empty) is the correct mapping here — no
      -- delimiter splitting needed, unlike a hypothetical multi-value CSV source.
      v_service_manager_email := nullif(trim(lower(v_row->>'service_manager_email')), '');

      insert into licenses (
        legacy_id, name, vendor, category, price, price_unit, notes, active, gtis_sponsored,
        billing_cycle, renewal_month, renewal_reminder, created_by, logo_url, activation_url,
        more_info_url, google_group_email, pro_rated, service_manager_emails
      ) values (
        v_legacy_id, v_name, nullif(trim(v_row->>'vendor'), ''), nullif(trim(v_row->>'category'), ''),
        nullif(v_row->>'price', '')::numeric,
        case v_billing_cycle when 'annual' then 'per seat/year' when 'monthly' then 'per seat/month' else 'one-time' end,
        nullif(v_row->>'notes', ''),
        coalesce((v_row->>'active')::boolean, true),
        coalesce((v_row->>'gtis_sponsored')::boolean, false),
        v_billing_cycle,
        nullif(v_row->>'renewal_month', '')::int,
        coalesce((v_row->>'renewal_reminder')::boolean, true),
        v_created_by,
        nullif(trim(v_row->>'logo_url'), ''), nullif(trim(v_row->>'activation_url'), ''),
        nullif(trim(v_row->>'more_info_url'), ''), nullif(trim(lower(v_row->>'google_group_email')), ''),
        coalesce((v_row->>'pro_rated')::boolean, false),
        case when v_service_manager_email is null then '{}'::text[] else array[v_service_manager_email] end
      ) returning id into v_id;

      v_results := v_results || jsonb_build_object('ok', true, 'id', v_id, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  return v_results;
end;
$$;


ALTER FUNCTION "public"."admin_import_licenses"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_sco_codes"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_row jsonb;
  v_results jsonb := '[]'::jsonb;
  v_code text;
  v_ou text;
  v_area text;
  v_zone text;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_code := nullif(trim(upper(v_row->>'code')), '');
      v_ou := nullif(trim(v_row->>'ou'), '');
      v_area := nullif(trim(v_row->>'area'), '');
      v_zone := nullif(trim(v_row->>'zone'), '');

      if v_code is null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', 'Missing code', 'row', v_row);
        continue;
      end if;
      if v_code !~ '^[A-Z]{3}$' then
        v_results := v_results || jsonb_build_object('ok', false, 'error', 'Code must be exactly 3 letters: ' || v_code, 'row', v_row);
        continue;
      end if;
      if v_ou is null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', 'Missing OU', 'row', v_row);
        continue;
      end if;

      insert into sco_codes (code, ou, area, zone) values (v_code, v_ou, v_area, v_zone)
      on conflict (code) do update set ou = excluded.ou, area = excluded.area, zone = excluded.zone;

      v_results := v_results || jsonb_build_object('ok', true, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  return v_results;
end;
$_$;


ALTER FUNCTION "public"."admin_import_sco_codes"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_subscriptions"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_admin text := current_profile_email();
  v_row jsonb;
  v_results jsonb := '[]'::jsonb;
  v_user_email text;
  v_license_name text;
  v_raw_suite_key text;
  v_start_date date;
  v_fy int;
  v_license licenses%rowtype;
  v_billing_type subscription_billing_type;
  v_suite_key text;
  v_ministry_id text;
  v_canonical_key text;
  v_requester_email text;
  v_requested_by uuid;
  v_sub_id uuid;
  v_error text;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_error := null;
      v_user_email := lower(trim(v_row->>'user_email'));
      v_license_name := trim(v_row->>'license_name');
      -- Anything from "~" onward is stray pasted text, not part of the real
      -- key (e.g. "Relations-U_SIL~5407") — ignore it rather than rejecting
      -- the row, same as admin_import_subscriptions_full() already does.
      v_raw_suite_key := regexp_replace(trim(coalesce(v_row->>'suite_key', '')), '~.*$', '');
      v_billing_type := null;
      v_suite_key := null;
      v_ministry_id := null;
      v_license := null;
      v_requested_by := current_profile_id();

      if v_user_email = '' or v_user_email is null then
        v_error := 'Missing email';
      elsif v_user_email !~ '^[^\s@]+@[^\s@]+\.[^\s@]+$' then
        v_error := 'Invalid email';
      elsif v_license_name = '' or v_license_name is null then
        v_error := 'Missing license name';
      end if;

      v_requester_email := nullif(trim(lower(v_row->>'requester_email')), '');
      if v_error is null and v_requester_email is not null then
        select id into v_requested_by from profiles where lower(primary_email) = v_requester_email;
        if v_requested_by is null then
          insert into profiles (display_name, primary_email) values (v_requester_email, v_requester_email)
            returning id into v_requested_by;
        end if;
      end if;

      if v_error is null then
        select * into v_license from licenses where lower(name) = lower(v_license_name) and active;
        if v_license.id is null then
          v_error := 'License not found in catalog: ' || v_license_name;
        end if;
      end if;

      if v_error is null then
        v_start_date := nullif(v_row->>'start_date', '')::date;
        if v_start_date is null then v_start_date := current_date; end if;

        if v_row->>'fy' is not null and (v_row->>'fy') != '' then
          v_fy := (v_row->>'fy')::int;
        else
          v_fy := extract(year from v_start_date)::int + (case when extract(month from v_start_date) >= 10 then 1 else 0 end);
        end if;

        if v_license.gtis_sponsored and v_raw_suite_key = '' then
          v_billing_type := 'gtis';
        elsif v_raw_suite_key ~ '^\d{6}$' or v_raw_suite_key ~* '^MIN:\d{6}$' then
          v_ministry_id := regexp_replace(v_raw_suite_key, '^MIN:', '', 'i');
          v_billing_type := 'ministry';
        elsif v_raw_suite_key = '' then
          v_error := 'Missing SuiteKey or Ministry ID';
        else
          v_billing_type := 'suite_key';
          select suite_key into v_canonical_key from suite_keys where lower(suite_key) = lower(v_raw_suite_key);
          v_suite_key := coalesce(v_canonical_key, v_raw_suite_key);
          if v_canonical_key is null then
            insert into suite_keys (suite_key, owner_email) values (v_suite_key, null);
          end if;
        end if;
      end if;

      if v_error is null and exists (
        select 1 from subscriptions
        where user_email = v_user_email and license_id = v_license.id and fy = v_fy
          and status not in ('declined', 'revoked', 'cancelled')
      ) then
        v_error := 'Already has a subscription for FY' || v_fy;
      end if;

      if v_error is not null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', v_error, 'row', v_row);
        continue;
      end if;

      insert into subscriptions (
        user_email, license_id, suite_key, billing_type, ministry_id, fy, status, start_date, activated_at,
        billing_cycle, renewal_month, renewal_reminder, price_at_signup, requested_by
      ) values (
        v_user_email, v_license.id, v_suite_key, v_billing_type, v_ministry_id, v_fy, 'active', v_start_date, v_start_date,
        v_license.billing_cycle, v_license.renewal_month, v_license.renewal_reminder, v_license.price, v_requested_by
      ) returning id into v_sub_id;

      if v_ministry_id is not null then
        insert into ministry_ids (email, ministry_id) values (v_user_email, v_ministry_id)
          on conflict (email) do update set ministry_id = excluded.ministry_id;
      end if;

      insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
      values (
        'imported', v_sub_id, v_license.name, v_user_email,
        case when v_billing_type = 'gtis' then 'GTIS' when v_billing_type = 'ministry' then 'MIN:' || v_ministry_id else v_suite_key end,
        v_admin, 'imported from legacy system', current_client_ip()
      );

      v_results := v_results || jsonb_build_object('ok', true, 'id', v_sub_id, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  return v_results;
end;
$_$;


ALTER FUNCTION "public"."admin_import_subscriptions"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_subscriptions_full"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_row jsonb;
  v_results jsonb := '[]'::jsonb;
  v_legacy_id text;
  v_user_email text;
  v_license licenses%rowtype;
  v_raw_suite_key text;
  v_suite_key text;
  v_ministry_id text;
  v_canonical_key text;
  v_billing_type subscription_billing_type;
  v_start_date date;
  v_fy int;
  v_status subscription_status;
  v_renewal_status renewal_status;
  v_billing_cycle billing_cycle;
  v_renewal_month int;
  v_renewal_reminder boolean;
  v_price_at_signup numeric;
  v_sub_id uuid;
  v_error text;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_error := null;
      v_legacy_id := nullif(trim(v_row->>'legacy_id'), '');
      v_user_email := lower(trim(v_row->>'user_email'));
      v_license := null;
      v_suite_key := null;
      v_ministry_id := null;

      if v_legacy_id is not null and exists (select 1 from subscriptions where legacy_id = v_legacy_id) then
        v_error := 'Already imported: ' || v_legacy_id;
      end if;

      if v_error is null then
        select * into v_license from licenses
        where (nullif(v_row->>'license_legacy_id', '') is not null and legacy_id = v_row->>'license_legacy_id')
           or lower(name) = lower(trim(v_row->>'license_name'))
        limit 1;
        if v_license.id is null then
          v_error := 'License not found: ' || (v_row->>'license_name');
        end if;
      end if;

      if v_error is null then
        v_fy := (v_row->>'fy')::int;
        if exists (
          select 1 from subscriptions
          where user_email = v_user_email and license_id = v_license.id and fy = v_fy and legacy_id is null
        ) then
          v_error := 'Live subscription already exists for this user/license/FY';
        end if;
      end if;

      if v_error is null then
        v_raw_suite_key := regexp_replace(trim(coalesce(v_row->>'suite_key', '')), '~.*$', '');

        if v_raw_suite_key = 'GTIS' or (v_license.gtis_sponsored and v_raw_suite_key = '') then
          v_billing_type := 'gtis';
        elsif v_raw_suite_key ~* '^(MIN:)?\d{6}$' then
          v_ministry_id := regexp_replace(v_raw_suite_key, '^MIN:', '', 'i');
          v_billing_type := 'ministry';
        elsif v_raw_suite_key = '' then
          v_error := 'Missing SuiteKey/Ministry ID';
        else
          v_billing_type := 'suite_key';
          select suite_key into v_canonical_key from suite_keys where lower(suite_key) = lower(v_raw_suite_key);
          v_suite_key := coalesce(v_canonical_key, v_raw_suite_key);
          if v_canonical_key is null then
            insert into suite_keys (suite_key, owner_email) values (v_suite_key, null);
          end if;
        end if;
      end if;

      if v_error is not null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', v_error, 'row', v_row);
        continue;
      end if;

      v_start_date := to_date(split_part(v_row->>'start_date', ' ', 1), 'FMMM/FMDD/YYYY');
      v_status := (v_row->>'status')::subscription_status;
      v_renewal_status := coalesce(nullif(v_row->>'renewal_status', '')::renewal_status, 'none');
      v_billing_cycle := coalesce(nullif(v_row->>'billing_cycle', '')::billing_cycle, v_license.billing_cycle);
      v_renewal_month := coalesce(nullif(v_row->>'renewal_month', '')::int, v_license.renewal_month);
      v_renewal_reminder := coalesce(nullif(v_row->>'renewal_reminder', '')::boolean, v_license.renewal_reminder);
      v_price_at_signup := nullif(v_row->>'price_at_signup', '')::numeric;

      -- Must precede the subscriptions insert below — subscriptions.ministry_id
      -- has an FK into ministry_ids(ministry_id), so the row has to exist first.
      if v_ministry_id is not null then
        insert into ministry_ids (email, ministry_id) values (v_user_email, v_ministry_id)
          on conflict (email) do update set ministry_id = excluded.ministry_id;
      end if;

      insert into subscriptions (
        legacy_id, user_email, license_id, suite_key, billing_type, ministry_id, start_date, activated_at, fy, status,
        renewal_status, billing_cycle, renewal_month, renewal_reminder, price_at_signup
      ) values (
        v_legacy_id, v_user_email, v_license.id, v_suite_key, v_billing_type, v_ministry_id, v_start_date,
        (case when v_status = 'active' then v_start_date else null end), v_fy, v_status,
        v_renewal_status, v_billing_cycle, v_renewal_month, v_renewal_reminder, v_price_at_signup
      ) returning id into v_sub_id;

      v_results := v_results || jsonb_build_object('ok', true, 'id', v_sub_id, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  return v_results;
end;
$_$;


ALTER FUNCTION "public"."admin_import_subscriptions_full"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_import_team_hierarchy"("p_rows" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_admin text := current_profile_email();
  v_row jsonb;
  v_results jsonb[] := '{}';
  v_email text;
  v_manager_email text;
  v_sco text;
  v_job_title text;
  v_employee_type text;
  v_staff_id text;
  v_ok_count int := 0;
begin
  if not is_admin() then raise exception 'admin only'; end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    begin
      v_email := lower(trim(v_row->>'primary_email'));
      v_manager_email := nullif(trim(lower(v_row->>'manager_email')), '');
      v_sco := nullif(trim(upper(v_row->>'sco')), '');
      v_job_title := nullif(trim(v_row->>'job_title'), '');
      v_employee_type := nullif(trim(v_row->>'employee_type'), '');
      v_staff_id := nullif(trim(v_row->>'staff_id'), '');

      if v_email = '' or v_email is null then
        v_results := v_results || jsonb_build_object('ok', false, 'error', 'Missing primary_email', 'row', v_row);
        continue;
      end if;

      if v_sco is not null and v_sco !~ '^[A-Z]{3}$' then
        v_results := v_results || jsonb_build_object('ok', false, 'error', 'SCO must be exactly 3 letters: ' || v_sco, 'row', v_row);
        continue;
      end if;

      if not exists (select 1 from profiles where lower(primary_email) = v_email) then
        if not is_eligible_staff_email(v_email) then
          v_results := v_results || jsonb_build_object('ok', false, 'error', 'Not an eligible staff email: ' || v_email, 'row', v_row);
          continue;
        end if;
        insert into profiles (display_name, primary_email) values (v_email, v_email);
      end if;

      update profiles set manager_email = v_manager_email, sco = v_sco, job_title = v_job_title,
        employee_type = v_employee_type, staff_id = v_staff_id
        where lower(primary_email) = v_email;

      v_ok_count := v_ok_count + 1;
      v_results := v_results || jsonb_build_object('ok', true, 'row', v_row);
    exception when others then
      v_results := v_results || jsonb_build_object('ok', false, 'error', sqlerrm, 'row', v_row);
    end;
  end loop;

  insert into team_hierarchy_imports (performed_by, row_count) values (v_admin, v_ok_count);

  return to_jsonb(v_results);
end;
$_$;


ALTER FUNCTION "public"."admin_import_team_hierarchy"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_is_service_manager_for"("p_license_id" "uuid", "p_target_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(
    select 1 from licenses, unnest(service_manager_emails) as sme(email)
    where licenses.id = p_license_id and lower(sme.email) = lower(p_target_email)
  )
$$;


ALTER FUNCTION "public"."admin_is_service_manager_for"("p_license_id" "uuid", "p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_is_suite_key_owner"("p_suite_key" "text", "p_target_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(
    select 1 from suite_keys sk
    where sk.suite_key = p_suite_key
      and (
        lower(sk.owner_email) = lower(p_target_email)
        or (
          sk.owner_group_email is not null
          and exists(
            select 1 from group_memberships gm
            where gm.group_email = sk.owner_group_email
              and lower(gm.member_email) = lower(p_target_email)
          )
        )
      )
  )
$$;


ALTER FUNCTION "public"."admin_is_suite_key_owner"("p_suite_key" "text", "p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_is_suite_key_owner_any"("p_target_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(select 1 from suite_keys where lower(owner_email) = lower(p_target_email))
$$;


ALTER FUNCTION "public"."admin_is_suite_key_owner_any"("p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_list_area_discounts"("p_license_id" "uuid") RETURNS TABLE("id" "uuid", "area" "text", "discount_percent" numeric)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select id, area, discount_percent from area_discounts
  where license_id = p_license_id order by area
$$;


ALTER FUNCTION "public"."admin_list_area_discounts"("p_license_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_list_areas"() RETURNS TABLE("area" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select distinct area from sco_codes where area is not null order by area
$$;


ALTER FUNCTION "public"."admin_list_areas"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_list_department_approvals"("p_license_id" "uuid") RETURNS TABLE("id" "uuid", "sco" "text", "approver_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select id, sco, approver_email from department_approvals
  where license_id = p_license_id order by sco
$$;


ALTER FUNCTION "public"."admin_list_department_approvals"("p_license_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_merge_suite_key"("p_bad_key" "text", "p_correct_key" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_bad text := trim(p_bad_key);
  v_correct text;
  v_owner text;
  v_owner_group text;
  r record;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  if v_bad = '' or p_correct_key is null or trim(p_correct_key) = '' then
    raise exception 'both the bad and correct suite keys are required';
  end if;

  select suite_key, owner_email, owner_group_email into v_correct, v_owner, v_owner_group
  from suite_keys where lower(suite_key) = lower(trim(p_correct_key));
  if v_correct is null then raise exception 'suite key % does not exist', p_correct_key; end if;

  if lower(v_bad) = lower(v_correct) then
    raise exception 'bad and correct suite keys must be different';
  end if;

  if exists (
    select 1 from suite_keys where suite_key = v_bad and (owner_email is not null or owner_group_email is not null)
  ) then
    raise exception 'suite key % has an owner on file — this looks like a real key, not a typo', v_bad;
  end if;

  update subscriptions set suite_key = v_correct where suite_key = v_bad;

  -- Repointing alone isn't enough: any of those subscriptions sitting in
  -- pending_sk_verification were waiting on someone to confirm the (bad,
  -- unowned) key's ownership. Now that they're on the correct key, ownership
  -- may already be established — re-run the same owner/group decision
  -- request_subscription() would have made if it had matched the right key
  -- to begin with, instead of leaving them stuck awaiting a confirmation
  -- that's no longer needed.
  for r in
    select s.id, s.user_email
    from subscriptions s
    where s.suite_key = v_correct and s.status = 'pending_sk_verification'
  loop
    if v_owner_group is not null then
      if exists (select 1 from group_memberships where group_email = v_owner_group and member_email = r.user_email) then
        update subscriptions set status = 'approved', pending_approver_email = null where id = r.id;
      else
        update subscriptions set status = 'pending', pending_approver_email = null where id = r.id;
      end if;
    elsif v_owner is not null then
      if v_owner = r.user_email then
        update subscriptions set status = 'approved', pending_approver_email = null where id = r.id;
      else
        update subscriptions set status = 'pending', pending_approver_email = null where id = r.id;
      end if;
    end if;
    -- else: the correct key is itself still unowned — leave it in
    -- pending_sk_verification, genuinely still awaiting a suggested approver.
  end loop;

  insert into audit_log (action, suite_key, performed_by, notes, ip_address)
  values ('sk_merged', v_correct, current_profile_email(), 'merged from "' || v_bad || '"', current_client_ip());

  delete from suite_keys where suite_key = v_bad;
end;
$$;


ALTER FUNCTION "public"."admin_merge_suite_key"("p_bad_key" "text", "p_correct_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_pending_approvals_for"("p_target_email" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    AS $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name
    from subscriptions s join licenses l on l.id = s.license_id
    where s.status = 'pending'
      and (admin_is_suite_key_owner(s.suite_key, v_target) or lower(s.pending_approver_email) = v_target)
    order by s.created_at;
end;
$$;


ALTER FUNCTION "public"."admin_pending_approvals_for"("p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_pending_provisioning_for"("p_target_email" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    AS $$
declare
  v_target text := lower(trim(p_target_email));
begin
  if not is_admin() then raise exception 'not authorized'; end if;
  return query
    select s.id, s.user_email, s.suite_key, l.name
    from subscriptions s join licenses l on l.id = s.license_id
    where s.status = 'approved'
      and admin_is_service_manager_for(s.license_id, v_target)
    order by s.created_at;
end;
$$;


ALTER FUNCTION "public"."admin_pending_provisioning_for"("p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_pending_renewal_approvals_for"("p_target_email" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text", "fiscal_year" integer)
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    AS $$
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
      and admin_can_approve_renewal_for_key(s.suite_key, v_target)
    order by r.reminder_sent_at nulls last;
end;
$$;


ALTER FUNCTION "public"."admin_pending_renewal_approvals_for"("p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_pending_sk_verifications_for"("p_target_email" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    AS $$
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


ALTER FUNCTION "public"."admin_pending_sk_verifications_for"("p_target_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_remove_area_discount"("p_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;
  delete from area_discounts where id = p_id;
end;
$$;


ALTER FUNCTION "public"."admin_remove_area_discount"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_remove_department_approval"("p_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;
  delete from department_approvals where id = p_id;
end;
$$;


ALTER FUNCTION "public"."admin_remove_department_approval"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_save_announcement"("p_message" "text", "p_cta_label" "text", "p_cta_url" "text", "p_enabled" boolean) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;

  if p_enabled and nullif(trim(p_message), '') is null then
    raise exception 'message is required to enable the announcement';
  end if;

  if nullif(trim(coalesce(p_cta_url, '')), '') is not null
     and p_cta_url !~ '^https?://' then
    raise exception 'call-to-action URL must start with http:// or https://';
  end if;

  update announcements
  set message    = trim(coalesce(p_message, '')),
      cta_label  = nullif(trim(coalesce(p_cta_label, '')), ''),
      cta_url    = nullif(trim(coalesce(p_cta_url, '')), ''),
      enabled    = p_enabled,
      updated_at = now(),
      updated_by = current_profile_email()
  where id = '00000000-0000-0000-0000-000000000001';
end;
$$;


ALTER FUNCTION "public"."admin_save_announcement"("p_message" "text", "p_cta_label" "text", "p_cta_url" "text", "p_enabled" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_set_role"("p_profile_id" "uuid", "p_role" "public"."user_role") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;

  if p_role = 'member' and (select role from profiles where id = p_profile_id) = 'admin' then
    if (select count(*) from profiles where role = 'admin') <= 1 then
      raise exception 'cannot demote the last remaining admin';
    end if;
  end if;

  update profiles set role = p_role where id = p_profile_id;
end;
$$;


ALTER FUNCTION "public"."admin_set_role"("p_profile_id" "uuid", "p_role" "public"."user_role") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_update_ministry_id"("p_email" "text", "p_ministry_id" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_email text := lower(trim(p_email));
  v_id text := nullif(trim(p_ministry_id), '');
begin
  if not is_admin() then raise exception 'admin only'; end if;
  if v_email = '' then raise exception 'email is required'; end if;

  if v_id is null then
    delete from ministry_ids where email = v_email;
    return;
  end if;

  if v_id !~ '^\d{6}$' then raise exception 'ministry ID must be exactly 6 digits'; end if;

  insert into ministry_ids (email, ministry_id) values (v_email, v_id)
  on conflict (email) do update set ministry_id = excluded.ministry_id;
end;
$_$;


ALTER FUNCTION "public"."admin_update_ministry_id"("p_email" "text", "p_ministry_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_update_subscription_suite_key"("p_subscription_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text" DEFAULT NULL::"text", "p_suggested_approver_is_group" boolean DEFAULT false) RETURNS TABLE("suite_key" "text", "owner_email" "text", "owner_group_email" "text", "pending_verification" boolean)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_admin text := current_profile_email();
  v_old_key text;
  v_billing_type subscription_billing_type;
  v_new_key text;
  v_canonical text;
  v_owner text;
  v_owner_group text;
  v_suggested text := nullif(lower(trim(p_suggested_approver_email)), '');
begin
  if not is_admin() then raise exception 'admin only'; end if;

  select s.suite_key, s.billing_type into v_old_key, v_billing_type
  from subscriptions s where s.id = p_subscription_id;
  if not found then raise exception 'subscription not found'; end if;
  if v_billing_type <> 'suite_key' then raise exception 'this subscription is not billed by SuiteKey'; end if;

  -- Anything from "~" onward is stray pasted text, not part of the real key —
  -- same normalization as request_subscription().
  v_new_key := regexp_replace(trim(p_suite_key), '~.*$', '');
  if v_new_key = '' then raise exception 'a suite key is required'; end if;
  if lower(v_new_key) = lower(coalesce(v_old_key, '')) then
    raise exception 'subscription already uses this suite key';
  end if;

  select sk.suite_key, sk.owner_email, sk.owner_group_email into v_canonical, v_owner, v_owner_group
  from suite_keys sk where lower(sk.suite_key) = lower(v_new_key);

  if v_canonical is not null then
    v_new_key := v_canonical;
  else
    insert into suite_keys (suite_key, owner_email) values (v_new_key, null);
  end if;

  if v_owner is null and v_owner_group is null and v_suggested is null then
    raise exception 'suite key % has no owner on file — provide a suggested approver email', v_new_key;
  end if;

  update subscriptions set suite_key = v_new_key where id = p_subscription_id;

  if v_owner is not null or v_owner_group is not null then
    insert into audit_log (action, subscription_id, suite_key, performed_by, notes, ip_address)
    values (
      'suite_key_updated', p_subscription_id, v_new_key, v_admin,
      'changed from ' || coalesce(v_old_key, '(none)') || ' to ' || v_new_key, current_client_ip()
    );
    return query select v_new_key, v_owner, v_owner_group, false;
    return;
  end if;

  update suite_keys
  set pending_owner_email = v_suggested, pending_owner_is_group = coalesce(p_suggested_approver_is_group, false)
  where suite_keys.suite_key = v_new_key;

  insert into audit_log (action, subscription_id, suite_key, performed_by, notes, ip_address)
  values (
    'suite_key_updated', p_subscription_id, v_new_key, v_admin,
    'changed from ' || coalesce(v_old_key, '(none)') || ' to ' || v_new_key ||
      '; awaiting ownership confirmation from ' || v_suggested,
    current_client_ip()
  );

  return query select v_new_key, null::text, null::text, true;
end;
$_$;


ALTER FUNCTION "public"."admin_update_subscription_suite_key"("p_subscription_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_suggested_approver_is_group" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_update_suite_key_owner"("p_suite_key" "text", "p_new_owner_email" "text", "p_owner_group_email" "text" DEFAULT NULL::"text") RETURNS TABLE("id" "uuid", "user_email" "text", "license_name" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
declare
  v_owner text := nullif(lower(trim(p_new_owner_email)), '');
  v_group text := nullif(lower(trim(p_owner_group_email)), '');
  v_canonical_key text;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  p_suite_key := regexp_replace(trim(p_suite_key), '~.*$', '');
  if p_suite_key = '' then raise exception 'suite key is required'; end if;
  if v_owner is not null and v_group is not null then
    raise exception 'a suite key can have an individual owner or a group owner, not both';
  end if;

  select suite_key into v_canonical_key from suite_keys where lower(suite_key) = lower(p_suite_key);
  if v_canonical_key is not null then
    p_suite_key := v_canonical_key;
  end if;

  insert into suite_keys (suite_key, owner_email, owner_group_email)
  values (p_suite_key, v_owner, v_group)
  on conflict (suite_key) do update
    set owner_email = v_owner,
        owner_group_email = v_group,
        pending_owner_email = case when v_owner is not null or v_group is not null then null else suite_keys.pending_owner_email end,
        pending_owner_is_group = case when v_owner is not null or v_group is not null then false else suite_keys.pending_owner_is_group end;

  if v_group is not null then
    return query
      update subscriptions s
      set status = 'pending', pending_approver_email = null
      from licenses l
      where s.suite_key = p_suite_key and s.status = 'pending_sk_verification' and l.id = s.license_id
      returning s.id, s.user_email, l.name;
  elsif v_owner is not null then
    return query
      update subscriptions s
      set pending_approver_email = v_owner
      from licenses l
      where s.suite_key = p_suite_key and s.status = 'pending_sk_verification' and l.id = s.license_id
      returning s.id, s.user_email, l.name;
  end if;
end;
$_$;


ALTER FUNCTION "public"."admin_update_suite_key_owner"("p_suite_key" "text", "p_new_owner_email" "text", "p_owner_group_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."approve_renewal"("p_subscription_id" "uuid") RETURNS TABLE("user_email" "text", "license_name" "text", "suite_key" "text", "fiscal_year" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_ren renewals%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  select * into v_ren from renewals r
    where r.subscription_id = p_subscription_id and r.fiscal_year = v_sub.open_renewal_fy and r.awaiting_owner_approval;
  if v_ren.id is null then raise exception 'no renewal is awaiting approval on this subscription'; end if;
  if not coalesce((is_admin() or can_approve_renewal_for_key(v_sub.suite_key)), false) then
    raise exception 'not authorized to approve this renewal';
  end if;

  update subscriptions
    set fy = v_ren.fiscal_year, renewal_status = 'opted_in', open_renewal_fy = null,
        renewal_needs_owner_approval = false
    where id = p_subscription_id;

  update renewals
    set decision = 'opted_in', decided_at = now(), decided_by = v_email,
        opt_in_date = current_date, opted_in_by = coalesce(v_ren.requested_by, v_sub.user_email),
        awaiting_owner_approval = false
    where id = v_ren.id;

  select l.name into v_license_name from licenses l where l.id = v_sub.license_id;
  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('approved', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email,
          'renewal for FY' || v_ren.fiscal_year || ' approved by SuiteKey owner', current_client_ip());

  return query select v_sub.user_email, v_license_name, v_sub.suite_key, v_ren.fiscal_year;
end;
$$;


ALTER FUNCTION "public"."approve_renewal"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."approve_subscription"("p_subscription_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license licenses%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status != 'pending' then raise exception 'subscription is not pending approval'; end if;
  if not coalesce((is_admin() or is_suite_key_owner(v_sub.suite_key) or lower(v_sub.pending_approver_email) = lower(v_email)), false) then
    raise exception 'not authorized to approve this subscription';
  end if;

  select * into v_license from licenses where id = v_sub.license_id;

  -- Owner approval only clears the SuiteKey-ownership (or, for
  -- department-gated licenses, department-approver) gate — it never skips
  -- provisioning. No license is auto-provisioned today, so this always lands
  -- on 'approved' and relies on buildProvisioningNotifications() (see
  -- src/lib/subscriptions.js) firing off the "someone needs to provision
  -- this" email, same as request_subscription()'s auto-approved paths.
  update subscriptions set status = 'approved' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
  values ('approved', p_subscription_id, v_license.name, v_sub.user_email, v_sub.suite_key, v_email, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."approve_subscription"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calc_prorated_cost"("p_price" numeric, "p_billing_cycle" "public"."billing_cycle", "p_renewal_month" integer, "p_pro_rated" boolean, "p_start_date" "date") RETURNS numeric
    LANGUAGE "plpgsql" IMMUTABLE
    AS $$
declare
  v_day int;
  v_days_in_month int;
  v_days_left int;
  v_renew_month int;
  v_start_month int;
  v_months int;
begin
  if not p_pro_rated then
    return p_price;
  end if;

  if p_billing_cycle = 'monthly' then
    v_day := extract(day from p_start_date)::int;
    v_days_in_month := extract(day from (date_trunc('month', p_start_date) + interval '1 month - 1 day'))::int;
    v_days_left := v_days_in_month - v_day + 1;
    -- Monthly subscriptions always bill at least one full month, even for a
    -- one- or two-day partial first month — no sub-month proration discount.
    return greatest(round(p_price * v_days_left / v_days_in_month, 2), p_price);
  end if;

  v_renew_month := coalesce(nullif(p_renewal_month, 0), 10);
  v_start_month := extract(month from p_start_date)::int;
  v_months := v_renew_month - v_start_month;
  if v_months <= 0 then
    v_months := v_months + 12;
  end if;
  return round(p_price * v_months / 12, 2);
end;
$$;


ALTER FUNCTION "public"."calc_prorated_cost"("p_price" numeric, "p_billing_cycle" "public"."billing_cycle", "p_renewal_month" integer, "p_pro_rated" boolean, "p_start_date" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calendar_month_span"("p_from_month" integer, "p_to_month" integer) RETURNS integer
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case when p_to_month - p_from_month <= 0 then p_to_month - p_from_month + 12 else p_to_month - p_from_month end
$$;


ALTER FUNCTION "public"."calendar_month_span"("p_from_month" integer, "p_to_month" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calendar_month_span_exact"("p_from" "date", "p_to" "date") RETURNS numeric
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select extract(year from age(p_to, p_from)) * 12 + extract(month from age(p_to, p_from))
$$;


ALTER FUNCTION "public"."calendar_month_span_exact"("p_from" "date", "p_to" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_approve_renewal_for_key"("p_suite_key" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select p_suite_key is not null and (
    is_suite_key_owner(p_suite_key)
    or exists (
      select 1 from suite_keys sk
      where sk.suite_key = p_suite_key
        and sk.owner_email is null and sk.owner_group_email is null
        and (
          lower(sk.pending_owner_email) = lower(current_profile_email())
          or (sk.pending_owner_is_group and exists (
            select 1 from group_memberships gm
            where gm.group_email = sk.pending_owner_email
              and lower(gm.member_email) = lower(current_profile_email())
          ))
        )
    )
  )
$$;


ALTER FUNCTION "public"."can_approve_renewal_for_key"("p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := current_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status not in ('pending', 'pending_sk_verification', 'approved', 'active') then
    raise exception 'subscription cannot be cancelled from its current status';
  end if;
  if not (is_admin() or v_sub.user_email = v_email) then
    raise exception 'not authorized to cancel this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'cancelled' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
  values ('cancelled', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid", "p_reason" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status not in ('pending', 'pending_sk_verification', 'approved', 'active') then
    raise exception 'subscription cannot be cancelled from its current status';
  end if;
  -- is_manager_of() covers My Team's "Cancel" button — a people manager
  -- cancelling a direct/indirect report's subscription.
  if not coalesce((is_admin() or v_sub.user_email = v_email or is_service_manager_for(v_sub.license_id) or is_manager_of(v_sub.user_email)), false) then
    raise exception 'not authorized to cancel this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'cancelled' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('cancelled', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, p_reason, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."confirm_sk_ownership"("p_suite_key" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "license_name" "text", "more_info_url" "text", "price" numeric, "price_unit" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := current_profile_email();
  v_approver text;
  v_is_group boolean;
  v_current_owner text;
begin
  select pending_approver_email, false into v_approver, v_is_group
  from subscriptions
  where suite_key = p_suite_key and status = 'pending_sk_verification' and pending_approver_email = v_email
  limit 1;

  if v_approver is null then
    select s.pending_approver_email, true into v_approver, v_is_group
    from subscriptions s
    where s.suite_key = p_suite_key and s.status = 'pending_sk_verification' and s.pending_approver_is_group
      and exists (
        select 1 from group_memberships gm
        where gm.group_email = s.pending_approver_email and lower(gm.member_email) = v_email
      )
    limit 1;
  end if;

  if v_approver is null then
    raise exception 'no request on suite key % is waiting for your confirmation — it may already have been confirmed or denied; reload the page', p_suite_key;
  end if;

  if v_is_group then
    update suite_keys set owner_group_email = v_approver, owner_email = null
    where suite_key = p_suite_key and owner_email is null and (owner_group_email is null or owner_group_email = v_approver);
  else
    update suite_keys set owner_email = v_approver, owner_group_email = null
    where suite_key = p_suite_key and (owner_email is null or owner_email = v_approver);
  end if;

  if not found then
    select coalesce(owner_email, owner_group_email) into v_current_owner
    from suite_keys where suite_key = p_suite_key;
    if v_current_owner is null then
      raise exception 'suite key % does not exist', p_suite_key;
    end if;
    raise exception 'suite key % is already owned by % — ask them or an admin to handle this request', p_suite_key, v_current_owner;
  end if;

  insert into audit_log (action, suite_key, performed_by, notes, ip_address)
  values (
    'sk_verified', p_suite_key, v_email,
    case when v_is_group then 'confirmed as a current member of ' || v_approver else null end,
    current_client_ip()
  );

  return query
    update subscriptions s
    set status = 'pending', pending_approver_email = null, pending_approver_is_group = false
    from licenses l
    where s.suite_key = p_suite_key and s.status = 'pending_sk_verification'
      and s.pending_approver_email = v_approver and l.id = s.license_id
    returning s.id, s.user_email, l.name, l.more_info_url, l.price, l.price_unit;
end;
$$;


ALTER FUNCTION "public"."confirm_sk_ownership"("p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_admin_users"() RETURNS TABLE("profile_id" "uuid", "display_name" "text", "primary_email" "text", "role" "public"."contract_role")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select p.id, p.display_name, p.primary_email, r.role
  from contract_roles r
  join profiles p on p.id = r.profile_id
  where contract_is_admin()
  order by p.display_name
$$;


ALTER FUNCTION "public"."contract_admin_users"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_audit_trigger"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  o jsonb; n jsonb; k text;
  oc jsonb := '{}'; nc jsonb := '{}';
  v_contract uuid; v_id text;
begin
  if tg_op = 'INSERT' then n := to_jsonb(new);
  elsif tg_op = 'DELETE' then o := to_jsonb(old);
  else
    o := to_jsonb(old); n := to_jsonb(new);
    for k in select jsonb_object_keys(n) loop
      if k <> 'updated_at' and (o->k) is distinct from (n->k) then
        oc := oc || jsonb_build_object(k, o->k);
        nc := nc || jsonb_build_object(k, n->k);
      end if;
    end loop;
    if nc = '{}'::jsonb then return new; end if;
    o := oc; n := nc;
  end if;

  v_id := coalesce(n->>'id', o->>'id', n->>'profile_id', o->>'profile_id', n->>'key', o->>'key');
  -- Read via jsonb, not new.id: this trigger runs on tables that have no id column.
  v_contract := case when tg_table_name = 'contracts'
                     then nullif(coalesce(n->>'id', o->>'id'), '')::uuid
                     else nullif(coalesce(n->>'contract_id', o->>'contract_id'), '')::uuid end;

  insert into contract_audit_log (profile_id, action, entity, entity_id, contract_id, old_values, new_values, ip_address)
  values (current_profile_id(), lower(tg_op), tg_table_name, v_id, v_contract, o, n, contract_request_ip());

  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;


ALTER FUNCTION "public"."contract_audit_trigger"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_block_mutation"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
  raise exception '% on % is not allowed: this table is append-only', tg_op, tg_table_name;
end $$;


ALTER FUNCTION "public"."contract_block_mutation"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_can_add"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select contract_current_role() in ('contributor', 'admin')
$$;


ALTER FUNCTION "public"."contract_can_add"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_can_edit"("p_contract" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select contract_can_edit_as(current_profile_id(), p_contract)
$$;


ALTER FUNCTION "public"."contract_can_edit"("p_contract" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_can_edit_as"("p_profile" "uuid", "p_contract" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select p_profile is not null and exists (
    select 1 from contracts c
    where c.id = p_contract and (
      contract_role_of(p_profile) = 'admin'
      or (contract_role_of(p_profile) = 'contributor'
          and (c.owner_id = p_profile or c.backup_owner_id = p_profile))
    )
  )
$$;


ALTER FUNCTION "public"."contract_can_edit_as"("p_profile" "uuid", "p_contract" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_can_view"("p_contract" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select contract_can_view_as(current_profile_id(), p_contract)
$$;


ALTER FUNCTION "public"."contract_can_view"("p_contract" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_can_view_as"("p_profile" "uuid", "p_contract" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select p_profile is not null and exists (
    select 1 from contracts c
    where c.id = p_contract and (
      contract_role_of(p_profile) in ('admin', 'auditor')
      or c.owner_id = p_profile
      or c.backup_owner_id = p_profile
      or (c.sensitivity = 'standard' and contract_role_of(p_profile) = 'viewer')
      or exists (select 1 from contract_access a where a.contract_id = c.id and a.profile_id = p_profile)
    )
  )
$$;


ALTER FUNCTION "public"."contract_can_view_as"("p_profile" "uuid", "p_contract" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_current_role"() RETURNS "public"."contract_role"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select contract_role_of(current_profile_id())
$$;


ALTER FUNCTION "public"."contract_current_role"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_directory"() RETURNS TABLE("id" "uuid", "display_name" "text", "primary_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select p.id, p.display_name, p.primary_email
  from profiles p
  where contract_current_role() is not null
    and p.id in (
      select profile_id from contract_roles
      union select owner_id from contracts
      union select backup_owner_id from contracts where backup_owner_id is not null
      union select created_by from contracts where created_by is not null
      union select uploaded_by from contract_documents where uploaded_by is not null
      union select decided_by from contract_decisions where decided_by is not null
      union select profile_id from contract_access
      union select profile_id from contract_audit_log where profile_id is not null
    )
  order by p.display_name
$$;


ALTER FUNCTION "public"."contract_directory"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_is_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(contract_current_role() = 'admin', false)
$$;


ALTER FUNCTION "public"."contract_is_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_is_admin_or_auditor"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(contract_current_role() in ('admin', 'auditor'), false)
$$;


ALTER FUNCTION "public"."contract_is_admin_or_auditor"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_log_access"("p_profile" "uuid", "p_contract" "uuid", "p_document" "uuid", "p_action" "text") RETURNS "void"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  insert into contract_audit_log (profile_id, action, entity, entity_id, contract_id, ip_address)
  values (p_profile, p_action, 'contract_documents', p_document::text, p_contract, contract_request_ip())
$$;


ALTER FUNCTION "public"."contract_log_access"("p_profile" "uuid", "p_contract" "uuid", "p_document" "uuid", "p_action" "text") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contracts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "title" "text" NOT NULL,
    "type_id" "uuid" NOT NULL,
    "counterparty_id" "uuid" NOT NULL,
    "owner_id" "uuid" NOT NULL,
    "backup_owner_id" "uuid",
    "department" "text",
    "status" "public"."contract_status" DEFAULT 'draft'::"public"."contract_status" NOT NULL,
    "effective_date" "date",
    "expiration_date" "date",
    "evergreen" boolean DEFAULT false NOT NULL,
    "signed_date" "date",
    "sensitivity" "public"."contract_sensitivity" DEFAULT 'standard'::"public"."contract_sensitivity" NOT NULL,
    "tags" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "notes" "text",
    "renewal_type" "public"."contract_renewal_type" DEFAULT 'none'::"public"."contract_renewal_type" NOT NULL,
    "renewal_term" "text",
    "notice_period_days" integer DEFAULT 0 NOT NULL,
    "notice_deadline" "date" GENERATED ALWAYS AS (
CASE
    WHEN (("expiration_date" IS NOT NULL) AND (NOT "evergreen")) THEN ("expiration_date" - "notice_period_days")
    ELSE NULL::"date"
END) STORED,
    "termination_for_convenience" boolean,
    "termination_notice_days" integer,
    "value_amount" numeric(14,2),
    "currency" "text",
    "payment_terms" "text",
    "billing_frequency" "text",
    "budget_code" "text",
    "amends_id" "uuid",
    "superseded_by_id" "uuid",
    "details" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "provisions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "reminders_enabled" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "system_name" "text",
    "department_manager" "text",
    "annual_amount" numeric(14,2),
    "annual_amount_note" "text",
    "mission_justification" "text",
    "initial_contract_date" "date",
    "signatory_name" "text",
    "last_renewal_date" "date",
    "notice_terms" "text",
    "administrators" "text",
    "corporate_license" boolean,
    "pricing_info" "text",
    "vendor_contact_note" "text",
    "no_original_exception" boolean DEFAULT false NOT NULL,
    "no_original_reason" "text",
    "no_original_exception_set_by" "uuid",
    "no_original_exception_set_at" timestamp with time zone,
    "signatory_email" "text",
    "department_manager_email" "text",
    "custom_msa" boolean DEFAULT false NOT NULL,
    "contract_length_years" numeric(4,1),
    "initial_signer" "text",
    "termination_date" "date",
    "amended_date" "date",
    "amendment_description" "text",
    "sign_on_methods" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "counterparty_signer_name" "text",
    "counterparty_signed_date" "date",
    CONSTRAINT "contracts_amends_supersede_check" CHECK ((("id" <> "amends_id") AND ("id" <> "superseded_by_id"))),
    CONSTRAINT "contracts_annual_amount_check" CHECK ((("annual_amount" IS NULL) OR ("annual_amount" >= (0)::numeric))),
    CONSTRAINT "contracts_check" CHECK ((("expiration_date" IS NULL) OR ("effective_date" IS NULL) OR ("expiration_date" >= "effective_date"))),
    CONSTRAINT "contracts_contract_length_years_check" CHECK ((("contract_length_years" IS NULL) OR ("contract_length_years" >= (0)::numeric))),
    CONSTRAINT "contracts_no_original_reason_chk" CHECK (((NOT "no_original_exception") OR ("btrim"(COALESCE("no_original_reason", ''::"text")) <> ''::"text"))),
    CONSTRAINT "contracts_notice_period_days_check" CHECK (("notice_period_days" >= 0)),
    CONSTRAINT "contracts_sign_on_methods_check" CHECK (("sign_on_methods" <@ ARRAY['google'::"text", 'saml'::"text", 'local'::"text"])),
    CONSTRAINT "contracts_termination_notice_days_check" CHECK ((("termination_notice_days" IS NULL) OR ("termination_notice_days" >= 0)))
);


ALTER TABLE "public"."contracts" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_missing_attrs"("c" "public"."contracts") RETURNS "text"[]
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select array_remove(array[
    case when nullif(btrim(c.system_name), '')             is null then 'System / product' end,
    case when c.annual_amount is null and c.value_amount is null  then 'Annual or total cost' end,
    case when nullif(btrim(c.mission_justification), '')   is null then 'Mission justification' end,
    case when nullif(btrim(c.signatory_name), '')          is null then 'SIL signer' end,
    case when nullif(btrim(c.signatory_email), '')         is null then 'SIL signer email' end,
    case when c.signed_date is null                        then 'SIL signed date' end,
    case when nullif(btrim(c.counterparty_signer_name), '') is null then 'Other party signer' end,
    case when c.counterparty_signed_date is null           then 'Other party signed date' end,
    case when c.contract_length_years is null              then 'Contract length (years)' end,
    case when c.effective_date is null                     then 'Effective date' end,
    case when c.expiration_date is null and not c.evergreen then 'Contract end date (or evergreen)' end
  ], null)
$$;


ALTER FUNCTION "public"."contract_missing_attrs"("c" "public"."contracts") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_my_role"() RETURNS "public"."contract_role"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select contract_current_role()
$$;


ALTER FUNCTION "public"."contract_my_role"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_recurs_on"("p_today" "date", "p_anchor" "date", "p_first_delay" integer, "p_interval" integer) RETURNS boolean
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select p_anchor is not null and p_interval > 0
     and (p_today - p_anchor) >= p_first_delay
     and ((p_today - p_anchor) - p_first_delay) % p_interval = 0
$$;


ALTER FUNCTION "public"."contract_recurs_on"("p_today" "date", "p_anchor" "date", "p_first_delay" integer, "p_interval" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_register_document"("p_profile" "uuid", "p_contract" "uuid", "p_doc_key" "uuid", "p_role" "public"."contract_doc_role", "p_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_sha256" "text", "p_s3_key" "text", "p_s3_version_id" "text", "p_change_note" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_key uuid; v_version int; v_id uuid;
begin
  if not contract_can_edit_as(p_profile, p_contract) then
    raise exception 'Not allowed to add documents to this contract.';
  end if;
  if p_role = 'original' and p_content_type <> 'application/pdf' then
    raise exception 'Executed originals must be PDF (R-D8).';
  end if;

  if p_doc_key is null then
    v_key := gen_random_uuid(); v_version := 1;
  else
    select coalesce(max(version), 0) + 1 into v_version
    from contract_documents
    where doc_key = p_doc_key and contract_id = p_contract and role = p_role;
    if v_version = 1 then
      raise exception 'Unknown document to version (doc_key does not match this contract and role).';
    end if;
    v_key := p_doc_key;
  end if;

  insert into contract_documents (contract_id, doc_key, version, role, filename, content_type, size_bytes,
                                  sha256, s3_key, s3_version_id, change_note, uploaded_by)
  values (p_contract, v_key, v_version, p_role, p_filename, p_content_type, p_size_bytes,
          lower(p_sha256), p_s3_key, p_s3_version_id, p_change_note, p_profile)
  returning id into v_id;
  return v_id;
end $$;


ALTER FUNCTION "public"."contract_register_document"("p_profile" "uuid", "p_contract" "uuid", "p_doc_key" "uuid", "p_role" "public"."contract_doc_role", "p_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_sha256" "text", "p_s3_key" "text", "p_s3_version_id" "text", "p_change_note" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_reminders_due"("p_today" "date" DEFAULT CURRENT_DATE) RETURNS TABLE("contract_id" "uuid", "milestone_id" "uuid", "kind" "text", "notice_deadline" "date", "due_on" "date", "days_left" integer, "title" "text", "counterparty" "text", "owner_name" "text", "to_emails" "text"[], "missing_fields" "text"[])
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
#variable_conflict use_column
declare
  v_leads int[]; v_esc int; v_mlead int; v_fallback text;
  v_term_leads int[]; v_end_leads int[];
  v_mdu_days int; v_mde_days int; v_tdu_days int; v_tde_days int;
  v_mde_emails text[]; v_tde_emails text[];
begin
  select array(select (x)::int from jsonb_array_elements_text(value) x order by (x)::int)
    into v_leads from contract_settings where key = 'reminder_lead_days';
  if v_leads is null or cardinality(v_leads) = 0 then v_leads := array[14, 60, 120]; end if;
  select coalesce((value #>> '{}')::int, 7)  into v_esc   from contract_settings where key = 'escalation_days';
  select coalesce((value #>> '{}')::int, 14) into v_mlead from contract_settings where key = 'milestone_lead_days';
  select nullif(btrim(value #>> '{}'), '')   into v_fallback from contract_settings where key = 'escalation_fallback_email';
  v_esc := coalesce(v_esc, 7); v_mlead := coalesce(v_mlead, 14);

  select array(select (x)::int from jsonb_array_elements_text(value) x order by (x)::int)
    into v_term_leads from contract_settings where key = 'termination_notice_lead_days';
  if v_term_leads is null or cardinality(v_term_leads) = 0 then v_term_leads := array[30, 90]; end if;
  select array(select (x)::int from jsonb_array_elements_text(value) x order by (x)::int)
    into v_end_leads from contract_settings where key = 'contract_end_lead_days';
  if v_end_leads is null or cardinality(v_end_leads) = 0 then v_end_leads := array[30, 90]; end if;

  select coalesce((value #>> '{}')::int, 14) into v_mdu_days from contract_settings where key = 'missing_data_update_days';
  select coalesce((value #>> '{}')::int, 30) into v_mde_days from contract_settings where key = 'missing_data_escalation_days';
  select coalesce((value #>> '{}')::int, 14) into v_tdu_days from contract_settings where key = 'termination_date_update_days';
  select coalesce((value #>> '{}')::int, 30) into v_tde_days from contract_settings where key = 'termination_date_escalation_days';
  v_mdu_days := coalesce(v_mdu_days, 14); v_mde_days := coalesce(v_mde_days, 30);
  v_tdu_days := coalesce(v_tdu_days, 14); v_tde_days := coalesce(v_tde_days, 30);

  select coalesce(array(select jsonb_array_elements_text(value)), '{}')
    into v_mde_emails from contract_settings where key = 'missing_data_escalation_emails';
  select coalesce(array(select jsonb_array_elements_text(value)), '{}')
    into v_tde_emails from contract_settings where key = 'termination_escalation_emails';

  return query
  with live as (
    select c.*, (c.notice_deadline - p_today) as dl,
           po.primary_email as owner_email, po.display_name as owner_name,
           pb.primary_email as backup_email, cp.name as cp_name
    from contracts c
    join profiles po on po.id = c.owner_id
    left join profiles pb on pb.id = c.backup_owner_id
    join contract_counterparties cp on cp.id = c.counterparty_id
    where c.status = 'active' and c.reminders_enabled and c.notice_deadline is not null
      and not exists (select 1 from contract_decisions d
                      where d.contract_id = c.id and d.notice_deadline = c.notice_deadline)
  ),
  notice as (
    select 'notice_' || (select min(x) from unnest(v_leads) x where x >= l.dl) as kind, l.*
    from live l
    where l.dl >= 0 and exists (select 1 from unnest(v_leads) x where x >= l.dl)
  ),
  esc as (
    select 'escalation'::text as kind, l.* from live l where l.dl >= 0 and l.dl <= v_esc
  ),
  passed as (
    select 'passed_deadline'::text as kind, l.* from live l where l.dl < 0
  ),
  -- ── new categories: 'draft' and 'active', signatory + owner (rows 1-6) ──────
  live2 as (
    select c.*, po.primary_email as owner_email, po.display_name as owner_name, cp.name as cp_name,
           (p_today - c.expiration_date) as days_past_end,
           contract_missing_attrs(c) as missing,
           coalesce(array(select distinct e from unnest(array[nullif(btrim(c.signatory_email), ''), po.primary_email]) e
                          where e is not null), '{}') as stakeholders,
           c.notice_deadline - p_today as dl
    from contracts c
    join profiles po on po.id = c.owner_id
    join contract_counterparties cp on cp.id = c.counterparty_id
    where c.status in ('draft', 'active') and c.reminders_enabled
  ),
  term_notice as (
    -- Row 1: "notice of termination date approaching" -- 3mo/1mo before the computed notice deadline.
    select 'termination_notice_' || (select min(x) from unnest(v_term_leads) x where x >= l.dl) as kind, l.*
    from live2 l
    where l.notice_deadline is not null and l.dl >= 0 and exists (select 1 from unnest(v_term_leads) x where x >= l.dl)
      and (l.notice_deadline is null or not exists (select 1 from contract_decisions d
                                                     where d.contract_id = l.id and d.notice_deadline = l.notice_deadline))
  ),
  end_notice as (
    -- Row 2: "notice of contract end date approaching" -- 3mo/1mo before the contract end date itself.
    select 'contract_end_notice_' || (select min(x) from unnest(v_end_leads) x where x >= (l.expiration_date - p_today)) as kind, l.*
    from live2 l
    where l.expiration_date is not null and not l.evergreen and (l.expiration_date - p_today) >= 0
      and exists (select 1 from unnest(v_end_leads) x where x >= (l.expiration_date - p_today))
      and (l.notice_deadline is null or not exists (select 1 from contract_decisions d
                                                     where d.contract_id = l.id and d.notice_deadline = l.notice_deadline))
  ),
  missing_update as (
    -- Row 3: 2 weeks after the record was added, retriggering every 2 weeks, while any attribute is missing.
    select 'missing_data_update'::text as kind, l.* from live2 l
    where cardinality(l.missing) > 0 and contract_recurs_on(p_today, l.created_at::date, v_mdu_days, v_mdu_days)
  ),
  missing_escalation as (
    -- Row 4: 1 month after the record was added, recurring monthly, to named individuals.
    select 'missing_data_escalation'::text as kind, l.* from live2 l
    where cardinality(l.missing) > 0 and contract_recurs_on(p_today, l.created_at::date, v_mde_days, v_mde_days)
      and cardinality(v_mde_emails) > 0
  ),
  term_date_update as (
    -- Row 5: the end date is in the past and termination_date isn't recorded; every 2 weeks until it is.
    select 'termination_date_update'::text as kind, l.* from live2 l
    where l.expiration_date is not null and l.termination_date is null
      and contract_recurs_on(p_today, l.expiration_date, 0, v_tdu_days)
  ),
  term_date_escalation as (
    -- Row 6: the end date is more than a month past and still not recorded; escalate to named individuals.
    select 'termination_date_escalation'::text as kind, l.* from live2 l
    where l.expiration_date is not null and l.termination_date is null
      and contract_recurs_on(p_today, l.expiration_date, v_tde_days + 1, v_tde_days)
      and cardinality(v_tde_emails) > 0
  ),
  allk as (
    select n.id, n.kind, n.notice_deadline, n.dl, n.title, n.cp_name, n.owner_name,
           array_remove(array[n.owner_email, n.backup_email], null) as tos, null::text[] as missing from notice n
    union all
    select e.id, e.kind, e.notice_deadline, e.dl, e.title, e.cp_name, e.owner_name,
           array_remove(array[e.backup_email, v_fallback], null), null::text[] from esc e
    union all
    select p.id, p.kind, p.notice_deadline, p.dl, p.title, p.cp_name, p.owner_name,
           array_remove(array[p.owner_email, p.backup_email], null), null::text[] from passed p
  )
  select a.id, null::uuid, a.kind, a.notice_deadline, a.notice_deadline, a.dl::int, a.title, a.cp_name, a.owner_name,
         -- escalation with nobody to escalate to must not vanish silently:
         -- fall back to the owner so it is at least delivered.
         case when cardinality(a.tos) = 0
              then array[(select primary_email from profiles where id = (select owner_id from contracts where id = a.id))]
              else a.tos end,
         a.missing
  from allk a
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = a.id and r.kind = a.kind
                      and r.notice_deadline = a.notice_deadline and r.status = 'sent'
                      and r.milestone_id is null)
  union all
  select c.id, m.id, 'milestone', null::date, m.due_on, (m.due_on - p_today)::int, c.title, cp.name, po.display_name,
         array_remove(array[po.primary_email, pb.primary_email], null), null::text[]
  from contract_milestones m
  join contracts c on c.id = m.contract_id
  join profiles po on po.id = c.owner_id
  left join profiles pb on pb.id = c.backup_owner_id
  join contract_counterparties cp on cp.id = c.counterparty_id
  where m.completed_at is null and c.status = 'active' and c.reminders_enabled
    and m.due_on - p_today between 0 and v_mlead
    and not exists (select 1 from contract_reminder_log r
                    where r.milestone_id = m.id and r.kind = 'milestone' and r.status = 'sent')
  -- ── the six new kinds: dedupe on (contract, kind, cycle-anchor) same as above; the
  -- cycle-anchor reuses the notice_deadline column as a generic "cycle key" (today's date for
  -- the recurring kinds, since the recurrence condition is only true on one day per cycle) ──
  union all
  select t.id, null::uuid, t.kind, t.notice_deadline, t.notice_deadline, t.dl::int, t.title, t.cp_name, t.owner_name,
         case when cardinality(t.stakeholders) = 0 then array[t.owner_email] else t.stakeholders end, null::text[]
  from term_notice t
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = t.id and r.kind = t.kind and r.notice_deadline = t.notice_deadline and r.status = 'sent')
  union all
  select e.id, null::uuid, e.kind, e.expiration_date, e.expiration_date, (e.expiration_date - p_today)::int, e.title, e.cp_name, e.owner_name,
         case when cardinality(e.stakeholders) = 0 then array[e.owner_email] else e.stakeholders end, null::text[]
  from end_notice e
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = e.id and r.kind = e.kind and r.notice_deadline = e.expiration_date and r.status = 'sent')
  union all
  select u.id, null::uuid, u.kind, p_today, u.created_at::date, (p_today - u.created_at::date)::int, u.title, u.cp_name, u.owner_name,
         case when cardinality(u.stakeholders) = 0 then array[u.owner_email] else u.stakeholders end, u.missing
  from missing_update u
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = u.id and r.kind = u.kind and r.notice_deadline = p_today and r.status = 'sent')
  union all
  select g.id, null::uuid, g.kind, p_today, g.created_at::date, (p_today - g.created_at::date)::int, g.title, g.cp_name, g.owner_name,
         v_mde_emails, g.missing
  from missing_escalation g
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = g.id and r.kind = g.kind and r.notice_deadline = p_today and r.status = 'sent')
  union all
  select d.id, null::uuid, d.kind, p_today, d.expiration_date, d.days_past_end::int, d.title, d.cp_name, d.owner_name,
         case when cardinality(d.stakeholders) = 0 then array[d.owner_email] else d.stakeholders end, null::text[]
  from term_date_update d
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = d.id and r.kind = d.kind and r.notice_deadline = p_today and r.status = 'sent')
  union all
  select x.id, null::uuid, x.kind, p_today, x.expiration_date, x.days_past_end::int, x.title, x.cp_name, x.owner_name,
         v_tde_emails, null::text[]
  from term_date_escalation x
  where not exists (select 1 from contract_reminder_log r
                    where r.contract_id = x.id and r.kind = x.kind and r.notice_deadline = p_today and r.status = 'sent');
end $$;


ALTER FUNCTION "public"."contract_reminders_due"("p_today" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_request_ip"() RETURNS "text"
    LANGUAGE "plpgsql" STABLE
    AS $$
declare h json;
begin
  h := nullif(current_setting('request.headers', true), '')::json;
  return nullif(btrim(split_part(coalesce(h->>'x-forwarded-for', ''), ',', 1)), '');
exception when others then
  return null;
end $$;


ALTER FUNCTION "public"."contract_request_ip"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_resync_signatories"() RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare v_id uuid;
begin
  for v_id in select distinct contract_id from contract_signatories loop
    perform contract_sync_signatory(v_id);
  end loop;
end $$;


ALTER FUNCTION "public"."contract_resync_signatories"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_role_of"("p_profile" "uuid") RETURNS "public"."contract_role"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(
    (select r.role from contract_roles r where r.profile_id = p_profile),
    (select 'contributor'::contract_role from profiles p where p.id = p_profile))
$$;


ALTER FUNCTION "public"."contract_role_of"("p_profile" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_roles_guard"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  if (tg_op = 'DELETE' and old.role = 'admin')
     or (tg_op = 'UPDATE' and old.role = 'admin' and new.role <> 'admin') then
    if not exists (select 1 from contract_roles where role = 'admin' and profile_id <> old.profile_id) then
      raise exception 'Cannot remove the last contract admin.';
    end if;
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;


ALTER FUNCTION "public"."contract_roles_guard"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_search_profiles"("p_query" "text", "p_limit" integer DEFAULT 25) RETURNS TABLE("profile_id" "uuid", "display_name" "text", "primary_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  with q as (
    select '%' || replace(replace(replace(btrim(coalesce(p_query, '')), '\', '\\'), '%', '\%'), '_', '\_') || '%' as pat,
           length(btrim(coalesce(p_query, ''))) as len
  )
  select p.id, p.display_name, p.primary_email
  from profiles p, q
  where contract_is_admin()
    and q.len >= 2
    and not exists (select 1 from contract_roles r where r.profile_id = p.id)
    and (p.display_name ilike q.pat escape '\' or p.primary_email ilike q.pat escape '\')
  order by p.display_name, p.primary_email
  limit least(greatest(coalesce(p_limit, 25), 1), 50)
$$;


ALTER FUNCTION "public"."contract_search_profiles"("p_query" "text", "p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_search_viewers"("p_contract" "uuid", "p_query" "text", "p_limit" integer DEFAULT 10) RETURNS TABLE("profile_id" "uuid", "display_name" "text", "primary_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  with q as (
    select '%' || replace(replace(replace(btrim(coalesce(p_query, '')), '\', '\\'), '%', '\%'), '_', '\_') || '%' as pat,
           length(btrim(coalesce(p_query, ''))) as len
  )
  select p.id, p.display_name, p.primary_email
  from profiles p, q
  where contract_can_edit(p_contract)
    and q.len >= 2
    and p.primary_email ilike '%@sil.org'
    and (p.display_name ilike q.pat escape '\' or p.primary_email ilike q.pat escape '\')
  order by p.display_name, p.primary_email
  limit least(greatest(coalesce(p_limit, 10), 1), 25)
$$;


ALTER FUNCTION "public"."contract_search_viewers"("p_contract" "uuid", "p_query" "text", "p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_signatories_sync_trigger"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  perform contract_sync_signatory(coalesce(new.contract_id, old.contract_id));
  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;


ALTER FUNCTION "public"."contract_signatories_sync_trigger"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contract_sync_signatory"("p_contract_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare v_name text; v_email text;
begin
  select s.name, s.email into v_name, v_email
  from contract_signatories s
  where s.contract_id = p_contract_id and s.start_date <= current_date
  order by s.start_date desc, s.created_at desc
  limit 1;

  update contracts set signatory_name = v_name, signatory_email = v_email
  where id = p_contract_id
    and (signatory_name is distinct from v_name or signatory_email is distinct from v_email);
end $$;


ALTER FUNCTION "public"."contract_sync_signatory"("p_contract_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."contracts_guard"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  new.updated_at := now();

  if tg_op = 'INSERT' then
    new.created_by := coalesce(new.created_by, current_profile_id());
    if new.status <> 'draft' then
      raise exception 'New contracts must start as draft; upload the executed original, then activate.';
    end if;
  end if;

  -- Only admins may change sensitivity once set to restricted, or reassign owners
  -- of contracts they do not own — keep it simple: non-admins cannot downgrade.
  if tg_op = 'UPDATE' and old.sensitivity = 'restricted' and new.sensitivity <> 'restricted'
     and current_profile_id() is not null and not contract_is_admin() then
    raise exception 'Only an admin can change a restricted contract to standard.';
  end if;

  -- Only an admin may grant, change the reason for, or revoke the "original not
  -- on file" exception.
  if ((tg_op = 'INSERT' and new.no_original_exception)
      or (tg_op = 'UPDATE' and (old.no_original_exception is distinct from new.no_original_exception
                                or coalesce(old.no_original_reason, '') is distinct from coalesce(new.no_original_reason, ''))))
     and current_profile_id() is not null and not contract_is_admin() then
    raise exception 'Only an admin can set the "original not on file" exception.';
  end if;
  if new.no_original_exception and (tg_op = 'INSERT'
      or old.no_original_exception is distinct from new.no_original_exception
      or coalesce(old.no_original_reason, '') is distinct from coalesce(new.no_original_reason, '')) then
    new.no_original_exception_set_by := current_profile_id();
    new.no_original_exception_set_at := now();
  elsif not new.no_original_exception then
    new.no_original_exception_set_by := null;
    new.no_original_exception_set_at := null;
  end if;

  -- R-D1: cannot be Active without an executed original, unless an admin has
  -- recorded the "original not on file" exception with a reason; required
  -- fields either way (§4.1).
  if new.status = 'active' and (tg_op = 'INSERT' or old.status is distinct from 'active') then
    if not exists (select 1 from contract_documents d where d.contract_id = new.id and d.role = 'original')
       and not new.no_original_exception then
      raise exception 'A contract cannot be Active without an uploaded executed original, or an admin-recorded exception.';
    end if;
    if new.effective_date is null or new.signed_date is null then
      raise exception 'Effective date and signed date are required before activating.';
    end if;
    if new.expiration_date is null and not new.evergreen then
      raise exception 'Expiration date (or evergreen) is required before activating.';
    end if;
  end if;

  -- Custom MSA: a copy must be attached (role 'msa') before the contract is Active —
  -- checked at first activation, and again if custom_msa is switched on afterward.
  if new.status = 'active' and new.custom_msa
     and (tg_op = 'INSERT' or old.status is distinct from 'active' or old.custom_msa is distinct from new.custom_msa)
     and not exists (select 1 from contract_documents d where d.contract_id = new.id and d.role = 'msa') then
    raise exception 'This contract has a custom MSA; attach a copy of the MSA (document type "MSA copy") before activating.';
  end if;

  return new;
end $$;


ALTER FUNCTION "public"."contracts_guard"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."create_link_token"() RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare v_token uuid;
begin
  if current_profile_id() is null then raise exception 'not authenticated'; end if;
  insert into profile_link_tokens (profile_id)
  values (current_profile_id())
  returning token into v_token;
  return v_token;
end;
$$;


ALTER FUNCTION "public"."create_link_token"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."current_client_ip"() RETURNS "text"
    LANGUAGE "plpgsql" STABLE
    AS $$
declare
  v_headers json;
  v_xff text;
begin
  begin
    v_headers := current_setting('request.headers', true)::json;
  exception when others then
    return null;
  end;
  if v_headers is null then return null; end if;
  if v_headers->>'cf-connecting-ip' is not null then
    return v_headers->>'cf-connecting-ip';
  end if;
  v_xff := v_headers->>'x-forwarded-for';
  if v_xff is not null and v_xff <> '' then
    return trim(split_part(v_xff, ',', 1));
  end if;
  return null;
end;
$$;


ALTER FUNCTION "public"."current_client_ip"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."current_profile_email"() RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select primary_email from profiles where id = current_profile_id()
$$;


ALTER FUNCTION "public"."current_profile_email"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."current_profile_id"() RETURNS "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select profile_id
  from linked_accounts
  where supabase_user_id = auth.uid()
  limit 1
$$;


ALTER FUNCTION "public"."current_profile_id"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."deactivate_license"("p_license_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;
  update licenses set active = false where id = p_license_id;
end;
$$;


ALTER FUNCTION "public"."deactivate_license"("p_license_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."decline_renewal"("p_subscription_id" "uuid", "p_notes" "text" DEFAULT NULL::"text") RETURNS TABLE("user_email" "text", "license_name" "text", "suite_key" "text", "fiscal_year" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_ren renewals%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  select * into v_ren from renewals r
    where r.subscription_id = p_subscription_id and r.fiscal_year = v_sub.open_renewal_fy and r.awaiting_owner_approval;
  if v_ren.id is null then raise exception 'no renewal is awaiting approval on this subscription'; end if;
  if not coalesce((is_admin() or can_approve_renewal_for_key(v_sub.suite_key)), false) then
    raise exception 'not authorized to decline this renewal';
  end if;

  -- Same end state as the requester opting out.
  update subscriptions set renewal_status = 'opted_out', open_renewal_fy = null where id = p_subscription_id;
  update renewals
    set decision = 'opted_out', decided_at = now(), decided_by = v_email, awaiting_owner_approval = false
    where id = v_ren.id;

  select l.name into v_license_name from licenses l where l.id = v_sub.license_id;
  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('declined', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email,
          'renewal for FY' || v_ren.fiscal_year || ' declined by SuiteKey owner' || coalesce(': ' || nullif(trim(p_notes), ''), ''),
          current_client_ip());

  return query select v_sub.user_email, v_license_name, v_sub.suite_key, v_ren.fiscal_year;
end;
$$;


ALTER FUNCTION "public"."decline_renewal"("p_subscription_id" "uuid", "p_notes" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."decline_subscription"("p_subscription_id" "uuid", "p_notes" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status not in ('pending', 'pending_sk_verification') then
    raise exception 'subscription is not awaiting approval';
  end if;
  if not coalesce((
    is_admin()
    or (v_sub.suite_key is not null and is_suite_key_owner(v_sub.suite_key))
    or lower(v_sub.pending_approver_email) = lower(v_email)
  ), false) then
    raise exception 'not authorized to decline this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'declined' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('declined', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, p_notes, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."decline_subscription"("p_subscription_id" "uuid", "p_notes" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."deny_sk_ownership"("p_suite_key" "text") RETURNS TABLE("id" "uuid", "user_email" "text", "license_name" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_approver text;
begin
  select pending_approver_email into v_approver
  from subscriptions
  where suite_key = p_suite_key and status = 'pending_sk_verification' and pending_approver_email = v_email
  limit 1;

  if v_approver is null then
    select s.pending_approver_email into v_approver
    from subscriptions s
    where s.suite_key = p_suite_key and s.status = 'pending_sk_verification' and s.pending_approver_is_group
      and exists (
        select 1 from group_memberships gm
        where gm.group_email = s.pending_approver_email and lower(gm.member_email) = v_email
      )
    limit 1;
  end if;

  insert into audit_log (action, suite_key, performed_by, notes, ip_address)
  values ('declined', p_suite_key, v_email, 'suite key ownership declined', current_client_ip());

  return query
    update subscriptions s
    set status = 'declined'
    from licenses l
    where s.suite_key = p_suite_key and s.status = 'pending_sk_verification'
      and s.pending_approver_email = v_approver and l.id = s.license_id
    returning s.id, s.user_email, l.name;
end;
$$;


ALTER FUNCTION "public"."deny_sk_ownership"("p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."flag_renewal_on_suite_key_change"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if new.suite_key is distinct from old.suite_key
     and new.billing_type = 'suite_key'
     and old.suite_key is not null
     and exists (
       select 1 from suite_keys sk
       where sk.suite_key = old.suite_key
         and (sk.owner_email is not null or sk.owner_group_email is not null)
     ) then
    new.renewal_needs_owner_approval := true;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."flag_renewal_on_suite_key_change"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."fy_boundary_months"("p_month" integer) RETURNS integer
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case when 10 - coalesce(nullif(p_month, 0), 10) <= 0
    then 10 - coalesce(nullif(p_month, 0), 10) + 12
    else 10 - coalesce(nullif(p_month, 0), 10)
  end
$$;


ALTER FUNCTION "public"."fy_boundary_months"("p_month" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_admin_emails"() RETURNS SETOF "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select primary_email from profiles where role = 'admin' and primary_email is not null;
$$;


ALTER FUNCTION "public"."get_admin_emails"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_area_discounted_price"("p_license_id" "uuid", "p_suite_key" "text") RETURNS numeric
    LANGUAGE "sql" STABLE
    AS $$
  select l.price * (1 - coalesce(ad.discount_percent, 0) / 100.0)
  from licenses l
  left join suite_keys sk on lower(sk.suite_key) = lower(p_suite_key)
  left join sco_codes sc on sc.code = sk.ou_code
  left join area_discounts ad on ad.license_id = l.id and ad.area = sc.area
  where l.id = p_license_id
$$;


ALTER FUNCTION "public"."get_area_discounted_price"("p_license_id" "uuid", "p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_finance_export"("p_start_date" "date", "p_end_date" "date", "p_license_ids" "uuid"[] DEFAULT NULL::"uuid"[]) RETURNS TABLE("user_email" "text", "license_name" "text", "billing_label" "text", "receiving_suite_key" "text", "cost" numeric, "price_paid" numeric, "product_key" "text", "invoice_number" "text", "start_date" "date", "renewed_date" "date", "status" "text", "notes" "text")
    LANGUAGE "sql" STABLE
    AS $$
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


ALTER FUNCTION "public"."get_finance_export"("p_start_date" "date", "p_end_date" "date", "p_license_ids" "uuid"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_last_team_import"() RETURNS TABLE("created_at" timestamp with time zone, "row_count" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select created_at, row_count from team_hierarchy_imports order by created_at desc limit 1
$$;


ALTER FUNCTION "public"."get_last_team_import"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_ministry_ids"() RETURNS SETOF "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select ministry_id from ministry_ids where email = current_profile_email()
$$;


ALTER FUNCTION "public"."get_my_ministry_ids"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_pending_approvals"() RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select s.id, s.user_email, s.suite_key, l.name
  from subscriptions s join licenses l on l.id = s.license_id
  where s.status = 'pending'
    and (is_suite_key_owner(s.suite_key) or lower(s.pending_approver_email) = lower(current_profile_email()))
  order by s.created_at
$$;


ALTER FUNCTION "public"."get_my_pending_approvals"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_pending_provisioning"() RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select s.id, s.user_email, s.suite_key, l.name
  from subscriptions s join licenses l on l.id = s.license_id
  where s.status = 'approved'
    and is_service_manager_for(s.license_id)
  order by s.created_at
$$;


ALTER FUNCTION "public"."get_my_pending_provisioning"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_pending_renewal_approvals"() RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text", "fiscal_year" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select s.id, s.user_email, s.suite_key, l.name, r.fiscal_year
  from renewals r
  join subscriptions s on s.id = r.subscription_id and s.open_renewal_fy = r.fiscal_year
  join licenses l on l.id = s.license_id
  where r.awaiting_owner_approval
    and can_approve_renewal_for_key(s.suite_key)
  order by r.reminder_sent_at nulls last
$$;


ALTER FUNCTION "public"."get_my_pending_renewal_approvals"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_pending_sk_verifications"() RETURNS TABLE("id" "uuid", "user_email" "text", "suite_key" "text", "license_name" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select s.id, s.user_email, s.suite_key, l.name
  from subscriptions s join licenses l on l.id = s.license_id
  where s.status = 'pending_sk_verification'
    and (
      lower(s.pending_approver_email) = lower(current_profile_email())
      or (s.pending_approver_is_group and exists (
        select 1 from group_memberships gm
        where gm.group_email = s.pending_approver_email and lower(gm.member_email) = lower(current_profile_email())
      ))
    )
  order by s.created_at
$$;


ALTER FUNCTION "public"."get_my_pending_sk_verifications"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_spend"("p_fiscal_year" integer) RETURNS TABLE("billing_type" "text", "actual" numeric, "projected" numeric, "estimated_count" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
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


ALTER FUNCTION "public"."get_my_spend"("p_fiscal_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_suite_keys"() RETURNS SETOF "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select suite_key from suite_keys where is_suite_key_owner(suite_key)
$$;


ALTER FUNCTION "public"."get_my_suite_keys"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_profile_role"() RETURNS "public"."user_role"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select role
  from profiles
  where id = current_profile_id()
$$;


ALTER FUNCTION "public"."get_profile_role"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_report_emails"() RETURNS SETOF "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  with recursive reports as (
    select lower(p.primary_email) as email
    from profiles p
    where lower(p.manager_email) = lower(current_profile_email())
    union
    select lower(p.primary_email)
    from profiles p
    join reports r on lower(p.manager_email) = r.email
  )
  select email from reports
$$;


ALTER FUNCTION "public"."get_report_emails"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_seat_provisioning_fields"("p_email" "text") RETURNS TABLE("display_name" "text", "job_title" "text", "department" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select p.display_name, p.job_title, sc.ou
  from profiles p
  left join sco_codes sc on sc.code = p.sco
  where lower(p.primary_email) = lower(p_email)
  limit 1
$$;


ALTER FUNCTION "public"."get_seat_provisioning_fields"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_suite_key_owner"("p_suite_key" "text") RETURNS TABLE("owner_email" "text", "owner_group_email" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select owner_email, owner_group_email from suite_keys where suite_key = p_suite_key;
$$;


ALTER FUNCTION "public"."get_suite_key_owner"("p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_suite_key_spend"("p_fiscal_year" integer) RETURNS TABLE("suite_key" "text", "actual" numeric, "projected" numeric, "estimated_count" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  with eligible_subs as (
    select s.*, l.price as license_price
    from subscriptions s
    join licenses l on l.id = s.license_id
    where s.billing_type = 'suite_key' and is_suite_key_owner(s.suite_key)
  ),
  actual_totals as (
    select suite_key, sum(subscription_actual_fy_amount(id, p_fiscal_year)) as amount
    from eligible_subs
    group by suite_key
  ),
  projected_amounts as (
    select suite_key,
      sum(license_price * 1.10 * fy_boundary_months(coalesce(nullif(renewal_month, 0), 10)) / 12.0) as amount
    from eligible_subs es
    where es.status = 'active'
      and es.billing_cycle = 'annual'
      and es.renewal_reminder = true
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
    group by suite_key
  ),
  estimated as (
    select es.suite_key, count(*)::int as n
    from eligible_subs es
    where es.price_at_signup is null
      and es.status <> 'declined'
      and es.billing_type <> 'gtis'
      and (
        es.billing_cycle = 'monthly'
        or (es.billing_cycle = 'annual' and (
              case when extract(month from es.start_date) >= 10
                   then extract(year from es.start_date)::int + 1
                   else extract(year from es.start_date)::int end
            ) in (p_fiscal_year, p_fiscal_year - 1))
      )
      and subscription_actual_fy_amount(es.id, p_fiscal_year) > 0
    group by es.suite_key
  ),
  keys as (
    select suite_key from suite_keys where is_suite_key_owner(suite_key)
  )
  select
    k.suite_key,
    coalesce((select amount from actual_totals att where att.suite_key = k.suite_key), 0) as actual,
    coalesce((select amount from projected_amounts pa where pa.suite_key = k.suite_key), 0) as projected,
    coalesce((select n from estimated e where e.suite_key = k.suite_key), 0) as estimated_count
  from keys k
  order by k.suite_key;
$$;


ALTER FUNCTION "public"."get_suite_key_spend"("p_fiscal_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_team_spend"("p_fiscal_year" integer) RETURNS TABLE("billing_type" "text", "actual" numeric, "projected" numeric, "estimated_count" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  with team as (
    select lower(current_profile_email()) as email
    union
    select get_report_emails()
  ),
  eligible_subs as (
    select s.*, l.price as license_price, s.billing_type::text as billing_type_text
    from subscriptions s
    join licenses l on l.id = s.license_id
    where lower(s.user_email) in (select email from team)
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


ALTER FUNCTION "public"."get_team_spend"("p_fiscal_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(get_profile_role() = 'admin', false)
$$;


ALTER FUNCTION "public"."is_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_eligible_staff_email"("p_email" "text") RETURNS boolean
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select lower(split_part(p_email, '@', 2)) in (
    'sil.org', 'hipaa.sil.org', 'ethnologue.com', 'scriptsource.org',
    'email7.net', 'i55seed.com', 'koastal.net', 'mailrapide.com',
    'pike34.net', 'sall.com', 'spbangladesh.org'
  )
$$;


ALTER FUNCTION "public"."is_eligible_staff_email"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_manager_of"("p_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select lower(p_email) in (select get_report_emails())
$$;


ALTER FUNCTION "public"."is_manager_of"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_ministry_id_holder"("p_ministry_id" "text", "p_email" "text" DEFAULT NULL::"text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(
    select 1 from ministry_ids mi
    where mi.ministry_id = p_ministry_id
      and lower(mi.email) = lower(coalesce(p_email, current_profile_email()))
  )
$$;


ALTER FUNCTION "public"."is_ministry_id_holder"("p_ministry_id" "text", "p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_org_manager"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(select 1 from profiles where lower(manager_email) = lower(current_profile_email()))
$$;


ALTER FUNCTION "public"."is_org_manager"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_service_manager_any"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(select 1 from licenses where current_profile_email() = any(service_manager_emails))
$$;


ALTER FUNCTION "public"."is_service_manager_any"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_service_manager_for"("p_license_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(
    select 1 from licenses
    where id = p_license_id and current_profile_email() = any(service_manager_emails)
  )
$$;


ALTER FUNCTION "public"."is_service_manager_for"("p_license_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_suite_key_owner"("p_suite_key" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(
    select 1 from suite_keys sk
    where sk.suite_key = p_suite_key
      and (
        lower(sk.owner_email) = lower(current_profile_email())
        or (
          sk.owner_group_email is not null
          and exists(
            select 1 from group_memberships gm
            where gm.group_email = sk.owner_group_email
              and lower(gm.member_email) = lower(current_profile_email())
          )
        )
      )
  )
$$;


ALTER FUNCTION "public"."is_suite_key_owner"("p_suite_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_suite_key_owner_any"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select exists(select 1 from suite_keys where lower(owner_email) = lower(current_profile_email()))
$$;


ALTER FUNCTION "public"."is_suite_key_owner_any"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."normalize_subscription_fy"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
declare
  v_fy int;
begin
  if new.legacy_id is not null or new.start_date is null then
    return new;
  end if;
  v_fy := extract(year from new.start_date)::int
          + (case when extract(month from new.start_date) >= 10 then 1 else 0 end);
  if new.fy is null or new.fy < v_fy then
    new.fy := v_fy;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."normalize_subscription_fy"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."opt_in_renewal"("p_subscription_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if not coalesce((is_admin() or v_sub.user_email = v_email), false) then raise exception 'not authorized'; end if;
  if v_sub.open_renewal_fy is null then raise exception 'no open renewal period'; end if;

  -- SuiteKey changed since the owner last signed off: park the renewal for the
  -- current key's owner instead of applying it. (If the caller IS that owner,
  -- there's nobody else to ask.)
  if v_sub.renewal_needs_owner_approval and not can_approve_renewal_for_key(v_sub.suite_key) then
    update renewals
      set awaiting_owner_approval = true, requested_by = v_email
      where subscription_id = p_subscription_id and fiscal_year = v_sub.open_renewal_fy;
    return;
  end if;

  update subscriptions
    set fy = v_sub.open_renewal_fy, renewal_status = 'opted_in', open_renewal_fy = null,
        renewal_needs_owner_approval = false
    where id = p_subscription_id;

  update renewals
    set decision = 'opted_in', decided_at = now(), decided_by = v_email,
        opt_in_date = current_date, opted_in_by = v_email, awaiting_owner_approval = false
    where subscription_id = p_subscription_id and fiscal_year = v_sub.open_renewal_fy;
end;
$$;


ALTER FUNCTION "public"."opt_in_renewal"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."opt_out_renewal"("p_subscription_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if not coalesce((is_admin() or v_sub.user_email = v_email), false) then raise exception 'not authorized'; end if;
  if v_sub.open_renewal_fy is null then raise exception 'no open renewal period'; end if;

  update subscriptions
    set renewal_status = 'opted_out', open_renewal_fy = null
    where id = p_subscription_id;

  update renewals
    set decision = 'opted_out', decided_at = now(), decided_by = v_email, awaiting_owner_approval = false
    where subscription_id = p_subscription_id and fiscal_year = v_sub.open_renewal_fy;
end;
$$;


ALTER FUNCTION "public"."opt_out_renewal"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."profiles_block_self_escalation"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
declare
  k text;
begin
  if current_user not in ('authenticated', 'anon') then
    return new;
  end if;
  foreach k in array array['id', 'primary_email', 'role', 'manager_email', 'sco', 'job_title', 'department'] loop
    if (to_jsonb(new) -> k) is distinct from (to_jsonb(old) -> k) then
      raise exception 'profiles.% can only be changed by an administrator', k using errcode = '42501';
    end if;
  end loop;
  return new;
end;
$$;


ALTER FUNCTION "public"."profiles_block_self_escalation"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."reactivate_license"("p_license_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;
  update licenses set active = true where id = p_license_id;
end;
$$;


ALTER FUNCTION "public"."reactivate_license"("p_license_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."reconcile_suite_keys_from_current"() RETURNS TABLE("added" integer, "deprecated" integer, "undeprecated" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_added int;
  v_deprecated int;
  v_undeprecated int;
  v_would_deprecate int;
  v_active int;
begin
  if not exists (select 1 from suite_keys_current) then
    raise exception 'suite_keys_current is empty — refusing to deprecate every suite_keys row; check today''s sync before retrying';
  end if;

  select count(*) into v_active from suite_keys where deprecated_at is null;

  select count(*) into v_would_deprecate
  from suite_keys sk
  where sk.deprecated_at is null
    and not exists (
      select 1 from suite_keys_current sc where lower(sc.suite_key) = lower(sk.suite_key)
    );

  if v_active > 0 and v_would_deprecate::numeric / v_active > 0.5 then
    raise exception 'refusing to deprecate % of % currently-active suite_keys in one run — suite_keys_current looks like a partial or test snapshot, not a full sync; confirm it''s complete before retrying', v_would_deprecate, v_active;
  end if;

  insert into suite_keys (suite_key, description, ou_code)
  select sc.suite_key, sc.cost_center, sc.ou_code
  from suite_keys_current sc
  where not exists (
    select 1 from suite_keys sk where lower(sk.suite_key) = lower(sc.suite_key)
  );
  get diagnostics v_added = row_count;

  update suite_keys sk
  set description = sc.cost_center
  from suite_keys_current sc
  where lower(sc.suite_key) = lower(sk.suite_key)
    and sc.cost_center is not null
    and sc.cost_center is distinct from sk.description;

  -- Same null-carve-out as description above: a null ou_code in a day's pull
  -- leaves the existing value alone rather than blanking a resolvable area.
  update suite_keys sk
  set ou_code = sc.ou_code
  from suite_keys_current sc
  where lower(sc.suite_key) = lower(sk.suite_key)
    and sc.ou_code is not null
    and sc.ou_code is distinct from sk.ou_code;

  update suite_keys sk
  set deprecated_at = current_date
  where sk.deprecated_at is null
    and not exists (
      select 1 from suite_keys_current sc where lower(sc.suite_key) = lower(sk.suite_key)
    );
  get diagnostics v_deprecated = row_count;

  update suite_keys sk
  set deprecated_at = null
  where sk.deprecated_at is not null
    and exists (
      select 1 from suite_keys_current sc where lower(sc.suite_key) = lower(sk.suite_key)
    );
  get diagnostics v_undeprecated = row_count;

  return query select v_added, v_deprecated, v_undeprecated;
end;
$$;


ALTER FUNCTION "public"."reconcile_suite_keys_from_current"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."refresh_suite_keys_current"("p_rows" "jsonb") RETURNS TABLE("added" integer, "deprecated" integer, "undeprecated" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if jsonb_typeof(p_rows) is distinct from 'array' then
    raise exception 'p_rows must be a JSON array';
  end if;
  if jsonb_array_length(p_rows) = 0 then
    raise exception 'p_rows is empty — refusing to wipe suite_keys_current; check today''s Pipedream export before retrying';
  end if;

  delete from suite_keys_current where suite_key is not null;

  insert into suite_keys_current (suite_key, ou_code, cost_center)
  select coalesce(r->>'suite_key', r->>'suitekey'), r->>'ou_code', r->>'cost_center'
  from jsonb_array_elements(p_rows) as r
  where nullif(trim(coalesce(r->>'suite_key', r->>'suitekey')), '') is not null;

  return query select * from reconcile_suite_keys_from_current();
end;
$$;


ALTER FUNCTION "public"."refresh_suite_keys_current"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."request_subscription"("p_license_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_ministry_id" "text", "p_fy" integer, "p_recipient_email" "text" DEFAULT NULL::"text", "p_acknowledged" boolean DEFAULT false, "p_extra_field_value" "text" DEFAULT NULL::"text", "p_suggested_approver_is_group" boolean DEFAULT false) RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
                  declare
                    v_license licenses%rowtype;
                      v_actor_email text := current_profile_email();
                        v_recipient_email text := coalesce(nullif(trim(lower(p_recipient_email)), ''), current_profile_email());
                          v_sub_id uuid;
                            v_status subscription_status;
                              v_billing_type subscription_billing_type;
                                v_suite_key text := null;
                                  v_ministry_id text := null;
                                    v_audit_suite_key text;
                                      v_canonical_key text;
                                        v_owner text;
                                          v_owner_group text;
                                            v_pending_approver text := null;
                                              v_is_group boolean := false;
                                                v_sco text;
                                                  v_price_at_signup numeric;
                                                  begin
                                                    if v_actor_email is null then raise exception 'not authenticated'; end if;
                                                      if not is_eligible_staff_email(v_recipient_email) then
                                                          raise exception 'License requests are only available to SIL staff.';
                                                            end if;

                                                              select * into v_license from licenses where id = p_license_id and active;
                                                                if v_license.id is null then raise exception 'license not found or inactive'; end if;
                                                                  v_price_at_signup := v_license.price;

                                                                    if v_license.requires_acknowledgement and not coalesce(p_acknowledged, false) then
                                                                        raise exception 'you must acknowledge the terms & conditions for this license before requesting it';
                                                                          end if;

                                                                            if v_license.extra_field_required and nullif(trim(p_extra_field_value), '') is null then
                                                                                raise exception '% is required for this license', coalesce(v_license.extra_field_label, 'this field');
                                                                                  end if;

                                                                                    -- A subscription is renewed in place, so any live subscription for this
                                                                                      -- person and license, from any fiscal year, means they already have it.
                                                                                        if not v_license.allow_multiple_per_person and exists (
                                                                                            select 1 from subscriptions
                                                                                                where user_email = v_recipient_email and license_id = p_license_id
                                                                                                      and status not in ('declined', 'revoked', 'cancelled')
                                                                                                        ) then
                                                                                                            raise exception 'you already have this license; if it renews annually you will be asked at renewal time, so it does not need to be requested again';
                                                                                                              end if;

                                                                                                                if v_license.gtis_sponsored then
                                                                                                                    v_billing_type := 'gtis';
                                                                                                                        v_audit_suite_key := 'GTIS';
                                                                                                                            v_status := 'approved';

                                                                                                                              elsif v_license.department_gated then
                                                                                                                                  v_billing_type := 'free';
                                                                                                                                      select sco into v_sco from profiles where lower(primary_email) = v_recipient_email;
                                                                                                                                          if v_sco is not null then
                                                                                                                                                select approver_email into v_pending_approver
                                                                                                                                                      from department_approvals where license_id = p_license_id and sco = v_sco;
                                                                                                                                                          end if;
                                                                                                                                                              v_audit_suite_key := 'DEPT:' || coalesce(v_sco, 'none');
                                                                                                                                                                  if v_pending_approver is not null then
                                                                                                                                                                        v_status := 'pending';
                                                                                                                                                                            else
                                                                                                                                                                                  v_pending_approver := null;
                                                                                                                                                                                        v_status := 'approved';
                                                                                                                                                                                            end if;

                                                                                                                                                                                              elsif p_ministry_id is not null then
                                                                                                                                                                                                  if p_ministry_id !~ '^\d{6}$' then
                                                                                                                                                                                                        raise exception 'ministry ID must be exactly 6 digits';
                                                                                                                                                                                                            end if;
                                                                                                                                                                                                                v_billing_type := 'ministry';
                                                                                                                                                                                                                    v_ministry_id := p_ministry_id;
                                                                                                                                                                                                                        v_audit_suite_key := 'MIN:' || p_ministry_id;
                                                                                                                                                                                                                            insert into ministry_ids (email, ministry_id) values (v_recipient_email, p_ministry_id)
                                                                                                                                                                                                                                  on conflict (email) do update set ministry_id = excluded.ministry_id;
                                                                                                                                                                                                                                      v_status := 'approved';

                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                            v_billing_type := 'suite_key';
                                                                                                                                                                                                                                                if p_suite_key is null then raise exception 'a suite key is required'; end if;
                                                                                                                                                                                                                                                    v_suite_key := regexp_replace(trim(p_suite_key), '~.*$', '');
                                                                                                                                                                                                                                                        if v_suite_key = '' then raise exception 'a suite key is required'; end if;

                                                                                                                                                                                                                                                            select suite_key, owner_email, owner_group_email into v_canonical_key, v_owner, v_owner_group
                                                                                                                                                                                                                                                                from suite_keys where lower(suite_key) = lower(v_suite_key);
                                                                                                                                                                                                                                                                    if v_canonical_key is not null then
                                                                                                                                                                                                                                                                          v_suite_key := v_canonical_key;
                                                                                                                                                                                                                                                                              end if;
                                                                                                                                                                                                                                                                                  v_audit_suite_key := v_suite_key;

                                                                                                                                                                                                                                                                                      if v_canonical_key is null then
                                                                                                                                                                                                                                                                                            insert into suite_keys (suite_key, owner_email) values (v_suite_key, null);
                                                                                                                                                                                                                                                                                                  v_owner := null;
                                                                                                                                                                                                                                                                                                        v_owner_group := null;
                                                                                                                                                                                                                                                                                                            end if;

                                                                                                                                                                                                                                                                                                                v_price_at_signup := get_area_discounted_price(p_license_id, v_suite_key);

                                                                                                                                                                                                                                                                                                                    if v_owner_group is not null then
                                                                                                                                                                                                                                                                                                                          if exists (
                                                                                                                                                                                                                                                                                                                                  select 1 from group_memberships where group_email = v_owner_group and lower(member_email) = lower(v_actor_email)
                                                                                                                                                                                                                                                                                                                                        ) then
                                                                                                                                                                                                                                                                                                                                                v_status := 'approved';
                                                                                                                                                                                                                                                                                                                                                      else
                                                                                                                                                                                                                                                                                                                                                              v_status := 'pending';
                                                                                                                                                                                                                                                                                                                                                                    end if;

                                                                                                                                                                                                                                                                                                                                                                        elsif v_owner is null then
                                                                                                                                                                                                                                                                                                                                                                              if p_suggested_approver_email is null then
                                                                                                                                                                                                                                                                                                                                                                                      raise exception 'suite key % has no owner on file — provide a suggested approver email', v_suite_key;
                                                                                                                                                                                                                                                                                                                                                                                            end if;
                                                                                                                                                                                                                                                                                                                                                                                                  v_pending_approver := nullif(lower(trim(p_suggested_approver_email)), '');
                                                                                                                                                                                                                                                                                                                                                                                                        if v_pending_approver = lower(v_actor_email) then
                                                                                                                                                                                                                                                                                                                                                                                                                update suite_keys set owner_email = lower(v_actor_email) where suite_key = v_suite_key;
                                                                                                                                                                                                                                                                                                                                                                                                                        insert into audit_log (action, suite_key, performed_by, ip_address)
                                                                                                                                                                                                                                                                                                                                                                                                                                values ('sk_verified', v_suite_key, v_actor_email, current_client_ip());
                                                                                                                                                                                                                                                                                                                                                                                                                                        v_status := 'approved';
                                                                                                                                                                                                                                                                                                                                                                                                                                                v_pending_approver := null;
                                                                                                                                                                                                                                                                                                                                                                                                                                                      else
                                                                                                                                                                                                                                                                                                                                                                                                                                                              v_status := 'pending_sk_verification';
                                                                                                                                                                                                                                                                                                                                                                                                                                                                      v_is_group := coalesce(p_suggested_approver_is_group, false);
                                                                                                                                                                                                                                                                                                                                                                                                                                                                            end if;
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                elsif lower(v_owner) = lower(v_actor_email) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      v_status := 'approved';
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          else
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                v_status := 'pending';
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    end if;
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      end if;

                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        insert into subscriptions (
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            user_email, license_id, suite_key, billing_type, ministry_id, fy, status, billing_cycle,
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                renewal_month, renewal_reminder, price_at_signup, pending_approver_email, pending_approver_is_group, requested_by, extra_field_value
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  ) values (
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      v_recipient_email, p_license_id, v_suite_key, v_billing_type, v_ministry_id, p_fy, v_status, v_license.billing_cycle,
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          v_license.renewal_month, v_license.renewal_reminder, v_price_at_signup, v_pending_approver, v_is_group, current_profile_id(),
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              nullif(trim(p_extra_field_value), '')
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                ) returning id into v_sub_id;

                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    values (
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        'requested', v_sub_id, v_license.name, v_recipient_email, v_audit_suite_key, v_actor_email,
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            nullif(trim(concat_ws(
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  '; ',
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        case when v_recipient_email <> v_actor_email then 'on behalf of ' || v_recipient_email else null end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              case when v_license.requires_acknowledgement then 'acknowledged terms & conditions' else null end
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  )), ''),
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      current_client_ip()
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        );

                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          if v_status = 'approved' then
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  values ('auto_approved', v_sub_id, v_license.name, v_recipient_email, v_audit_suite_key, v_actor_email, current_client_ip());
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    end if;

                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      return v_sub_id;
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      end;
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      $_$;


ALTER FUNCTION "public"."request_subscription"("p_license_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_ministry_id" "text", "p_fy" integer, "p_recipient_email" "text", "p_acknowledged" boolean, "p_extra_field_value" "text", "p_suggested_approver_is_group" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."require_profile_email"() RETURNS "text"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_email text := current_profile_email();
begin
  if v_email is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  return v_email;
end;
$$;


ALTER FUNCTION "public"."require_profile_email"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."resolve_profile"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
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


ALTER FUNCTION "public"."resolve_profile"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_block_cancelled"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
begin
  if tg_table_name = 'rev_goals' then
    if old.status = 'cancelled' then raise exception 'this goal was cancelled and cannot be changed'; end if;
  else
    if exists (select 1 from rev_goals g where g.id = new.goal_id and g.status = 'cancelled') then
      raise exception 'this goal was cancelled; check-ins are closed';
    end if;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."rev_block_cancelled"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_block_locked"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
declare
  v_review_id uuid;
  v_status    text;
begin
  if tg_table_name = 'rev_reviews' then
    v_status := old.status;
  else
    if tg_op = 'DELETE' then v_review_id := old.review_id; else v_review_id := new.review_id; end if;
    select status into v_status from rev_reviews where id = v_review_id;
  end if;

  if v_status = 'locked' then
    raise exception 'This review is locked and cannot be changed' using errcode = '42501';
  end if;

  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;


ALTER FUNCTION "public"."rev_block_locked"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_can_comment"("p_review_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_reviews r
    where r.id = p_review_id and r.manager_email = rev_me() and r.status = 'with_manager'
  ), false)
$$;


ALTER FUNCTION "public"."rev_can_comment"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_can_edit_answers"("p_review_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_reviews r
    where r.id = p_review_id and r.employee_email = rev_me() and r.status = 'draft'
  ), false)
$$;


ALTER FUNCTION "public"."rev_can_edit_answers"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_can_read_comments"("p_review_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_reviews r
    where r.id = p_review_id
      and (rev_is_admin()
           or (r.manager_email = rev_me() and r.status <> 'draft')
           or (r.employee_email = rev_me() and r.status in ('awaiting_employee', 'locked')))
  ), false)
$$;


ALTER FUNCTION "public"."rev_can_read_comments"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_can_read_review"("p_review_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_reviews r
    where r.id = p_review_id
      and (r.employee_email = rev_me()
           or (r.manager_email = rev_me() and r.status <> 'draft')
           or rev_is_admin())
  ), false)
$$;


ALTER FUNCTION "public"."rev_can_read_review"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_cancel_goal"("p_goal_id" "uuid", "p_reason" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me text := lower(require_profile_email());
  g    rev_goals%rowtype;
begin
  select * into g from rev_goals where id = p_goal_id for update;
  if not found or g.owner_email is distinct from v_me then raise exception 'goal not found' using errcode = '42501'; end if;
  if g.status <> 'active' then raise exception 'only an active goal can be cancelled'; end if;

  update rev_goals
    set status = 'cancelled', cancelled_at = now(), cancel_reason = nullif(trim(p_reason), '')
    where id = g.id;
end;
$$;


ALTER FUNCTION "public"."rev_cancel_goal"("p_goal_id" "uuid", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_compute_hash"("p_review_id" "uuid") RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select encode(sha256(convert_to(jsonb_build_object(
    'review_id', r.id,
    'employee',  r.employee_email,
    'manager',   r.manager_email,
    'kind',      r.kind,
    'year',      r.period_year,
    'quarter',   r.period_quarter,
    'questions', r.questions,
    'answers',   (select coalesce(jsonb_object_agg(a.question_key, a.value), '{}'::jsonb)
                    from rev_answers a where a.review_id = r.id),
    'comments',  (select coalesce(jsonb_object_agg(c.question_key, c.body), '{}'::jsonb)
                    from rev_comments c where c.review_id = r.id),
    'agreed',    s.agreed,
    'signoff_note', s.note
  )::text, 'UTF8')), 'hex')
  from rev_reviews r
  join rev_signoffs s on s.review_id = r.id
  where r.id = p_review_id
$$;


ALTER FUNCTION "public"."rev_compute_hash"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_create_reviews"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) RETURNS TABLE("employee_email" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_template rev_templates%rowtype;
  v_key      text;
begin
  if p_kind not in ('quarterly', 'annual') then raise exception 'kind must be quarterly or annual'; end if;
  if p_kind = 'quarterly' then
    if p_quarter is null or p_quarter not between 1 and 4 then
      raise exception 'quarter must be 1-4 for a quarterly review';
    end if;
    if p_quarter = 4 and coalesce((select skip_q4_review from rev_settings where id = 1), true) then
      raise exception 'Q4 reviews are turned off in settings (the annual review covers Q4)';
    end if;
  else
    p_quarter := null;
  end if;
  v_key := rev_review_key(p_kind, p_quarter);

  select * into v_template from rev_templates t where t.kind = p_kind and t.is_active;
  if not found then raise exception 'No active % template', p_kind; end if;
  if not exists (select 1 from rev_questions q where q.template_id = v_template.id) then
    raise exception 'The active % template has no questions', p_kind;
  end if;

  return query
  insert into rev_reviews as rv (employee_email, manager_email, kind, period_year, period_quarter,
                                 template_id, questions, employee_hours, worker_type)
  select pt.email, lower(nullif(trim(pr.manager_email), '')), p_kind, p_year, p_quarter,
         v_template.id, qs.questions, pt.hours, rev_worker_type(pr.employee_type)
  from rev_participants pt
  join rev_required_reviews rr on rr.hours = pt.hours and rr.review = v_key and rr.required
  left join profiles pr on lower(pr.primary_email) = pt.email
  cross join lateral (
    select jsonb_agg(jsonb_build_object(
             'key', q.id::text, 'position', q.position, 'prompt', q.prompt,
             'help_text', q.help_text, 'type', q.type, 'options', q.options,
             'required', q.required) order by q.position) as questions
    from rev_questions q
    where q.template_id = v_template.id and rev_worker_type(pr.employee_type) = any (q.worker_types)
  ) qs
  -- Contingent workers never get reviews, however they're set up as a participant.
  where pt.active and qs.questions is not null
    and (p_dept is null or pt.department_id in (select rev_dept_subtree(p_dept)))
    and pr.employee_type is distinct from 'contingent'
  on conflict do nothing
  returning rv.employee_email;
end;
$$;


ALTER FUNCTION "public"."rev_create_reviews"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_cycle_history"() RETURNS TABLE("kind" "text", "period_year" integer, "period_quarter" integer, "opened_at" timestamp with time zone, "total" integer, "locked" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select kind, period_year, period_quarter, min(created_at), count(*)::int, count(*) filter (where status = 'locked')::int
  from rev_reviews
  where rev_is_admin()
  group by kind, period_year, period_quarter
  order by period_year desc, period_quarter desc nulls last, min(created_at) desc
$$;


ALTER FUNCTION "public"."rev_cycle_history"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_cycle_preview"("p_kind" "text", "p_year" integer, "p_quarter" integer DEFAULT NULL::integer) RETURNS TABLE("eligible" integer, "not_required" integer, "already_open" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_key text;
begin
  if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  if p_kind = 'annual' then p_quarter := null; end if;
  v_key := rev_review_key(p_kind, p_quarter);

  return query
  select
    count(*) filter (where coalesce(rr.required, false) and r.id is null)::int,
    count(*) filter (where not coalesce(rr.required, false))::int,
    count(*) filter (where r.id is not null)::int
  from rev_participants pt
  left join profiles pr on lower(pr.primary_email) = pt.email
  left join rev_required_reviews rr on rr.hours = pt.hours and rr.review = v_key
  left join rev_reviews r on r.employee_email = pt.email and r.kind = p_kind
                          and r.period_year = p_year and coalesce(r.period_quarter, 0) = coalesce(p_quarter, 0)
  -- Contingent workers never get reviews, so they're excluded here too -- a preview
  -- that counted them as eligible/not_required would never match what opening the
  -- cycle actually creates (rev_create_reviews applies the same exclusion).
  where pt.active and pr.employee_type is distinct from 'contingent';
end;
$$;


ALTER FUNCTION "public"."rev_cycle_preview"("p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_department_report"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer DEFAULT NULL::integer) RETURNS TABLE("department_id" "uuid", "name" "text", "parent_id" "uuid", "head_email" "text", "depth" integer, "people" integer, "drafts" integer, "with_manager" integer, "awaiting_employee" integer, "locked" integer)
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  if p_dept is null then
    if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  elsif not (rev_is_admin() or rev_heads_dept(p_dept)) then
    raise exception 'only the head of this department can see this report' using errcode = '42501';
  end if;
  if p_kind = 'annual' then p_quarter := null; end if;

  return query
  with recursive tree as (
    select d.id, d.name, d.parent_id, d.head_email, 0 as depth from rev_departments d
    where (p_dept is null and d.parent_id is null) or d.id = p_dept
    union all
    select c.id, c.name, c.parent_id, c.head_email, t.depth + 1 from rev_departments c join tree t on c.parent_id = t.id
  )
  select t.id, t.name, t.parent_id, t.head_email, t.depth,
         (select count(*) from rev_participants pt
           where pt.active and pt.department_id in (select rev_dept_subtree(t.id)))::int,
         (count(*) filter (where r.status = 'draft'))::int,
         (count(*) filter (where r.status = 'with_manager'))::int,
         (count(*) filter (where r.status = 'awaiting_employee'))::int,
         (count(*) filter (where r.status = 'locked'))::int
  from tree t
  left join rev_participants pt on pt.department_id in (select rev_dept_subtree(t.id)) and pt.active
  left join rev_reviews r on r.employee_email = pt.email and r.kind = p_kind
                          and r.period_year = p_year and coalesce(r.period_quarter, 0) = coalesce(p_quarter, 0)
  group by t.id, t.name, t.parent_id, t.head_email, t.depth
  order by t.depth, t.name;
end;
$$;


ALTER FUNCTION "public"."rev_department_report"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_department_status"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer DEFAULT NULL::integer) RETURNS TABLE("employee_email" "text", "display_name" "text", "department_name" "text", "status" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  if p_dept is null then
    if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  elsif not (rev_is_admin() or rev_heads_dept(p_dept)) then
    raise exception 'only the head of this department can see this' using errcode = '42501';
  end if;
  if p_kind = 'annual' then p_quarter := null; end if;

  return query
  select pt.email, pr.display_name, d.name, coalesce(r.status, 'not_started')
  from rev_participants pt
  left join rev_departments d on d.id = pt.department_id
  left join profiles pr on lower(pr.primary_email) = pt.email
  left join rev_reviews r on r.employee_email = pt.email and r.kind = p_kind
                          and r.period_year = p_year and coalesce(r.period_quarter, 0) = coalesce(p_quarter, 0)
  where pt.active and (p_dept is null or pt.department_id in (select rev_dept_subtree(p_dept)))
  order by d.name, pr.display_name;
end;
$$;


ALTER FUNCTION "public"."rev_department_status"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_dept_ancestors"("p_dept" "uuid") RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  with recursive t as (
    select id, parent_id from rev_departments where id = p_dept
    union
    select d.id, d.parent_id from rev_departments d join t on d.id = t.parent_id
  ) select id from t
$$;


ALTER FUNCTION "public"."rev_dept_ancestors"("p_dept" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_dept_no_cycle"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
  new.updated_at := now();
  if new.parent_id is not null then
    if new.parent_id = new.id then raise exception 'A department cannot be its own parent'; end if;
    if tg_op = 'UPDATE' and exists (
      with recursive up as (
        select id, parent_id from rev_departments where id = new.parent_id
        union
        select d.id, d.parent_id from rev_departments d join up on d.id = up.parent_id
      ) select 1 from up where id = new.id
    ) then
      raise exception 'That move would put a department inside itself';
    end if;
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."rev_dept_no_cycle"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_dept_subtree"("p_dept" "uuid") RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  with recursive t as (
    select id from rev_departments where id = p_dept
    union
    select d.id from rev_departments d join t on d.parent_id = t.id
  ) select id from t
$$;


ALTER FUNCTION "public"."rev_dept_subtree"("p_dept" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_guard_participant_dept"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
  if current_user in ('authenticated', 'anon')
     and (tg_op = 'INSERT' and new.department_id is not null
          or tg_op = 'UPDATE' and new.department_id is distinct from old.department_id)
     and not rev_is_super_admin() then
    raise exception 'Only a super admin can assign departments' using errcode = '42501';
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."rev_guard_participant_dept"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_head_can_view"("p_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_participants pt
    join rev_departments d on d.id = pt.department_id
    where pt.email = lower(p_email) and d.head_email = rev_me()
  ), false)
$$;


ALTER FUNCTION "public"."rev_head_can_view"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_heads_dept"("p_dept" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_departments d
    where d.id in (select rev_dept_ancestors(p_dept)) and d.head_email = rev_me()
  ), false)
$$;


ALTER FUNCTION "public"."rev_heads_dept"("p_dept" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_is_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(select 1 from rev_admins where email = lower(current_profile_email())), false)
$$;


ALTER FUNCTION "public"."rev_is_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_is_direct_manager_of"("p_email" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from profiles p
    where lower(p.primary_email) = lower(p_email)
      and lower(p.manager_email) = lower(current_profile_email())
  ), false)
$$;


ALTER FUNCTION "public"."rev_is_direct_manager_of"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_is_super_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(exists(
    select 1 from rev_super_admins s join rev_admins a on a.email = s.email
    where s.email = lower(current_profile_email())
  ), false)
$$;


ALTER FUNCTION "public"."rev_is_super_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_launch_cycle"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer, "p_subject" "text", "p_body_html" "text") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me        text := lower(require_profile_email());
  v_dept_name text;
  v_emails    text[];
  v_count     int;
  v_launch    uuid;
begin
  if p_dept is null then
    if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
    v_dept_name := 'the whole organization';
  else
    if not (rev_is_admin() or rev_heads_dept(p_dept)) then
      raise exception 'only the head of this department can launch reviews' using errcode = '42501';
    end if;
    select name into v_dept_name from rev_departments where id = p_dept;
    if v_dept_name is null then raise exception 'department not found'; end if;
  end if;

  if nullif(trim(p_subject), '') is null or nullif(trim(p_body_html), '') is null then
    raise exception 'The email needs a subject and a message';
  end if;
  if p_body_html ~* '<\s*(script|iframe|object|embed)' or p_body_html ~* '\son[a-z]+\s*=' or p_body_html ~* 'javascript:' then
    raise exception 'The email contains markup that is not allowed';
  end if;
  if p_kind = 'annual' then p_quarter := null; end if;

  select array_agg(c.employee_email) into v_emails from rev_create_reviews(p_dept, p_kind, p_year, p_quarter) c;
  v_count := coalesce(cardinality(v_emails), 0);
  if v_count = 0 then
    raise exception 'Nothing to send: everyone in % who needs this review already has it', v_dept_name;
  end if;

  insert into rev_launches (department_id, department_name, kind, period_year, period_quarter,
                            launched_by, subject, body_html, created_count)
  values (p_dept, v_dept_name, p_kind, p_year, p_quarter, v_me, p_subject, p_body_html, v_count)
  returning id into v_launch;

  insert into rev_reminder_log (kind, recipient_email, requested_by, launch_id)
  select 'launch', e, v_me, v_launch from unnest(v_emails) e;

  return v_count;
end;
$$;


ALTER FUNCTION "public"."rev_launch_cycle"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer, "p_subject" "text", "p_body_html" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_launch_preview"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer DEFAULT NULL::integer) RETURNS TABLE("eligible" integer, "already_open" integer, "not_required" integer, "prior_launches" "jsonb")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_key text;
begin
  if p_dept is null then
    if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  elsif not (rev_is_admin() or rev_heads_dept(p_dept)) then
    raise exception 'only the head of this department can launch reviews' using errcode = '42501';
  end if;
  if p_kind = 'annual' then p_quarter := null; end if;
  v_key := rev_review_key(p_kind, p_quarter);

  return query
  select
    (count(*) filter (where coalesce(rr.required, false) and r.id is null))::int,
    (count(*) filter (where r.id is not null))::int,
    (count(*) filter (where not coalesce(rr.required, false)))::int,
    coalesce((
      select jsonb_agg(jsonb_build_object(
               'department', l.department_name, 'launched_by', l.launched_by,
               'launched_at', l.launched_at, 'created', l.created_count) order by l.launched_at)
      from rev_launches l
      where l.kind = p_kind and l.period_year = p_year
        and coalesce(l.period_quarter, 0) = coalesce(p_quarter, 0)
        and (l.department_id is null
             or p_dept is null
             or l.department_id in (select rev_dept_ancestors(p_dept))
             or l.department_id in (select rev_dept_subtree(p_dept)))
    ), '[]'::jsonb)
  from rev_participants pt
  left join profiles pr on lower(pr.primary_email) = pt.email
  left join rev_required_reviews rr on rr.hours = pt.hours and rr.review = v_key
  left join rev_reviews r on r.employee_email = pt.email and r.kind = p_kind
                          and r.period_year = p_year and coalesce(r.period_quarter, 0) = coalesce(p_quarter, 0)
  where pt.active and (p_dept is null or pt.department_id in (select rev_dept_subtree(p_dept)))
    and pr.employee_type is distinct from 'contingent';
end;
$$;


ALTER FUNCTION "public"."rev_launch_preview"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_me"() RETURNS "text"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select lower(current_profile_email())
$$;


ALTER FUNCTION "public"."rev_me"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_open_cycle"("p_kind" "text", "p_year" integer, "p_quarter" integer DEFAULT NULL::integer) RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me        text := lower(require_profile_email());
  v_template  rev_templates%rowtype;
  v_key       text;
  v_count     int;
begin
  if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  if p_kind not in ('quarterly', 'annual') then
    raise exception 'kind must be quarterly or annual';
  end if;

  if p_kind = 'quarterly' then
    if p_quarter is null or p_quarter not between 1 and 4 then
      raise exception 'quarter must be 1-4 for a quarterly review';
    end if;
    if p_quarter = 4 and coalesce((select skip_q4_review from rev_settings where id = 1), true) then
      raise exception 'Q4 reviews are turned off in settings (the annual review covers Q4)';
    end if;
  else
    p_quarter := null;
  end if;
  v_key := rev_review_key(p_kind, p_quarter);

  select * into v_template from rev_templates where kind = p_kind and is_active;
  if not found then raise exception 'No active % template', p_kind; end if;
  if not exists (select 1 from rev_questions where template_id = v_template.id) then
    raise exception 'The active % template has no questions', p_kind;
  end if;

  -- A person whose worker type matches no question gets no review rather than an empty one.
  -- Superseded by 02_rev_departments.sql's rev_create_reviews-backed version; kept in sync
  -- (worker type from profiles, contingent workers excluded) in case 01 is ever run alone.
  insert into rev_reviews (employee_email, manager_email, kind, period_year, period_quarter,
                           template_id, questions, employee_hours, worker_type)
  select pt.email, lower(nullif(trim(pr.manager_email), '')), p_kind, p_year, p_quarter,
         v_template.id, qs.questions, pt.hours, rev_worker_type(pr.employee_type)
  from rev_participants pt
  join rev_required_reviews rr on rr.hours = pt.hours and rr.review = v_key and rr.required
  left join profiles pr on lower(pr.primary_email) = pt.email
  cross join lateral (
    select jsonb_agg(jsonb_build_object(
             'key', q.id::text, 'position', q.position, 'prompt', q.prompt,
             'help_text', q.help_text, 'type', q.type, 'options', q.options,
             'required', q.required) order by q.position) as questions
    from rev_questions q
    where q.template_id = v_template.id and rev_worker_type(pr.employee_type) = any (q.worker_types)
  ) qs
  where pt.active and qs.questions is not null and pr.employee_type is distinct from 'contingent'
  on conflict do nothing;

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;


ALTER FUNCTION "public"."rev_open_cycle"("p_kind" "text", "p_year" integer, "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_reassign_manager"("p_review_id" "uuid", "p_new_manager_email" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_new text := lower(nullif(trim(p_new_manager_email), ''));
begin
  perform require_profile_email();
  if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  if v_new is null then raise exception 'new manager email is required'; end if;
  update rev_reviews set manager_email = v_new
    where id = p_review_id and status <> 'locked';
  if not found then raise exception 'review not found or already locked'; end if;
end;
$$;


ALTER FUNCTION "public"."rev_reassign_manager"("p_review_id" "uuid", "p_new_manager_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_request_nudge"("p_employee_email" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me     text := lower(require_profile_email());
  v_target text := lower(trim(p_employee_email));
begin
  if not (rev_is_admin() or v_target in (select get_report_emails())) then
    raise exception 'you can only send reminders to people on your team' using errcode = '42501';
  end if;

  if exists (
    select 1 from rev_reminder_log
    where kind = 'nudge' and recipient_email = v_target and created_at > now() - interval '3 days'
  ) then
    return false;
  end if;

  insert into rev_reminder_log (kind, recipient_email, requested_by)
  values ('nudge', v_target, v_me);
  return true;
end;
$$;


ALTER FUNCTION "public"."rev_request_nudge"("p_employee_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_review_key"("p_kind" "text", "p_quarter" integer) RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    SET "search_path" TO 'public'
    AS $$
  select case when p_kind = 'annual' then 'annual' else 'q' || p_quarter end;
$$;


ALTER FUNCTION "public"."rev_review_key"("p_kind" "text", "p_quarter" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_send_for_signoff"("p_review_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me text := lower(require_profile_email());
  r    rev_reviews%rowtype;
begin
  select * into r from rev_reviews where id = p_review_id for update;
  if not found or r.manager_email is distinct from v_me then raise exception 'review not found' using errcode = '42501'; end if;
  if r.status <> 'with_manager' then raise exception 'review is not with the manager'; end if;

  update rev_reviews
    set status = 'awaiting_employee', manager_done_at = now()
    where id = r.id;
end;
$$;


ALTER FUNCTION "public"."rev_send_for_signoff"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_sign_review"("p_review_id" "uuid", "p_agreed" boolean, "p_note" "text") RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me   text := lower(require_profile_email());
  r      rev_reviews%rowtype;
  v_hash text;
begin
  select * into r from rev_reviews where id = p_review_id for update;
  if not found or r.employee_email <> v_me then raise exception 'review not found' using errcode = '42501'; end if;
  if r.status <> 'awaiting_employee' then raise exception 'review is not waiting for your sign-off'; end if;
  if p_agreed is null then raise exception 'choose agree or disagree'; end if;
  if not p_agreed and nullif(trim(p_note), '') is null then
    raise exception 'a note is required when you disagree';
  end if;

  insert into rev_signoffs (review_id, employee_email, agreed, note)
  values (r.id, v_me, p_agreed, nullif(trim(p_note), ''));

  v_hash := rev_compute_hash(r.id);

  update rev_reviews
    set status = 'locked', locked_at = now(), content_hash = v_hash
    where id = r.id;

  return v_hash;
end;
$$;


ALTER FUNCTION "public"."rev_sign_review"("p_review_id" "uuid", "p_agreed" boolean, "p_note" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_submit_review"("p_review_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_me      text := lower(require_profile_email());
  r         rev_reviews%rowtype;
  v_missing int;
  v_invalid int;
begin
  select * into r from rev_reviews where id = p_review_id for update;
  if not found or r.employee_email <> v_me then raise exception 'review not found' using errcode = '42501'; end if;
  if r.status <> 'draft' then raise exception 'only a draft can be submitted'; end if;
  if r.manager_email is null then raise exception 'No manager on file for you - ask an administrator'; end if;

  select count(*) into v_missing
  from jsonb_array_elements(r.questions) q
  where coalesce((q->>'required')::boolean, false)
    and not exists (
      select 1 from rev_answers a
      where a.review_id = r.id and a.question_key = q->>'key' and nullif(trim(a.value), '') is not null
    );
  if v_missing > 0 then
    raise exception '% required question(s) still need an answer', v_missing;
  end if;

  select count(*) into v_invalid
  from jsonb_array_elements(r.questions) q
  join rev_answers a on a.review_id = r.id and a.question_key = q->>'key'
  where q->>'type' = 'select'
    and nullif(trim(a.value), '') is not null
    and not (q->'options') @> to_jsonb(a.value);
  if v_invalid > 0 then
    raise exception '% answer(s) are not one of the allowed choices', v_invalid;
  end if;

  update rev_reviews
    set status = 'with_manager', submitted_at = now()
    where id = r.id;
end;
$$;


ALTER FUNCTION "public"."rev_submit_review"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_team_checkin_status"("p_period_month" "date" DEFAULT ("date_trunc"('month'::"text", "now"()))::"date") RETURNS TABLE("employee_email" "text", "active_goals" integer, "checked_in" integer)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select pt.email,
         count(*) filter (where g.status = 'active')::int,
         count(*) filter (where g.status = 'active' and c.id is not null)::int
  from rev_participants pt
  left join rev_goals g on g.owner_email = pt.email and g.status = 'active'
  left join rev_checkins c on c.goal_id = g.id and c.period_month = date_trunc('month', p_period_month)::date
  where pt.active
    and (rev_is_admin() or pt.email in (select get_report_emails()))
  group by pt.email
$$;


ALTER FUNCTION "public"."rev_team_checkin_status"("p_period_month" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_team_last_nudge"() RETURNS TABLE("employee_email" "text", "last_nudged_at" timestamp with time zone)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select recipient_email, max(created_at)
  from rev_reminder_log
  where kind = 'nudge'
    and (rev_is_admin() or recipient_email in (select get_report_emails()))
  group by recipient_email
$$;


ALTER FUNCTION "public"."rev_team_last_nudge"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_team_roster"() RETURNS TABLE("employee_email" "text", "display_name" "text", "manager_email" "text", "is_direct" boolean, "is_participant" boolean, "hours" "text", "worker_type" "text", "employee_type" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select lower(pr.primary_email), pr.display_name, lower(nullif(trim(pr.manager_email), '')),
         lower(nullif(trim(pr.manager_email), '')) = rev_me(),
         coalesce(rp.active, false), rp.hours, rev_worker_type(pr.employee_type), pr.employee_type
  from profiles pr
  left join rev_participants rp on rp.email = lower(pr.primary_email)
  where current_profile_email() is not null
    and lower(pr.primary_email) in (select get_report_emails())
  order by pr.display_name
$$;


ALTER FUNCTION "public"."rev_team_roster"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_team_status"() RETURNS TABLE("employee_email" "text", "display_name" "text", "manager_email" "text", "kind" "text", "period_year" integer, "period_quarter" integer, "status" "text", "submitted_at" timestamp with time zone, "locked_at" timestamp with time zone)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select r.employee_email, pr.display_name, r.manager_email, r.kind,
         r.period_year, r.period_quarter, r.status, r.submitted_at, r.locked_at
  from rev_reviews r
  left join profiles pr on lower(pr.primary_email) = r.employee_email
  where current_profile_email() is not null
    and (rev_is_admin() or r.employee_email in (select get_report_emails()))
  order by r.period_year desc, r.period_quarter desc nulls last, r.employee_email
$$;


ALTER FUNCTION "public"."rev_team_status"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_touch_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
begin
  new.updated_at := now();
  return new;
end;
$$;


ALTER FUNCTION "public"."rev_touch_updated_at"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_validate_comment"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public'
    AS $$
declare
  q jsonb;
begin
  if new.question_key = '_overall' then return new; end if;

  select x into q
  from rev_reviews r, jsonb_array_elements(r.questions) x
  where r.id = new.review_id and x->>'key' = new.question_key;
  if q is null then raise exception 'unknown question %', new.question_key; end if;

  if q->>'type' = 'select' and not (q->'options') @> to_jsonb(new.body) then
    raise exception 'response must be one of the question''s choices';
  elsif q->>'type' = 'short_text' and (new.body ~ '[\r\n]' or length(new.body) > 255) then
    raise exception 'response must be a single line (255 characters or fewer)';
  end if;
  return new;
end;
$$;


ALTER FUNCTION "public"."rev_validate_comment"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_verify_review"("p_review_id" "uuid") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_stored text;
begin
  perform require_profile_email();
  if not rev_is_admin() then raise exception 'admin only' using errcode = '42501'; end if;
  select content_hash into v_stored from rev_reviews where id = p_review_id and status = 'locked';
  if v_stored is null then raise exception 'review is not locked'; end if;
  return v_stored = rev_compute_hash(p_review_id);
end;
$$;


ALTER FUNCTION "public"."rev_verify_review"("p_review_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rev_worker_type"("p_employee_type" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  select case p_employee_type
    when 'employee'  then 'paid'
    when 'member'    then 'seconded'
    when 'volunteer' then 'volunteer'
    else case when p_employee_type is null then 'seconded' else null end
  end
$$;


ALTER FUNCTION "public"."rev_worker_type"("p_employee_type" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := current_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status != 'active' then raise exception 'subscription is not active'; end if;
  if not (is_admin() or (v_sub.suite_key is not null and is_suite_key_owner(v_sub.suite_key))) then
    raise exception 'not authorized to revoke this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'revoked' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, ip_address)
  values ('revoked', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid", "p_reason" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_email text := require_profile_email();
  v_sub subscriptions%rowtype;
  v_license_name text;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if v_sub.status != 'active' then raise exception 'subscription is not active'; end if;
  if not coalesce((is_admin() or (v_sub.suite_key is not null and is_suite_key_owner(v_sub.suite_key))), false) then
    raise exception 'not authorized to revoke this subscription';
  end if;

  select name into v_license_name from licenses where id = v_sub.license_id;
  update subscriptions set status = 'revoked' where id = p_subscription_id;

  insert into audit_log (action, subscription_id, license_name, user_email, suite_key, performed_by, notes, ip_address)
  values ('revoked', p_subscription_id, v_license_name, v_sub.user_email, v_sub.suite_key, v_email, p_reason, current_client_ip());
end;
$$;


ALTER FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid", "p_reason" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."save_license"("p_license" "jsonb") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_id uuid;
  v_service_manager_emails text[];
begin
  if not is_admin() then raise exception 'admin only'; end if;

  select coalesce(array_agg(trim(e)), '{}'::text[]) into v_service_manager_emails
  from jsonb_array_elements_text(coalesce(p_license->'service_manager_emails', '[]'::jsonb)) e
  where trim(e) <> '';

  v_id := (p_license->>'id')::uuid;
  if v_id is null then
    insert into licenses (
      name, vendor, category, price, price_unit, notes, gtis_sponsored,
      billing_cycle, renewal_month, renewal_reminder, logo_url, activation_url,
      more_info_url, google_group_email, pro_rated, service_manager_emails,
      onboarding_message, reminder_message, provisioning_adapter, provisioning_config,
      provisioning_email_show_name, provisioning_email_show_job_title, provisioning_email_show_department,
      department_gated, requires_acknowledgement, acknowledgement_text,
      extra_field_label, extra_field_required, allow_multiple_per_person, receiving_suite_key, created_by
    ) values (
      p_license->>'name', p_license->>'vendor', p_license->>'category',
      (p_license->>'price')::numeric, p_license->>'price_unit', p_license->>'notes',
      coalesce((p_license->>'gtis_sponsored')::boolean, false),
      coalesce((p_license->>'billing_cycle')::billing_cycle, 'annual'),
      (p_license->>'renewal_month')::int,
      coalesce((p_license->>'renewal_reminder')::boolean, true),
      p_license->>'logo_url', p_license->>'activation_url', p_license->>'more_info_url',
      p_license->>'google_group_email', coalesce((p_license->>'pro_rated')::boolean, false),
      v_service_manager_emails,
      nullif(p_license->>'onboarding_message', ''), nullif(p_license->>'reminder_message', ''),
      nullif(p_license->>'provisioning_adapter', ''), nullif(p_license->>'provisioning_config', '')::jsonb,
      coalesce((p_license->>'provisioning_email_show_name')::boolean, false),
      coalesce((p_license->>'provisioning_email_show_job_title')::boolean, false),
      coalesce((p_license->>'provisioning_email_show_department')::boolean, false),
      coalesce((p_license->>'department_gated')::boolean, false),
      coalesce((p_license->>'requires_acknowledgement')::boolean, false),
      nullif(p_license->>'acknowledgement_text', ''),
      nullif(p_license->>'extra_field_label', ''),
      coalesce((p_license->>'extra_field_required')::boolean, false),
      coalesce((p_license->>'allow_multiple_per_person')::boolean, false),
      coalesce(nullif(trim(p_license->>'receiving_suite_key'), ''), 'WaxhawIT-U_SIL'),
      current_profile_id()
    ) returning id into v_id;
  else
    update licenses set
      name = p_license->>'name', vendor = p_license->>'vendor', category = p_license->>'category',
      price = (p_license->>'price')::numeric, price_unit = p_license->>'price_unit', notes = p_license->>'notes',
      gtis_sponsored = coalesce((p_license->>'gtis_sponsored')::boolean, false),
      billing_cycle = coalesce((p_license->>'billing_cycle')::billing_cycle, 'annual'),
      renewal_month = (p_license->>'renewal_month')::int,
      renewal_reminder = coalesce((p_license->>'renewal_reminder')::boolean, true),
      logo_url = p_license->>'logo_url', activation_url = p_license->>'activation_url',
      more_info_url = p_license->>'more_info_url', google_group_email = p_license->>'google_group_email',
      pro_rated = coalesce((p_license->>'pro_rated')::boolean, false),
      service_manager_emails = v_service_manager_emails,
      onboarding_message = nullif(p_license->>'onboarding_message', ''),
      reminder_message = nullif(p_license->>'reminder_message', ''),
      provisioning_adapter = nullif(p_license->>'provisioning_adapter', ''),
      provisioning_config = nullif(p_license->>'provisioning_config', '')::jsonb,
      provisioning_email_show_name = coalesce((p_license->>'provisioning_email_show_name')::boolean, false),
      provisioning_email_show_job_title = coalesce((p_license->>'provisioning_email_show_job_title')::boolean, false),
      provisioning_email_show_department = coalesce((p_license->>'provisioning_email_show_department')::boolean, false),
      department_gated = coalesce((p_license->>'department_gated')::boolean, false),
      requires_acknowledgement = coalesce((p_license->>'requires_acknowledgement')::boolean, false),
      acknowledgement_text = nullif(p_license->>'acknowledgement_text', ''),
      extra_field_label = nullif(p_license->>'extra_field_label', ''),
      extra_field_required = coalesce((p_license->>'extra_field_required')::boolean, false),
      allow_multiple_per_person = coalesce((p_license->>'allow_multiple_per_person')::boolean, false),
      receiving_suite_key = coalesce(nullif(trim(p_license->>'receiving_suite_key'), ''), 'WaxhawIT-U_SIL')
    where id = v_id;
  end if;

  return v_id;
end;
$$;


ALTER FUNCTION "public"."save_license"("p_license" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."search_suite_keys"("p_query" "text") RETURNS TABLE("suite_key" "text", "description" "text", "has_owner" boolean)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    AS $$
  select suite_key, description, (owner_email is not null or owner_group_email is not null) as has_owner
  from suite_keys
  where suite_key ilike '%' || trim(p_query) || '%'
  order by suite_key
  limit 10
$$;


ALTER FUNCTION "public"."search_suite_keys"("p_query" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."start_renewal_period"("p_license_id" "uuid", "p_fiscal_year" integer) RETURNS TABLE("subscription_id" "uuid", "user_email" "text", "license_name" "text", "billing_label" "text", "renewal_price" numeric, "renewal_month" integer, "reminder_message" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
begin
  if not is_admin() then raise exception 'admin only'; end if;

  return query
  with opened as (
    update subscriptions s set open_renewal_fy = p_fiscal_year
    where s.license_id = p_license_id
      and s.status = 'active'
      and s.billing_cycle = 'annual'
      and s.renewal_reminder = true
      and s.billing_type != 'gtis'
      and s.open_renewal_fy is null
      and s.fy < p_fiscal_year
      and not exists (
        select 1 from renewals r where r.subscription_id = s.id and r.fiscal_year = p_fiscal_year
      )
    returning s.id, s.user_email, s.suite_key, s.ministry_id, s.billing_type,
      s.renewal_month, s.license_id
  ), logged as (
    insert into renewals (subscription_id, fiscal_year, reminder_sent_at, decision)
    select o.id, p_fiscal_year, now(), 'none' from opened o
    returning renewals.subscription_id
  )
  select
    o.id, o.user_email, l.name,
    case
      when o.billing_type = 'gtis' then 'GTIS'
      when o.billing_type = 'ministry' then 'Ministry ID ' || o.ministry_id
      when o.billing_type = 'free' then 'Free'
      else o.suite_key
    end,
    get_area_discounted_price(l.id, o.suite_key), o.renewal_month, l.reminder_message
  from opened o
  join licenses l on l.id = o.license_id;
end;
$$;


ALTER FUNCTION "public"."start_renewal_period"("p_license_id" "uuid", "p_fiscal_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."subscription_actual_fy_amount"("p_subscription_id" "uuid", "p_fiscal_year" integer) RETURNS numeric
    LANGUAGE "plpgsql" STABLE
    AS $$
declare
  s subscriptions%rowtype;
  l licenses%rowtype;
  v_cutoff date;
  v_renewal_month int;
  v_signup_months int;
  v_signup_fy int;
  v_head_months int;
  v_effective_months numeric;
  v_amount numeric := 0;
  r record;
  v_term_start date;
  v_term_head_months int;
  v_term_effective_months numeric;
  v_fy_start date;
  v_fy_end date;
  v_overlap_start date;
  v_overlap_end date;
  v_monthly_price numeric;
  v_signup_price numeric;
begin
  select * into s from subscriptions where id = p_subscription_id;
  if s.id is null or s.status = 'declined'
     or s.billing_cycle is null
     or s.billing_cycle not in ('annual', 'monthly') then
    return 0;
  end if;

  if s.status in ('cancelled', 'revoked') then
    select max(a.created_at)::date into v_cutoff
    from audit_log a
    where a.subscription_id = s.id and a.action::text = s.status::text;
  end if;

  if s.billing_cycle = 'monthly' then
    select * into l from licenses where id = s.license_id;
    v_monthly_price := case when s.billing_type = 'gtis' then l.price
      else coalesce(s.price_at_signup, l.price) end;
    v_fy_start := make_date(p_fiscal_year - 1, 10, 1);
    v_fy_end := make_date(p_fiscal_year, 10, 1); -- exclusive
    v_overlap_start := greatest(date_trunc('month', s.start_date)::date, v_fy_start);
    v_overlap_end := least(
      coalesce((date_trunc('month', v_cutoff) + interval '1 month')::date, v_fy_end),
      v_fy_end);
    if v_overlap_end > v_overlap_start and v_monthly_price is not null then
      return v_monthly_price * calendar_month_span_exact(v_overlap_start, v_overlap_end);
    end if;
    return 0;
  end if;

  if s.billing_type = 'gtis' then
    select * into l from licenses where id = s.license_id;
    v_fy_start := make_date(p_fiscal_year - 1, 10, 1);
    v_fy_end := make_date(p_fiscal_year, 10, 1); -- exclusive
    v_overlap_start := greatest(s.start_date, v_fy_start);
    v_overlap_end := least(coalesce(v_cutoff, v_fy_end), v_fy_end);
    if v_overlap_end > v_overlap_start then
      return (l.price / 12.0) * calendar_month_span_exact(v_overlap_start, v_overlap_end);
    end if;
    return 0;
  end if;

  v_renewal_month := coalesce(nullif(s.renewal_month, 0), 10);

  -- Unknown (null) signup price: estimate from the license's current price;
  -- if that is unknown too, contribute 0 rather than NULLing the whole total.
  select * into l from licenses where id = s.license_id;
  v_signup_price := coalesce(s.price_at_signup, l.price, 0);

  v_signup_months := calendar_month_span(extract(month from s.start_date)::int, v_renewal_month);
  v_signup_fy := case when extract(month from s.start_date) >= 10
    then extract(year from s.start_date)::int + 1
    else extract(year from s.start_date)::int end;

  if v_signup_fy = p_fiscal_year or v_signup_fy + 1 = p_fiscal_year then
    v_head_months := fy_boundary_months(extract(month from s.start_date)::int);
    v_effective_months := case when v_cutoff is null then v_signup_months::numeric
      else least(v_signup_months::numeric, greatest(0, calendar_month_span_exact(s.start_date, v_cutoff))) end;

    if v_signup_fy = p_fiscal_year then
      v_amount := v_amount + (v_signup_price / v_signup_months) * least(v_effective_months, v_head_months);
    else
      v_amount := v_amount + (v_signup_price / v_signup_months) * greatest(0, v_effective_months - v_head_months);
    end if;
  end if;

  for r in
    select ren.fiscal_year, ren.renewal_price
    from renewals ren
    where ren.subscription_id = s.id and ren.decision = 'opted_in' and ren.renewal_price is not null
      and ren.fiscal_year in (p_fiscal_year, p_fiscal_year - 1)
  loop
    v_term_start := make_date(
      case when v_renewal_month >= 10 then r.fiscal_year - 1 else r.fiscal_year end,
      v_renewal_month, 1);
    v_term_head_months := fy_boundary_months(v_renewal_month);
    v_term_effective_months := case when v_cutoff is null then 12
      else least(12, greatest(0, calendar_month_span_exact(v_term_start, v_cutoff))) end;

    if r.fiscal_year = p_fiscal_year then
      v_amount := v_amount + (r.renewal_price / 12.0) * least(v_term_effective_months, v_term_head_months);
    else
      v_amount := v_amount + (r.renewal_price / 12.0) * greatest(0, v_term_effective_months - v_term_head_months);
    end if;
  end loop;

  return v_amount;
end;
$$;


ALTER FUNCTION "public"."subscription_actual_fy_amount"("p_subscription_id" "uuid", "p_fiscal_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_sub subscriptions%rowtype;
begin
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if not (is_admin() or is_service_manager_for(v_sub.license_id)) then
    raise exception 'not authorized to edit this subscription';
  end if;

  update subscriptions set
    notes = nullif(trim(p_notes), ''),
    product_key = nullif(trim(p_product_key), ''),
    invoice_number = nullif(trim(p_invoice_number), ''),
    price_at_signup = p_price_paid
  where id = p_subscription_id;
end;
$$;


ALTER FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric, "p_extra_field_value" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_sub subscriptions%rowtype;
begin
  perform require_profile_email();
  select * into v_sub from subscriptions where id = p_subscription_id;
  if v_sub.id is null then raise exception 'subscription not found'; end if;
  if not coalesce((is_admin() or is_service_manager_for(v_sub.license_id)), false) then
    raise exception 'not authorized to edit this subscription';
  end if;

  update subscriptions set
    notes = nullif(trim(p_notes), ''),
    product_key = nullif(trim(p_product_key), ''),
    invoice_number = nullif(trim(p_invoice_number), ''),
    price_at_signup = p_price_paid,
    extra_field_value = nullif(trim(p_extra_field_value), '')
  where id = p_subscription_id;
end;
$$;


ALTER FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric, "p_extra_field_value" "text") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "dashboard"."helpdesk_daily" (
    "as_of" "date" NOT NULL,
    "desk_slug" "text" DEFAULT ''::"text" NOT NULL,
    "requester_sco" "text" DEFAULT ''::"text" NOT NULL,
    "status" "text" NOT NULL,
    "ticket_count" integer NOT NULL
);


ALTER TABLE "dashboard"."helpdesk_daily" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "dashboard"."license_daily" (
    "as_of" "date" NOT NULL,
    "license_id" "uuid" NOT NULL,
    "license_name" "text" NOT NULL,
    "ou_code" "text" DEFAULT ''::"text" NOT NULL,
    "active_count" integer NOT NULL
);


ALTER TABLE "dashboard"."license_daily" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "dashboard"."sco_ou" (
    "ou_code" "text" NOT NULL,
    "sco_type" "text",
    "organization" "text",
    "area" "text"
);


ALTER TABLE "dashboard"."sco_ou" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "dashboard"."viewers" (
    "email" "text" NOT NULL,
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "dashboard"."viewers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "dashboard"."workspace_metric_daily" (
    "as_of" "date" NOT NULL,
    "metric" "text" NOT NULL,
    "dim" "text" DEFAULT ''::"text" NOT NULL,
    "value" numeric NOT NULL,
    "loaded_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "dashboard"."workspace_metric_daily" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."app_config" (
    "key" "text" NOT NULL,
    "value" "text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."app_config" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."attachments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "request_id" "text" NOT NULL,
    "storage_path" "text" NOT NULL,
    "original_filename" "text" NOT NULL,
    "content_type" "text",
    "size_bytes" bigint,
    "uploaded_by" "public"."citext" NOT NULL,
    "uploaded_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "is_proof_of_payment" boolean DEFAULT false NOT NULL
);


ALTER TABLE "finance"."attachments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."email_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "to_email" "public"."citext" NOT NULL,
    "subject" "text" NOT NULL,
    "resend_id" "text",
    "status" "text" NOT NULL,
    "error" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "email_log_status_check" CHECK (("status" = ANY (ARRAY['sent'::"text", 'failed'::"text"])))
);


ALTER TABLE "finance"."email_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."finance_pending_permissions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "email" "public"."citext" NOT NULL,
    "is_admin" boolean DEFAULT false NOT NULL,
    "is_requestor" boolean DEFAULT false NOT NULL,
    "invited_by" "public"."citext",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."finance_pending_permissions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."finance_permissions" (
    "profile_id" "uuid" NOT NULL,
    "is_admin" boolean DEFAULT false NOT NULL,
    "is_requestor" boolean DEFAULT false NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_by" "uuid"
);


ALTER TABLE "finance"."finance_permissions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."gl_codes" (
    "gl_code" "text" NOT NULL,
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."gl_codes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."notification_outbox" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "request_id" "text",
    "action" "finance"."event_action" NOT NULL,
    "actor_email" "public"."citext",
    "actor_name" "text",
    "comments" "text",
    "previous_status" "finance"."request_status",
    "recipient_email" "public"."citext" NOT NULL,
    "subject" "text" NOT NULL,
    "html_body" "text" NOT NULL,
    "urgent" boolean DEFAULT false NOT NULL,
    "status" "finance"."notification_status" DEFAULT 'pending'::"finance"."notification_status" NOT NULL,
    "attempt_count" integer DEFAULT 0 NOT NULL,
    "max_attempts" integer DEFAULT 3 NOT NULL,
    "next_attempt_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_error" "text",
    "resend_id" "text",
    "queued_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sent_at" timestamp with time zone
);


ALTER TABLE "finance"."notification_outbox" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."org_watchers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sco_code" "text" NOT NULL,
    "email" "public"."citext" NOT NULL,
    "name" "text",
    "added_by" "public"."citext" NOT NULL,
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."org_watchers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."purge_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "purged_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "request_id" "text" NOT NULL,
    "request_type" "finance"."request_type",
    "requestor_email" "public"."citext",
    "submitted_at" timestamp with time zone,
    "final_status" "finance"."request_status",
    "final_date" timestamp with time zone,
    "attachments_deleted" integer DEFAULT 0 NOT NULL,
    "reason" "text" NOT NULL,
    "initiated_by" "public"."citext" NOT NULL,
    "events_retained" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "purge_log_reason_check" CHECK (("reason" = ANY (ARRAY['cancelled'::"text", 'rejected'::"text", 'executed_7yr'::"text", 'manual'::"text"])))
);


ALTER TABLE "finance"."purge_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."request_events" (
    "id" bigint NOT NULL,
    "event_uuid" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "request_id" "text" NOT NULL,
    "actor_email" "public"."citext" NOT NULL,
    "actor_name" "text",
    "action" "finance"."event_action" NOT NULL,
    "from_status" "finance"."request_status",
    "to_status" "finance"."request_status",
    "step_number" smallint,
    "comments" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "prev_hash" "bytea",
    "row_hash" "bytea" NOT NULL
);


ALTER TABLE "finance"."request_events" OWNER TO "postgres";


ALTER TABLE "finance"."request_events" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "finance"."request_events_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "finance"."request_gl_lines" (
    "request_id" "text" NOT NULL,
    "line_no" integer NOT NULL,
    "gl_code" "text" NOT NULL,
    "suite_key" "text",
    "amount" numeric(14,2) NOT NULL,
    "description" "text",
    CONSTRAINT "request_gl_lines_amount_check" CHECK (("amount" > (0)::numeric))
);


ALTER TABLE "finance"."request_gl_lines" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."sco_approvers" (
    "sco_code" "text" NOT NULL,
    "email" "public"."citext" NOT NULL,
    "name" "text" NOT NULL,
    "sort_order" smallint DEFAULT 0 NOT NULL
);


ALTER TABLE "finance"."sco_approvers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."sco_config" (
    "sco_code" "text" NOT NULL,
    "sco_name" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."sco_config" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."settings" (
    "key" "text" NOT NULL,
    "value" "text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_by" "public"."citext"
);


ALTER TABLE "finance"."settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."storage_purge_queue" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "bucket" "text" NOT NULL,
    "object_path" "text" NOT NULL,
    "request_id" "text",
    "reason" "text" DEFAULT 'delete_attachment'::"text" NOT NULL,
    "queued_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "attempt_count" integer DEFAULT 0 NOT NULL,
    "last_error" "text",
    CONSTRAINT "storage_purge_queue_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'sending'::"text", 'done'::"text", 'failed'::"text"])))
);


ALTER TABLE "finance"."storage_purge_queue" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."user_sco_assignments" (
    "email" "public"."citext" NOT NULL,
    "sco_code" "text" NOT NULL,
    "display_name" "text",
    "added_by" "public"."citext",
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."user_sco_assignments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "finance"."watchers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "request_id" "text" NOT NULL,
    "email" "public"."citext" NOT NULL,
    "added_by" "public"."citext" NOT NULL,
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "finance"."watchers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."agent_desks" (
    "profile_id" "uuid" NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "role" "text" DEFAULT 'agent'::"text" NOT NULL,
    CONSTRAINT "agent_desks_role_check" CHECK (("role" = ANY (ARRAY['agent'::"text", 'admin'::"text"])))
);


ALTER TABLE "helpdesk"."agent_desks" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_addresses" (
    "address" "text" NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "can_send_from" boolean DEFAULT false NOT NULL,
    "is_default_reply" boolean DEFAULT false NOT NULL,
    "live_replies" boolean DEFAULT false NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "first_received_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "desk_addresses_address_check" CHECK (("address" = "lower"("address"))),
    CONSTRAINT "desk_addresses_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'receiving'::"text"])))
);


ALTER TABLE "helpdesk"."desk_addresses" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_kb_cache" (
    "desk_id" "uuid" NOT NULL,
    "content" "text",
    "shareable_content" "text",
    "source_doc_id" "text",
    "refreshed_at" timestamp with time zone
);


ALTER TABLE "helpdesk"."desk_kb_cache" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_kb_sources" (
    "desk_id" "uuid" NOT NULL,
    "source_desk_id" "uuid" NOT NULL,
    "precedence" integer DEFAULT 100 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "desk_kb_sources_check" CHECK (("desk_id" <> "source_desk_id"))
);


ALTER TABLE "helpdesk"."desk_kb_sources" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_mailboxes" (
    "mailbox" "text" NOT NULL,
    "desk_id" "uuid",
    "auth_type" "text" NOT NULL,
    "secret_prefix" "text",
    "isolation_label" "text",
    "enabled" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "desk_mailboxes_auth_type_check" CHECK (("auth_type" = ANY (ARRAY['service_account'::"text", 'oauth'::"text"]))),
    CONSTRAINT "desk_mailboxes_check" CHECK ((("auth_type" <> 'oauth'::"text") OR ("secret_prefix" IS NOT NULL))),
    CONSTRAINT "desk_mailboxes_mailbox_check" CHECK (("mailbox" = "lower"("mailbox")))
);


ALTER TABLE "helpdesk"."desk_mailboxes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_role_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "from_role" "text",
    "to_role" "text",
    "actor_profile_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."desk_role_events" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."desk_settings" (
    "desk_id" "uuid" NOT NULL,
    "business_hours_start" time without time zone DEFAULT '09:00:00'::time without time zone NOT NULL,
    "business_hours_end" time without time zone DEFAULT '17:00:00'::time without time zone NOT NULL,
    "business_hours_timezone" "text" DEFAULT 'UTC'::"text" NOT NULL,
    "follow_up_nudge_days" integer DEFAULT 3 NOT NULL,
    "auto_close_days" integer DEFAULT 7 NOT NULL,
    "signature" "text",
    "tone_notes" "text",
    "contribute_to_corpus" boolean DEFAULT true NOT NULL,
    "deleted_retention_days" integer,
    "attachment_retention_days" integer,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "kb_doc_id" "text",
    "kb_shared" boolean DEFAULT false NOT NULL,
    "kb_folder_id" "text",
    "kb_internal_audience" "text" DEFAULT 'signed_in'::"text" NOT NULL,
    "auto_response_html" "text",
    CONSTRAINT "desk_settings_attachment_retention_days_check" CHECK (("attachment_retention_days" > 0)),
    CONSTRAINT "desk_settings_deleted_retention_days_check" CHECK (("deleted_retention_days" > 0)),
    CONSTRAINT "desk_settings_kb_internal_audience_check" CHECK (("kb_internal_audience" = ANY (ARRAY['signed_in'::"text", 'ticket_requesters'::"text"])))
);


ALTER TABLE "helpdesk"."desk_settings" OWNER TO "postgres";


COMMENT ON COLUMN "helpdesk"."desk_settings"."contribute_to_corpus" IS 'Unused since the per-desk KB redesign (spec decision 14); kept so old data is not dropped.';



COMMENT ON COLUMN "helpdesk"."desk_settings"."kb_folder_id" IS 'Drive folder holding this desk''s KB (public/, internal/, agents/ subfolders). Super admin only: the service account can read any folder it is shared on.';



COMMENT ON COLUMN "helpdesk"."desk_settings"."kb_internal_audience" IS 'signed_in: any signed-in person may read internal articles. ticket_requesters: only people who have a ticket on this desk (agents always can).';



COMMENT ON COLUMN "helpdesk"."desk_settings"."auto_response_html" IS 'HTML emailed to the reporter when their ticket is first created. [Name] and [#TICKET-ID] are replaced before sending. Null = no auto-response for this desk.';



CREATE TABLE IF NOT EXISTS "helpdesk"."desks" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "slug" "text" NOT NULL,
    "name" "text" NOT NULL,
    "logo_url" "text",
    "theme_primary" "text",
    "theme_accent" "text",
    "accepts_transfers" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "desks_theme_accent_check" CHECK (("theme_accent" ~ '^#[0-9A-Fa-f]{6}$'::"text")),
    CONSTRAINT "desks_theme_primary_check" CHECK (("theme_primary" ~ '^#[0-9A-Fa-f]{6}$'::"text"))
);


ALTER TABLE "helpdesk"."desks" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."global_settings" (
    "id" boolean DEFAULT true NOT NULL,
    "deleted_retention_days" integer DEFAULT 60 NOT NULL,
    "attachment_retention_days" integer DEFAULT 60 NOT NULL,
    CONSTRAINT "global_settings_attachment_retention_days_check" CHECK (("attachment_retention_days" > 0)),
    CONSTRAINT "global_settings_deleted_retention_days_check" CHECK (("deleted_retention_days" > 0)),
    CONSTRAINT "global_settings_id_check" CHECK ("id")
);


ALTER TABLE "helpdesk"."global_settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ingest_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "mailbox" "text" NOT NULL,
    "gmail_message_id" "text" NOT NULL,
    "outcome" "text" NOT NULL,
    "reason" "text",
    "ticket_id" "uuid",
    "from_email" "text",
    "subject" "text",
    "snippet" "text",
    "headers" "jsonb",
    "attempts" integer DEFAULT 1 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "ingest_log_outcome_check" CHECK (("outcome" = ANY (ARRAY['ingested'::"text", 'skipped'::"text", 'unrouted'::"text", 'error'::"text"])))
);


ALTER TABLE "helpdesk"."ingest_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ingest_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "mailbox" "text" NOT NULL,
    "started_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "finished_at" timestamp with time zone,
    "processed" integer DEFAULT 0 NOT NULL,
    "ingested" integer DEFAULT 0 NOT NULL,
    "skipped" integer DEFAULT 0 NOT NULL,
    "unrouted" integer DEFAULT 0 NOT NULL,
    "errors" integer DEFAULT 0 NOT NULL,
    "error" "text"
);


ALTER TABLE "helpdesk"."ingest_runs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."kb_article_images" (
    "storage_path" "text" NOT NULL,
    "article_id" "uuid" NOT NULL,
    "ref" "text" NOT NULL,
    "mime" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."kb_article_images" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."kb_articles" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "drive_id" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "title" "text" NOT NULL,
    "tier" "text" NOT NULL,
    "topic" "text",
    "body" "text" NOT NULL,
    "body_shareable" "text" NOT NULL,
    "is_draft" boolean DEFAULT false NOT NULL,
    "archived" boolean DEFAULT false NOT NULL,
    "content_hash" "text",
    "drive_modified_at" timestamp with time zone,
    "synced_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "search_tsv" "tsvector" GENERATED ALWAYS AS ((("setweight"("to_tsvector"('"english"'::"regconfig", COALESCE("title", ''::"text")), 'A'::"char") || "setweight"("to_tsvector"('"english"'::"regconfig", COALESCE("topic", ''::"text")), 'B'::"char")) || "setweight"("to_tsvector"('"english"'::"regconfig", COALESCE("body", ''::"text")), 'C'::"char"))) STORED,
    CONSTRAINT "kb_articles_tier_check" CHECK (("tier" = ANY (ARRAY['public'::"text", 'internal'::"text", 'agents'::"text"])))
);


ALTER TABLE "helpdesk"."kb_articles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."kb_cache" (
    "id" boolean DEFAULT true NOT NULL,
    "content" "text",
    "source_doc_id" "text",
    "refreshed_at" timestamp with time zone,
    CONSTRAINT "kb_cache_id_check" CHECK ("id")
);


ALTER TABLE "helpdesk"."kb_cache" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."requesters" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "email" "text" NOT NULL,
    "display_name" "text",
    "profile_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "requesters_email_check" CHECK (("email" = "lower"("email")))
);


ALTER TABLE "helpdesk"."requesters" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."saved_searches" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "query" "jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."saved_searches" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."super_admins" (
    "profile_id" "uuid" NOT NULL,
    "granted_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."super_admins" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_attachments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ticket_id" "uuid" NOT NULL,
    "message_id" "uuid" NOT NULL,
    "filename" "text" NOT NULL,
    "content_type" "text",
    "size_bytes" bigint,
    "storage_path" "text",
    "skipped_reason" "text",
    "scan_status" "text" DEFAULT 'unscanned'::"text" NOT NULL,
    "removed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."ticket_attachments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_desk_access" (
    "ticket_id" "uuid" NOT NULL,
    "desk_id" "uuid" NOT NULL,
    "granted_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."ticket_desk_access" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_drafts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ticket_id" "uuid" NOT NULL,
    "body" "text" NOT NULL,
    "cited_sources" "jsonb",
    "model" "text",
    "superseded_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sender_trust" "text",
    "sent_message_id" "uuid",
    "used_draft" boolean,
    "outcome" "text",
    "outcome_by" "uuid",
    "outcome_at" timestamp with time zone,
    "reviewed_for_learning_at" timestamp with time zone,
    CONSTRAINT "ticket_drafts_outcome_check" CHECK (("outcome" = ANY (ARRAY['as_written'::"text", 'edited'::"text", 'rewritten'::"text"]))),
    CONSTRAINT "ticket_drafts_sender_trust_check" CHECK (("sender_trust" = ANY (ARRAY['sil_verified'::"text", 'sil_unverified'::"text", 'external'::"text"])))
);


ALTER TABLE "helpdesk"."ticket_drafts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ticket_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "actor_profile_id" "uuid",
    "from_value" "text",
    "to_value" "text",
    "note" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."ticket_events" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_links" (
    "ticket_id" "uuid" NOT NULL,
    "linked_ticket_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "helpdesk"."ticket_links" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_messages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ticket_id" "uuid" NOT NULL,
    "direction" "text" NOT NULL,
    "internal" boolean DEFAULT false NOT NULL,
    "author_email" "text",
    "profile_id" "uuid",
    "body" "text" NOT NULL,
    "raw_headers" "jsonb",
    "mailbox" "text",
    "external_message_id" "text",
    "rfc_message_id" "text",
    "in_reply_to" "text",
    "gmail_thread_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "assignee_notified_at" timestamp with time zone,
    CONSTRAINT "ticket_messages_check" CHECK ((NOT ("internal" AND ("direction" = 'inbound'::"text")))),
    CONSTRAINT "ticket_messages_direction_check" CHECK (("direction" = ANY (ARRAY['inbound'::"text", 'outbound'::"text"])))
);


ALTER TABLE "helpdesk"."ticket_messages" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."ticket_participants" (
    "ticket_id" "uuid" NOT NULL,
    "email" "text" NOT NULL,
    "type" "text" NOT NULL,
    "profile_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "ticket_participants_email_check" CHECK (("email" = "lower"("email"))),
    CONSTRAINT "ticket_participants_type_check" CHECK (("type" = ANY (ARRAY['cc'::"text", 'follower'::"text"])))
);


ALTER TABLE "helpdesk"."ticket_participants" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "helpdesk"."tickets" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ticket_number" bigint NOT NULL,
    "current_desk_id" "uuid" NOT NULL,
    "status" "helpdesk"."ticket_status" DEFAULT 'new'::"helpdesk"."ticket_status" NOT NULL,
    "subject" "text",
    "requester_id" "uuid",
    "sender_email" "text" NOT NULL,
    "assignee_profile_id" "uuid",
    "detected_language" "text",
    "paused_until" timestamp with time zone,
    "last_agent_reply_at" timestamp with time zone,
    "last_requester_reply_at" timestamp with time zone,
    "nudged_at" timestamp with time zone,
    "deleted_at" timestamp with time zone,
    "sensitive" boolean DEFAULT false NOT NULL,
    "reporter_confidence" numeric(3,2),
    "reporter_verified" boolean DEFAULT true NOT NULL,
    "forwarded_to" "text",
    "source_address" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "detected_sender_name" "text",
    "detected_sender_email" "text",
    "merged_into_ticket_id" "uuid",
    CONSTRAINT "tickets_detected_sender_email_check" CHECK (("detected_sender_email" = "lower"("detected_sender_email"))),
    CONSTRAINT "tickets_reporter_confidence_check" CHECK ((("reporter_confidence" >= (0)::numeric) AND ("reporter_confidence" <= (1)::numeric)))
);


ALTER TABLE "helpdesk"."tickets" OWNER TO "postgres";


ALTER TABLE "helpdesk"."tickets" ALTER COLUMN "ticket_number" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "helpdesk"."tickets_ticket_number_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."announcements" (
    "id" "uuid" NOT NULL,
    "message" "text" DEFAULT ''::"text" NOT NULL,
    "cta_label" "text",
    "cta_url" "text",
    "enabled" boolean DEFAULT false NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_by" "text"
);


ALTER TABLE "public"."announcements" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."area_discounts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "license_id" "uuid" NOT NULL,
    "area" "text" NOT NULL,
    "discount_percent" numeric NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "area_discounts_discount_percent_check" CHECK ((("discount_percent" > (0)::numeric) AND ("discount_percent" <= (100)::numeric)))
);


ALTER TABLE "public"."area_discounts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."audit_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "action" "public"."audit_action" NOT NULL,
    "subscription_id" "uuid",
    "license_name" "text",
    "user_email" "text",
    "suite_key" "text",
    "performed_by" "text",
    "notes" "text",
    "legacy_id" "text",
    "ip_address" "text"
);


ALTER TABLE "public"."audit_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_access" (
    "contract_id" "uuid" NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "granted_by" "uuid",
    "granted_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."contract_access" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_administrators" (
    "contract_id" "uuid" NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "added_by" "uuid",
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."contract_administrators" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_audit_log" (
    "id" bigint NOT NULL,
    "at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "profile_id" "uuid",
    "action" "text" NOT NULL,
    "entity" "text" NOT NULL,
    "entity_id" "text",
    "contract_id" "uuid",
    "old_values" "jsonb",
    "new_values" "jsonb",
    "ip_address" "text"
);


ALTER TABLE "public"."contract_audit_log" OWNER TO "postgres";


ALTER TABLE "public"."contract_audit_log" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."contract_audit_log_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."contract_counterparties" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."contract_counterparties" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_decisions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "notice_deadline" "date" NOT NULL,
    "decision" "text" NOT NULL,
    "rationale" "text",
    "decided_by" "uuid",
    "decided_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "contract_decisions_decision_check" CHECK (("decision" = ANY (ARRAY['renew'::"text", 'renegotiate'::"text", 'terminate'::"text", 'no_action'::"text"])))
);


ALTER TABLE "public"."contract_decisions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_departments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "sort_order" integer DEFAULT 100 NOT NULL,
    "active" boolean DEFAULT true NOT NULL
);


ALTER TABLE "public"."contract_departments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_documents" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "doc_key" "uuid" NOT NULL,
    "version" integer NOT NULL,
    "role" "public"."contract_doc_role" NOT NULL,
    "filename" "text" NOT NULL,
    "content_type" "text" NOT NULL,
    "size_bytes" bigint NOT NULL,
    "sha256" "text" NOT NULL,
    "s3_key" "text" NOT NULL,
    "s3_version_id" "text" NOT NULL,
    "change_note" "text" NOT NULL,
    "uploaded_by" "uuid",
    "uploaded_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "contract_documents_change_note_check" CHECK (("btrim"("change_note") <> ''::"text")),
    CONSTRAINT "contract_documents_sha256_check" CHECK (("sha256" ~ '^[0-9a-f]{64}$'::"text")),
    CONSTRAINT "contract_documents_size_bytes_check" CHECK (("size_bytes" > 0)),
    CONSTRAINT "contract_documents_version_check" CHECK (("version" >= 1))
);


ALTER TABLE "public"."contract_documents" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "url" "text" NOT NULL,
    "label" "text" DEFAULT 'Working copy'::"text" NOT NULL,
    "added_by" "uuid",
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_checked_at" timestamp with time zone,
    "last_status" "text",
    CONSTRAINT "contract_links_url_check" CHECK (("url" ~* '^https?://'::"text"))
);


ALTER TABLE "public"."contract_links" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_milestones" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "due_on" "date" NOT NULL,
    "description" "text" NOT NULL,
    "completed_at" timestamp with time zone
);


ALTER TABLE "public"."contract_milestones" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_reminder_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "milestone_id" "uuid",
    "kind" "text" NOT NULL,
    "notice_deadline" "date",
    "recipients" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "status" "text" NOT NULL,
    "error" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "contract_reminder_log_status_check" CHECK (("status" = ANY (ARRAY['sent'::"text", 'failed'::"text"])))
);


ALTER TABLE "public"."contract_reminder_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_roles" (
    "profile_id" "uuid" NOT NULL,
    "role" "public"."contract_role" NOT NULL,
    "granted_by" "uuid",
    "granted_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."contract_roles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_settings" (
    "key" "text" NOT NULL,
    "value" "jsonb" NOT NULL
);


ALTER TABLE "public"."contract_settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_signatories" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "email" "text",
    "start_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "note" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "contract_signatories_name_check" CHECK (("btrim"("name") <> ''::"text"))
);


ALTER TABLE "public"."contract_signatories" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."contract_types" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "form_kind" "text" DEFAULT 'other'::"text" NOT NULL,
    "sort_order" integer DEFAULT 100 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    CONSTRAINT "contract_types_form_kind_check" CHECK (("form_kind" = ANY (ARRAY['mou'::"text", 'sow'::"text", 'vendor'::"text", 'other'::"text"])))
);


ALTER TABLE "public"."contract_types" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."corpus_documents" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "source_type" "text" NOT NULL,
    "source_desk_id" "uuid",
    "source_system" "text",
    "source_ticket_id" "uuid",
    "title" "text",
    "content" "text" NOT NULL,
    "embedding" "public"."vector"(1024),
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "corpus_documents_source_type_check" CHECK (("source_type" = ANY (ARRAY['resolved_ticket'::"text", 'documentation'::"text"])))
);


ALTER TABLE "public"."corpus_documents" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."department_approvals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "license_id" "uuid" NOT NULL,
    "sco" "text" NOT NULL,
    "approver_email" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "department_approvals_sco_check" CHECK (("sco" ~ '^[A-Z]{3}$'::"text"))
);


ALTER TABLE "public"."department_approvals" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."email_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "to_email" "text" NOT NULL,
    "subject" "text" NOT NULL,
    "template" "text" NOT NULL,
    "subscription_id" "uuid",
    "resend_id" "text",
    "status" "text" NOT NULL,
    "error" "text",
    "sent_by" "text"
);


ALTER TABLE "public"."email_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."group_memberships" (
    "group_email" "text" NOT NULL,
    "member_email" "text" NOT NULL,
    "synced_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."group_memberships" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."licenses" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "vendor" "text",
    "category" "text",
    "price" numeric,
    "price_unit" "text",
    "notes" "text",
    "active" boolean DEFAULT true NOT NULL,
    "gtis_sponsored" boolean DEFAULT false NOT NULL,
    "billing_cycle" "public"."billing_cycle" DEFAULT 'annual'::"public"."billing_cycle" NOT NULL,
    "renewal_month" integer,
    "renewal_reminder" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "logo_url" "text",
    "activation_url" "text",
    "more_info_url" "text",
    "google_group_email" "text",
    "pro_rated" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "onboarding_message" "text",
    "provisioning_adapter" "text",
    "provisioning_config" "jsonb",
    "provisioning_lock_until" timestamp with time zone,
    "legacy_id" "text",
    "reminder_message" "text",
    "service_manager_emails" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "provisioning_email_show_name" boolean DEFAULT false NOT NULL,
    "provisioning_email_show_job_title" boolean DEFAULT false NOT NULL,
    "provisioning_email_show_department" boolean DEFAULT false NOT NULL,
    "department_gated" boolean DEFAULT false NOT NULL,
    "requires_acknowledgement" boolean DEFAULT false NOT NULL,
    "acknowledgement_text" "text",
    "extra_field_label" "text",
    "extra_field_required" boolean DEFAULT false NOT NULL,
    "allow_multiple_per_person" boolean DEFAULT false NOT NULL,
    "receiving_suite_key" "text" DEFAULT 'WaxhawIT-U_SIL'::"text" NOT NULL,
    CONSTRAINT "licenses_renewal_month_check" CHECK ((("renewal_month" >= 1) AND ("renewal_month" <= 12)))
);


ALTER TABLE "public"."licenses" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."linked_accounts" (
    "supabase_user_id" "uuid" NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "email" "text" NOT NULL,
    "linked_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "provider" "public"."identity_provider" DEFAULT 'google_oauth'::"public"."identity_provider" NOT NULL
);


ALTER TABLE "public"."linked_accounts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ministry_ids" (
    "email" "text" NOT NULL,
    "ministry_id" "text" NOT NULL
);


ALTER TABLE "public"."ministry_ids" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profile_link_tokens" (
    "token" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone DEFAULT ("now"() + '00:15:00'::interval) NOT NULL,
    "used_at" timestamp with time zone
);


ALTER TABLE "public"."profile_link_tokens" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "display_name" "text" NOT NULL,
    "primary_email" "text" NOT NULL,
    "role" "public"."user_role" DEFAULT 'member'::"public"."user_role" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "manager_email" "text",
    "status" "public"."profile_status" DEFAULT 'active'::"public"."profile_status" NOT NULL,
    "provider" "public"."identity_provider" DEFAULT 'google_oauth'::"public"."identity_provider" NOT NULL,
    "sco" "text",
    "job_title" "text",
    "employee_type" "text",
    "staff_id" "text"
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."provisioning_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "license_id" "uuid",
    "adapter" "text" NOT NULL,
    "email" "text" NOT NULL,
    "action" "text" NOT NULL,
    "external_id" "text",
    "status" "text" NOT NULL,
    "error" "text"
);


ALTER TABLE "public"."provisioning_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."renewals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "subscription_id" "uuid" NOT NULL,
    "fiscal_year" integer NOT NULL,
    "opt_in_date" "date",
    "opted_in_by" "text",
    "reminder_sent_at" timestamp with time zone,
    "decision" "public"."renewal_status" DEFAULT 'none'::"public"."renewal_status" NOT NULL,
    "decided_at" timestamp with time zone,
    "decided_by" "text",
    "renewal_price" numeric,
    "awaiting_owner_approval" boolean DEFAULT false NOT NULL,
    "requested_by" "text"
);


ALTER TABLE "public"."renewals" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_admins" (
    "email" "text" NOT NULL,
    "added_by" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_admins_email_check" CHECK (("email" = "lower"("email")))
);


ALTER TABLE "public"."rev_admins" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_answers" (
    "review_id" "uuid" NOT NULL,
    "question_key" "text" NOT NULL,
    "value" "text",
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."rev_answers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_checkins" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "goal_id" "uuid" NOT NULL,
    "owner_email" "text" NOT NULL,
    "period_month" "date" NOT NULL,
    "progress_value" numeric,
    "progress_pct" integer,
    "status" "text" NOT NULL,
    "note" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_checkins_owner_email_check" CHECK (("owner_email" = "lower"("owner_email"))),
    CONSTRAINT "rev_checkins_period_month_check" CHECK (("period_month" = ("date_trunc"('month'::"text", ("period_month")::timestamp with time zone))::"date")),
    CONSTRAINT "rev_checkins_progress_pct_check" CHECK ((("progress_pct" >= 0) AND ("progress_pct" <= 100))),
    CONSTRAINT "rev_checkins_status_check" CHECK (("status" = ANY (ARRAY['on_track'::"text", 'at_risk'::"text", 'off_track'::"text", 'done'::"text"])))
);


ALTER TABLE "public"."rev_checkins" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_comments" (
    "review_id" "uuid" NOT NULL,
    "question_key" "text" NOT NULL,
    "body" "text" NOT NULL,
    "author_email" "text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."rev_comments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_departments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "parent_id" "uuid",
    "head_email" "text",
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_departments_head_email_check" CHECK ((("head_email" IS NULL) OR ("head_email" = "lower"("head_email")))),
    CONSTRAINT "rev_departments_name_check" CHECK (("length"(TRIM(BOTH FROM "name")) > 0)),
    CONSTRAINT "rev_departments_source_check" CHECK (("source" = ANY (ARRAY['import'::"text", 'manual'::"text"])))
);


ALTER TABLE "public"."rev_departments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_goals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "owner_email" "text" NOT NULL,
    "fiscal_year" integer NOT NULL,
    "title" "text" NOT NULL,
    "description" "text",
    "success_measure" "text",
    "target_value" numeric,
    "unit" "text",
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "cancelled_at" timestamp with time zone,
    "cancel_reason" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_goals_owner_email_check" CHECK (("owner_email" = "lower"("owner_email"))),
    CONSTRAINT "rev_goals_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'completed'::"text", 'cancelled'::"text"])))
);


ALTER TABLE "public"."rev_goals" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_launches" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "department_id" "uuid",
    "department_name" "text" NOT NULL,
    "kind" "text" NOT NULL,
    "period_year" integer NOT NULL,
    "period_quarter" integer,
    "launched_by" "text" NOT NULL,
    "launched_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "subject" "text" NOT NULL,
    "body_html" "text" NOT NULL,
    "created_count" integer NOT NULL,
    CONSTRAINT "rev_launches_kind_check" CHECK (("kind" = ANY (ARRAY['quarterly'::"text", 'annual'::"text"]))),
    CONSTRAINT "rev_launches_period_quarter_check" CHECK ((("period_quarter" >= 1) AND ("period_quarter" <= 4)))
);


ALTER TABLE "public"."rev_launches" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_participants" (
    "email" "text" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "hours" "text" DEFAULT 'full_time'::"text" NOT NULL,
    "added_by" "text" NOT NULL,
    "added_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "department_id" "uuid",
    CONSTRAINT "rev_participants_email_check" CHECK (("email" = "lower"("email"))),
    CONSTRAINT "rev_participants_hours_check" CHECK (("hours" = ANY (ARRAY['full_time'::"text", 'part_time'::"text"])))
);


ALTER TABLE "public"."rev_participants" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_questions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "template_id" "uuid" NOT NULL,
    "position" integer NOT NULL,
    "prompt" "text" NOT NULL,
    "help_text" "text",
    "type" "text" NOT NULL,
    "options" "jsonb",
    "required" boolean DEFAULT false NOT NULL,
    "worker_types" "text"[] DEFAULT ARRAY['paid'::"text", 'seconded'::"text", 'volunteer'::"text"] NOT NULL,
    CONSTRAINT "rev_questions_select_options" CHECK ((("type" <> 'select'::"text") OR (("jsonb_typeof"("options") = 'array'::"text") AND ("jsonb_array_length"("options") > 0)))),
    CONSTRAINT "rev_questions_type_check" CHECK (("type" = ANY (ARRAY['short_text'::"text", 'paragraph'::"text", 'select'::"text"]))),
    CONSTRAINT "rev_questions_worker_types" CHECK ((("cardinality"("worker_types") > 0) AND ("worker_types" <@ ARRAY['paid'::"text", 'seconded'::"text", 'volunteer'::"text"])))
);


ALTER TABLE "public"."rev_questions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_reminder_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "kind" "text" NOT NULL,
    "recipient_email" "text" NOT NULL,
    "requested_by" "text",
    "period_month" "date",
    "status" "text" DEFAULT 'queued'::"text" NOT NULL,
    "error" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sent_at" timestamp with time zone,
    "launch_id" "uuid",
    CONSTRAINT "rev_reminder_log_kind_check" CHECK (("kind" = ANY (ARRAY['monthly_checkin'::"text", 'manager_digest'::"text", 'nudge'::"text", 'launch'::"text"]))),
    CONSTRAINT "rev_reminder_log_status_check" CHECK (("status" = ANY (ARRAY['queued'::"text", 'sent'::"text", 'failed'::"text"])))
);


ALTER TABLE "public"."rev_reminder_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_required_reviews" (
    "hours" "text" NOT NULL,
    "review" "text" NOT NULL,
    "required" boolean NOT NULL,
    CONSTRAINT "rev_required_reviews_hours_check" CHECK (("hours" = ANY (ARRAY['full_time'::"text", 'part_time'::"text"]))),
    CONSTRAINT "rev_required_reviews_review_check" CHECK (("review" = ANY (ARRAY['q1'::"text", 'q2'::"text", 'q3'::"text", 'q4'::"text", 'annual'::"text"])))
);


ALTER TABLE "public"."rev_required_reviews" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_reviews" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_email" "text" NOT NULL,
    "manager_email" "text",
    "kind" "text" NOT NULL,
    "period_year" integer NOT NULL,
    "period_quarter" integer,
    "template_id" "uuid",
    "questions" "jsonb" NOT NULL,
    "employee_hours" "text",
    "worker_type" "text",
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "submitted_at" timestamp with time zone,
    "manager_done_at" timestamp with time zone,
    "locked_at" timestamp with time zone,
    "content_hash" "text",
    "pdf_path" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_reviews_employee_email_check" CHECK (("employee_email" = "lower"("employee_email"))),
    CONSTRAINT "rev_reviews_kind_check" CHECK (("kind" = ANY (ARRAY['quarterly'::"text", 'annual'::"text"]))),
    CONSTRAINT "rev_reviews_manager_email_check" CHECK (("manager_email" = "lower"("manager_email"))),
    CONSTRAINT "rev_reviews_period" CHECK (((("kind" = 'quarterly'::"text") AND ("period_quarter" IS NOT NULL)) OR (("kind" = 'annual'::"text") AND ("period_quarter" IS NULL)))),
    CONSTRAINT "rev_reviews_period_quarter_check" CHECK ((("period_quarter" >= 1) AND ("period_quarter" <= 4))),
    CONSTRAINT "rev_reviews_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'with_manager'::"text", 'awaiting_employee'::"text", 'locked'::"text"])))
);


ALTER TABLE "public"."rev_reviews" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_settings" (
    "id" integer DEFAULT 1 NOT NULL,
    "skip_q4_review" boolean DEFAULT true NOT NULL,
    "reminder_day_of_month" integer DEFAULT 1 NOT NULL,
    "launch_subject" "text" DEFAULT 'Your {{review}} is ready'::"text" NOT NULL,
    "launch_body_html" "text" DEFAULT '<p>Hi {{name}},</p><p>Your <strong>{{review}}</strong> is ready for you to start.</p><ol><li>Open <a href="{{link}}">your review</a> and answer each question.</li><li>Submit it when you are done. Submitting is final, so read it over first.</li><li>Your manager will respond next, and then you will be asked to sign off.</li></ol><p>Thank you!</p>'::"text" NOT NULL,
    CONSTRAINT "rev_settings_id_check" CHECK (("id" = 1)),
    CONSTRAINT "rev_settings_reminder_day_of_month_check" CHECK ((("reminder_day_of_month" >= 1) AND ("reminder_day_of_month" <= 28)))
);


ALTER TABLE "public"."rev_settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_signoffs" (
    "review_id" "uuid" NOT NULL,
    "employee_email" "text" NOT NULL,
    "agreed" boolean NOT NULL,
    "note" "text",
    "signed_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."rev_signoffs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_super_admins" (
    "email" "text" NOT NULL,
    "added_by" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."rev_super_admins" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rev_templates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "kind" "text" NOT NULL,
    "name" "text" NOT NULL,
    "is_active" boolean DEFAULT false NOT NULL,
    "created_by" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rev_templates_kind_check" CHECK (("kind" = ANY (ARRAY['quarterly'::"text", 'annual'::"text"])))
);


ALTER TABLE "public"."rev_templates" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."sco_codes" (
    "code" "text" NOT NULL,
    "ou" "text" NOT NULL,
    "area" "text",
    "zone" "text",
    CONSTRAINT "sco_codes_code_check" CHECK (("code" ~ '^[A-Z]{3}$'::"text"))
);


ALTER TABLE "public"."sco_codes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."subscriptions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_email" "text" NOT NULL,
    "license_id" "uuid" NOT NULL,
    "suite_key" "text",
    "start_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "fy" integer NOT NULL,
    "status" "public"."subscription_status" DEFAULT 'pending'::"public"."subscription_status" NOT NULL,
    "renewal_status" "public"."renewal_status" DEFAULT 'none'::"public"."renewal_status" NOT NULL,
    "billing_cycle" "public"."billing_cycle",
    "renewal_month" integer,
    "renewal_reminder" boolean,
    "pending_approver_email" "text",
    "price_at_signup" numeric,
    "requested_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "billing_type" "public"."subscription_billing_type" DEFAULT 'suite_key'::"public"."subscription_billing_type" NOT NULL,
    "ministry_id" "text",
    "legacy_id" "text",
    "activated_at" "date",
    "notes" "text",
    "product_key" "text",
    "invoice_number" "text",
    "extra_field_value" "text",
    "open_renewal_fy" integer,
    "pending_approver_is_group" boolean DEFAULT false NOT NULL,
    "renewal_needs_owner_approval" boolean DEFAULT false NOT NULL
);


ALTER TABLE "public"."subscriptions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."suite_keys" (
    "suite_key" "text" NOT NULL,
    "owner_email" "text",
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "owner_group_email" "text",
    "deprecated_at" "date",
    "pending_owner_email" "text",
    "pending_owner_is_group" boolean DEFAULT false NOT NULL,
    "ou_code" "text"
);


ALTER TABLE "public"."suite_keys" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."suite_keys_current" (
    "suite_key" "text" NOT NULL,
    "ou_code" "text",
    "cost_center" "text",
    "synced_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."suite_keys_current" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."team_hierarchy_imports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "performed_by" "text" NOT NULL,
    "row_count" integer NOT NULL
);


ALTER TABLE "public"."team_hierarchy_imports" OWNER TO "postgres";


ALTER TABLE ONLY "dashboard"."helpdesk_daily"
    ADD CONSTRAINT "helpdesk_daily_pkey" PRIMARY KEY ("as_of", "desk_slug", "requester_sco", "status");



ALTER TABLE ONLY "dashboard"."license_daily"
    ADD CONSTRAINT "license_daily_pkey" PRIMARY KEY ("as_of", "license_id", "ou_code");



ALTER TABLE ONLY "dashboard"."sco_ou"
    ADD CONSTRAINT "sco_ou_pkey" PRIMARY KEY ("ou_code");



ALTER TABLE ONLY "dashboard"."viewers"
    ADD CONSTRAINT "viewers_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "dashboard"."workspace_metric_daily"
    ADD CONSTRAINT "workspace_metric_daily_pkey" PRIMARY KEY ("as_of", "metric", "dim");



ALTER TABLE ONLY "finance"."app_config"
    ADD CONSTRAINT "app_config_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "finance"."attachments"
    ADD CONSTRAINT "attachments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."email_log"
    ADD CONSTRAINT "email_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."finance_pending_permissions"
    ADD CONSTRAINT "finance_pending_permissions_email_key" UNIQUE ("email");



ALTER TABLE ONLY "finance"."finance_pending_permissions"
    ADD CONSTRAINT "finance_pending_permissions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."finance_permissions"
    ADD CONSTRAINT "finance_permissions_pkey" PRIMARY KEY ("profile_id");



ALTER TABLE ONLY "finance"."gl_codes"
    ADD CONSTRAINT "gl_codes_pkey" PRIMARY KEY ("gl_code");



ALTER TABLE ONLY "finance"."notification_outbox"
    ADD CONSTRAINT "notification_outbox_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."org_watchers"
    ADD CONSTRAINT "org_watchers_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."org_watchers"
    ADD CONSTRAINT "org_watchers_sco_code_email_key" UNIQUE ("sco_code", "email");



ALTER TABLE ONLY "finance"."purge_log"
    ADD CONSTRAINT "purge_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."request_events"
    ADD CONSTRAINT "request_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."request_gl_lines"
    ADD CONSTRAINT "request_gl_lines_pkey" PRIMARY KEY ("request_id", "line_no");



ALTER TABLE ONLY "finance"."requests"
    ADD CONSTRAINT "requests_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."sco_approvers"
    ADD CONSTRAINT "sco_approvers_pkey" PRIMARY KEY ("sco_code", "email");



ALTER TABLE ONLY "finance"."sco_config"
    ADD CONSTRAINT "sco_config_pkey" PRIMARY KEY ("sco_code");



ALTER TABLE ONLY "finance"."settings"
    ADD CONSTRAINT "settings_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "finance"."storage_purge_queue"
    ADD CONSTRAINT "storage_purge_queue_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."user_sco_assignments"
    ADD CONSTRAINT "user_sco_assignments_pkey" PRIMARY KEY ("email", "sco_code");



ALTER TABLE ONLY "finance"."watchers"
    ADD CONSTRAINT "watchers_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "finance"."watchers"
    ADD CONSTRAINT "watchers_request_id_email_key" UNIQUE ("request_id", "email");



ALTER TABLE ONLY "helpdesk"."agent_desks"
    ADD CONSTRAINT "agent_desks_pkey" PRIMARY KEY ("profile_id", "desk_id");



ALTER TABLE ONLY "helpdesk"."corpus_proposals"
    ADD CONSTRAINT "corpus_proposals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."desk_addresses"
    ADD CONSTRAINT "desk_addresses_pkey" PRIMARY KEY ("address");



ALTER TABLE ONLY "helpdesk"."desk_kb_cache"
    ADD CONSTRAINT "desk_kb_cache_pkey" PRIMARY KEY ("desk_id");



ALTER TABLE ONLY "helpdesk"."desk_kb_sources"
    ADD CONSTRAINT "desk_kb_sources_pkey" PRIMARY KEY ("desk_id", "source_desk_id");



ALTER TABLE ONLY "helpdesk"."desk_mailboxes"
    ADD CONSTRAINT "desk_mailboxes_pkey" PRIMARY KEY ("mailbox");



ALTER TABLE ONLY "helpdesk"."desk_role_events"
    ADD CONSTRAINT "desk_role_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."desk_settings"
    ADD CONSTRAINT "desk_settings_kb_doc_id_key" UNIQUE ("kb_doc_id");



ALTER TABLE ONLY "helpdesk"."desk_settings"
    ADD CONSTRAINT "desk_settings_kb_folder_id_key" UNIQUE ("kb_folder_id");



ALTER TABLE ONLY "helpdesk"."desk_settings"
    ADD CONSTRAINT "desk_settings_pkey" PRIMARY KEY ("desk_id");



ALTER TABLE ONLY "helpdesk"."desks"
    ADD CONSTRAINT "desks_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."desks"
    ADD CONSTRAINT "desks_slug_key" UNIQUE ("slug");



ALTER TABLE ONLY "helpdesk"."global_settings"
    ADD CONSTRAINT "global_settings_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ingest_log"
    ADD CONSTRAINT "ingest_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ingest_runs"
    ADD CONSTRAINT "ingest_runs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."kb_article_images"
    ADD CONSTRAINT "kb_article_images_pkey" PRIMARY KEY ("storage_path");



ALTER TABLE ONLY "helpdesk"."kb_articles"
    ADD CONSTRAINT "kb_articles_desk_id_drive_id_key" UNIQUE ("desk_id", "drive_id");



ALTER TABLE ONLY "helpdesk"."kb_articles"
    ADD CONSTRAINT "kb_articles_desk_id_slug_key" UNIQUE ("desk_id", "slug");



ALTER TABLE ONLY "helpdesk"."kb_articles"
    ADD CONSTRAINT "kb_articles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."kb_cache"
    ADD CONSTRAINT "kb_cache_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."requesters"
    ADD CONSTRAINT "requesters_email_key" UNIQUE ("email");



ALTER TABLE ONLY "helpdesk"."requesters"
    ADD CONSTRAINT "requesters_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."saved_searches"
    ADD CONSTRAINT "saved_searches_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."super_admins"
    ADD CONSTRAINT "super_admins_pkey" PRIMARY KEY ("profile_id");



ALTER TABLE ONLY "helpdesk"."ticket_attachments"
    ADD CONSTRAINT "ticket_attachments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ticket_desk_access"
    ADD CONSTRAINT "ticket_desk_access_pkey" PRIMARY KEY ("ticket_id", "desk_id");



ALTER TABLE ONLY "helpdesk"."ticket_drafts"
    ADD CONSTRAINT "ticket_drafts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ticket_events"
    ADD CONSTRAINT "ticket_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ticket_links"
    ADD CONSTRAINT "ticket_links_pkey" PRIMARY KEY ("ticket_id", "linked_ticket_id");



ALTER TABLE ONLY "helpdesk"."ticket_messages"
    ADD CONSTRAINT "ticket_messages_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."ticket_participants"
    ADD CONSTRAINT "ticket_participants_pkey" PRIMARY KEY ("ticket_id", "email");



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_ticket_number_key" UNIQUE ("ticket_number");



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."area_discounts"
    ADD CONSTRAINT "area_discounts_license_id_area_key" UNIQUE ("license_id", "area");



ALTER TABLE ONLY "public"."area_discounts"
    ADD CONSTRAINT "area_discounts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."audit_log"
    ADD CONSTRAINT "audit_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_access"
    ADD CONSTRAINT "contract_access_pkey" PRIMARY KEY ("contract_id", "profile_id");



ALTER TABLE ONLY "public"."contract_administrators"
    ADD CONSTRAINT "contract_administrators_pkey" PRIMARY KEY ("contract_id", "profile_id");



ALTER TABLE ONLY "public"."contract_audit_log"
    ADD CONSTRAINT "contract_audit_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_counterparties"
    ADD CONSTRAINT "contract_counterparties_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_decisions"
    ADD CONSTRAINT "contract_decisions_contract_id_notice_deadline_key" UNIQUE ("contract_id", "notice_deadline");



ALTER TABLE ONLY "public"."contract_decisions"
    ADD CONSTRAINT "contract_decisions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_departments"
    ADD CONSTRAINT "contract_departments_name_key" UNIQUE ("name");



ALTER TABLE ONLY "public"."contract_departments"
    ADD CONSTRAINT "contract_departments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_documents"
    ADD CONSTRAINT "contract_documents_doc_key_version_key" UNIQUE ("doc_key", "version");



ALTER TABLE ONLY "public"."contract_documents"
    ADD CONSTRAINT "contract_documents_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_links"
    ADD CONSTRAINT "contract_links_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_milestones"
    ADD CONSTRAINT "contract_milestones_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_reminder_log"
    ADD CONSTRAINT "contract_reminder_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_roles"
    ADD CONSTRAINT "contract_roles_pkey" PRIMARY KEY ("profile_id");



ALTER TABLE ONLY "public"."contract_settings"
    ADD CONSTRAINT "contract_settings_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "public"."contract_signatories"
    ADD CONSTRAINT "contract_signatories_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contract_types"
    ADD CONSTRAINT "contract_types_name_key" UNIQUE ("name");



ALTER TABLE ONLY "public"."contract_types"
    ADD CONSTRAINT "contract_types_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."corpus_documents"
    ADD CONSTRAINT "corpus_documents_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."department_approvals"
    ADD CONSTRAINT "department_approvals_license_id_sco_key" UNIQUE ("license_id", "sco");



ALTER TABLE ONLY "public"."department_approvals"
    ADD CONSTRAINT "department_approvals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."email_log"
    ADD CONSTRAINT "email_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."group_memberships"
    ADD CONSTRAINT "group_memberships_pkey" PRIMARY KEY ("group_email", "member_email");



ALTER TABLE ONLY "public"."licenses"
    ADD CONSTRAINT "licenses_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."linked_accounts"
    ADD CONSTRAINT "linked_accounts_pkey" PRIMARY KEY ("supabase_user_id");



ALTER TABLE ONLY "public"."ministry_ids"
    ADD CONSTRAINT "ministry_ids_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "public"."profile_link_tokens"
    ADD CONSTRAINT "profile_link_tokens_pkey" PRIMARY KEY ("token");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."provisioning_log"
    ADD CONSTRAINT "provisioning_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."renewals"
    ADD CONSTRAINT "renewals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."renewals"
    ADD CONSTRAINT "renewals_subscription_fy_unique" UNIQUE ("subscription_id", "fiscal_year");



ALTER TABLE ONLY "public"."rev_admins"
    ADD CONSTRAINT "rev_admins_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "public"."rev_answers"
    ADD CONSTRAINT "rev_answers_pkey" PRIMARY KEY ("review_id", "question_key");



ALTER TABLE ONLY "public"."rev_checkins"
    ADD CONSTRAINT "rev_checkins_goal_id_period_month_key" UNIQUE ("goal_id", "period_month");



ALTER TABLE ONLY "public"."rev_checkins"
    ADD CONSTRAINT "rev_checkins_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_comments"
    ADD CONSTRAINT "rev_comments_pkey" PRIMARY KEY ("review_id", "question_key");



ALTER TABLE ONLY "public"."rev_departments"
    ADD CONSTRAINT "rev_departments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_goals"
    ADD CONSTRAINT "rev_goals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_launches"
    ADD CONSTRAINT "rev_launches_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_participants"
    ADD CONSTRAINT "rev_participants_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "public"."rev_questions"
    ADD CONSTRAINT "rev_questions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_questions"
    ADD CONSTRAINT "rev_questions_position_uq" UNIQUE ("template_id", "position") DEFERRABLE INITIALLY DEFERRED;



ALTER TABLE ONLY "public"."rev_reminder_log"
    ADD CONSTRAINT "rev_reminder_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_required_reviews"
    ADD CONSTRAINT "rev_required_reviews_pkey" PRIMARY KEY ("hours", "review");



ALTER TABLE ONLY "public"."rev_reviews"
    ADD CONSTRAINT "rev_reviews_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_settings"
    ADD CONSTRAINT "rev_settings_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rev_signoffs"
    ADD CONSTRAINT "rev_signoffs_pkey" PRIMARY KEY ("review_id");



ALTER TABLE ONLY "public"."rev_super_admins"
    ADD CONSTRAINT "rev_super_admins_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "public"."rev_templates"
    ADD CONSTRAINT "rev_templates_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."sco_codes"
    ADD CONSTRAINT "sco_codes_pkey" PRIMARY KEY ("code");



ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."suite_keys_current"
    ADD CONSTRAINT "suite_keys_current_pkey" PRIMARY KEY ("suite_key");



ALTER TABLE ONLY "public"."suite_keys"
    ADD CONSTRAINT "suite_keys_pkey" PRIMARY KEY ("suite_key");



ALTER TABLE ONLY "public"."team_hierarchy_imports"
    ADD CONSTRAINT "team_hierarchy_imports_pkey" PRIMARY KEY ("id");



CREATE INDEX "hd_day_idx" ON "dashboard"."helpdesk_daily" USING "btree" ("as_of");



CREATE INDEX "ld_day_idx" ON "dashboard"."license_daily" USING "btree" ("as_of");



CREATE INDEX "wmd_metric_idx" ON "dashboard"."workspace_metric_daily" USING "btree" ("metric", "as_of");



CREATE INDEX "attachments_request_idx" ON "finance"."attachments" USING "btree" ("request_id");



CREATE INDEX "notification_outbox_pending_idx" ON "finance"."notification_outbox" USING "btree" ("status", "next_attempt_at") WHERE ("status" = ANY (ARRAY['pending'::"finance"."notification_status", 'failed'::"finance"."notification_status"]));



CREATE INDEX "request_events_request_idx" ON "finance"."request_events" USING "btree" ("request_id", "occurred_at");



CREATE UNIQUE INDEX "request_events_uuid_idx" ON "finance"."request_events" USING "btree" ("event_uuid");



CREATE INDEX "requests_current_approver_idx" ON "finance"."requests" USING "btree" ("current_approver_email") WHERE ("status" <> ALL (ARRAY['executed'::"finance"."request_status", 'rejected'::"finance"."request_status", 'cancelled'::"finance"."request_status"]));



CREATE INDEX "requests_requestor_idx" ON "finance"."requests" USING "btree" ("requestor_email");



CREATE INDEX "requests_sco_idx" ON "finance"."requests" USING "btree" ("sco_code");



CREATE INDEX "requests_status_idx" ON "finance"."requests" USING "btree" ("status");



CREATE INDEX "corpus_proposals_desk_id_idx" ON "helpdesk"."corpus_proposals" USING "btree" ("desk_id", "status");



CREATE UNIQUE INDEX "desk_addresses_one_default_idx" ON "helpdesk"."desk_addresses" USING "btree" ("desk_id") WHERE "is_default_reply";



CREATE INDEX "ingest_log_msg_idx" ON "helpdesk"."ingest_log" USING "btree" ("mailbox", "gmail_message_id");



CREATE INDEX "ingest_log_outcome_idx" ON "helpdesk"."ingest_log" USING "btree" ("outcome", "created_at" DESC);



CREATE INDEX "ingest_runs_mailbox_idx" ON "helpdesk"."ingest_runs" USING "btree" ("mailbox", "started_at" DESC);



CREATE INDEX "kb_article_images_article_idx" ON "helpdesk"."kb_article_images" USING "btree" ("article_id");



CREATE INDEX "kb_articles_desk_tier_idx" ON "helpdesk"."kb_articles" USING "btree" ("desk_id", "tier");



CREATE INDEX "kb_articles_search_idx" ON "helpdesk"."kb_articles" USING "gin" ("search_tsv");



CREATE INDEX "requesters_profile_id_idx" ON "helpdesk"."requesters" USING "btree" ("profile_id");



CREATE INDEX "saved_searches_profile_desk_idx" ON "helpdesk"."saved_searches" USING "btree" ("profile_id", "desk_id");



CREATE INDEX "ticket_attachments_ticket_idx" ON "helpdesk"."ticket_attachments" USING "btree" ("ticket_id");



CREATE INDEX "ticket_drafts_ticket_id_idx" ON "helpdesk"."ticket_drafts" USING "btree" ("ticket_id", "created_at" DESC);



CREATE INDEX "ticket_events_ticket_id_idx" ON "helpdesk"."ticket_events" USING "btree" ("ticket_id");



CREATE UNIQUE INDEX "ticket_messages_external_uniq" ON "helpdesk"."ticket_messages" USING "btree" ("mailbox", "external_message_id") WHERE ("external_message_id" IS NOT NULL);



CREATE INDEX "ticket_messages_rfc_idx" ON "helpdesk"."ticket_messages" USING "btree" ("rfc_message_id");



CREATE INDEX "ticket_messages_thread_idx" ON "helpdesk"."ticket_messages" USING "btree" ("mailbox", "gmail_thread_id");



CREATE INDEX "ticket_messages_ticket_id_idx" ON "helpdesk"."ticket_messages" USING "btree" ("ticket_id");



CREATE INDEX "tickets_assignee_idx" ON "helpdesk"."tickets" USING "btree" ("assignee_profile_id");



CREATE INDEX "tickets_current_desk_id_idx" ON "helpdesk"."tickets" USING "btree" ("current_desk_id");



CREATE INDEX "tickets_merged_into_idx" ON "helpdesk"."tickets" USING "btree" ("merged_into_ticket_id") WHERE ("merged_into_ticket_id" IS NOT NULL);



CREATE INDEX "tickets_requester_id_idx" ON "helpdesk"."tickets" USING "btree" ("requester_id");



CREATE INDEX "tickets_status_idx" ON "helpdesk"."tickets" USING "btree" ("status");



CREATE UNIQUE INDEX "audit_log_legacy_id_idx" ON "public"."audit_log" USING "btree" ("legacy_id") WHERE ("legacy_id" IS NOT NULL);



CREATE INDEX "audit_log_subscription_id_idx" ON "public"."audit_log" USING "btree" ("subscription_id");



CREATE INDEX "audit_log_suite_key_idx" ON "public"."audit_log" USING "btree" ("suite_key");



CREATE INDEX "contract_audit_log_at_idx" ON "public"."contract_audit_log" USING "btree" ("at" DESC);



CREATE INDEX "contract_audit_log_contract_idx" ON "public"."contract_audit_log" USING "btree" ("contract_id", "at" DESC);



CREATE INDEX "contract_audit_log_profile_idx" ON "public"."contract_audit_log" USING "btree" ("profile_id");



CREATE UNIQUE INDEX "contract_counterparties_name_idx" ON "public"."contract_counterparties" USING "btree" ("lower"("btrim"("name")));



CREATE INDEX "contract_documents_contract_idx" ON "public"."contract_documents" USING "btree" ("contract_id");



CREATE INDEX "contract_milestones_due_idx" ON "public"."contract_milestones" USING "btree" ("due_on") WHERE ("completed_at" IS NULL);



CREATE UNIQUE INDEX "contract_reminder_milestone_sent_once_idx" ON "public"."contract_reminder_log" USING "btree" ("milestone_id", "kind") WHERE (("status" = 'sent'::"text") AND ("milestone_id" IS NOT NULL));



CREATE UNIQUE INDEX "contract_reminder_sent_once_idx" ON "public"."contract_reminder_log" USING "btree" ("contract_id", "kind", "notice_deadline") WHERE (("status" = 'sent'::"text") AND ("milestone_id" IS NULL));



CREATE INDEX "contract_signatories_contract_idx" ON "public"."contract_signatories" USING "btree" ("contract_id", "start_date" DESC);



CREATE INDEX "contracts_notice_deadline_idx" ON "public"."contracts" USING "btree" ("notice_deadline") WHERE ("status" = 'active'::"public"."contract_status");



CREATE INDEX "contracts_owner_idx" ON "public"."contracts" USING "btree" ("owner_id");



CREATE INDEX "contracts_status_idx" ON "public"."contracts" USING "btree" ("status");



CREATE INDEX "contracts_system_name_idx" ON "public"."contracts" USING "btree" ("lower"("system_name"));



CREATE INDEX "corpus_documents_embedding_idx" ON "public"."corpus_documents" USING "ivfflat" ("embedding" "public"."vector_cosine_ops") WITH ("lists"='100');



CREATE INDEX "email_log_subscription_id_idx" ON "public"."email_log" USING "btree" ("subscription_id");



CREATE UNIQUE INDEX "licenses_legacy_id_idx" ON "public"."licenses" USING "btree" ("legacy_id") WHERE ("legacy_id" IS NOT NULL);



CREATE INDEX "linked_accounts_profile_id_idx" ON "public"."linked_accounts" USING "btree" ("profile_id");



CREATE INDEX "ministry_ids_ministry_id_idx" ON "public"."ministry_ids" USING "btree" ("ministry_id");



CREATE INDEX "profiles_lower_manager_email_idx" ON "public"."profiles" USING "btree" ("lower"("manager_email"));



CREATE INDEX "profiles_lower_primary_email_idx" ON "public"."profiles" USING "btree" ("lower"("primary_email"));



CREATE UNIQUE INDEX "profiles_primary_email_idx" ON "public"."profiles" USING "btree" ("lower"("primary_email"));



CREATE INDEX "provisioning_log_license_id_idx" ON "public"."provisioning_log" USING "btree" ("license_id");



CREATE INDEX "rev_checkins_owner_idx" ON "public"."rev_checkins" USING "btree" ("owner_email", "period_month");



CREATE INDEX "rev_departments_head_idx" ON "public"."rev_departments" USING "btree" ("head_email");



CREATE UNIQUE INDEX "rev_departments_name_uq" ON "public"."rev_departments" USING "btree" (COALESCE("parent_id", '00000000-0000-0000-0000-000000000000'::"uuid"), "lower"("name"));



CREATE INDEX "rev_departments_parent_idx" ON "public"."rev_departments" USING "btree" ("parent_id");



CREATE INDEX "rev_goals_owner_idx" ON "public"."rev_goals" USING "btree" ("owner_email", "fiscal_year", "status");



CREATE INDEX "rev_launches_cycle_idx" ON "public"."rev_launches" USING "btree" ("kind", "period_year", "period_quarter");



CREATE INDEX "rev_participants_dept_idx" ON "public"."rev_participants" USING "btree" ("department_id");



CREATE INDEX "rev_reminder_log_recipient_idx" ON "public"."rev_reminder_log" USING "btree" ("recipient_email", "created_at" DESC);



CREATE INDEX "rev_reviews_manager_idx" ON "public"."rev_reviews" USING "btree" ("manager_email", "status");



CREATE UNIQUE INDEX "rev_reviews_one_per_period" ON "public"."rev_reviews" USING "btree" ("employee_email", "kind", "period_year", COALESCE("period_quarter", 0));



CREATE UNIQUE INDEX "rev_templates_one_active" ON "public"."rev_templates" USING "btree" ("kind") WHERE "is_active";



CREATE UNIQUE INDEX "subscriptions_legacy_id_idx" ON "public"."subscriptions" USING "btree" ("legacy_id") WHERE ("legacy_id" IS NOT NULL);



CREATE INDEX "subscriptions_license_id_idx" ON "public"."subscriptions" USING "btree" ("license_id");



CREATE INDEX "subscriptions_suite_key_idx" ON "public"."subscriptions" USING "btree" ("suite_key");



CREATE INDEX "subscriptions_user_email_idx" ON "public"."subscriptions" USING "btree" ("user_email");



CREATE UNIQUE INDEX "suite_keys_lower_suite_key_idx" ON "public"."suite_keys" USING "btree" ("lower"("suite_key"));



CREATE CONSTRAINT TRIGGER "gl_lines_sum_matches" AFTER INSERT OR DELETE OR UPDATE ON "finance"."request_gl_lines" DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION "finance"."_check_gl_lines_sum"();



CREATE OR REPLACE TRIGGER "wycliffe_guard_trigger" BEFORE INSERT OR UPDATE ON "finance"."requests" FOR EACH ROW EXECUTE FUNCTION "finance"."_enforce_wycliffe_guard"();



CREATE OR REPLACE TRIGGER "agent_desks_notify_insert" AFTER INSERT ON "helpdesk"."agent_desks" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."notify_new_agent"();



CREATE OR REPLACE TRIGGER "desk_settings_guard_kb_doc_id" BEFORE INSERT OR UPDATE ON "helpdesk"."desk_settings" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."guard_kb_doc_id"();



CREATE OR REPLACE TRIGGER "desk_settings_set_updated_at" BEFORE UPDATE ON "helpdesk"."desk_settings" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."set_updated_at"();



CREATE OR REPLACE TRIGGER "ticket_messages_after_insert" AFTER INSERT ON "helpdesk"."ticket_messages" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."ticket_messages_after_insert"();



CREATE OR REPLACE TRIGGER "tickets_audit_insert" AFTER INSERT ON "helpdesk"."tickets" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."tickets_audit"();



CREATE OR REPLACE TRIGGER "tickets_audit_update" AFTER UPDATE ON "helpdesk"."tickets" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."tickets_audit"();



CREATE OR REPLACE TRIGGER "tickets_before_update" BEFORE UPDATE ON "helpdesk"."tickets" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."tickets_before_update"();



CREATE OR REPLACE TRIGGER "tickets_set_updated_at" BEFORE UPDATE ON "helpdesk"."tickets" FOR EACH ROW EXECUTE FUNCTION "helpdesk"."set_updated_at"();



CREATE OR REPLACE TRIGGER "contract_access_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_access" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_administrators_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_administrators" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_audit_immutable" BEFORE DELETE OR UPDATE ON "public"."contract_audit_log" FOR EACH ROW EXECUTE FUNCTION "public"."contract_block_mutation"();



CREATE OR REPLACE TRIGGER "contract_counterparties_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_counterparties" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_decisions_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_decisions" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_departments_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_departments" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_documents_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_documents" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_documents_immutable" BEFORE DELETE OR UPDATE ON "public"."contract_documents" FOR EACH ROW EXECUTE FUNCTION "public"."contract_block_mutation"();



CREATE OR REPLACE TRIGGER "contract_links_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_links" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_milestones_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_milestones" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_roles_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_roles" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_roles_guard_trg" BEFORE DELETE OR UPDATE ON "public"."contract_roles" FOR EACH ROW EXECUTE FUNCTION "public"."contract_roles_guard"();



CREATE OR REPLACE TRIGGER "contract_settings_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_settings" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_signatories_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_signatories" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contract_signatories_sync" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_signatories" FOR EACH ROW EXECUTE FUNCTION "public"."contract_signatories_sync_trigger"();



CREATE OR REPLACE TRIGGER "contract_types_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contract_types" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contracts_audit" AFTER INSERT OR DELETE OR UPDATE ON "public"."contracts" FOR EACH ROW EXECUTE FUNCTION "public"."contract_audit_trigger"();



CREATE OR REPLACE TRIGGER "contracts_guard_trg" BEFORE INSERT OR UPDATE ON "public"."contracts" FOR EACH ROW EXECUTE FUNCTION "public"."contracts_guard"();



CREATE OR REPLACE TRIGGER "on_profile_created_apply_finance_permissions" AFTER INSERT ON "public"."profiles" FOR EACH ROW EXECUTE FUNCTION "finance"."finance_apply_pending_permissions"();



CREATE OR REPLACE TRIGGER "profiles_block_self_escalation" BEFORE UPDATE ON "public"."profiles" FOR EACH ROW EXECUTE FUNCTION "public"."profiles_block_self_escalation"();



CREATE OR REPLACE TRIGGER "rev_block_cancelled" BEFORE INSERT OR UPDATE ON "public"."rev_checkins" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_cancelled"();



CREATE OR REPLACE TRIGGER "rev_block_cancelled" BEFORE UPDATE ON "public"."rev_goals" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_cancelled"();



CREATE OR REPLACE TRIGGER "rev_block_locked" BEFORE INSERT OR DELETE OR UPDATE ON "public"."rev_answers" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_locked"();



CREATE OR REPLACE TRIGGER "rev_block_locked" BEFORE INSERT OR DELETE OR UPDATE ON "public"."rev_comments" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_locked"();



CREATE OR REPLACE TRIGGER "rev_block_locked" BEFORE DELETE OR UPDATE ON "public"."rev_reviews" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_locked"();



CREATE OR REPLACE TRIGGER "rev_block_locked" BEFORE INSERT OR DELETE OR UPDATE ON "public"."rev_signoffs" FOR EACH ROW EXECUTE FUNCTION "public"."rev_block_locked"();



CREATE OR REPLACE TRIGGER "rev_dept_no_cycle" BEFORE INSERT OR UPDATE ON "public"."rev_departments" FOR EACH ROW EXECUTE FUNCTION "public"."rev_dept_no_cycle"();



CREATE OR REPLACE TRIGGER "rev_guard_dept" BEFORE INSERT OR UPDATE ON "public"."rev_participants" FOR EACH ROW EXECUTE FUNCTION "public"."rev_guard_participant_dept"();



CREATE OR REPLACE TRIGGER "rev_touch" BEFORE UPDATE ON "public"."rev_answers" FOR EACH ROW EXECUTE FUNCTION "public"."rev_touch_updated_at"();



CREATE OR REPLACE TRIGGER "rev_touch" BEFORE UPDATE ON "public"."rev_checkins" FOR EACH ROW EXECUTE FUNCTION "public"."rev_touch_updated_at"();



CREATE OR REPLACE TRIGGER "rev_touch" BEFORE UPDATE ON "public"."rev_comments" FOR EACH ROW EXECUTE FUNCTION "public"."rev_touch_updated_at"();



CREATE OR REPLACE TRIGGER "rev_touch" BEFORE UPDATE ON "public"."rev_goals" FOR EACH ROW EXECUTE FUNCTION "public"."rev_touch_updated_at"();



CREATE OR REPLACE TRIGGER "rev_touch" BEFORE UPDATE ON "public"."rev_templates" FOR EACH ROW EXECUTE FUNCTION "public"."rev_touch_updated_at"();



CREATE OR REPLACE TRIGGER "rev_validate" BEFORE INSERT OR UPDATE ON "public"."rev_comments" FOR EACH ROW EXECUTE FUNCTION "public"."rev_validate_comment"();



CREATE OR REPLACE TRIGGER "subscriptions_flag_renewal_on_suite_key_change" BEFORE UPDATE OF "suite_key" ON "public"."subscriptions" FOR EACH ROW EXECUTE FUNCTION "public"."flag_renewal_on_suite_key_change"();



CREATE OR REPLACE TRIGGER "subscriptions_normalize_fy" BEFORE INSERT ON "public"."subscriptions" FOR EACH ROW EXECUTE FUNCTION "public"."normalize_subscription_fy"();



ALTER TABLE ONLY "finance"."attachments"
    ADD CONSTRAINT "attachments_request_id_fkey" FOREIGN KEY ("request_id") REFERENCES "finance"."requests"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."finance_permissions"
    ADD CONSTRAINT "finance_permissions_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."finance_permissions"
    ADD CONSTRAINT "finance_permissions_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "finance"."notification_outbox"
    ADD CONSTRAINT "notification_outbox_request_id_fkey" FOREIGN KEY ("request_id") REFERENCES "finance"."requests"("id");



ALTER TABLE ONLY "finance"."org_watchers"
    ADD CONSTRAINT "org_watchers_sco_code_fkey" FOREIGN KEY ("sco_code") REFERENCES "finance"."sco_config"("sco_code") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."request_gl_lines"
    ADD CONSTRAINT "request_gl_lines_request_id_fkey" FOREIGN KEY ("request_id") REFERENCES "finance"."requests"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."requests"
    ADD CONSTRAINT "requests_sco_code_fkey" FOREIGN KEY ("sco_code") REFERENCES "finance"."sco_config"("sco_code");



ALTER TABLE ONLY "finance"."sco_approvers"
    ADD CONSTRAINT "sco_approvers_sco_code_fkey" FOREIGN KEY ("sco_code") REFERENCES "finance"."sco_config"("sco_code") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."user_sco_assignments"
    ADD CONSTRAINT "user_sco_assignments_sco_code_fkey" FOREIGN KEY ("sco_code") REFERENCES "finance"."sco_config"("sco_code") ON DELETE CASCADE;



ALTER TABLE ONLY "finance"."watchers"
    ADD CONSTRAINT "watchers_request_id_fkey" FOREIGN KEY ("request_id") REFERENCES "finance"."requests"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."agent_desks"
    ADD CONSTRAINT "agent_desks_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."agent_desks"
    ADD CONSTRAINT "agent_desks_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."corpus_proposals"
    ADD CONSTRAINT "corpus_proposals_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."corpus_proposals"
    ADD CONSTRAINT "corpus_proposals_proposed_by_fkey" FOREIGN KEY ("proposed_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."corpus_proposals"
    ADD CONSTRAINT "corpus_proposals_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."desk_addresses"
    ADD CONSTRAINT "desk_addresses_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_kb_cache"
    ADD CONSTRAINT "desk_kb_cache_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_kb_sources"
    ADD CONSTRAINT "desk_kb_sources_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_kb_sources"
    ADD CONSTRAINT "desk_kb_sources_source_desk_id_fkey" FOREIGN KEY ("source_desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_mailboxes"
    ADD CONSTRAINT "desk_mailboxes_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_role_events"
    ADD CONSTRAINT "desk_role_events_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."desk_role_events"
    ADD CONSTRAINT "desk_role_events_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_role_events"
    ADD CONSTRAINT "desk_role_events_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."desk_settings"
    ADD CONSTRAINT "desk_settings_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ingest_log"
    ADD CONSTRAINT "ingest_log_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "helpdesk"."kb_article_images"
    ADD CONSTRAINT "kb_article_images_article_id_fkey" FOREIGN KEY ("article_id") REFERENCES "helpdesk"."kb_articles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."kb_articles"
    ADD CONSTRAINT "kb_articles_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."requesters"
    ADD CONSTRAINT "requesters_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "helpdesk"."saved_searches"
    ADD CONSTRAINT "saved_searches_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."saved_searches"
    ADD CONSTRAINT "saved_searches_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."super_admins"
    ADD CONSTRAINT "super_admins_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_attachments"
    ADD CONSTRAINT "ticket_attachments_message_id_fkey" FOREIGN KEY ("message_id") REFERENCES "helpdesk"."ticket_messages"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_attachments"
    ADD CONSTRAINT "ticket_attachments_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_desk_access"
    ADD CONSTRAINT "ticket_desk_access_desk_id_fkey" FOREIGN KEY ("desk_id") REFERENCES "helpdesk"."desks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_desk_access"
    ADD CONSTRAINT "ticket_desk_access_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_drafts"
    ADD CONSTRAINT "ticket_drafts_outcome_by_fkey" FOREIGN KEY ("outcome_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."ticket_drafts"
    ADD CONSTRAINT "ticket_drafts_sent_message_id_fkey" FOREIGN KEY ("sent_message_id") REFERENCES "helpdesk"."ticket_messages"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "helpdesk"."ticket_drafts"
    ADD CONSTRAINT "ticket_drafts_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_events"
    ADD CONSTRAINT "ticket_events_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."ticket_events"
    ADD CONSTRAINT "ticket_events_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_links"
    ADD CONSTRAINT "ticket_links_linked_ticket_id_fkey" FOREIGN KEY ("linked_ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_links"
    ADD CONSTRAINT "ticket_links_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_messages"
    ADD CONSTRAINT "ticket_messages_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."ticket_messages"
    ADD CONSTRAINT "ticket_messages_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."ticket_participants"
    ADD CONSTRAINT "ticket_participants_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."ticket_participants"
    ADD CONSTRAINT "ticket_participants_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "helpdesk"."tickets"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_assignee_profile_id_fkey" FOREIGN KEY ("assignee_profile_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_current_desk_id_fkey" FOREIGN KEY ("current_desk_id") REFERENCES "helpdesk"."desks"("id");



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_merged_into_ticket_id_fkey" FOREIGN KEY ("merged_into_ticket_id") REFERENCES "helpdesk"."tickets"("id");



ALTER TABLE ONLY "helpdesk"."tickets"
    ADD CONSTRAINT "tickets_requester_id_fkey" FOREIGN KEY ("requester_id") REFERENCES "helpdesk"."requesters"("id");



ALTER TABLE ONLY "public"."area_discounts"
    ADD CONSTRAINT "area_discounts_license_id_fkey" FOREIGN KEY ("license_id") REFERENCES "public"."licenses"("id");



ALTER TABLE ONLY "public"."audit_log"
    ADD CONSTRAINT "audit_log_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "public"."subscriptions"("id");



ALTER TABLE ONLY "public"."contract_access"
    ADD CONSTRAINT "contract_access_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_access"
    ADD CONSTRAINT "contract_access_granted_by_fkey" FOREIGN KEY ("granted_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_access"
    ADD CONSTRAINT "contract_access_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_administrators"
    ADD CONSTRAINT "contract_administrators_added_by_fkey" FOREIGN KEY ("added_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_administrators"
    ADD CONSTRAINT "contract_administrators_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_administrators"
    ADD CONSTRAINT "contract_administrators_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_decisions"
    ADD CONSTRAINT "contract_decisions_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_decisions"
    ADD CONSTRAINT "contract_decisions_decided_by_fkey" FOREIGN KEY ("decided_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_documents"
    ADD CONSTRAINT "contract_documents_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id");



ALTER TABLE ONLY "public"."contract_documents"
    ADD CONSTRAINT "contract_documents_uploaded_by_fkey" FOREIGN KEY ("uploaded_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_links"
    ADD CONSTRAINT "contract_links_added_by_fkey" FOREIGN KEY ("added_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_links"
    ADD CONSTRAINT "contract_links_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_milestones"
    ADD CONSTRAINT "contract_milestones_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_reminder_log"
    ADD CONSTRAINT "contract_reminder_log_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_reminder_log"
    ADD CONSTRAINT "contract_reminder_log_milestone_id_fkey" FOREIGN KEY ("milestone_id") REFERENCES "public"."contract_milestones"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_roles"
    ADD CONSTRAINT "contract_roles_granted_by_fkey" FOREIGN KEY ("granted_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contract_roles"
    ADD CONSTRAINT "contract_roles_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_signatories"
    ADD CONSTRAINT "contract_signatories_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."contracts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."contract_signatories"
    ADD CONSTRAINT "contract_signatories_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_amends_id_fkey" FOREIGN KEY ("amends_id") REFERENCES "public"."contracts"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_backup_owner_id_fkey" FOREIGN KEY ("backup_owner_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_counterparty_id_fkey" FOREIGN KEY ("counterparty_id") REFERENCES "public"."contract_counterparties"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_no_original_exception_set_by_fkey" FOREIGN KEY ("no_original_exception_set_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_superseded_by_id_fkey" FOREIGN KEY ("superseded_by_id") REFERENCES "public"."contracts"("id");



ALTER TABLE ONLY "public"."contracts"
    ADD CONSTRAINT "contracts_type_id_fkey" FOREIGN KEY ("type_id") REFERENCES "public"."contract_types"("id");



ALTER TABLE ONLY "public"."department_approvals"
    ADD CONSTRAINT "department_approvals_license_id_fkey" FOREIGN KEY ("license_id") REFERENCES "public"."licenses"("id");



ALTER TABLE ONLY "public"."email_log"
    ADD CONSTRAINT "email_log_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "public"."subscriptions"("id");



ALTER TABLE ONLY "public"."licenses"
    ADD CONSTRAINT "licenses_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."linked_accounts"
    ADD CONSTRAINT "linked_accounts_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profile_link_tokens"
    ADD CONSTRAINT "profile_link_tokens_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."provisioning_log"
    ADD CONSTRAINT "provisioning_log_license_id_fkey" FOREIGN KEY ("license_id") REFERENCES "public"."licenses"("id");



ALTER TABLE ONLY "public"."renewals"
    ADD CONSTRAINT "renewals_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "public"."subscriptions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rev_answers"
    ADD CONSTRAINT "rev_answers_review_id_fkey" FOREIGN KEY ("review_id") REFERENCES "public"."rev_reviews"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rev_checkins"
    ADD CONSTRAINT "rev_checkins_goal_id_fkey" FOREIGN KEY ("goal_id") REFERENCES "public"."rev_goals"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rev_comments"
    ADD CONSTRAINT "rev_comments_review_id_fkey" FOREIGN KEY ("review_id") REFERENCES "public"."rev_reviews"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rev_departments"
    ADD CONSTRAINT "rev_departments_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "public"."rev_departments"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."rev_launches"
    ADD CONSTRAINT "rev_launches_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."rev_departments"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."rev_participants"
    ADD CONSTRAINT "rev_participants_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."rev_departments"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."rev_questions"
    ADD CONSTRAINT "rev_questions_template_id_fkey" FOREIGN KEY ("template_id") REFERENCES "public"."rev_templates"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rev_reminder_log"
    ADD CONSTRAINT "rev_reminder_log_launch_id_fkey" FOREIGN KEY ("launch_id") REFERENCES "public"."rev_launches"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."rev_reviews"
    ADD CONSTRAINT "rev_reviews_template_id_fkey" FOREIGN KEY ("template_id") REFERENCES "public"."rev_templates"("id");



ALTER TABLE ONLY "public"."rev_signoffs"
    ADD CONSTRAINT "rev_signoffs_review_id_fkey" FOREIGN KEY ("review_id") REFERENCES "public"."rev_reviews"("id");



ALTER TABLE ONLY "public"."rev_super_admins"
    ADD CONSTRAINT "rev_super_admins_email_fkey" FOREIGN KEY ("email") REFERENCES "public"."rev_admins"("email") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_license_id_fkey" FOREIGN KEY ("license_id") REFERENCES "public"."licenses"("id");



ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_suite_key_fkey" FOREIGN KEY ("suite_key") REFERENCES "public"."suite_keys"("suite_key");



ALTER TABLE "dashboard"."helpdesk_daily" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "dashboard"."license_daily" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "dashboard"."sco_ou" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "dashboard"."viewers" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "viewers read" ON "dashboard"."helpdesk_daily" FOR SELECT TO "authenticated" USING ("dashboard"."is_viewer"());



CREATE POLICY "viewers read" ON "dashboard"."license_daily" FOR SELECT TO "authenticated" USING ("dashboard"."is_viewer"());



CREATE POLICY "viewers read" ON "dashboard"."sco_ou" FOR SELECT TO "authenticated" USING ("dashboard"."is_viewer"());



CREATE POLICY "viewers read" ON "dashboard"."workspace_metric_daily" FOR SELECT TO "authenticated" USING ("dashboard"."is_viewer"());



ALTER TABLE "dashboard"."workspace_metric_daily" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."app_config" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."attachments" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."email_log" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."finance_pending_permissions" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."finance_permissions" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."gl_codes" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."notification_outbox" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."org_watchers" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."purge_log" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."request_events" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."requests" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."sco_approvers" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."sco_config" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."settings" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."storage_purge_queue" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."user_sco_assignments" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "finance"."watchers" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "helpdesk"."agent_desks" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "agent_desks_select" ON "helpdesk"."agent_desks" FOR SELECT TO "authenticated" USING ((("profile_id" = "public"."current_profile_id"()) OR "helpdesk"."is_desk_agent"("desk_id")));



ALTER TABLE "helpdesk"."corpus_proposals" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "corpus_proposals_select" ON "helpdesk"."corpus_proposals" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



ALTER TABLE "helpdesk"."desk_addresses" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_addresses_delete" ON "helpdesk"."desk_addresses" FOR DELETE TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id"));



CREATE POLICY "desk_addresses_insert" ON "helpdesk"."desk_addresses" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."is_desk_admin"("desk_id"));



CREATE POLICY "desk_addresses_select" ON "helpdesk"."desk_addresses" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



CREATE POLICY "desk_addresses_update" ON "helpdesk"."desk_addresses" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id")) WITH CHECK ("helpdesk"."is_desk_admin"("desk_id"));



ALTER TABLE "helpdesk"."desk_kb_cache" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_kb_cache_select" ON "helpdesk"."desk_kb_cache" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



ALTER TABLE "helpdesk"."desk_kb_sources" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_kb_sources_delete" ON "helpdesk"."desk_kb_sources" FOR DELETE TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id"));



CREATE POLICY "desk_kb_sources_insert" ON "helpdesk"."desk_kb_sources" FOR INSERT TO "authenticated" WITH CHECK (("helpdesk"."is_desk_admin"("desk_id") AND "helpdesk"."desk_kb_is_shared"("source_desk_id")));



CREATE POLICY "desk_kb_sources_select" ON "helpdesk"."desk_kb_sources" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



CREATE POLICY "desk_kb_sources_update" ON "helpdesk"."desk_kb_sources" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id")) WITH CHECK (("helpdesk"."is_desk_admin"("desk_id") AND "helpdesk"."desk_kb_is_shared"("source_desk_id")));



ALTER TABLE "helpdesk"."desk_mailboxes" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_mailboxes_all" ON "helpdesk"."desk_mailboxes" TO "authenticated" USING ("helpdesk"."is_super_admin"()) WITH CHECK ("helpdesk"."is_super_admin"());



ALTER TABLE "helpdesk"."desk_role_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_role_events_select" ON "helpdesk"."desk_role_events" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id"));



ALTER TABLE "helpdesk"."desk_settings" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desk_settings_insert" ON "helpdesk"."desk_settings" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."is_desk_admin"("desk_id"));



CREATE POLICY "desk_settings_select" ON "helpdesk"."desk_settings" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



CREATE POLICY "desk_settings_update" ON "helpdesk"."desk_settings" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_desk_admin"("desk_id")) WITH CHECK ("helpdesk"."is_desk_admin"("desk_id"));



ALTER TABLE "helpdesk"."desks" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "desks_delete" ON "helpdesk"."desks" FOR DELETE TO "authenticated" USING ("helpdesk"."is_super_admin"());



CREATE POLICY "desks_insert" ON "helpdesk"."desks" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."is_super_admin"());



CREATE POLICY "desks_select" ON "helpdesk"."desks" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "desks_update" ON "helpdesk"."desks" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_desk_admin"("id")) WITH CHECK ("helpdesk"."is_desk_admin"("id"));



ALTER TABLE "helpdesk"."global_settings" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "global_settings_select" ON "helpdesk"."global_settings" FOR SELECT TO "authenticated" USING ("helpdesk"."is_super_admin"());



CREATE POLICY "global_settings_update" ON "helpdesk"."global_settings" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_super_admin"()) WITH CHECK ("helpdesk"."is_super_admin"());



ALTER TABLE "helpdesk"."ingest_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ingest_log_select" ON "helpdesk"."ingest_log" FOR SELECT TO "authenticated" USING ("helpdesk"."is_super_admin"());



ALTER TABLE "helpdesk"."ingest_runs" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ingest_runs_select" ON "helpdesk"."ingest_runs" FOR SELECT TO "authenticated" USING ("helpdesk"."is_super_admin"());



ALTER TABLE "helpdesk"."kb_article_images" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "kb_article_images_select" ON "helpdesk"."kb_article_images" FOR SELECT TO "authenticated", "anon" USING ((EXISTS ( SELECT 1
   FROM "helpdesk"."kb_articles" "a"
  WHERE ("a"."id" = "kb_article_images"."article_id"))));



ALTER TABLE "helpdesk"."kb_articles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "kb_articles_select" ON "helpdesk"."kb_articles" FOR SELECT TO "authenticated" USING (("helpdesk"."is_desk_agent"("desk_id") OR ((NOT "is_draft") AND (NOT "archived") AND "helpdesk"."kb_can_read_tier"("desk_id", "tier"))));



CREATE POLICY "kb_articles_select_anon" ON "helpdesk"."kb_articles" FOR SELECT TO "anon" USING ((("tier" = 'public'::"text") AND (NOT "is_draft") AND (NOT "archived")));



ALTER TABLE "helpdesk"."kb_cache" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "kb_cache_select" ON "helpdesk"."kb_cache" FOR SELECT TO "authenticated" USING ("helpdesk"."is_super_admin"());



ALTER TABLE "helpdesk"."requesters" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "requesters_insert" ON "helpdesk"."requesters" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."is_any_agent"());



CREATE POLICY "requesters_select" ON "helpdesk"."requesters" FOR SELECT TO "authenticated" USING (("helpdesk"."is_any_agent"() OR ("profile_id" = "public"."current_profile_id"())));



CREATE POLICY "requesters_update" ON "helpdesk"."requesters" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_any_agent"()) WITH CHECK ("helpdesk"."is_any_agent"());



ALTER TABLE "helpdesk"."saved_searches" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "saved_searches_delete" ON "helpdesk"."saved_searches" FOR DELETE TO "authenticated" USING (("profile_id" = "public"."current_profile_id"()));



CREATE POLICY "saved_searches_insert" ON "helpdesk"."saved_searches" FOR INSERT TO "authenticated" WITH CHECK ((("profile_id" = "public"."current_profile_id"()) AND "helpdesk"."is_desk_agent"("desk_id")));



CREATE POLICY "saved_searches_select" ON "helpdesk"."saved_searches" FOR SELECT TO "authenticated" USING (("profile_id" = "public"."current_profile_id"()));



ALTER TABLE "helpdesk"."super_admins" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "super_admins_select" ON "helpdesk"."super_admins" FOR SELECT TO "authenticated" USING ((("profile_id" = "public"."current_profile_id"()) OR "helpdesk"."is_super_admin"()));



ALTER TABLE "helpdesk"."ticket_attachments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_attachments_select" ON "helpdesk"."ticket_attachments" FOR SELECT TO "authenticated" USING (("helpdesk"."is_ticket_staff"("ticket_id") OR ("helpdesk"."is_ticket_reporter"("ticket_id") AND (EXISTS ( SELECT 1
   FROM "helpdesk"."ticket_messages" "m"
  WHERE (("m"."id" = "ticket_attachments"."message_id") AND (NOT "m"."internal")))))));



ALTER TABLE "helpdesk"."ticket_desk_access" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_desk_access_select" ON "helpdesk"."ticket_desk_access" FOR SELECT TO "authenticated" USING ("helpdesk"."is_desk_agent"("desk_id"));



ALTER TABLE "helpdesk"."ticket_drafts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_drafts_select" ON "helpdesk"."ticket_drafts" FOR SELECT TO "authenticated" USING ("helpdesk"."is_ticket_staff"("ticket_id"));



CREATE POLICY "ticket_drafts_update" ON "helpdesk"."ticket_drafts" FOR UPDATE TO "authenticated" USING ("helpdesk"."is_ticket_staff"("ticket_id")) WITH CHECK ("helpdesk"."is_ticket_staff"("ticket_id"));



ALTER TABLE "helpdesk"."ticket_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_events_select" ON "helpdesk"."ticket_events" FOR SELECT TO "authenticated" USING ("helpdesk"."is_ticket_staff"("ticket_id"));



ALTER TABLE "helpdesk"."ticket_links" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_links_delete" ON "helpdesk"."ticket_links" FOR DELETE TO "authenticated" USING ("helpdesk"."can_work_ticket"("ticket_id"));



CREATE POLICY "ticket_links_insert" ON "helpdesk"."ticket_links" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."can_work_ticket"("ticket_id"));



CREATE POLICY "ticket_links_select" ON "helpdesk"."ticket_links" FOR SELECT TO "authenticated" USING ("helpdesk"."is_ticket_staff"("ticket_id"));



ALTER TABLE "helpdesk"."ticket_messages" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_messages_insert" ON "helpdesk"."ticket_messages" FOR INSERT TO "authenticated" WITH CHECK (("helpdesk"."can_work_ticket"("ticket_id") AND ("direction" = 'outbound'::"text") AND ("profile_id" = "public"."current_profile_id"())));



CREATE POLICY "ticket_messages_select" ON "helpdesk"."ticket_messages" FOR SELECT TO "authenticated" USING (("helpdesk"."is_ticket_staff"("ticket_id") OR ("helpdesk"."is_ticket_reporter"("ticket_id") AND (NOT "internal"))));



ALTER TABLE "helpdesk"."ticket_participants" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ticket_participants_delete" ON "helpdesk"."ticket_participants" FOR DELETE TO "authenticated" USING ("helpdesk"."can_work_ticket"("ticket_id"));



CREATE POLICY "ticket_participants_insert" ON "helpdesk"."ticket_participants" FOR INSERT TO "authenticated" WITH CHECK ("helpdesk"."can_work_ticket"("ticket_id"));



CREATE POLICY "ticket_participants_select" ON "helpdesk"."ticket_participants" FOR SELECT TO "authenticated" USING ("helpdesk"."is_ticket_staff"("ticket_id"));



ALTER TABLE "helpdesk"."tickets" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "tickets_select" ON "helpdesk"."tickets" FOR SELECT TO "authenticated" USING (("helpdesk"."is_ticket_staff"("id") OR "helpdesk"."is_ticket_reporter"("id")));



CREATE POLICY "tickets_update" ON "helpdesk"."tickets" FOR UPDATE TO "authenticated" USING ("helpdesk"."can_work_ticket"("id")) WITH CHECK ("helpdesk"."is_desk_agent"("current_desk_id"));



ALTER TABLE "public"."announcements" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "announcements: admin write" ON "public"."announcements" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



CREATE POLICY "announcements: read enabled or admin" ON "public"."announcements" FOR SELECT USING (("enabled" OR "public"."is_admin"()));



ALTER TABLE "public"."area_discounts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "area_discounts: admin only" ON "public"."area_discounts" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



ALTER TABLE "public"."audit_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "audit_log: admin read all" ON "public"."audit_log" FOR SELECT USING ("public"."is_admin"());



CREATE POLICY "audit_log: suite key owner read own" ON "public"."audit_log" FOR SELECT USING ((("suite_key" IS NOT NULL) AND "public"."is_suite_key_owner"("suite_key")));



CREATE POLICY "audit_log: user read own" ON "public"."audit_log" FOR SELECT USING (("user_email" = "public"."current_profile_email"()));



ALTER TABLE "public"."contract_access" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_access: edit" ON "public"."contract_access" USING ("public"."contract_can_edit"("contract_id")) WITH CHECK ("public"."contract_can_edit"("contract_id"));



CREATE POLICY "contract_access: view" ON "public"."contract_access" FOR SELECT USING (("public"."contract_can_edit"("contract_id") OR ("profile_id" = "public"."current_profile_id"())));



ALTER TABLE "public"."contract_administrators" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_administrators: edit" ON "public"."contract_administrators" USING ("public"."contract_can_edit"("contract_id")) WITH CHECK ("public"."contract_can_edit"("contract_id"));



CREATE POLICY "contract_administrators: view" ON "public"."contract_administrators" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_audit_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_audit_log: admin/auditor read" ON "public"."contract_audit_log" FOR SELECT USING ("public"."contract_is_admin_or_auditor"());



ALTER TABLE "public"."contract_counterparties" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_counterparties: add" ON "public"."contract_counterparties" FOR INSERT WITH CHECK ("public"."contract_can_add"());



CREATE POLICY "contract_counterparties: admin update" ON "public"."contract_counterparties" FOR UPDATE USING ("public"."contract_is_admin"()) WITH CHECK ("public"."contract_is_admin"());



CREATE POLICY "contract_counterparties: read" ON "public"."contract_counterparties" FOR SELECT USING (("public"."contract_current_role"() IS NOT NULL));



ALTER TABLE "public"."contract_decisions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_decisions: record" ON "public"."contract_decisions" FOR INSERT WITH CHECK (("public"."contract_can_edit"("contract_id") AND ("decided_by" = "public"."current_profile_id"())));



CREATE POLICY "contract_decisions: view" ON "public"."contract_decisions" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_departments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_departments: admin write" ON "public"."contract_departments" USING ("public"."contract_is_admin"()) WITH CHECK ("public"."contract_is_admin"());



CREATE POLICY "contract_departments: read" ON "public"."contract_departments" FOR SELECT USING (("public"."contract_current_role"() IS NOT NULL));



ALTER TABLE "public"."contract_documents" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_documents: view" ON "public"."contract_documents" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_links" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_links: edit" ON "public"."contract_links" USING ("public"."contract_can_edit"("contract_id")) WITH CHECK ("public"."contract_can_edit"("contract_id"));



CREATE POLICY "contract_links: view" ON "public"."contract_links" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_milestones" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_milestones: edit" ON "public"."contract_milestones" USING ("public"."contract_can_edit"("contract_id")) WITH CHECK ("public"."contract_can_edit"("contract_id"));



CREATE POLICY "contract_milestones: view" ON "public"."contract_milestones" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_reminder_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_reminder_log: admin/auditor read" ON "public"."contract_reminder_log" FOR SELECT USING ("public"."contract_is_admin_or_auditor"());



ALTER TABLE "public"."contract_roles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_roles: admin write" ON "public"."contract_roles" USING ("public"."contract_is_admin"()) WITH CHECK ("public"."contract_is_admin"());



CREATE POLICY "contract_roles: read own or admin" ON "public"."contract_roles" FOR SELECT USING ((("profile_id" = "public"."current_profile_id"()) OR "public"."contract_is_admin"()));



ALTER TABLE "public"."contract_settings" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_settings: admin write" ON "public"."contract_settings" USING ("public"."contract_is_admin"()) WITH CHECK ("public"."contract_is_admin"());



CREATE POLICY "contract_settings: read" ON "public"."contract_settings" FOR SELECT USING (("public"."contract_current_role"() IS NOT NULL));



ALTER TABLE "public"."contract_signatories" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_signatories: edit" ON "public"."contract_signatories" USING ("public"."contract_can_edit"("contract_id")) WITH CHECK ("public"."contract_can_edit"("contract_id"));



CREATE POLICY "contract_signatories: view" ON "public"."contract_signatories" FOR SELECT USING ("public"."contract_can_view"("contract_id"));



ALTER TABLE "public"."contract_types" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contract_types: admin write" ON "public"."contract_types" USING ("public"."contract_is_admin"()) WITH CHECK ("public"."contract_is_admin"());



CREATE POLICY "contract_types: read" ON "public"."contract_types" FOR SELECT USING (("public"."contract_current_role"() IS NOT NULL));



ALTER TABLE "public"."contracts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "contracts: add" ON "public"."contracts" FOR INSERT WITH CHECK (("public"."contract_is_admin"() OR ("public"."contract_can_add"() AND (("owner_id" = "public"."current_profile_id"()) OR ("backup_owner_id" = "public"."current_profile_id"())))));



CREATE POLICY "contracts: edit" ON "public"."contracts" FOR UPDATE USING ("public"."contract_can_edit"("id")) WITH CHECK ("public"."contract_can_edit"("id"));



CREATE POLICY "contracts: view" ON "public"."contracts" FOR SELECT USING ((("owner_id" = "public"."current_profile_id"()) OR ("backup_owner_id" = "public"."current_profile_id"()) OR "public"."contract_is_admin_or_auditor"() OR "public"."contract_can_view"("id")));



ALTER TABLE "public"."corpus_documents" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."department_approvals" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "department_approvals: admin only" ON "public"."department_approvals" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



ALTER TABLE "public"."email_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "email_log: admin read" ON "public"."email_log" FOR SELECT USING ("public"."is_admin"());



ALTER TABLE "public"."group_memberships" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "group_memberships: admin read" ON "public"."group_memberships" FOR SELECT USING ("public"."is_admin"());



ALTER TABLE "public"."licenses" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "licenses: admin write" ON "public"."licenses" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



CREATE POLICY "licenses: read active, or own scope" ON "public"."licenses" FOR SELECT USING (("active" OR "public"."is_admin"() OR ("public"."current_profile_email"() = ANY ("service_manager_emails"))));



CREATE POLICY "link_tokens: own insert" ON "public"."profile_link_tokens" FOR INSERT WITH CHECK (("profile_id" = "public"."current_profile_id"()));



CREATE POLICY "link_tokens: own read" ON "public"."profile_link_tokens" FOR SELECT USING (("profile_id" = "public"."current_profile_id"()));



ALTER TABLE "public"."linked_accounts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "linked_accounts: admin update" ON "public"."linked_accounts" FOR UPDATE USING (("public"."get_profile_role"() = 'admin'::"public"."user_role"));



CREATE POLICY "linked_accounts: own read" ON "public"."linked_accounts" FOR SELECT USING ((("profile_id" = "public"."current_profile_id"()) OR ("public"."get_profile_role"() = 'admin'::"public"."user_role")));



ALTER TABLE "public"."ministry_ids" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ministry_ids: own or admin read" ON "public"."ministry_ids" FOR SELECT USING ((("email" = "public"."current_profile_email"()) OR "public"."is_admin"()));



ALTER TABLE "public"."profile_link_tokens" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "profiles read corpus" ON "public"."corpus_documents" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "profiles: own read" ON "public"."profiles" FOR SELECT USING ((("id" = "public"."current_profile_id"()) OR ("public"."get_profile_role"() = 'admin'::"public"."user_role")));



CREATE POLICY "profiles: own update" ON "public"."profiles" FOR UPDATE USING (("id" = "public"."current_profile_id"())) WITH CHECK ((("id" = "public"."current_profile_id"()) AND ("role" = "public"."get_profile_role"())));



ALTER TABLE "public"."provisioning_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "provisioning_log: admin read" ON "public"."provisioning_log" FOR SELECT USING ("public"."is_admin"());



ALTER TABLE "public"."renewals" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "renewals: read via subscription" ON "public"."renewals" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."subscriptions" "s"
  WHERE (("s"."id" = "renewals"."subscription_id") AND (("s"."user_email" = "public"."current_profile_email"()) OR "public"."is_admin"() OR (("s"."suite_key" IS NOT NULL) AND "public"."is_suite_key_owner"("s"."suite_key")))))));



ALTER TABLE "public"."rev_admins" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_admins: admin all" ON "public"."rev_admins" USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



ALTER TABLE "public"."rev_answers" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_answers: employee insert" ON "public"."rev_answers" FOR INSERT WITH CHECK ("public"."rev_can_edit_answers"("review_id"));



CREATE POLICY "rev_answers: employee update" ON "public"."rev_answers" FOR UPDATE USING ("public"."rev_can_edit_answers"("review_id")) WITH CHECK ("public"."rev_can_edit_answers"("review_id"));



CREATE POLICY "rev_answers: read" ON "public"."rev_answers" FOR SELECT USING ("public"."rev_can_read_review"("review_id"));



ALTER TABLE "public"."rev_checkins" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_checkins: insert own" ON "public"."rev_checkins" FOR INSERT WITH CHECK ((("owner_email" = "public"."rev_me"()) AND (EXISTS ( SELECT 1
   FROM "public"."rev_goals" "g"
  WHERE (("g"."id" = "rev_checkins"."goal_id") AND ("g"."owner_email" = "public"."rev_me"()))))));



CREATE POLICY "rev_checkins: read own or direct manager" ON "public"."rev_checkins" FOR SELECT USING ((("owner_email" = "public"."rev_me"()) OR "public"."rev_is_direct_manager_of"("owner_email")));



CREATE POLICY "rev_checkins: update own" ON "public"."rev_checkins" FOR UPDATE USING (("owner_email" = "public"."rev_me"())) WITH CHECK (("owner_email" = "public"."rev_me"()));



ALTER TABLE "public"."rev_comments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_comments: manager insert" ON "public"."rev_comments" FOR INSERT WITH CHECK (("public"."rev_can_comment"("review_id") AND ("author_email" = "public"."rev_me"())));



CREATE POLICY "rev_comments: manager update" ON "public"."rev_comments" FOR UPDATE USING ("public"."rev_can_comment"("review_id")) WITH CHECK (("public"."rev_can_comment"("review_id") AND ("author_email" = "public"."rev_me"())));



CREATE POLICY "rev_comments: read" ON "public"."rev_comments" FOR SELECT USING ("public"."rev_can_read_comments"("review_id"));



ALTER TABLE "public"."rev_departments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_departments: signed-in read" ON "public"."rev_departments" FOR SELECT USING (("public"."current_profile_email"() IS NOT NULL));



CREATE POLICY "rev_departments: super write" ON "public"."rev_departments" USING ("public"."rev_is_super_admin"()) WITH CHECK ("public"."rev_is_super_admin"());



ALTER TABLE "public"."rev_goals" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_goals: insert own" ON "public"."rev_goals" FOR INSERT WITH CHECK (("owner_email" = "public"."rev_me"()));



CREATE POLICY "rev_goals: read own or direct manager" ON "public"."rev_goals" FOR SELECT USING ((("owner_email" = "public"."rev_me"()) OR "public"."rev_is_direct_manager_of"("owner_email")));



CREATE POLICY "rev_goals: update own" ON "public"."rev_goals" FOR UPDATE USING (("owner_email" = "public"."rev_me"())) WITH CHECK (("owner_email" = "public"."rev_me"()));



ALTER TABLE "public"."rev_launches" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_launches: read" ON "public"."rev_launches" FOR SELECT USING (("public"."rev_is_admin"() OR ("launched_by" = "public"."rev_me"()) OR (("department_id" IS NOT NULL) AND ("public"."rev_heads_dept"("department_id") OR (EXISTS ( SELECT 1
   FROM "public"."rev_departments" "d"
  WHERE (("d"."id" IN ( SELECT "public"."rev_dept_subtree"("rev_launches"."department_id") AS "rev_dept_subtree")) AND ("d"."head_email" = "public"."rev_me"()))))))));



ALTER TABLE "public"."rev_participants" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_participants: admin all" ON "public"."rev_participants" USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



ALTER TABLE "public"."rev_questions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_questions: admin write" ON "public"."rev_questions" USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



CREATE POLICY "rev_questions: signed-in read" ON "public"."rev_questions" FOR SELECT USING (("public"."current_profile_id"() IS NOT NULL));



ALTER TABLE "public"."rev_reminder_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_reminder_log: admin read" ON "public"."rev_reminder_log" FOR SELECT USING ("public"."rev_is_admin"());



CREATE POLICY "rev_required: admin write" ON "public"."rev_required_reviews" USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



CREATE POLICY "rev_required: signed-in read" ON "public"."rev_required_reviews" FOR SELECT USING (("public"."current_profile_id"() IS NOT NULL));



ALTER TABLE "public"."rev_required_reviews" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rev_reviews" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_reviews: read" ON "public"."rev_reviews" FOR SELECT USING ("public"."rev_can_read_review"("id"));



ALTER TABLE "public"."rev_settings" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_settings: admin update" ON "public"."rev_settings" FOR UPDATE USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



CREATE POLICY "rev_settings: signed-in read" ON "public"."rev_settings" FOR SELECT USING (("public"."current_profile_id"() IS NOT NULL));



ALTER TABLE "public"."rev_signoffs" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_signoffs: read" ON "public"."rev_signoffs" FOR SELECT USING ("public"."rev_can_read_review"("review_id"));



ALTER TABLE "public"."rev_super_admins" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_super_admins: read" ON "public"."rev_super_admins" FOR SELECT USING ("public"."rev_is_admin"());



CREATE POLICY "rev_super_admins: super write" ON "public"."rev_super_admins" USING ("public"."rev_is_super_admin"()) WITH CHECK ("public"."rev_is_super_admin"());



ALTER TABLE "public"."rev_templates" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "rev_templates: admin write" ON "public"."rev_templates" USING ("public"."rev_is_admin"()) WITH CHECK ("public"."rev_is_admin"());



CREATE POLICY "rev_templates: signed-in read" ON "public"."rev_templates" FOR SELECT USING (("public"."current_profile_id"() IS NOT NULL));



ALTER TABLE "public"."sco_codes" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "sco_codes: admin only" ON "public"."sco_codes" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



ALTER TABLE "public"."subscriptions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "subscriptions: admin write" ON "public"."subscriptions" USING ("public"."is_admin"()) WITH CHECK ("public"."is_admin"());



CREATE POLICY "subscriptions: read own or authority" ON "public"."subscriptions" FOR SELECT USING ((("user_email" = "public"."current_profile_email"()) OR "public"."is_admin"() OR (("suite_key" IS NOT NULL) AND "public"."is_suite_key_owner"("suite_key")) OR (("ministry_id" IS NOT NULL) AND "public"."is_ministry_id_holder"("ministry_id")) OR "public"."is_service_manager_for"("license_id") OR ("lower"("user_email") IN ( SELECT "public"."get_report_emails"() AS "get_report_emails")) OR ("requested_by" = "public"."current_profile_id"()) OR ("pending_approver_email" = "public"."current_profile_email"())));



ALTER TABLE "public"."suite_keys" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "suite_keys: admin update" ON "public"."suite_keys" FOR UPDATE USING ("public"."is_admin"());



CREATE POLICY "suite_keys: admin write" ON "public"."suite_keys" FOR INSERT WITH CHECK ("public"."is_admin"());



CREATE POLICY "suite_keys: owner or admin read" ON "public"."suite_keys" FOR SELECT USING (("public"."is_suite_key_owner"("suite_key") OR "public"."is_admin"()));



ALTER TABLE "public"."suite_keys_current" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "suite_keys_current: admin read" ON "public"."suite_keys_current" FOR SELECT USING ("public"."is_admin"());



ALTER TABLE "public"."team_hierarchy_imports" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "team_hierarchy_imports: admin read" ON "public"."team_hierarchy_imports" FOR SELECT USING ("public"."is_admin"());





ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";





GRANT USAGE ON SCHEMA "dashboard" TO "anon";
GRANT USAGE ON SCHEMA "dashboard" TO "authenticated";
GRANT USAGE ON SCHEMA "dashboard" TO "service_role";



GRANT USAGE ON SCHEMA "finance" TO "authenticated";
GRANT USAGE ON SCHEMA "finance" TO "anon";
GRANT USAGE ON SCHEMA "finance" TO "service_role";



GRANT USAGE ON SCHEMA "helpdesk" TO "authenticated";
GRANT USAGE ON SCHEMA "helpdesk" TO "service_role";
GRANT USAGE ON SCHEMA "helpdesk" TO "anon";






GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



GRANT ALL ON FUNCTION "public"."citextin"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."citextin"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."citextin"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citextin"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."citextout"("public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citextout"("public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citextout"("public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citextout"("public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citextrecv"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."citextrecv"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."citextrecv"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citextrecv"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."citextsend"("public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citextsend"("public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citextsend"("public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citextsend"("public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_in"("cstring", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_in"("cstring", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_in"("cstring", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_in"("cstring", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_out"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_out"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_out"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_out"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_recv"("internal", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_recv"("internal", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_recv"("internal", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_recv"("internal", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_send"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_send"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_send"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_send"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_typmod_in"("cstring"[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_typmod_in"("cstring"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_typmod_in"("cstring"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_typmod_in"("cstring"[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_in"("cstring", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_in"("cstring", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_in"("cstring", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_in"("cstring", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_out"("public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_out"("public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_out"("public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_out"("public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_recv"("internal", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_recv"("internal", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_recv"("internal", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_recv"("internal", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_send"("public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_send"("public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_send"("public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_send"("public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_typmod_in"("cstring"[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_typmod_in"("cstring"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_typmod_in"("cstring"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_typmod_in"("cstring"[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_in"("cstring", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_in"("cstring", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_in"("cstring", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_in"("cstring", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_out"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_out"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_out"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_out"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_recv"("internal", "oid", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_recv"("internal", "oid", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_recv"("internal", "oid", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_recv"("internal", "oid", integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_send"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_send"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_send"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_send"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_typmod_in"("cstring"[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_typmod_in"("cstring"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_typmod_in"("cstring"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_typmod_in"("cstring"[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_halfvec"(real[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(real[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(real[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(real[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(real[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(real[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(real[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(real[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_vector"(real[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_vector"(real[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_vector"(real[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_vector"(real[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_halfvec"(double precision[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(double precision[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(double precision[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(double precision[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(double precision[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(double precision[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(double precision[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(double precision[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_vector"(double precision[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_vector"(double precision[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_vector"(double precision[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_vector"(double precision[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_halfvec"(integer[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(integer[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(integer[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(integer[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(integer[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(integer[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(integer[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(integer[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_vector"(integer[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_vector"(integer[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_vector"(integer[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_vector"(integer[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_halfvec"(numeric[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(numeric[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(numeric[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_halfvec"(numeric[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(numeric[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(numeric[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(numeric[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_sparsevec"(numeric[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."array_to_vector"(numeric[], integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."array_to_vector"(numeric[], integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."array_to_vector"(numeric[], integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."array_to_vector"(numeric[], integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."citext"(boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."citext"(boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."citext"(boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext"(boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."citext"(character) TO "postgres";
GRANT ALL ON FUNCTION "public"."citext"(character) TO "anon";
GRANT ALL ON FUNCTION "public"."citext"(character) TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext"(character) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_to_float4"("public"."halfvec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_to_float4"("public"."halfvec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_to_float4"("public"."halfvec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_to_float4"("public"."halfvec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec"("public"."halfvec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec"("public"."halfvec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec"("public"."halfvec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec"("public"."halfvec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_to_sparsevec"("public"."halfvec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_to_sparsevec"("public"."halfvec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_to_sparsevec"("public"."halfvec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_to_sparsevec"("public"."halfvec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_to_vector"("public"."halfvec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_to_vector"("public"."halfvec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_to_vector"("public"."halfvec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_to_vector"("public"."halfvec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."citext"("inet") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext"("inet") TO "anon";
GRANT ALL ON FUNCTION "public"."citext"("inet") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext"("inet") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_to_halfvec"("public"."sparsevec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_to_halfvec"("public"."sparsevec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_to_halfvec"("public"."sparsevec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_to_halfvec"("public"."sparsevec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec"("public"."sparsevec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec"("public"."sparsevec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec"("public"."sparsevec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec"("public"."sparsevec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_to_vector"("public"."sparsevec", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_to_vector"("public"."sparsevec", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_to_vector"("public"."sparsevec", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_to_vector"("public"."sparsevec", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_to_float4"("public"."vector", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_to_float4"("public"."vector", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_to_float4"("public"."vector", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_to_float4"("public"."vector", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_to_halfvec"("public"."vector", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_to_halfvec"("public"."vector", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_to_halfvec"("public"."vector", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_to_halfvec"("public"."vector", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_to_sparsevec"("public"."vector", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_to_sparsevec"("public"."vector", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_to_sparsevec"("public"."vector", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_to_sparsevec"("public"."vector", integer, boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector"("public"."vector", integer, boolean) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector"("public"."vector", integer, boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."vector"("public"."vector", integer, boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector"("public"."vector", integer, boolean) TO "service_role";
























REVOKE ALL ON FUNCTION "dashboard"."backfill_licenses"("p_from" "date", "p_to" "date") FROM PUBLIC;



GRANT ALL ON FUNCTION "dashboard"."helpdesk_by_desk"("p_to" "date", "p_ous" "text"[]) TO "authenticated";



GRANT ALL ON FUNCTION "dashboard"."helpdesk_series"("p_from" "date", "p_to" "date", "p_ous" "text"[]) TO "authenticated";



REVOKE ALL ON FUNCTION "dashboard"."is_viewer"() FROM PUBLIC;
GRANT ALL ON FUNCTION "dashboard"."is_viewer"() TO "authenticated";



GRANT ALL ON FUNCTION "dashboard"."license_latest"("p_to" "date", "p_ous" "text"[]) TO "authenticated";



GRANT ALL ON FUNCTION "dashboard"."license_series"("p_from" "date", "p_to" "date", "p_ous" "text"[], "p_top" integer) TO "authenticated";



REVOKE ALL ON FUNCTION "dashboard"."snapshot_helpdesk"("p_day" "date") FROM PUBLIC;



REVOKE ALL ON FUNCTION "dashboard"."snapshot_licenses"("p_day" "date") FROM PUBLIC;






















































































































































REVOKE ALL ON FUNCTION "finance"."_append_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_metadata" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_append_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_metadata" "jsonb") TO "service_role";



GRANT ALL ON SEQUENCE "finance"."request_id_seq" TO "service_role";



GRANT ALL ON TABLE "finance"."requests" TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_approver_still_eligible"("r" "finance"."requests") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_approver_still_eligible"("r" "finance"."requests") TO "service_role";



GRANT ALL ON FUNCTION "finance"."_build_notification"("r" "finance"."requests", "p_app_name" "text", "p_app_url" "text", "p_email" "public"."citext", "p_subject" "text", "p_heading" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_assignee_name" "text", "p_footer" "text", "p_urgent" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_can_view_request"("r" "finance"."requests", "p_email" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_can_view_request"("r" "finance"."requests", "p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."_canonical_event_text"("p_request_id" "text", "p_actor_email" "public"."citext", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_prev_hash" "bytea") TO "service_role";



GRANT ALL ON FUNCTION "finance"."_check_gl_lines_sum"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."_display_name"("p_email" "public"."citext", "p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."_enforce_wycliffe_guard"() TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_enqueue_notifications"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_enqueue_notifications"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_is_current_approver"("r" "finance"."requests", "p_email" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_is_current_approver"("r" "finance"."requests", "p_email" "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_mask_value"("v" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_mask_value"("v" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_request_to_jsonb"("r" "finance"."requests", "p_email" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_request_to_jsonb"("r" "finance"."requests", "p_email" "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."_unmask_allowed"("r" "finance"."requests", "p_email" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."_unmask_allowed"("r" "finance"."requests", "p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."add_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_is_proof_of_payment" boolean) TO "service_role";



GRANT ALL ON FUNCTION "finance"."add_comment"("p_request_id" "text", "p_text" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."add_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_activate_profile"("p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_add_org_watcher"("p_sco_code" "text", "p_email" "public"."citext", "p_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_bulk_import_gl_codes"("p_rows" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_bulk_import_sco_approvers"("p_rows" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_bulk_import_user_assignments"("p_rows" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_delete_gl_code"("p_gl_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_delete_sco"("p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_delete_user_assignment"("p_email" "public"."citext", "p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_audit_log"("p_limit" integer, "p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_gl_codes"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_notification_queue_status"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_org_watchers"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_pending_roles"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_profiles"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_purge_log"("p_limit" integer) TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_sco_config"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_settings"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_get_user_assignments"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_import_attachment"("p_request_id" "text", "p_storage_path" "text", "p_original_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_uploaded_by" "public"."citext", "p_uploaded_at" timestamp with time zone) TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_import_event"("p_request_id" "text", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_action" "finance"."event_action", "p_from_status" "finance"."request_status", "p_to_status" "finance"."request_status", "p_step_number" smallint, "p_comments" "text", "p_occurred_at" timestamp with time zone, "p_metadata" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_import_request"("p_id" "text", "p_fields" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_import_watcher"("p_request_id" "text", "p_email" "public"."citext", "p_added_by" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_remove_org_watcher"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_request_edit"("p_request_id" "text", "p_reason" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_run_purge"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_save_gl_code"("p_gl_code" "text", "p_description" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_save_sco"("p_sco_code" "text", "p_sco_name" "text", "p_approvers" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_save_setting"("p_key" "text", "p_value" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_save_user_assignment"("p_email" "public"."citext", "p_sco_code" "text", "p_display_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_set_request_id_seq"("p_value" bigint) TO "service_role";



GRANT ALL ON FUNCTION "finance"."admin_set_roles"("p_email" "public"."citext", "p_roles" "finance"."finance_role"[]) TO "service_role";



GRANT ALL ON FUNCTION "finance"."approve_request"("p_request_id" "text", "p_comments" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."authorize_attachment_upload"("p_request_id" "text", "p_filename" "text", "p_content_type" "text", "p_is_proof_of_payment" boolean) TO "service_role";



GRANT ALL ON FUNCTION "finance"."build_email_body"("p_app_name" "text", "p_heading" "text", "p_summary" "text", "p_request_id" "text", "p_request_type" "finance"."request_type", "p_usd_amount" numeric, "p_local_currency_amount" numeric, "p_currency_name" "text", "p_sco_code" "text", "p_requestor_name" "text", "p_current_assignee_name" "text", "p_status_line" "text", "p_reason" "text", "p_reason_author" "text", "p_app_url" "text", "p_footer_note" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."cancel_request"("p_request_id" "text", "p_reason" "text", "p_silent" boolean) TO "service_role";



GRANT ALL ON FUNCTION "finance"."compute_recipients"("r" "finance"."requests", "p_action" "finance"."event_action", "p_actor_email" "public"."citext", "p_actor_name" "text", "p_comments" "text", "p_previous_status" "finance"."request_status") TO "service_role";



GRANT ALL ON FUNCTION "finance"."current_display_name"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."current_email"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."delete_attachment"("p_request_id" "text", "p_attachment_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "finance"."determine_next_step"("r" "finance"."requests", "p_action" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."drain_notification_outbox"() FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."drain_notification_outbox"() TO "service_role";



REVOKE ALL ON FUNCTION "finance"."drain_storage_purge_queue"() FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."drain_storage_purge_queue"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."duplicate_request"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."execute_request"("p_request_id" "text", "p_execution_notes" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."finance_apply_pending_permissions"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_all_requests"("p_status" "finance"."request_status", "p_request_type" "finance"."request_type", "p_sco_code" "text", "p_email_contains" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_ap_clerk_email_for_sco"("p_sco_code" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."get_app_config"("p_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."get_app_config"("p_key" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_attachment_url"("p_attachment_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_bootstrap"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_current_assignee_name"("r" "finance"."requests") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_finance_approver_email_for_sco"("p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_latest_comment"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_latest_comment_author"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_my_profile"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_my_requests"("p_status" "finance"."request_status", "p_request_type" "finance"."request_type") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_pending_count"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_pending_for_me"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_profile_display_name"("p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_request"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_request_only_watcher_emails"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_setting"("p_key" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_user_scos"("p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_watched_requests"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."get_watcher_emails"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."has_role"("r" "finance"."finance_role") TO "service_role";



GRANT ALL ON FUNCTION "finance"."is_ap_clerk"("p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."is_ap_clerk_for_sco"("p_email" "public"."citext", "p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."is_finance_approver"("p_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."is_finance_approver_for_sco"("p_email" "public"."citext", "p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."log_request_view"("p_request_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."lookup_gl_codes"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."lookup_my_scos"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."lookup_sco_approvers"("p_sco_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."lookup_suite_keys"() TO "service_role";



REVOKE ALL ON FUNCTION "finance"."mark_notification_failed"("p_outbox_id" "uuid", "p_error" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."mark_notification_failed"("p_outbox_id" "uuid", "p_error" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."mark_notification_sent"("p_outbox_id" "uuid", "p_resend_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."mark_notification_sent"("p_outbox_id" "uuid", "p_resend_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."preview_notifications"("p_request_id" "text", "p_action" "finance"."event_action", "p_comments" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."purge_eligible_requests"("p_initiated_by" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."purge_eligible_requests"("p_initiated_by" "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."reap_stuck_notifications"() FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."reap_stuck_notifications"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."reject_request"("p_request_id" "text", "p_reason" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."remove_watcher"("p_request_id" "text", "p_watcher_email" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."request_edit"("p_request_id" "text", "p_reason" "text") TO "service_role";



GRANT ALL ON FUNCTION "finance"."resolve_profile_finance"() TO "service_role";



GRANT ALL ON FUNCTION "finance"."resubmit_request"("p_request_id" "text", "p_updated_fields" "jsonb", "p_comments" "text") TO "service_role";



REVOKE ALL ON FUNCTION "finance"."seed_watchers"("p_request_id" "text", "p_emails" "public"."citext"[], "p_added_by" "public"."citext") FROM PUBLIC;
GRANT ALL ON FUNCTION "finance"."seed_watchers"("p_request_id" "text", "p_emails" "public"."citext"[], "p_added_by" "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "finance"."status_label"("s" "finance"."request_status") TO "service_role";



GRANT ALL ON FUNCTION "finance"."submit_request"("p_fields" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "finance"."type_label"("t" "finance"."request_type") TO "service_role";



GRANT ALL ON FUNCTION "finance"."verify_audit_chain"("p_request_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."add_reporter_comment"("p_ticket_id" "uuid", "p_body" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."add_reporter_comment"("p_ticket_id" "uuid", "p_body" "text") TO "authenticated";



GRANT SELECT ON TABLE "helpdesk"."corpus_proposals" TO "authenticated";
GRANT ALL ON TABLE "helpdesk"."corpus_proposals" TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."decide_corpus_proposal"("p_id" "uuid", "p_status" "text", "p_proposed_text" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."decide_corpus_proposal"("p_id" "uuid", "p_status" "text", "p_proposed_text" "text") TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."decide_corpus_proposal"("p_id" "uuid", "p_status" "text", "p_proposed_text" "text") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."find_profile_by_email"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."find_profile_by_email"("p_email" "text") TO "authenticated";



REVOKE ALL ON FUNCTION "helpdesk"."forward_ticket_outside"("p_ticket_id" "uuid", "p_to_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."forward_ticket_outside"("p_ticket_id" "uuid", "p_to_email" "text") TO "authenticated";



REVOKE ALL ON FUNCTION "helpdesk"."ingest_inbound"("p" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."ingest_inbound"("p" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") TO "anon";
GRANT ALL ON FUNCTION "helpdesk"."kb_can_read_tier"("p_desk_id" "uuid", "p_tier" "text") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."kb_desks"() FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."kb_desks"() TO "anon";
GRANT ALL ON FUNCTION "helpdesk"."kb_desks"() TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."kb_desks"() TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") TO "anon";
GRANT ALL ON FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."kb_signin_hint"("p_query" "text") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid", "p_include_unpublished" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid", "p_include_unpublished" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid", "p_include_unpublished" boolean) TO "anon";
GRANT ALL ON FUNCTION "helpdesk"."kb_topics"("p_desk_id" "uuid", "p_include_unpublished" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."merge_tickets"("p_ticket_ids" "uuid"[], "p_survivor_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."merge_tickets"("p_ticket_ids" "uuid"[], "p_survivor_id" "uuid") TO "authenticated";



REVOKE ALL ON FUNCTION "helpdesk"."reassign_reporter"("p_ticket_id" "uuid", "p_email" "text", "p_display_name" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."reassign_reporter"("p_ticket_id" "uuid", "p_email" "text", "p_display_name" "text") TO "authenticated";



REVOKE ALL ON FUNCTION "helpdesk"."record_draft_outcome"("p_draft_id" "uuid", "p_message_id" "uuid", "p_used" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."record_draft_outcome"("p_draft_id" "uuid", "p_message_id" "uuid", "p_used" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."record_draft_outcome"("p_draft_id" "uuid", "p_message_id" "uuid", "p_used" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid", "p_include_unpublished" boolean, "p_limit" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid", "p_include_unpublished" boolean, "p_limit" integer) TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid", "p_include_unpublished" boolean, "p_limit" integer) TO "anon";
GRANT ALL ON FUNCTION "helpdesk"."search_kb"("p_query" "text", "p_desk_id" "uuid", "p_include_unpublished" boolean, "p_limit" integer) TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."set_desk_role"("p_desk_id" "uuid", "p_profile_id" "uuid", "p_role" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."set_desk_role"("p_desk_id" "uuid", "p_profile_id" "uuid", "p_role" "text") TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."set_desk_role"("p_desk_id" "uuid", "p_profile_id" "uuid", "p_role" "text") TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."shared_kb_desk_ids"() FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."shared_kb_desk_ids"() TO "authenticated";
GRANT ALL ON FUNCTION "helpdesk"."shared_kb_desk_ids"() TO "service_role";



REVOKE ALL ON FUNCTION "helpdesk"."staff_profiles"("p_ids" "uuid"[]) FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."staff_profiles"("p_ids" "uuid"[]) TO "authenticated";



REVOKE ALL ON FUNCTION "helpdesk"."transfer_ticket"("p_ticket_id" "uuid", "p_desk_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "helpdesk"."transfer_ticket"("p_ticket_id" "uuid", "p_desk_id" "uuid") TO "authenticated";



REVOKE ALL ON FUNCTION "public"."activate_subscription"("p_subscription_id" "uuid", "p_price" numeric) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."activate_subscription"("p_subscription_id" "uuid", "p_price" numeric) TO "authenticated";
GRANT ALL ON FUNCTION "public"."activate_subscription"("p_subscription_id" "uuid", "p_price" numeric) TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_active_subscription_counts"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_active_subscription_counts"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_active_subscription_counts"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_add_area_discount"("p_license_id" "uuid", "p_area" "text", "p_discount_percent" numeric) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_add_area_discount"("p_license_id" "uuid", "p_area" "text", "p_discount_percent" numeric) TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_add_area_discount"("p_license_id" "uuid", "p_area" "text", "p_discount_percent" numeric) TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_add_department_approval"("p_license_id" "uuid", "p_sco" "text", "p_approver_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_add_department_approval"("p_license_id" "uuid", "p_sco" "text", "p_approver_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_add_department_approval"("p_license_id" "uuid", "p_sco" "text", "p_approver_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_can_approve_renewal_for_key"("p_suite_key" "text", "p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_can_approve_renewal_for_key"("p_suite_key" "text", "p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_confirm_sk_ownership"("p_suite_key" "text", "p_owner_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_confirm_sk_ownership"("p_suite_key" "text", "p_owner_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_confirm_sk_ownership"("p_suite_key" "text", "p_owner_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_audit_log"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_audit_log"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_audit_log"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_licenses"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_licenses"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_licenses"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_sco_codes"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_sco_codes"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_sco_codes"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_subscriptions"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_subscriptions"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_subscriptions"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_subscriptions_full"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_subscriptions_full"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_subscriptions_full"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_import_team_hierarchy"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_import_team_hierarchy"("p_rows" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_import_team_hierarchy"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_is_service_manager_for"("p_license_id" "uuid", "p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_is_service_manager_for"("p_license_id" "uuid", "p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_is_suite_key_owner"("p_suite_key" "text", "p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_is_suite_key_owner"("p_suite_key" "text", "p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_is_suite_key_owner_any"("p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_is_suite_key_owner_any"("p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_list_area_discounts"("p_license_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_list_area_discounts"("p_license_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_list_area_discounts"("p_license_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_list_areas"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_list_areas"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_list_areas"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_list_department_approvals"("p_license_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_list_department_approvals"("p_license_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_list_department_approvals"("p_license_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_merge_suite_key"("p_bad_key" "text", "p_correct_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_merge_suite_key"("p_bad_key" "text", "p_correct_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_merge_suite_key"("p_bad_key" "text", "p_correct_key" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_pending_approvals_for"("p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_pending_approvals_for"("p_target_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_pending_approvals_for"("p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_pending_provisioning_for"("p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_pending_provisioning_for"("p_target_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_pending_provisioning_for"("p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_pending_renewal_approvals_for"("p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_pending_renewal_approvals_for"("p_target_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_pending_renewal_approvals_for"("p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_pending_sk_verifications_for"("p_target_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_pending_sk_verifications_for"("p_target_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_pending_sk_verifications_for"("p_target_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_remove_area_discount"("p_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_remove_area_discount"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_remove_area_discount"("p_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_remove_department_approval"("p_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_remove_department_approval"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_remove_department_approval"("p_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_save_announcement"("p_message" "text", "p_cta_label" "text", "p_cta_url" "text", "p_enabled" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_save_announcement"("p_message" "text", "p_cta_label" "text", "p_cta_url" "text", "p_enabled" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_save_announcement"("p_message" "text", "p_cta_label" "text", "p_cta_url" "text", "p_enabled" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_set_role"("p_profile_id" "uuid", "p_role" "public"."user_role") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_set_role"("p_profile_id" "uuid", "p_role" "public"."user_role") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_set_role"("p_profile_id" "uuid", "p_role" "public"."user_role") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_update_ministry_id"("p_email" "text", "p_ministry_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_update_ministry_id"("p_email" "text", "p_ministry_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_update_ministry_id"("p_email" "text", "p_ministry_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_update_subscription_suite_key"("p_subscription_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_suggested_approver_is_group" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_update_subscription_suite_key"("p_subscription_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_suggested_approver_is_group" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_update_subscription_suite_key"("p_subscription_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_suggested_approver_is_group" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_update_suite_key_owner"("p_suite_key" "text", "p_new_owner_email" "text", "p_owner_group_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_update_suite_key_owner"("p_suite_key" "text", "p_new_owner_email" "text", "p_owner_group_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_update_suite_key_owner"("p_suite_key" "text", "p_new_owner_email" "text", "p_owner_group_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."approve_renewal"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."approve_renewal"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."approve_renewal"("p_subscription_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."approve_subscription"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."approve_subscription"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."approve_subscription"("p_subscription_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."binary_quantize"("public"."vector") TO "service_role";



REVOKE ALL ON FUNCTION "public"."calc_prorated_cost"("p_price" numeric, "p_billing_cycle" "public"."billing_cycle", "p_renewal_month" integer, "p_pro_rated" boolean, "p_start_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calc_prorated_cost"("p_price" numeric, "p_billing_cycle" "public"."billing_cycle", "p_renewal_month" integer, "p_pro_rated" boolean, "p_start_date" "date") TO "authenticated";
GRANT ALL ON FUNCTION "public"."calc_prorated_cost"("p_price" numeric, "p_billing_cycle" "public"."billing_cycle", "p_renewal_month" integer, "p_pro_rated" boolean, "p_start_date" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."calendar_month_span"("p_from_month" integer, "p_to_month" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calendar_month_span"("p_from_month" integer, "p_to_month" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."calendar_month_span"("p_from_month" integer, "p_to_month" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."calendar_month_span_exact"("p_from" "date", "p_to" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calendar_month_span_exact"("p_from" "date", "p_to" "date") TO "authenticated";
GRANT ALL ON FUNCTION "public"."calendar_month_span_exact"("p_from" "date", "p_to" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_approve_renewal_for_key"("p_suite_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_approve_renewal_for_key"("p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_approve_renewal_for_key"("p_suite_key" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid", "p_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid", "p_reason" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cancel_subscription"("p_subscription_id" "uuid", "p_reason" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_cmp"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_cmp"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_cmp"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_cmp"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_eq"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_eq"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_eq"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_eq"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_ge"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_ge"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_ge"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_ge"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_gt"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_gt"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_gt"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_gt"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_hash"("public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_hash"("public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_hash"("public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_hash"("public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_hash_extended"("public"."citext", bigint) TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_hash_extended"("public"."citext", bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."citext_hash_extended"("public"."citext", bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_hash_extended"("public"."citext", bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_larger"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_larger"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_larger"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_larger"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_le"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_le"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_le"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_le"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_lt"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_lt"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_lt"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_lt"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_ne"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_ne"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_ne"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_ne"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_pattern_cmp"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_pattern_cmp"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_pattern_cmp"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_pattern_cmp"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_pattern_ge"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_pattern_ge"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_pattern_ge"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_pattern_ge"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_pattern_gt"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_pattern_gt"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_pattern_gt"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_pattern_gt"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_pattern_le"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_pattern_le"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_pattern_le"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_pattern_le"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_pattern_lt"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_pattern_lt"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_pattern_lt"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_pattern_lt"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."citext_smaller"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."citext_smaller"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."citext_smaller"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."citext_smaller"("public"."citext", "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "public"."confirm_sk_ownership"("p_suite_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."confirm_sk_ownership"("p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."confirm_sk_ownership"("p_suite_key" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_admin_users"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_admin_users"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_admin_users"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_audit_trigger"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_audit_trigger"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_audit_trigger"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_block_mutation"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_block_mutation"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_block_mutation"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_can_add"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_can_add"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_can_add"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_can_edit"("p_contract" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."contract_can_edit"("p_contract" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_can_edit"("p_contract" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_can_edit_as"("p_profile" "uuid", "p_contract" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_can_edit_as"("p_profile" "uuid", "p_contract" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_can_view"("p_contract" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."contract_can_view"("p_contract" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_can_view"("p_contract" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_can_view_as"("p_profile" "uuid", "p_contract" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_can_view_as"("p_profile" "uuid", "p_contract" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_current_role"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_current_role"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_current_role"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_directory"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_directory"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_directory"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_is_admin"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_is_admin"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_is_admin"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_is_admin_or_auditor"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_is_admin_or_auditor"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_is_admin_or_auditor"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_log_access"("p_profile" "uuid", "p_contract" "uuid", "p_document" "uuid", "p_action" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_log_access"("p_profile" "uuid", "p_contract" "uuid", "p_document" "uuid", "p_action" "text") TO "service_role";



GRANT ALL ON TABLE "public"."contracts" TO "anon";
GRANT ALL ON TABLE "public"."contracts" TO "authenticated";
GRANT ALL ON TABLE "public"."contracts" TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_missing_attrs"("c" "public"."contracts") TO "anon";
GRANT ALL ON FUNCTION "public"."contract_missing_attrs"("c" "public"."contracts") TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_missing_attrs"("c" "public"."contracts") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_my_role"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_my_role"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_my_role"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_recurs_on"("p_today" "date", "p_anchor" "date", "p_first_delay" integer, "p_interval" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."contract_recurs_on"("p_today" "date", "p_anchor" "date", "p_first_delay" integer, "p_interval" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_recurs_on"("p_today" "date", "p_anchor" "date", "p_first_delay" integer, "p_interval" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_register_document"("p_profile" "uuid", "p_contract" "uuid", "p_doc_key" "uuid", "p_role" "public"."contract_doc_role", "p_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_sha256" "text", "p_s3_key" "text", "p_s3_version_id" "text", "p_change_note" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_register_document"("p_profile" "uuid", "p_contract" "uuid", "p_doc_key" "uuid", "p_role" "public"."contract_doc_role", "p_filename" "text", "p_content_type" "text", "p_size_bytes" bigint, "p_sha256" "text", "p_s3_key" "text", "p_s3_version_id" "text", "p_change_note" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_reminders_due"("p_today" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_reminders_due"("p_today" "date") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_request_ip"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_request_ip"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_request_ip"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_resync_signatories"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_resync_signatories"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."contract_role_of"("p_profile" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."contract_role_of"("p_profile" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_roles_guard"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_roles_guard"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_roles_guard"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_search_profiles"("p_query" "text", "p_limit" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."contract_search_profiles"("p_query" "text", "p_limit" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_search_profiles"("p_query" "text", "p_limit" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_search_viewers"("p_contract" "uuid", "p_query" "text", "p_limit" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."contract_search_viewers"("p_contract" "uuid", "p_query" "text", "p_limit" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_search_viewers"("p_contract" "uuid", "p_query" "text", "p_limit" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_signatories_sync_trigger"() TO "anon";
GRANT ALL ON FUNCTION "public"."contract_signatories_sync_trigger"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_signatories_sync_trigger"() TO "service_role";



GRANT ALL ON FUNCTION "public"."contract_sync_signatory"("p_contract_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."contract_sync_signatory"("p_contract_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."contract_sync_signatory"("p_contract_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."contracts_guard"() TO "anon";
GRANT ALL ON FUNCTION "public"."contracts_guard"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."contracts_guard"() TO "service_role";



GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cosine_distance"("public"."vector", "public"."vector") TO "service_role";



REVOKE ALL ON FUNCTION "public"."create_link_token"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."create_link_token"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."create_link_token"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."current_client_ip"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."current_client_ip"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."current_client_ip"() TO "service_role";



GRANT ALL ON FUNCTION "public"."current_profile_email"() TO "anon";
GRANT ALL ON FUNCTION "public"."current_profile_email"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."current_profile_email"() TO "service_role";



GRANT ALL ON FUNCTION "public"."current_profile_id"() TO "anon";
GRANT ALL ON FUNCTION "public"."current_profile_id"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."current_profile_id"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."deactivate_license"("p_license_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."deactivate_license"("p_license_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."deactivate_license"("p_license_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."decline_renewal"("p_subscription_id" "uuid", "p_notes" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."decline_renewal"("p_subscription_id" "uuid", "p_notes" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."decline_renewal"("p_subscription_id" "uuid", "p_notes" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."decline_subscription"("p_subscription_id" "uuid", "p_notes" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."decline_subscription"("p_subscription_id" "uuid", "p_notes" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."decline_subscription"("p_subscription_id" "uuid", "p_notes" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."deny_sk_ownership"("p_suite_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."deny_sk_ownership"("p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."deny_sk_ownership"("p_suite_key" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."flag_renewal_on_suite_key_change"() TO "anon";
GRANT ALL ON FUNCTION "public"."flag_renewal_on_suite_key_change"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."flag_renewal_on_suite_key_change"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."fy_boundary_months"("p_month" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."fy_boundary_months"("p_month" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."fy_boundary_months"("p_month" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_admin_emails"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_admin_emails"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_admin_emails"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_area_discounted_price"("p_license_id" "uuid", "p_suite_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_area_discounted_price"("p_license_id" "uuid", "p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_area_discounted_price"("p_license_id" "uuid", "p_suite_key" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_finance_export"("p_start_date" "date", "p_end_date" "date", "p_license_ids" "uuid"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."get_finance_export"("p_start_date" "date", "p_end_date" "date", "p_license_ids" "uuid"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_finance_export"("p_start_date" "date", "p_end_date" "date", "p_license_ids" "uuid"[]) TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_last_team_import"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_last_team_import"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_last_team_import"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_ministry_ids"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_ministry_ids"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_ministry_ids"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_pending_approvals"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_pending_approvals"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_pending_approvals"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_pending_provisioning"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_pending_provisioning"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_pending_provisioning"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_pending_renewal_approvals"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_pending_renewal_approvals"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_pending_renewal_approvals"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_pending_sk_verifications"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_pending_sk_verifications"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_pending_sk_verifications"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_spend"("p_fiscal_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_spend"("p_fiscal_year" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_spend"("p_fiscal_year" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_suite_keys"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_suite_keys"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_suite_keys"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_profile_role"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_profile_role"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_profile_role"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_report_emails"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_report_emails"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_report_emails"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_seat_provisioning_fields"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_seat_provisioning_fields"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_seat_provisioning_fields"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_suite_key_owner"("p_suite_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_suite_key_owner"("p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_suite_key_owner"("p_suite_key" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_suite_key_spend"("p_fiscal_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_suite_key_spend"("p_fiscal_year" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_suite_key_spend"("p_fiscal_year" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_team_spend"("p_fiscal_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_team_spend"("p_fiscal_year" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_team_spend"("p_fiscal_year" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_accum"(double precision[], "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_accum"(double precision[], "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_accum"(double precision[], "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_accum"(double precision[], "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_add"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_add"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_add"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_add"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_avg"(double precision[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_avg"(double precision[]) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_avg"(double precision[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_avg"(double precision[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_cmp"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_cmp"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_cmp"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_cmp"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_combine"(double precision[], double precision[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_combine"(double precision[], double precision[]) TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_combine"(double precision[], double precision[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_combine"(double precision[], double precision[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_concat"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_concat"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_concat"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_concat"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_eq"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_eq"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_eq"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_eq"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_ge"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_ge"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_ge"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_ge"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_gt"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_gt"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_gt"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_gt"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_l2_squared_distance"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_l2_squared_distance"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_l2_squared_distance"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_l2_squared_distance"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_le"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_le"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_le"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_le"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_lt"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_lt"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_lt"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_lt"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_mul"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_mul"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_mul"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_mul"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_ne"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_ne"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_ne"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_ne"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_negative_inner_product"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_negative_inner_product"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_negative_inner_product"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_negative_inner_product"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_spherical_distance"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_spherical_distance"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_spherical_distance"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_spherical_distance"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."halfvec_sub"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."halfvec_sub"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."halfvec_sub"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."halfvec_sub"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."hamming_distance"(bit, bit) TO "postgres";
GRANT ALL ON FUNCTION "public"."hamming_distance"(bit, bit) TO "anon";
GRANT ALL ON FUNCTION "public"."hamming_distance"(bit, bit) TO "authenticated";
GRANT ALL ON FUNCTION "public"."hamming_distance"(bit, bit) TO "service_role";



GRANT ALL ON FUNCTION "public"."hnsw_bit_support"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."hnsw_bit_support"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."hnsw_bit_support"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."hnsw_bit_support"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."hnsw_halfvec_support"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."hnsw_halfvec_support"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."hnsw_halfvec_support"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."hnsw_halfvec_support"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."hnsw_sparsevec_support"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."hnsw_sparsevec_support"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."hnsw_sparsevec_support"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."hnsw_sparsevec_support"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."hnswhandler"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."hnswhandler"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."hnswhandler"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."hnswhandler"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."inner_product"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."inner_product"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."inner_product"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."inner_product"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."is_admin"() TO "anon";
GRANT ALL ON FUNCTION "public"."is_admin"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_admin"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_eligible_staff_email"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_eligible_staff_email"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_eligible_staff_email"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_manager_of"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_manager_of"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_manager_of"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_ministry_id_holder"("p_ministry_id" "text", "p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_ministry_id_holder"("p_ministry_id" "text", "p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_ministry_id_holder"("p_ministry_id" "text", "p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_org_manager"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_org_manager"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_org_manager"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_service_manager_any"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_service_manager_any"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_service_manager_any"() TO "service_role";



GRANT ALL ON FUNCTION "public"."is_service_manager_for"("p_license_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."is_service_manager_for"("p_license_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_service_manager_for"("p_license_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."is_suite_key_owner"("p_suite_key" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."is_suite_key_owner"("p_suite_key" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_suite_key_owner"("p_suite_key" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_suite_key_owner_any"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_suite_key_owner_any"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_suite_key_owner_any"() TO "service_role";



GRANT ALL ON FUNCTION "public"."ivfflat_bit_support"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."ivfflat_bit_support"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."ivfflat_bit_support"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."ivfflat_bit_support"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."ivfflat_halfvec_support"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."ivfflat_halfvec_support"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."ivfflat_halfvec_support"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."ivfflat_halfvec_support"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."ivfflathandler"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."ivfflathandler"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."ivfflathandler"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."ivfflathandler"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."jaccard_distance"(bit, bit) TO "postgres";
GRANT ALL ON FUNCTION "public"."jaccard_distance"(bit, bit) TO "anon";
GRANT ALL ON FUNCTION "public"."jaccard_distance"(bit, bit) TO "authenticated";
GRANT ALL ON FUNCTION "public"."jaccard_distance"(bit, bit) TO "service_role";



GRANT ALL ON FUNCTION "public"."l1_distance"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l1_distance"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l1_distance"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l1_distance"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_distance"("public"."halfvec", "public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."halfvec", "public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."halfvec", "public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."halfvec", "public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_distance"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_distance"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_distance"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_norm"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_norm"("public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_norm"("public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."l2_normalize"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."normalize_subscription_fy"() TO "anon";
GRANT ALL ON FUNCTION "public"."normalize_subscription_fy"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."normalize_subscription_fy"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."opt_in_renewal"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."opt_in_renewal"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."opt_in_renewal"("p_subscription_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."opt_out_renewal"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."opt_out_renewal"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."opt_out_renewal"("p_subscription_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."profiles_block_self_escalation"() TO "anon";
GRANT ALL ON FUNCTION "public"."profiles_block_self_escalation"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."profiles_block_self_escalation"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."reactivate_license"("p_license_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."reactivate_license"("p_license_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."reactivate_license"("p_license_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."reconcile_suite_keys_from_current"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."reconcile_suite_keys_from_current"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."refresh_suite_keys_current"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."refresh_suite_keys_current"("p_rows" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_match"("public"."citext", "public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_matches"("public"."citext", "public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_replace"("public"."citext", "public"."citext", "text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_split_to_array"("public"."citext", "public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."regexp_split_to_table"("public"."citext", "public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."replace"("public"."citext", "public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."replace"("public"."citext", "public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."replace"("public"."citext", "public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."replace"("public"."citext", "public"."citext", "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "public"."request_subscription"("p_license_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_ministry_id" "text", "p_fy" integer, "p_recipient_email" "text", "p_acknowledged" boolean, "p_extra_field_value" "text", "p_suggested_approver_is_group" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."request_subscription"("p_license_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_ministry_id" "text", "p_fy" integer, "p_recipient_email" "text", "p_acknowledged" boolean, "p_extra_field_value" "text", "p_suggested_approver_is_group" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."request_subscription"("p_license_id" "uuid", "p_suite_key" "text", "p_suggested_approver_email" "text", "p_ministry_id" "text", "p_fy" integer, "p_recipient_email" "text", "p_acknowledged" boolean, "p_extra_field_value" "text", "p_suggested_approver_is_group" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "public"."require_profile_email"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."require_profile_email"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."require_profile_email"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."resolve_profile"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."resolve_profile"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."resolve_profile"("p_token" "uuid", "p_supabase_user_id" "uuid", "p_email" "text", "p_display_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_block_cancelled"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_block_cancelled"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_block_cancelled"() TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_block_locked"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_block_locked"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_block_locked"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_can_comment"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_can_comment"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_can_comment"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_can_edit_answers"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_can_edit_answers"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_can_edit_answers"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_can_read_comments"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_can_read_comments"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_can_read_comments"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_can_read_review"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_can_read_review"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_can_read_review"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_cancel_goal"("p_goal_id" "uuid", "p_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_cancel_goal"("p_goal_id" "uuid", "p_reason" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_cancel_goal"("p_goal_id" "uuid", "p_reason" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_compute_hash"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_compute_hash"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_create_reviews"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_create_reviews"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_cycle_history"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_cycle_history"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_cycle_history"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_cycle_preview"("p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_cycle_preview"("p_kind" "text", "p_year" integer, "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_cycle_preview"("p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_department_report"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_department_report"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_department_report"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_department_status"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_department_status"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_department_status"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_dept_ancestors"("p_dept" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_dept_ancestors"("p_dept" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_dept_ancestors"("p_dept" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_dept_no_cycle"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_dept_no_cycle"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_dept_no_cycle"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_dept_subtree"("p_dept" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_dept_subtree"("p_dept" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_dept_subtree"("p_dept" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_guard_participant_dept"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_guard_participant_dept"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_guard_participant_dept"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_head_can_view"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_head_can_view"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_head_can_view"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_heads_dept"("p_dept" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_heads_dept"("p_dept" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_heads_dept"("p_dept" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_is_admin"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_is_admin"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_is_admin"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_is_direct_manager_of"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_is_direct_manager_of"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_is_direct_manager_of"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_is_super_admin"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_is_super_admin"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_is_super_admin"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_launch_cycle"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer, "p_subject" "text", "p_body_html" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_launch_cycle"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer, "p_subject" "text", "p_body_html" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_launch_cycle"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer, "p_subject" "text", "p_body_html" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_launch_preview"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_launch_preview"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_launch_preview"("p_dept" "uuid", "p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_me"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_me"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_me"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_open_cycle"("p_kind" "text", "p_year" integer, "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_open_cycle"("p_kind" "text", "p_year" integer, "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_open_cycle"("p_kind" "text", "p_year" integer, "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_reassign_manager"("p_review_id" "uuid", "p_new_manager_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_reassign_manager"("p_review_id" "uuid", "p_new_manager_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_reassign_manager"("p_review_id" "uuid", "p_new_manager_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_request_nudge"("p_employee_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_request_nudge"("p_employee_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_request_nudge"("p_employee_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_review_key"("p_kind" "text", "p_quarter" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_review_key"("p_kind" "text", "p_quarter" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_review_key"("p_kind" "text", "p_quarter" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_send_for_signoff"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_send_for_signoff"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_send_for_signoff"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_sign_review"("p_review_id" "uuid", "p_agreed" boolean, "p_note" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_sign_review"("p_review_id" "uuid", "p_agreed" boolean, "p_note" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_sign_review"("p_review_id" "uuid", "p_agreed" boolean, "p_note" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_submit_review"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_submit_review"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_submit_review"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_team_checkin_status"("p_period_month" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_team_checkin_status"("p_period_month" "date") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_team_checkin_status"("p_period_month" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_team_last_nudge"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_team_last_nudge"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_team_last_nudge"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_team_roster"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_team_roster"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_team_roster"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_team_status"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_team_status"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_team_status"() TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_touch_updated_at"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_touch_updated_at"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_touch_updated_at"() TO "service_role";



GRANT ALL ON FUNCTION "public"."rev_validate_comment"() TO "anon";
GRANT ALL ON FUNCTION "public"."rev_validate_comment"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_validate_comment"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_verify_review"("p_review_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_verify_review"("p_review_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_verify_review"("p_review_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."rev_worker_type"("p_employee_type" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rev_worker_type"("p_employee_type" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."rev_worker_type"("p_employee_type" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid", "p_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid", "p_reason" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."revoke_subscription"("p_subscription_id" "uuid", "p_reason" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."save_license"("p_license" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."save_license"("p_license" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."save_license"("p_license" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."search_suite_keys"("p_query" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."search_suite_keys"("p_query" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."search_suite_keys"("p_query" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_cmp"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_cmp"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_cmp"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_cmp"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_eq"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_eq"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_eq"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_eq"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_ge"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_ge"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_ge"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_ge"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_gt"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_gt"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_gt"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_gt"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_l2_squared_distance"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_l2_squared_distance"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_l2_squared_distance"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_l2_squared_distance"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_le"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_le"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_le"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_le"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_lt"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_lt"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_lt"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_lt"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_ne"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_ne"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_ne"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_ne"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sparsevec_negative_inner_product"("public"."sparsevec", "public"."sparsevec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sparsevec_negative_inner_product"("public"."sparsevec", "public"."sparsevec") TO "anon";
GRANT ALL ON FUNCTION "public"."sparsevec_negative_inner_product"("public"."sparsevec", "public"."sparsevec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sparsevec_negative_inner_product"("public"."sparsevec", "public"."sparsevec") TO "service_role";



GRANT ALL ON FUNCTION "public"."split_part"("public"."citext", "public"."citext", integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."split_part"("public"."citext", "public"."citext", integer) TO "anon";
GRANT ALL ON FUNCTION "public"."split_part"("public"."citext", "public"."citext", integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."split_part"("public"."citext", "public"."citext", integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."start_renewal_period"("p_license_id" "uuid", "p_fiscal_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."start_renewal_period"("p_license_id" "uuid", "p_fiscal_year" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."start_renewal_period"("p_license_id" "uuid", "p_fiscal_year" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."strpos"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."strpos"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."strpos"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strpos"("public"."citext", "public"."citext") TO "service_role";



REVOKE ALL ON FUNCTION "public"."subscription_actual_fy_amount"("p_subscription_id" "uuid", "p_fiscal_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."subscription_actual_fy_amount"("p_subscription_id" "uuid", "p_fiscal_year" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."subscription_actual_fy_amount"("p_subscription_id" "uuid", "p_fiscal_year" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."subvector"("public"."halfvec", integer, integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."subvector"("public"."halfvec", integer, integer) TO "anon";
GRANT ALL ON FUNCTION "public"."subvector"("public"."halfvec", integer, integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."subvector"("public"."halfvec", integer, integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."subvector"("public"."vector", integer, integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."subvector"("public"."vector", integer, integer) TO "anon";
GRANT ALL ON FUNCTION "public"."subvector"("public"."vector", integer, integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."subvector"("public"."vector", integer, integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticlike"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticnlike"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticregexeq"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."texticregexne"("public"."citext", "public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."translate"("public"."citext", "public"."citext", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."translate"("public"."citext", "public"."citext", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."translate"("public"."citext", "public"."citext", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."translate"("public"."citext", "public"."citext", "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric) TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric) TO "service_role";



REVOKE ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric, "p_extra_field_value" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric, "p_extra_field_value" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_subscription_details"("p_subscription_id" "uuid", "p_notes" "text", "p_product_key" "text", "p_invoice_number" "text", "p_price_paid" numeric, "p_extra_field_value" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_accum"(double precision[], "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_accum"(double precision[], "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_accum"(double precision[], "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_accum"(double precision[], "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_add"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_add"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_add"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_add"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_avg"(double precision[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_avg"(double precision[]) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_avg"(double precision[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_avg"(double precision[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_cmp"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_cmp"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_cmp"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_cmp"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_combine"(double precision[], double precision[]) TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_combine"(double precision[], double precision[]) TO "anon";
GRANT ALL ON FUNCTION "public"."vector_combine"(double precision[], double precision[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_combine"(double precision[], double precision[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_concat"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_concat"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_concat"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_concat"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_dims"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_dims"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_dims"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_eq"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_eq"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_eq"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_eq"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_ge"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_ge"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_ge"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_ge"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_gt"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_gt"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_gt"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_gt"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_l2_squared_distance"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_l2_squared_distance"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_l2_squared_distance"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_l2_squared_distance"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_le"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_le"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_le"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_le"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_lt"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_lt"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_lt"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_lt"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_mul"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_mul"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_mul"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_mul"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_ne"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_ne"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_ne"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_ne"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_negative_inner_product"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_negative_inner_product"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_negative_inner_product"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_negative_inner_product"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_norm"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_norm"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_norm"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_norm"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_spherical_distance"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_spherical_distance"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_spherical_distance"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_spherical_distance"("public"."vector", "public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."vector_sub"("public"."vector", "public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."vector_sub"("public"."vector", "public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."vector_sub"("public"."vector", "public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."vector_sub"("public"."vector", "public"."vector") TO "service_role";












GRANT ALL ON FUNCTION "public"."avg"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."avg"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."avg"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."avg"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."avg"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."avg"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."avg"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."avg"("public"."vector") TO "service_role";



GRANT ALL ON FUNCTION "public"."max"("public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."max"("public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."max"("public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."max"("public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."min"("public"."citext") TO "postgres";
GRANT ALL ON FUNCTION "public"."min"("public"."citext") TO "anon";
GRANT ALL ON FUNCTION "public"."min"("public"."citext") TO "authenticated";
GRANT ALL ON FUNCTION "public"."min"("public"."citext") TO "service_role";



GRANT ALL ON FUNCTION "public"."sum"("public"."halfvec") TO "postgres";
GRANT ALL ON FUNCTION "public"."sum"("public"."halfvec") TO "anon";
GRANT ALL ON FUNCTION "public"."sum"("public"."halfvec") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sum"("public"."halfvec") TO "service_role";



GRANT ALL ON FUNCTION "public"."sum"("public"."vector") TO "postgres";
GRANT ALL ON FUNCTION "public"."sum"("public"."vector") TO "anon";
GRANT ALL ON FUNCTION "public"."sum"("public"."vector") TO "authenticated";
GRANT ALL ON FUNCTION "public"."sum"("public"."vector") TO "service_role";









GRANT SELECT ON TABLE "dashboard"."helpdesk_daily" TO "authenticated";
GRANT ALL ON TABLE "dashboard"."helpdesk_daily" TO "service_role";



GRANT SELECT ON TABLE "dashboard"."license_daily" TO "authenticated";
GRANT ALL ON TABLE "dashboard"."license_daily" TO "service_role";



GRANT SELECT ON TABLE "dashboard"."sco_ou" TO "authenticated";
GRANT ALL ON TABLE "dashboard"."sco_ou" TO "service_role";



GRANT SELECT ON TABLE "dashboard"."workspace_metric_daily" TO "authenticated";
GRANT ALL ON TABLE "dashboard"."workspace_metric_daily" TO "service_role";









GRANT ALL ON TABLE "finance"."app_config" TO "service_role";



GRANT ALL ON TABLE "finance"."attachments" TO "service_role";



GRANT ALL ON TABLE "finance"."email_log" TO "service_role";



GRANT ALL ON TABLE "finance"."finance_pending_permissions" TO "service_role";



GRANT ALL ON TABLE "finance"."finance_permissions" TO "service_role";



GRANT ALL ON TABLE "finance"."gl_codes" TO "service_role";



GRANT ALL ON TABLE "finance"."notification_outbox" TO "service_role";



GRANT ALL ON TABLE "finance"."org_watchers" TO "service_role";



GRANT ALL ON TABLE "finance"."purge_log" TO "service_role";



GRANT ALL ON TABLE "finance"."request_events" TO "service_role";



GRANT ALL ON SEQUENCE "finance"."request_events_id_seq" TO "service_role";



GRANT ALL ON TABLE "finance"."request_gl_lines" TO "service_role";



GRANT ALL ON TABLE "finance"."sco_approvers" TO "service_role";



GRANT ALL ON TABLE "finance"."sco_config" TO "service_role";



GRANT ALL ON TABLE "finance"."settings" TO "service_role";



GRANT ALL ON TABLE "finance"."storage_purge_queue" TO "service_role";



GRANT ALL ON TABLE "finance"."user_sco_assignments" TO "service_role";



GRANT ALL ON TABLE "finance"."watchers" TO "service_role";



GRANT ALL ON TABLE "helpdesk"."agent_desks" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."agent_desks" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."desk_addresses" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "helpdesk"."desk_addresses" TO "authenticated";



GRANT UPDATE("can_send_from") ON TABLE "helpdesk"."desk_addresses" TO "authenticated";



GRANT UPDATE("is_default_reply") ON TABLE "helpdesk"."desk_addresses" TO "authenticated";



GRANT UPDATE("live_replies") ON TABLE "helpdesk"."desk_addresses" TO "authenticated";



GRANT SELECT ON TABLE "helpdesk"."desk_kb_cache" TO "authenticated";
GRANT ALL ON TABLE "helpdesk"."desk_kb_cache" TO "service_role";



GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "helpdesk"."desk_kb_sources" TO "authenticated";
GRANT ALL ON TABLE "helpdesk"."desk_kb_sources" TO "service_role";



GRANT ALL ON TABLE "helpdesk"."desk_mailboxes" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "helpdesk"."desk_mailboxes" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."desk_role_events" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."desk_role_events" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."desk_settings" TO "service_role";
GRANT SELECT,INSERT,UPDATE ON TABLE "helpdesk"."desk_settings" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."desks" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "helpdesk"."desks" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."global_settings" TO "service_role";
GRANT SELECT,UPDATE ON TABLE "helpdesk"."global_settings" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ingest_log" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ingest_log" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ingest_runs" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ingest_runs" TO "authenticated";



GRANT SELECT ON TABLE "helpdesk"."kb_article_images" TO "anon";
GRANT SELECT ON TABLE "helpdesk"."kb_article_images" TO "authenticated";
GRANT ALL ON TABLE "helpdesk"."kb_article_images" TO "service_role";



GRANT SELECT ON TABLE "helpdesk"."kb_articles" TO "anon";
GRANT SELECT ON TABLE "helpdesk"."kb_articles" TO "authenticated";
GRANT ALL ON TABLE "helpdesk"."kb_articles" TO "service_role";



GRANT ALL ON TABLE "helpdesk"."kb_cache" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."kb_cache" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."requesters" TO "service_role";
GRANT SELECT,INSERT ON TABLE "helpdesk"."requesters" TO "authenticated";



GRANT UPDATE("display_name") ON TABLE "helpdesk"."requesters" TO "authenticated";



GRANT UPDATE("profile_id") ON TABLE "helpdesk"."requesters" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."saved_searches" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "helpdesk"."saved_searches" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."super_admins" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."super_admins" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_attachments" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ticket_attachments" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_desk_access" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ticket_desk_access" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_drafts" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ticket_drafts" TO "authenticated";



GRANT UPDATE("superseded_at") ON TABLE "helpdesk"."ticket_drafts" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_events" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."ticket_events" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_links" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "helpdesk"."ticket_links" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_messages" TO "service_role";
GRANT SELECT,INSERT ON TABLE "helpdesk"."ticket_messages" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."ticket_participants" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "helpdesk"."ticket_participants" TO "authenticated";



GRANT ALL ON TABLE "helpdesk"."tickets" TO "service_role";
GRANT SELECT ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT UPDATE("status") ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT UPDATE("subject") ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT UPDATE("assignee_profile_id") ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT UPDATE("paused_until") ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT UPDATE("sensitive") ON TABLE "helpdesk"."tickets" TO "authenticated";



GRANT ALL ON SEQUENCE "helpdesk"."tickets_ticket_number_seq" TO "service_role";



GRANT ALL ON TABLE "public"."announcements" TO "anon";
GRANT ALL ON TABLE "public"."announcements" TO "authenticated";
GRANT ALL ON TABLE "public"."announcements" TO "service_role";



GRANT ALL ON TABLE "public"."area_discounts" TO "anon";
GRANT ALL ON TABLE "public"."area_discounts" TO "authenticated";
GRANT ALL ON TABLE "public"."area_discounts" TO "service_role";



GRANT ALL ON TABLE "public"."audit_log" TO "anon";
GRANT ALL ON TABLE "public"."audit_log" TO "authenticated";
GRANT ALL ON TABLE "public"."audit_log" TO "service_role";



GRANT ALL ON TABLE "public"."contract_access" TO "anon";
GRANT ALL ON TABLE "public"."contract_access" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_access" TO "service_role";



GRANT ALL ON TABLE "public"."contract_administrators" TO "anon";
GRANT ALL ON TABLE "public"."contract_administrators" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_administrators" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."contract_audit_log" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."contract_audit_log" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_audit_log" TO "service_role";



GRANT ALL ON SEQUENCE "public"."contract_audit_log_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."contract_audit_log_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."contract_audit_log_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."contract_counterparties" TO "anon";
GRANT ALL ON TABLE "public"."contract_counterparties" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_counterparties" TO "service_role";



GRANT ALL ON TABLE "public"."contract_decisions" TO "anon";
GRANT ALL ON TABLE "public"."contract_decisions" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_decisions" TO "service_role";



GRANT ALL ON TABLE "public"."contract_departments" TO "anon";
GRANT ALL ON TABLE "public"."contract_departments" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_departments" TO "service_role";



GRANT ALL ON TABLE "public"."contract_documents" TO "anon";
GRANT ALL ON TABLE "public"."contract_documents" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_documents" TO "service_role";



GRANT ALL ON TABLE "public"."contract_links" TO "anon";
GRANT ALL ON TABLE "public"."contract_links" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_links" TO "service_role";



GRANT ALL ON TABLE "public"."contract_milestones" TO "anon";
GRANT ALL ON TABLE "public"."contract_milestones" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_milestones" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."contract_reminder_log" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."contract_reminder_log" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_reminder_log" TO "service_role";



GRANT ALL ON TABLE "public"."contract_roles" TO "anon";
GRANT ALL ON TABLE "public"."contract_roles" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_roles" TO "service_role";



GRANT ALL ON TABLE "public"."contract_settings" TO "anon";
GRANT ALL ON TABLE "public"."contract_settings" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_settings" TO "service_role";



GRANT ALL ON TABLE "public"."contract_signatories" TO "anon";
GRANT ALL ON TABLE "public"."contract_signatories" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_signatories" TO "service_role";



GRANT ALL ON TABLE "public"."contract_types" TO "anon";
GRANT ALL ON TABLE "public"."contract_types" TO "authenticated";
GRANT ALL ON TABLE "public"."contract_types" TO "service_role";



GRANT ALL ON TABLE "public"."corpus_documents" TO "anon";
GRANT ALL ON TABLE "public"."corpus_documents" TO "authenticated";
GRANT ALL ON TABLE "public"."corpus_documents" TO "service_role";



GRANT ALL ON TABLE "public"."department_approvals" TO "anon";
GRANT ALL ON TABLE "public"."department_approvals" TO "authenticated";
GRANT ALL ON TABLE "public"."department_approvals" TO "service_role";



GRANT ALL ON TABLE "public"."email_log" TO "anon";
GRANT ALL ON TABLE "public"."email_log" TO "authenticated";
GRANT ALL ON TABLE "public"."email_log" TO "service_role";



GRANT ALL ON TABLE "public"."group_memberships" TO "anon";
GRANT ALL ON TABLE "public"."group_memberships" TO "authenticated";
GRANT ALL ON TABLE "public"."group_memberships" TO "service_role";



GRANT ALL ON TABLE "public"."licenses" TO "anon";
GRANT ALL ON TABLE "public"."licenses" TO "authenticated";
GRANT ALL ON TABLE "public"."licenses" TO "service_role";



GRANT ALL ON TABLE "public"."linked_accounts" TO "anon";
GRANT ALL ON TABLE "public"."linked_accounts" TO "authenticated";
GRANT ALL ON TABLE "public"."linked_accounts" TO "service_role";



GRANT ALL ON TABLE "public"."ministry_ids" TO "anon";
GRANT ALL ON TABLE "public"."ministry_ids" TO "authenticated";
GRANT ALL ON TABLE "public"."ministry_ids" TO "service_role";



GRANT ALL ON TABLE "public"."profile_link_tokens" TO "anon";
GRANT ALL ON TABLE "public"."profile_link_tokens" TO "authenticated";
GRANT ALL ON TABLE "public"."profile_link_tokens" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";



GRANT ALL ON TABLE "public"."provisioning_log" TO "anon";
GRANT ALL ON TABLE "public"."provisioning_log" TO "authenticated";
GRANT ALL ON TABLE "public"."provisioning_log" TO "service_role";



GRANT ALL ON TABLE "public"."renewals" TO "anon";
GRANT ALL ON TABLE "public"."renewals" TO "authenticated";
GRANT ALL ON TABLE "public"."renewals" TO "service_role";



GRANT ALL ON TABLE "public"."rev_admins" TO "anon";
GRANT ALL ON TABLE "public"."rev_admins" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_admins" TO "service_role";



GRANT ALL ON TABLE "public"."rev_answers" TO "anon";
GRANT ALL ON TABLE "public"."rev_answers" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_answers" TO "service_role";



GRANT ALL ON TABLE "public"."rev_checkins" TO "anon";
GRANT ALL ON TABLE "public"."rev_checkins" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_checkins" TO "service_role";



GRANT ALL ON TABLE "public"."rev_comments" TO "anon";
GRANT ALL ON TABLE "public"."rev_comments" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_comments" TO "service_role";



GRANT ALL ON TABLE "public"."rev_departments" TO "anon";
GRANT ALL ON TABLE "public"."rev_departments" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_departments" TO "service_role";



GRANT ALL ON TABLE "public"."rev_goals" TO "anon";
GRANT ALL ON TABLE "public"."rev_goals" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_goals" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_launches" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_launches" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_launches" TO "service_role";



GRANT ALL ON TABLE "public"."rev_participants" TO "anon";
GRANT ALL ON TABLE "public"."rev_participants" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_participants" TO "service_role";



GRANT ALL ON TABLE "public"."rev_questions" TO "anon";
GRANT ALL ON TABLE "public"."rev_questions" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_questions" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_reminder_log" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_reminder_log" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_reminder_log" TO "service_role";



GRANT ALL ON TABLE "public"."rev_required_reviews" TO "anon";
GRANT ALL ON TABLE "public"."rev_required_reviews" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_required_reviews" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_reviews" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_reviews" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_reviews" TO "service_role";



GRANT ALL ON TABLE "public"."rev_settings" TO "anon";
GRANT ALL ON TABLE "public"."rev_settings" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_settings" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_signoffs" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rev_signoffs" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_signoffs" TO "service_role";



GRANT ALL ON TABLE "public"."rev_super_admins" TO "anon";
GRANT ALL ON TABLE "public"."rev_super_admins" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_super_admins" TO "service_role";



GRANT ALL ON TABLE "public"."rev_templates" TO "anon";
GRANT ALL ON TABLE "public"."rev_templates" TO "authenticated";
GRANT ALL ON TABLE "public"."rev_templates" TO "service_role";



GRANT ALL ON TABLE "public"."sco_codes" TO "anon";
GRANT ALL ON TABLE "public"."sco_codes" TO "authenticated";
GRANT ALL ON TABLE "public"."sco_codes" TO "service_role";



GRANT ALL ON TABLE "public"."subscriptions" TO "anon";
GRANT ALL ON TABLE "public"."subscriptions" TO "authenticated";
GRANT ALL ON TABLE "public"."subscriptions" TO "service_role";



GRANT ALL ON TABLE "public"."suite_keys" TO "anon";
GRANT ALL ON TABLE "public"."suite_keys" TO "authenticated";
GRANT ALL ON TABLE "public"."suite_keys" TO "service_role";



GRANT ALL ON TABLE "public"."suite_keys_current" TO "anon";
GRANT ALL ON TABLE "public"."suite_keys_current" TO "authenticated";
GRANT ALL ON TABLE "public"."suite_keys_current" TO "service_role";



GRANT ALL ON TABLE "public"."team_hierarchy_imports" TO "anon";
GRANT ALL ON TABLE "public"."team_hierarchy_imports" TO "authenticated";
GRANT ALL ON TABLE "public"."team_hierarchy_imports" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "finance" GRANT ALL ON SEQUENCES TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "finance" GRANT ALL ON FUNCTIONS TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "finance" GRANT ALL ON TABLES TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";
































-- ─── PG_CRON JOBS ───────────────────────────────────────────────────────────
do $u$ begin perform cron.unschedule('contract-daily-reminders'); exception when others then null; end $u$;
select cron.schedule('contract-daily-reminders', '0 13 * * *', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/contract-reminders'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer '' || (select decrypted_secret from vault.decrypted_secrets where name = ''cron_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('drain-notifications'); exception when others then null; end $u$;
select cron.schedule('drain-notifications', '* * * * *', 'select finance.drain_notification_outbox()');

do $u$ begin perform cron.unschedule('drain-storage-purge'); exception when others then null; end $u$;
select cron.schedule('drain-storage-purge', '*/2 * * * *', 'select finance.drain_storage_purge_queue()');

do $u$ begin perform cron.unschedule('helpdesk-kb-nightly-review'); exception when others then null; end $u$;
select cron.schedule('helpdesk-kb-nightly-review', '35 3 * * *', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/kb-nightly-review'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''x-helpdesk-secret'', (select decrypted_secret from vault.decrypted_secrets where name = ''helpdesk_kb_refresh_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('helpdesk-purge-deleted-tickets'); exception when others then null; end $u$;
select cron.schedule('helpdesk-purge-deleted-tickets', '41 3 * * *', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/purge-deleted-tickets'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''x-helpdesk-secret'', (select decrypted_secret from vault.decrypted_secrets where name = ''helpdesk_purge_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('helpdesk-refresh-kb-cache'); exception when others then null; end $u$;
select cron.schedule('helpdesk-refresh-kb-cache', '17 3 * * *', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/refresh-kb-cache'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''x-helpdesk-secret'', (select decrypted_secret from vault.decrypted_secrets where name = ''helpdesk_kb_refresh_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('helpdesk-sync-kb-articles'); exception when others then null; end $u$;
select cron.schedule('helpdesk-sync-kb-articles', '23 * * * *', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/sync-kb-articles'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''x-helpdesk-secret'', (select decrypted_secret from vault.decrypted_secrets where name = ''helpdesk_kb_refresh_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('purge-requests-monthly'); exception when others then null; end $u$;
select cron.schedule('purge-requests-monthly', '0 3 1 * *', 'select finance.purge_eligible_requests(''scheduler'')');

do $u$ begin perform cron.unschedule('reap-notifications'); exception when others then null; end $u$;
select cron.schedule('reap-notifications', '*/5 * * * *', 'select finance.reap_stuck_notifications()');

do $u$ begin perform cron.unschedule('weekly-pending-reminders'); exception when others then null; end $u$;
select cron.schedule('weekly-pending-reminders', '5 13 * * 1', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/send-pending-reminders'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer '' || (select decrypted_secret from vault.decrypted_secrets where name = ''cron_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

do $u$ begin perform cron.unschedule('weekly-renewal-reminders'); exception when others then null; end $u$;
select cron.schedule('weekly-renewal-reminders', '0 13 * * 1', '
  select net.http_post(
    url := ''https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/send-renewal-reminders'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer '' || (select decrypted_secret from vault.decrypted_secrets where name = ''cron_secret'')
    ),
    body := ''{}''::jsonb
  );
  ');

