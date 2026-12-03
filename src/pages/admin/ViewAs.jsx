import { useEffect, useState } from 'react'
import AppLayout from '../../components/AppLayout'
import AdminTabs from '../../components/AdminTabs'
import { getLinks } from '../../navLinks'
import { getProfiles, getActionCenterFor } from '../../lib/admin'

// Read-only diagnostic: "what does this person's Action Center show, and
// why." No approve/decline/confirm/provision actions here on purpose — an
// admin can see what someone would see, never act as them (see
// supabase/pending/92_admin_view_as_action_center.sql). Built directly off
// the ILVOrgDev-U_MXB/Dan ticket, where the only way to check "is Dan's
// owner-match actually failing" was reading SQL by hand.
export default function ViewAs() {
  const [profiles, setProfiles] = useState(null)
  const [search, setSearch] = useState('')
  const [selected, setSelected] = useState(null)
  const [data, setData] = useState(null)
  const [error, setError] = useState(null)

  useEffect(() => { getProfiles().then(setProfiles).catch(e => setError(e.message)) }, [])

  function selectProfile(p) {
    setSelected(p)
    setSearch('')
    setData(null)
    setError(null)
    getActionCenterFor(p.primary_email).then(setData).catch(e => setError(e.message))
  }

  const q = search.trim().toLowerCase()
  const matches = q
    ? profiles?.filter(p => p.primary_email.toLowerCase().includes(q) || (p.display_name || '').toLowerCase().includes(q)).slice(0, 8)
    : []

  const nothingToDo = data && !data.verifications?.length && !data.approvals?.length && !data.renewals?.length && !data.provisioning?.length

  return (
    <AppLayout appName="License Manager" links={getLinks()}>
      <div className="max-w-6xl mx-auto p-6">
        <AdminTabs />
        <h1 className="font-display text-2xl font-bold text-brand mb-2">Admin — View As</h1>
        <p className="text-sm text-gray-500 mb-6">
          See exactly what someone's Action Center shows them, read-only. Nothing here can approve,
          decline, confirm, or provision anything — it's a diagnostic view only.
        </p>

        <div className="relative mb-6">
          <input
            type="text"
            value={selected ? selected.primary_email : search}
            onChange={e => { setSearch(e.target.value); setSelected(null); setData(null) }}
            placeholder="Search by name or email…"
            className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm"
          />
          {matches?.length > 0 && !selected && (
            <div className="absolute z-10 mt-1 w-full bg-white border border-gray-200 rounded-lg shadow-lg overflow-hidden">
              {matches.map(p => (
                <button
                  key={p.id}
                  onClick={() => selectProfile(p)}
                  className="block w-full text-left px-3 py-2 text-sm hover:bg-brand/5"
                >
                  <span className="font-medium">{p.display_name || p.primary_email}</span>
                  {p.display_name && <span className="text-gray-400 ml-2">{p.primary_email}</span>}
                </button>
              ))}
            </div>
          )}
        </div>

        {error && <p className="text-sil-red mb-4">{error}</p>}

        {selected && data && (
          <div className="bg-brand/6 border border-brand/20 rounded-xl p-4 mb-6 text-sm text-gray-700">
            Viewing <span className="font-medium">{selected.display_name || selected.primary_email}</span>'s Action
            Center ({selected.primary_email}).
          </div>
        )}

        {nothingToDo && (
          <p className="text-gray-400">Nothing needs this person's attention right now.</p>
        )}

        {data?.verifications?.length > 0 && (
          <Section title="SuiteKey verification needed">
            {data.verifications.map(sub => (
              <Row key={sub.id} title={sub.license_name} sub={`SuiteKey ${sub.suite_key} · ${sub.user_email}`} />
            ))}
          </Section>
        )}

        {data?.approvals?.length > 0 && (
          <Section title="Pending approvals">
            {data.approvals.map(sub => (
              <Row key={sub.id} title={sub.license_name} sub={`${sub.user_email} · ${sub.suite_key}`} />
            ))}
          </Section>
        )}

        {data?.renewals?.length > 0 && (
          <Section title="Renewal approvals (SuiteKey changed)">
            {data.renewals.map(sub => (
              <Row key={sub.id} title={`${sub.license_name} — FY${sub.fiscal_year} renewal`} sub={`${sub.user_email} · ${sub.suite_key}`} />
            ))}
          </Section>
        )}

        {data?.provisioning?.length > 0 && (
          <Section title="Needs provisioning">
            {data.provisioning.map(sub => (
              <Row key={sub.id} title={sub.license_name} sub={`${sub.user_email} · ${sub.suite_key}`} />
            ))}
          </Section>
        )}
      </div>
    </AppLayout>
  )
}

function Section({ title, children }) {
  return (
    <div className="mb-8">
      <h2 className="text-sm font-semibold text-gray-500 uppercase tracking-wide mb-3">{title}</h2>
      <div className="space-y-2">{children}</div>
    </div>
  )
}

function Row({ title, sub }) {
  return (
    <div className="bg-white rounded-xl shadow-xs p-4">
      <p className="font-medium text-brand">{title}</p>
      <p className="text-xs text-gray-400">{sub}</p>
    </div>
  )
}
