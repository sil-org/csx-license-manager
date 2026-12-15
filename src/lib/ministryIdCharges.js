import { supabase } from './supabase'

// Mirrors getMySuiteKeyCharges() in suiteKeyCharges.js: every non-cancelled
// subscription charged to any Ministry ID the current user holds — not just
// their own row (that's what My Subscriptions is for). Needed because the
// same Ministry ID is often shared by more than one person (e.g. spouses —
// see supabase/pending/96_allow_shared_ministry_id.sql), so a holder's own
// subscription is only part of what's charged to the ID they share. Uses
// get_my_ministry_ids() rather than a plain select on ministry_ids, since
// that table's RLS only returns the caller's own row, same reasoning as
// get_my_suite_keys() there.
export async function getMyMinistryIdCharges() {
  const { data: held, error: heldError } = await supabase.rpc('get_my_ministry_ids')
  if (heldError) throw heldError
  if (!held?.length) return { charges: [], ministryIds: [] }

  const ministryIds = held.map(id => (typeof id === 'string' ? id : id.get_my_ministry_ids))
  const { data, error } = await supabase
    .from('subscriptions')
    .select('*, license:licenses(name, vendor, category)')
    .in('ministry_id', ministryIds)
    .neq('status', 'cancelled')
    .order('ministry_id')
  if (error) throw error
  return { charges: data, ministryIds }
}
