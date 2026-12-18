import { useEffect, useRef, useState } from 'react'
import AppLayout from '../../components/AppLayout'
import AdminTabs from '../../components/AdminTabs'
import { getLinks } from '../../navLinks'
import { getFinanceExport, getLicenseOptions } from '../../lib/admin'
import { downloadCsv } from '../../lib/csv'

function todayStr() {
  return new Date().toISOString().split('T')[0]
}
function firstOfMonthStr() {
  const d = new Date()
  return new Date(d.getFullYear(), d.getMonth(), 1).toISOString().split('T')[0]
}

// Lets the admin include/exclude specific licenses from the export.
// Empty selection means "all licenses" — same as before this control existed.
function LicenseMultiSelect({ options, selected, onChange }) {
  const [open, setOpen] = useState(false)
  const ref = useRef(null)

  useEffect(() => {
    function onClickOutside(e) {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', onClickOutside)
    return () => document.removeEventListener('mousedown', onClickOutside)
  }, [])

  function toggle(id) {
    onChange(selected.includes(id) ? selected.filter(x => x !== id) : [...selected, id])
  }

  const label = selected.length === 0
    ? 'All licenses'
    : selected.length === 1
      ? options.find(o => o.id === selected[0])?.name || '1 license'
      : `${selected.length} licenses`

  return (
    <div className="relative" ref={ref}>
      <label className="text-sm text-gray-700 block mb-1">Licenses</label>
      <button
        type="button"
        onClick={() => setOpen(o => !o)}
        className="border border-gray-300 rounded-lg px-3 py-2 text-sm text-left bg-white min-w-[180px]"
      >
        {label}
      </button>
      {open && (
        <div className="absolute z-10 mt-1 w-72 max-h-80 overflow-y-auto bg-white border border-gray-200 rounded-lg shadow-lg p-2">
          <div className="flex justify-between px-2 pb-2 mb-2 border-b text-xs">
            <button type="button" className="text-brand font-medium" onClick={() => onChange(options.map(o => o.id))}>
              Select all
            </button>
            <button type="button" className="text-gray-400 font-medium" onClick={() => onChange([])}>
              Clear
            </button>
          </div>
          {options.map(o => (
            <label key={o.id} className="flex items-center gap-2 px-2 py-1 text-sm hover:bg-gray-50 rounded cursor-pointer">
              <input type="checkbox" checked={selected.includes(o.id)} onChange={() => toggle(o.id)} />
              {o.name}
            </label>
          ))}
        </div>
      )}
    </div>
  )
}

const CSV_HEADER = ['User', 'License', 'Billed to', 'Receiving suite key', 'Cost', 'Price paid', 'Product key', 'Invoice #', 'Started', 'Renewed', 'Status', 'Notes']

function toCsvRow(r) {
  return [
    r.user_email, r.license_name, r.billing_label, r.receiving_suite_key, r.cost, r.price_paid, r.product_key, r.invoice_number,
    r.start_date, r.renewed_date, r.status, r.notes,
  ]
}

// Mirrors GAS's Admin Panel "Finance Export" tab. Pro-rated cost math lives
// in calc_prorated_cost() (supabase/schema_licenses.sql) — see its comment
// for the monthly-vs-annual formulas ported from Catalog.gs.
export default function AdminFinanceExport() {
  const [from, setFrom] = useState(firstOfMonthStr())
  const [to, setTo] = useState(todayStr())
  const [licenseOptions, setLicenseOptions] = useState([])
  const [licenseIds, setLicenseIds] = useState([])
  const [rows, setRows] = useState(null)
  const [error, setError] = useState(null)
  const [loading, setLoading] = useState(false)

  useEffect(() => {
    getLicenseOptions().then(setLicenseOptions).catch(err => setError(err.message))
  }, [])

  async function handlePreview() {
    setLoading(true)
    setError(null)
    try {
      setRows(await getFinanceExport({ from, to, licenseIds }))
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  async function handleExport() {
    setError(null)
    try {
      const data = await getFinanceExport({ from, to, licenseIds })
      downloadCsv(CSV_HEADER, data.map(toCsvRow), `finance-export-${from}-to-${to}.csv`)
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <AppLayout appName="License Manager" links={getLinks()}>
      <div className="max-w-6xl mx-auto p-6">
        <AdminTabs />
        <h1 className="font-display text-2xl font-bold text-brand mb-2">Finance Export</h1>
        <p className="text-sm text-gray-500 mb-6">
          Exports all active subscriptions, plus approved (not-yet-activated) subscriptions started
          in the selected date range. Licenses marked "Pro-rated" calculate cost based on months
          (or days, for monthly billing) remaining until renewal.
        </p>

        <div className="flex items-end gap-3 mb-6">
          <label className="text-sm text-gray-700">
            From
            <input type="date" value={from} onChange={e => setFrom(e.target.value)}
              className="block mt-1 border border-gray-300 rounded-lg px-3 py-2 text-sm" />
          </label>
          <label className="text-sm text-gray-700">
            To
            <input type="date" value={to} onChange={e => setTo(e.target.value)}
              className="block mt-1 border border-gray-300 rounded-lg px-3 py-2 text-sm" />
          </label>
          <LicenseMultiSelect options={licenseOptions} selected={licenseIds} onChange={setLicenseIds} />
          <button onClick={handleExport} className="text-sm font-medium bg-brand text-white rounded-lg px-4 py-2 hover:bg-brand-dark transition">
            Export CSV
          </button>
          <button onClick={handlePreview} disabled={loading} className="text-sm font-medium text-brand border border-brand rounded-lg px-4 py-2">
            {loading ? 'Loading…' : 'Preview'}
          </button>
        </div>

        {error && <p className="text-sil-red mb-4">{error}</p>}

        {rows && (
          rows.length === 0 ? (
            <p className="text-gray-400">No active subscriptions, or approved subscriptions started in that range.</p>
          ) : (
            <div className="bg-white rounded-xl shadow-xs overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="text-left text-gray-400 border-b">
                  <tr>
                    <th className="p-3">User</th>
                    <th className="p-3">License</th>
                    <th className="p-3">Billed to</th>
                    <th className="p-3">Receiving suite key</th>
                    <th className="p-3">Cost</th>
                    <th className="p-3">Price paid</th>
                    <th className="p-3">Product key</th>
                    <th className="p-3">Invoice #</th>
                    <th className="p-3">Started</th>
                    <th className="p-3">Renewed</th>
                    <th className="p-3">Status</th>
                    <th className="p-3">Notes</th>
                  </tr>
                </thead>
                <tbody className="divide-y">
                  {rows.map((r, i) => (
                    <tr key={i} className="hover:bg-gray-50 transition-colors">
                      <td className="p-3">{r.user_email}</td>
                      <td className="p-3 font-medium text-brand">{r.license_name}</td>
                      <td className="p-3 text-gray-500">{r.billing_label}</td>
                      <td className="p-3 text-gray-500">{r.receiving_suite_key}</td>
                      <td className="p-3 text-gray-700">${Number(r.cost).toFixed(2)}</td>
                      <td className="p-3 text-gray-700">{r.price_paid != null ? `$${Number(r.price_paid).toFixed(2)}` : '—'}</td>
                      <td className="p-3 text-gray-500">{r.product_key || '—'}</td>
                      <td className="p-3 text-gray-500">{r.invoice_number || '—'}</td>
                      <td className="p-3 text-gray-500 whitespace-nowrap">{r.start_date}</td>
                      <td className="p-3 text-gray-500 whitespace-nowrap">{r.renewed_date || '—'}</td>
                      <td className="p-3 text-gray-500">{r.status}</td>
                      <td className="p-3 text-gray-500">{r.notes || '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )
        )}
      </div>
    </AppLayout>
  )
}
