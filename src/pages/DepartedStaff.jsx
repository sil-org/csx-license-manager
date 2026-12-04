import { useEffect, useState } from 'react'
import AppLayout from '../components/AppLayout'
import { getLinks } from '../navLinks'
import { useAuth } from '../context/AuthContext'
import { getOffboardingTasks, completeOffboardingTask, releaseOffboardingTasks } from '../lib/offboarding'

const HELD_LABELS = {
  backlog: 'Backlog: review before sending',
  review: 'Needs review before sending',
  backup: 'Keep until the account is removed',
}

// Licenses still held by people who have left. Service managers see their own
// open items; admins also see held ones and can release them.
export default function DepartedStaff() {
  const { profile } = useAuth()
  const isAdmin = profile?.role === 'admin'
  const [tasks, setTasks] = useState(null)
  const [error, setError] = useState(null)
  const [busy, setBusy] = useState(false)

  function reload() {
    return getOffboardingTasks().then(setTasks).catch(e => setError(e.message))
  }

  useEffect(() => { reload() }, [])

  async function run(action) {
    setBusy(true)
    setError(null)
    try { await action() } catch (e) { setError(e.message) }
    await reload()
    setBusy(false)
  }

  function complete(task, outcome) {
    const question = outcome === 'removed'
      ? `Have you removed ${task.user_email} from ${task.license_name}? This also cancels the subscription.`
      : `Close without changing the subscription for ${task.user_email}?`
    if (confirm(question)) run(() => completeOffboardingTask(task, outcome))
  }

  const open = (tasks || []).filter(t => t.status === 'open')
  const held = (tasks || []).filter(t => t.status === 'held')
  const backlog = held.filter(t => t.held_reason === 'backlog')

  function releaseBacklog() {
    if (confirm(`Send ${backlog.length} backlog item(s) to their service owners?`)) {
      run(() => releaseOffboardingTasks(backlog.map(t => t.task_id)))
    }
  }

  function rows(list) {
    return list.map(task => (
      <li key={task.task_id} className="flex flex-wrap items-center justify-between gap-3 border-b border-gray-200 py-3">
        <div className="min-w-0">
          <div className="font-medium">{task.license_name}</div>
          <div className="text-sm text-gray-500 break-words">
            {task.user_name && task.user_name !== task.user_email ? `${task.user_name} · ` : ''}{task.user_email} · ended {task.end_date}
            {task.held_reason ? ` · ${HELD_LABELS[task.held_reason]}` : ''}
          </div>
        </div>
        <div className="flex gap-4">
          {task.status === 'held' && (
            <button disabled={busy} onClick={() => run(() => releaseOffboardingTasks([task.task_id]))} className="text-xs font-medium text-brand">Release</button>
          )}
          <button disabled={busy} onClick={() => complete(task, 'removed')} className="text-xs font-medium text-sil-green">Mark Removed</button>
          <button disabled={busy} onClick={() => complete(task, 'not_needed')} className="text-xs font-medium text-gray-500">Not needed</button>
        </div>
      </li>
    ))
  }

  return (
    <AppLayout appName="License Manager" links={getLinks()}>
      <div className="max-w-3xl mx-auto p-6">
        <h1 className="font-display text-2xl font-bold text-brand mb-6">Departed Staff</h1>
        {error && <p className="text-sil-red mb-4">{error}</p>}
        {tasks?.length === 0 && <p className="text-gray-400">No licenses are waiting to be removed.</p>}

        {open.length > 0 && (
          <section className="mb-8">
            <h2 className="font-display font-bold mb-2">To remove ({open.length})</h2>
            <ul>{rows(open)}</ul>
          </section>
        )}

        {isAdmin && held.length > 0 && (
          <section>
            <div className="flex items-center justify-between mb-2">
              <h2 className="font-display font-bold">Held ({held.length})</h2>
              {backlog.length > 0 && (
                <button disabled={busy} onClick={releaseBacklog} className="text-xs font-medium text-brand">Release backlog ({backlog.length})</button>
              )}
            </div>
            <ul>{rows(held)}</ul>
          </section>
        )}
      </div>
    </AppLayout>
  )
}
