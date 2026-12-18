# License Manager — developer context for Claude

SIL software license/subscription request-and-approval tool. React + Vite +
Tailwind frontend, Supabase (Postgres + Auth + RLS + Edge Functions) backend.
Ported from a Google Apps Script app (kept in `gas-legacy/` for reference only).
`README.md` has the feature tour; `SETUP.md` has the one-time external setup.
This file is the fast on-ramp — keep it short and current.

> **Maintenance:** refreshed weekly by a scheduled task. See "Weekly refresh
> routine" at the bottom. Last reviewed: **2026-11-02** at commit `2d633f8`
> (v0.2.10).

## 1. Get the repo running

```bash
git clone https://github.com/sil-org/license-manager && cd license-manager
cp .env.example .env     # fill VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY, VITE_SSO_PROVIDER_ID
npm install
npm run dev              # http://localhost:<port from vite.config.js> (fixed, strictPort —
                         # the Supabase OAuth redirect allowlist is keyed to that exact port)
npm run build            # production build (what Amplify runs)
```

- Node 22 works. There is **no lint and no frontend test suite**; `npm run build`
  is the only automated check for the frontend.
- Edge Function tests need Deno: `deno test supabase/functions/send-email/auth_test.ts`
  and `deno run -A --no-check supabase/functions/send-email/e2e_check.ts`.
- Real sign-in requires Google OAuth (SIL accounts) against the shared Supabase
  project. The `.env` values (Supabase URL/anon key, SSO provider ID) are in the
  **1Password "license manager" vault**; never commit `.env`.
- Make yourself admin after first sign-in: see `SETUP.md` §8.

## 2. Architecture in one screen

- `src/pages/` (user pages) and `src/pages/admin/` (admin tabs); routes in
  `src/App.jsx`, nav in `src/navLinks.js`. `src/lib/*.js` are thin wrappers
  that call Supabase RPCs. `src/context/AuthContext.jsx` owns the session.
- **Business logic lives in Postgres RPCs, not the frontend** (approval rules,
  status transitions, SuiteKey matching/merging, finance math). The UI just calls
  them. Authorization is RLS + RPC checks.
- `supabase/schema.sql` = auth kernel (profiles, linked accounts, roles).
  `supabase/schema_licenses.sql` = living domain schema (re-runnable; enums are
  guarded). **The Supabase project is shared with other SIL apps** (e.g. a
  contracts app), so a valid session alone is not enough — check the
  `linked_accounts`/profile for this app.
- `supabase/functions/` Edge Functions, all deployed with `--no-verify-jwt`, so
  **each must authenticate its own callers** (see `supabase/functions/README.md`).
  Functions: `send-email` (Resend), `feedback` (emails help desk),
  `classify-approver-email`, `sync-group-memberships`, `sync-provisioning`
  (adapter framework; CubeBackup first), `send-renewal-reminders`,
  `send-pending-reminders`.
- Hosting: AWS Amplify auto-builds the frontend on push to `main`. GitHub
  Actions (`.github/workflows/deploy.yml`) only deploys Edge Functions on push
  to `main`. HSTS is being ramped in `customHttp.yml` (currently max-age 1 month).
- `.github/workflows/dr-schema-snapshot.yml` dumps the live DB (functions, RLS,
  grants, pg_cron jobs) to `supabase/dr/restore.sql` via `supabase db dump`
  against the **Session pooler** connection string (`SUPABASE_DB_URL` secret) —
  not Transaction pooler (`pg_dump` needs session-level consistency Transaction
  mode breaks) and not the direct host (IPv6-only; GitHub runners are IPv4-only).
  Runs on push to `main`, daily at 06:11 UTC, and on demand; commits only on
  change, tagged `[skip-cd]` so Amplify doesn't rebuild for a schema-only commit.
  It ran on every trigger from its introduction (546e428, ~2026-12-11) through
  2026-12-18 with `--db-url cannot be empty` — `SUPABASE_DB_URL` was never added
  as a repo secret, only `SUPABASE_ACCESS_TOKEN`/`SUPABASE_PROJECT_REF` existed.
  Fixed 2026-12-18 (Kate added the secret); a manual `workflow_dispatch` run
  confirmed it now succeeds and produced the first real `supabase/dr/restore.sql`
  (commit `0660bc4`). If this file is ever missing/stale again, check the
  workflow's run history first, not the SQL itself.

## 3. Database migration workflow

- New migrations are numbered files in `supabase/pending/` (latest: `102_*`).
  They're run by hand, in order, in the Supabase SQL Editor, then folded into
  `schema_licenses.sql`. Numbers 72, 78, 79, 83, 84 and 85 each have two files,
  and 76 is absent — pick the next free number above the highest (103+).
- Whenever you change an RPC signature, drop the old overload (an overload
  ambiguity caused issue #23, and again — same mechanism — migration 92, fixed
  by 93 below). `create or replace function` only replaces a function with the
  *exact same argument types*; adding a trailing parameter, even with a
  default, creates a second overload and leaves the original in place. If you
  need to widen a shared helper for a new caller, give the new signature its
  own name instead (see 93's `admin_is_suite_key_owner()` etc.) rather than
  overloading the one existing call sites already use.
- All of `supabase/pending/` through 89 has been applied to production: 83 (Kate,
  2026-11-02); `84_monthly_subscription_spend` (2026-11-04); `85_block_duplicate_requests_and_cancel_on_opt_out`
  (2026-11-05); `85_annual_null_price_fallback` and 86–89 (2026-11-11). Other branches may
  also use 84 — check them before assuming a number is free. 90–95 are this branch's
  (case-insensitive SuiteKey owner matching, admin View As, resolve_profile concurrency
  fix). `92_admin_view_as_action_center` was live in production (confirmed by its bug —
  see next) but not yet reflected in `schema_licenses.sql`; 90/91/94/95 status vs.
  production still not reconfirmed here; verify before assuming applied.
  `93_fix_view_as_overload_ambiguity` applied (Kate, 2026-12-17), not yet folded into
  `schema_licenses.sql`: 92 added a trailing default-valued `p_email` param to
  `is_suite_key_owner()`/`is_suite_key_owner_any()`/`is_service_manager_for()`/
  `can_approve_renewal_for_key()` via `create or replace`, meaning to widen them in
  place for admin "View As" — but Postgres doesn't replace a function whose argument
  list differs, it creates a second overload instead. Every pre-existing 1-arg call
  site (`get_my_pending_approvals()`, `approve_subscription()`, `decline_subscription()`,
  RLS policies, etc.) then hit `function is_suite_key_owner(text) is not unique` —
  seen live as a white Action Center page and Approve/Decline silently doing nothing
  (also hit SuiteKey Charges and Admin > All Subscriptions earlier the same way). 93
  gives View As its own `admin_is_suite_key_owner()`/etc. (required target email, no
  default) and the four `admin_pending_*_for` RPCs now call those instead, then drops
  the stray overloads 92 created — the original helpers are untouched. General lesson
  for next time (also in Conventions below): `create or replace` cannot widen an RPC's
  argument list without creating a second overload; give a new signature its own name.
  `96_allow_shared_ministry_id` applied (Kate, 2026-12-07) and folded into
  `schema_licenses.sql`: drops `ministry_ids.ministry_id`'s unique constraint (and the
  FK it forced on `subscriptions.ministry_id`) — a ministry/support account number can
  be shared by more than one person (e.g. spouses), which the old 1:1 constraint broke
  with "duplicate key value violates unique constraint ministry_ids_ministry_id_key" on
  signup. `97_active_subscription_counts_by_license` applied (Kate, 2026-12-15) and
  folded into `schema_licenses.sql`: adds `admin_active_subscription_counts()`, backing
  Admin -> All Subscriptions' "Copy subscription counts" button (per-active-license
  active/in-use headcounts, formatted for pasting into a report).
  `98_ministry_id_charges` applied (Kate, 2026-12-15) and folded into `schema_licenses.sql`:
  adds `is_ministry_id_holder()`/`get_my_ministry_ids()` and widens subscriptions' RLS so a
  Ministry ID holder can read every subscription charged to a Ministry ID they hold, not
  just their own row — backs the /ministry-id-charges page (mirrors SuiteKey
  Charges; read-only, since Ministry ID billing has no approval authority to extend).
  `99_my_spend` applied (Kate, 2026-12-15) and folded into `schema_licenses.sql`: adds
  `get_my_spend()` (get_team_spend() narrowed to just the caller, no reports) — backs My
  Subscriptions' MySpendCard, so anyone (not just a SuiteKey owner or a manager) can see
  their own total SuiteKey/Ministry ID/GTIS spend for a fiscal year. Note: this whole
  actual/projected spend ledger chain (`get_suite_key_spend()`, `get_team_spend()`,
  `subscription_actual_fy_amount()`, `calendar_month_span()`/`calendar_month_span_exact()`,
  and `renewals.renewal_price` itself) is live in production from pending/68–73 but
  **not folded into `schema_licenses.sql`** — a pre-existing gap, not introduced here.
  `schema_licenses.sql`'s `renewals` table is missing `renewal_price` as a result; don't
  assume the file's table defs are complete for this feature. `100_finance_export_exclude_gtis`
  applied (Kate, 2026-12-15) and folded into `schema_licenses.sql`: `get_finance_export()`
  now excludes `billing_type = 'gtis'` outright — GTIS is centrally paid for, never billed
  to a SuiteKey or Ministry ID, so it had nothing to reconcile against an invoice.
  `101_finance_export_billable_in_window` applied (Kate, 2026-12-15) and folded into
  `schema_licenses.sql`: narrows `get_finance_export()` to rows with a real billing
  event (signup or renewal opt-in) inside the requested date range — an `active`
  subscription years old with nothing billed in the window no longer appears — and
  prefers the recorded `price_at_signup` over the `calc_prorated_cost()` estimate for
  the `cost` column, falling back to the estimate only when `price_at_signup` is null.
  `102_finance_export_license_filter` applied (Kate, 2026-12-16) and folded into
  `schema_licenses.sql`: adds an optional `p_license_ids` array param to
  `get_finance_export()` backing Finance Export's license multiselect (null/empty =
  all, unchanged default). Anything above 102 is unapplied until told otherwise. (87/88: `get_suite_key_spend()`
  / `get_team_spend()` return `estimated_count`, which drives the "Est." chip on SuiteKey
  Charges / My Team. 89: `subscriptions` BEFORE INSERT trigger raises `fy` to the FY of
  `start_date` if lower, non-legacy rows only.)
- Spend tiles (SuiteKey Charges, My Team) = `subscription_actual_fy_amount()` (annual:
  signup fragment + decided renewals; monthly: whole months billed; gtis: license
  price/12) + a projected undecided-renewal estimate (price + 10%, only once the
  signup term has ended). Null `price_at_signup` (legacy imports) is estimated at
  the license's current price. Test as a user by impersonating in a transaction
  (`set local role authenticated` + `request.jwt.claim.sub`), then `rollback`.

## 4. Conventions

- Develop on the branch you're assigned; don't push to `main` directly; don't
  open a PR unless asked. Bump `package.json` version for user-visible changes
  (recent commits do this).
- Don't put user emails or other PII from GitHub issues into committed files.
- SIL brand kit applies to UI (colors/typography per `sil-app-template`).

## 5. Outstanding to-dos (as of 2026-11-02)

**Open PRs**
- #27 Dependabot: fast-uri 3.1.8 → 3.1.9 (security fixes; dev-only transitive dep) — recommend merge.
- #28 Dependabot: serialize-javascript 7.0.7 → 7.1.4 (security fixes; dev-only transitive dep, build tooling) — recommend merge.

**Open GitHub issues** (all user-submitted; none assigned)
- Bugs: #23 "Could not choose the best candidate function" when requesting
  Claude Premium (likely the duplicate `request_subscription` overload —
  migration 81 dropped one; verify it's applied in prod, then close);
  #8 Storage quota form shows FY2026 instead of FY2027 (the form bug itself was
  fixed 2026-10-01 in `834325a`; subscriptions requested before that may have
  `fy` = calendar year, i.e. `fy` < the FY of `start_date`; `fy` > that is normal —
  `opt_in_renewal()` bumps it); #6 SuiteKey change on
  renewable subscriptions.
- Requests: #5, #7 change SuiteKey on existing subscriptions (same need as #6 —
  a user-facing "change SuiteKey" flow doesn't exist); #17 charge missing from
  project YTD statement (investigate billing/ledger, may be support-only);
  #10 Gemini comment (likely no action); #3 renewal notices to target account +
  requester (reminder functions were built for this — confirm and close);
  #2 show price paid on every subscription (migrations 71/72/77 touched this —
  confirm remaining gap).

**Known unfinished work** (from `README.md` "What's not ported yet")
- Schedule the four cron-style Edge Functions: `sync-group-memberships`,
  `sync-provisioning`, `send-renewal-reminders`, `send-pending-reminders`
  (reminders via pg_cron in `supabase/pending/35_*`; the other two need setup).
- `sync-group-memberships` needs a Google Workspace domain-wide-delegation
  service account before it can run.
- Adding users to a license's own Google Group on activation — not built.
- One-time import of historical GAS data via Admin → Import — not yet run.
- Requesting on behalf of someone else — partially supported
  (`p_recipient_email`); README still says not ported, reconcile.
- `supabase/functions/sync-provisioning/adapters/cubebackup.ts:109` — TODO:
  verify CubeBackup API before relying on it in production.
- `IDEAS.md` backlog is empty.

## 6. Weekly refresh routine (for the scheduled task)

1. `git fetch origin main`; compare `origin/main` to the "Last reviewed" commit
   above (`git log <sha>..origin/main --oneline`). Also check open PRs/issues
   (GitHub MCP tools; `gh` is not available).
2. **If nothing changed** (no new commits, and no change in open PRs/issues),
   stop without editing or pushing anything.
3. If something changed, update this file only where needed: setup steps,
   architecture notes, latest migration number, the to-do list (add new, strike
   finished), and the "Last reviewed" line. Cross-check `README.md`/`SETUP.md`
   for staleness but prefer fixing those separately and briefly.
4. Commit to the assigned `claude/…` branch and push. No PR unless asked.
