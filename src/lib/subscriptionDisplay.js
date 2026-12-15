// Shared display helpers for subscription rows — used across My Subscriptions,
// My Team, SuiteKey Charges, Ministry ID Charges, and outbound emails, so
// this logic lives in exactly one place instead of being copy-pasted per page.

import { fiscalYearOf } from './fiscalYear'

// Postgres numeric columns come through supabase-js as strings, hence the
// Number().
export function formatPrice(price) {
  const n = Number(price)
  return n % 1 === 0 ? `$${n}` : `$${n.toFixed(2)}`
}

// price_at_signup is frozen at whatever it was the day the subscription was
// first created — opt_in_renewal() bumps sub.fy to the new fiscal year but
// never updates price_at_signup itself. The real price for a later FY lives
// on the matching renewals row instead (opt_in_renewal() snapshots the
// license's price there at decision time), so once a subscription has
// renewed at least once, price_at_signup is stale.
//
// Only request_subscription() and opt_in_renewal() ever set sub.fy, and the
// latter always writes a matching renewals row in the same breath — so
// sub.fy outrunning both a renewals row AND its own signup year only
// happens for legacy-imported subscriptions, whose fy was carried straight
// over from the old GAS sheet across years with no renewals trail at all.
// For those (and for anything else that's simply outlived its first term
// with no tracked renewal), the license's current price is a far better
// answer than a possibly years-stale price_at_signup — a SuiteKey/Ministry
// annual subscription is always billed at the current catalog price on
// renewal anyway (same principle as the open_renewal_fy branch in callers).
export function currentPeriodPrice(sub) {
  const decided = sub.renewals?.find(r => r.fiscal_year === sub.fy && r.decision === 'opted_in' && r.renewal_price != null)
  if (decided) return decided.renewal_price
  if (sub.price_at_signup != null && sub.fy === fiscalYearOf(sub.start_date)) return sub.price_at_signup
  return sub.license?.price ?? null
}

export const STATUS_LABEL = {
  pending_sk_verification: 'Awaiting SuiteKey verification',
  pending: 'Awaiting approval',
  approved: 'Approved — being provisioned',
  active: 'Active',
  declined: 'Declined',
  revoked: 'Revoked',
  cancelled: 'Cancelled',
}

export const STATUS_COLOR = {
  pending_sk_verification: 'text-sil-yellow',
  pending: 'text-sil-yellow',
  approved: 'text-sil-light-blue',
  active: 'text-sil-green',
  declined: 'text-sil-red',
  revoked: 'text-sil-red',
  cancelled: 'text-gray-400',
}

// Same palette as STATUS_COLOR, as a pill background+text combo for cards
// (e.g. My Subscriptions) instead of plain colored text.
export const STATUS_BADGE = {
  pending_sk_verification: 'bg-sil-yellow/10 text-sil-yellow',
  pending: 'bg-sil-yellow/10 text-sil-yellow',
  approved: 'bg-sil-light-blue/10 text-sil-light-blue',
  active: 'bg-sil-green/10 text-sil-green',
  declined: 'bg-sil-red/10 text-sil-red',
  revoked: 'bg-sil-red/10 text-sil-red',
  cancelled: 'bg-gray-100 text-gray-400',
}

// Terminal, no-longer-relevant statuses — hidden by default on My
// Subscriptions and My Team so old cancelled/declined/revoked requests don't
// clutter the list of what's actually current.
export const INACTIVE_STATUSES = ['cancelled', 'declined', 'revoked']

// True when cancelling this subscription leaves a recurring charge behind —
// an annual, non-free subscription billed to a SuiteKey or Ministry ID keeps
// charging that key until someone else requests the license. GTIS-funded and
// free billing have no committed key on the hook, so they're
// excluded even though shouldShowRenewal() above only excludes GTIS.
export function suiteKeyKeepsBillingAfterCancel(sub) {
  return sub.billing_cycle === 'annual'
    && (sub.billing_type === 'suite_key' || sub.billing_type === 'ministry')
    && Number(sub.license?.price) > 0
}

// billing_cycle -> unit text for a price. Keyed off the *subscription's own*
// billing_cycle snapshot (copied from the license at request time — see
// request_license() in schema_licenses.sql), never the license's current
// price_unit column: a license's price/billing_cycle can change after
// signup (e.g. Claude moving from $40/month to $600/year), and pairing an
// old price_at_signup with the license's now-different price_unit produces
// nonsense like "$40 per year" for someone who actually signed up monthly.
export const PRICE_UNIT_LABEL = { annual: 'per year', monthly: 'per month', one_time: 'one-time' }

export function billingLabel(sub) {
  if (sub.billing_type === 'gtis') return 'GTIS'
  if (sub.billing_type === 'ministry') return `Ministry ID ${sub.ministry_id}`
  if (sub.billing_type === 'free') return 'Free'
  return sub.suite_key
}

// Fiscal year isn't a meaningful concept for month-to-month billing or
// GTIS-sponsored licenses, which don't follow the FY renewal cycle — hide it
// rather than show a number that doesn't mean anything for these.
export function shouldShowFY(sub) {
  return sub.billing_cycle !== 'monthly' && sub.billing_type !== 'gtis'
}

export function fyLabel(sub) {
  return shouldShowFY(sub) ? `FY${sub.fy}` : null
}

// Next occurrence of the 1st of renewalMonth — this year if it hasn't
// happened yet, otherwise next year. Mirrors Emails.gs's renewal-date
// calculation (gas-legacy/src/Emails.gs), used for the renewal-reminder
// email's "Renews <date>" line.
export function nextRenewalLabel(renewalMonth) {
  if (!renewalMonth) return null
  const now = new Date()
  let date = new Date(now.getFullYear(), renewalMonth - 1, 1)
  if (date.getTime() <= now.getTime()) date = new Date(now.getFullYear() + 1, renewalMonth - 1, 1)
  return date.toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' })
}
