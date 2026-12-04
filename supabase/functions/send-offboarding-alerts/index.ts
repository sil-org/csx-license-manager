import { createClient } from 'jsr:@supabase/supabase-js@2'
import { safeEqual } from '../send-email/auth.ts'

// Daily digest to service owners: new removals, plus anything still open a week
// after the last email. After 14 days License Manager admins are copied.
// Sends nothing unless offboarding_settings.alerts_enabled is true.
// Optional body { "limit": n } caps recipients for a test run.
const CRON_SECRET = Deno.env.get('CRON_SECRET')
const APP_ORIGIN = 'https://licensemanager.sil.org'
const DAY = 24 * 60 * 60 * 1000

Deno.serve(async (req) => {
  const token = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '') ?? ''
  if (!CRON_SECRET || !safeEqual(token, CRON_SECRET)) return json({ error: 'Unauthorized' }, 401)
  const { limit } = await req.json().catch(() => ({ limit: undefined }))

  try {
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
    const supabase = createClient(Deno.env.get('SUPABASE_URL')!, serviceRoleKey)

    const { data: settings, error: settingsError } = await supabase
      .from('offboarding_settings').select('alerts_enabled').single()
    if (settingsError) throw settingsError
    if (!settings.alerts_enabled) return json({ ok: true, skipped: 'alerts are off' })

    const tasks: any[] = []
    for (let from = 0; ; from += 1000) {
      const { data, error } = await supabase
        .from('offboarding_tasks')
        .select('id, end_date, notified_at, last_reminded_at, subscription:subscriptions(user_email, license:licenses(name, service_manager_emails))')
        .eq('status', 'open')
        .order('id')
        .range(from, from + 999)
      if (error) throw error
      tasks.push(...data)
      if (data.length < 1000) break
    }

    // 6.5 days rather than 7 so a slightly early cron run doesn't slip a day.
    const now = Date.now()
    const due = tasks.filter(t => !t.notified_at ||
      now - Date.parse(t.last_reminded_at ?? t.notified_at) >= 6.5 * DAY)
    if (!due.length) return json({ ok: true, emailsSent: 0 })

    const { data: admins, error: adminError } = await supabase
      .from('profiles').select('primary_email').eq('role', 'admin')
    if (adminError) throw adminError
    const adminEmails: string[] = admins.map((a: any) => a.primary_email.toLowerCase())

    const emails = due.map(t => t.subscription.user_email)
    const names = new Map<string, string>()
    for (let i = 0; i < emails.length; i += 200) {
      const { data, error } = await supabase
        .from('profiles').select('primary_email, display_name').in('primary_email', emails.slice(i, i + 200))
      if (error) throw error
      for (const p of data) names.set(p.primary_email.toLowerCase(), p.display_name)
    }

    const byOwner = new Map<string, any[]>()
    for (const task of due) {
      const managers: string[] = task.subscription.license.service_manager_emails ?? []
      for (const owner of new Set((managers.length ? managers : adminEmails).map(e => e.toLowerCase()))) {
        if (!byOwner.has(owner)) byOwner.set(owner, [])
        byOwner.get(owner)!.push(task)
      }
    }

    const sent = new Set<string>()
    const errors: { email: string; error: string }[] = []
    let emailsSent = 0
    for (const [owner, list] of [...byOwner].slice(0, limit ?? byOwner.size)) {
      const overdue = list.some(t => t.notified_at && now - Date.parse(t.notified_at) >= 13.5 * DAY)
      const { error } = await supabase.functions.invoke('send-email', {
        headers: { Authorization: `Bearer ${serviceRoleKey}` },
        body: {
          to: owner,
          cc: overdue && adminEmails.some(a => a !== owner) ? adminEmails.filter(a => a !== owner) : undefined,
          subject: 'Remove Access For Departed Staff',
          html: digestHtml(list, names),
          template: 'offboarding_alert',
        },
      })
      if (error) { errors.push({ email: owner, error: error.message }); continue }
      emailsSent++
      for (const t of list) sent.add(t.id)
    }

    const stamp = new Date().toISOString()
    const first = due.filter(t => sent.has(t.id) && !t.notified_at).map(t => t.id)
    const again = due.filter(t => sent.has(t.id) && t.notified_at).map(t => t.id)
    for (const [ids, column] of [[first, 'notified_at'], [again, 'last_reminded_at']] as const) {
      for (let i = 0; i < ids.length; i += 200) {
        const { error } = await supabase.from('offboarding_tasks')
          .update({ [column]: stamp }).in('id', ids.slice(i, i + 200))
        if (error) throw error
      }
    }
    return json({ ok: true, emailsSent, errors })
  } catch (err) {
    console.error(err)
    return json({ error: err.message }, 500)
  }
})

function esc(value: unknown) {
  return String(value ?? '').replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`)
}

function digestHtml(tasks: any[], names: Map<string, string>) {
  const cell = 'padding:10px 12px;border-bottom:1px solid #e0e0e0;text-align:left'
  const rows = tasks.map(t => {
    const email = t.subscription.user_email
    return `<tr>${[names.get(email.toLowerCase()) ?? '', email, t.subscription.license.name, t.end_date]
      .map(v => `<td style="${cell}">${esc(v)}</td>`).join('')}</tr>`
  }).join('')
  return `
<div style="font-family: Arial, sans-serif; max-width: 680px; margin: 0 auto; color: #202124;">
  <h2 style="color:#005CB9;font-size:20px">License Manager — Remove Access</h2>
  <p>These people are no longer affiliated with SIL and still hold a license you manage.
  Please remove their access, then mark each one removed in License Manager.</p>
  <table style="border-collapse:collapse;width:100%;font-size:14px">
    <thead><tr>${['Name', 'Email', 'License', 'Affiliation ended'].map(h => `<th style="${cell}">${h}</th>`).join('')}</tr></thead>
    <tbody>${rows}</tbody>
  </table>
  <p><a href="${APP_ORIGIN}/departed-staff" style="color:#005CB9">Open Departed Staff</a></p>
</div>`
}

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: { 'Content-Type': 'application/json' } })
}
