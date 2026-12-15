-- Fixes "duplicate key value violates unique constraint
-- ministry_ids_ministry_id_key" on signup/request_subscription() when a
-- Wycliffe/SIL ministry (support) account number is entered that's already
-- on file under a different email — the common case being two staff (e.g.
-- spouses) who share one ministry account number but each have their own
-- license-manager login.
--
-- ministry_ids.email is the real identity key here (one number on file per
-- person, upserted via `on conflict (email)`); the `ministry_id` column was
-- additionally declared `unique`, which assumes a 1:1 person<->number
-- mapping that doesn't hold. Drop that constraint so more than one email can
-- record the same number.
--
-- subscriptions.ministry_id had a FK into ministry_ids(ministry_id), which
-- requires the referenced column to stay unique, so it has to go too.
-- request_subscription() and the import RPCs always upsert the ministry_ids
-- row before inserting/updating a subscription that points at it (see the
-- "Must precede the subscriptions insert" comments in schema_licenses.sql),
-- so that invariant is already enforced procedurally — it just won't be
-- declared at the DB level anymore. Add a plain index in its place since
-- ministry_id is no longer backed by a unique index.

alter table subscriptions drop constraint if exists subscriptions_ministry_id_fkey;
alter table ministry_ids drop constraint if exists ministry_ids_ministry_id_key;
create index if not exists ministry_ids_ministry_id_idx on ministry_ids (ministry_id);
