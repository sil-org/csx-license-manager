import { createClient } from 'jsr:@supabase/supabase-js@2'
import { safeEqual } from '../send-email/auth.ts'

// Receives the nightly departures feed from scripts/offboarding-feed.gs.
// Deployed with --no-verify-jwt, so it checks its own secret. This is
// deliberately NOT CRON_SECRET: the secret stored in the Apps Script must only
// be able to submit the feed, never send email.
const FEED_SECRET = Deno.env.get('OFFBOARDING_FEED_SECRET')

Deno.serve(async (req) => {
  const token = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '') ?? ''
  if (!FEED_SECRET || !safeEqual(token, FEED_SECRET)) return json({ error: 'Unauthorized' }, 401)

  try {
    const { rows } = await req.json()
    const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!)
    const { data, error } = await supabase.rpc('ingest_departures', { p_rows: rows })
    if (error) throw error
    return json({ ok: true, ...data })
  } catch (err) {
    console.error(err)
    return json({ error: err.message }, 500)
  }
})

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: { 'Content-Type': 'application/json' } })
}
