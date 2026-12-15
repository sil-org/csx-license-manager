import { useEffect, useState } from 'react'
import AppLayout from '../components/AppLayout'
import { getLinks } from '../navLinks'
import { getMyMinistryIdCharges } from '../lib/ministryIdCharges'
import { fyLabel, STATUS_LABEL, STATUS_COLOR, formatPrice, currentPeriodPrice } from '../lib/subscriptionDisplay'

// Mirrors SuiteKey Charges, for the other self-owned billing path: every
// charge against any Ministry ID the signed-in user holds, not just their
// own row (My Subscriptions already covers that). Unlike SuiteKey Charges,
// there's nothing to act on here — Ministry ID billing skips approval
// entirely, so a holder has no authority over anyone else's subscription,
// just visibility into what's charged to the ID they share (e.g. spouses —
// see supabase/pending/96_allow_shared_ministry_id.sql). Not role-gated,
// same convention as Action Center/My Team/SuiteKey Charges: empty unless
// you hold at least one Ministry ID.
export default function MinistryIdCharges() {
  const [charges, setCharges] = useState(null)
  const [ministryIds, setMinistryIds] = useState([])
  const [error, setError] = useState(null)

  useEffect(() => {
    getMyMinistryIdCharges()
      .then(({ charges, ministryIds }) => { setCharges(charges); setMinistryIds(ministryIds) })
      .catch(e => setError(e.message))
  }, [])

  return (
    <AppLayout appName="License Manager" links={getLinks()}>
      <div className="max-w-4xl mx-auto p-6">
        <h1 className="font-display text-2xl font-bold text-brand mb-1">Ministry ID Charges</h1>
        {ministryIds.length > 0 && (
          <p className="text-sm text-gray-500 mb-6">Ministry ID{ministryIds.length === 1 ? '' : 's'}: {ministryIds.join(', ')}</p>
        )}

        {error && <p className="text-sil-red mb-4">{error}</p>}
        {!charges && !error && <p className="text-gray-400">Loading…</p>}
        {charges?.length === 0 && (
          <p className="text-gray-400">
            Nothing to show — you don't have a Ministry ID on file, or none have a charge against them yet.
          </p>
        )}

        {charges?.length > 0 && (
          <div className="bg-white rounded-xl shadow-xs overflow-x-auto">
            <table className="w-full text-sm">
              <thead className="text-left text-gray-400 border-b">
                <tr>
                  <th className="p-3">Ministry ID</th>
                  <th className="p-3">User</th>
                  <th className="p-3">License</th>
                  <th className="p-3">FY</th>
                  <th className="p-3">Price</th>
                  <th className="p-3">Charged</th>
                  <th className="p-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y">
                {charges.map(sub => {
                  const price = currentPeriodPrice(sub)
                  return (
                    <tr key={sub.id}>
                      <td className="p-3 font-medium text-brand">{sub.ministry_id}</td>
                      <td className="p-3">{sub.user_email}</td>
                      <td className="p-3">{sub.license?.name}</td>
                      <td className="p-3 text-gray-500">{fyLabel(sub) || '—'}</td>
                      <td className="p-3 text-gray-500">{price != null ? formatPrice(price) : '—'}</td>
                      <td className="p-3 text-gray-500 whitespace-nowrap">{sub.activated_at || sub.start_date}</td>
                      <td className={`p-3 ${STATUS_COLOR[sub.status]}`}>{STATUS_LABEL[sub.status]}</td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </AppLayout>
  )
}
