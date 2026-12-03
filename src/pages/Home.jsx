import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { KeyRound } from 'lucide-react'
import { useAuth } from '../context/AuthContext'
import { signInWithSSO } from '../lib/auth'

const REDIRECT_HINT = "If your browser blocked a redirect, allow redirects for sil.org, then try again."

// Google OAuth sign-in removed 2026-12-03: moving solely onto SSO now that
// resolve_profile()'s concurrency bug (94_resolve_profile_concurrency_fix.sql)
// no longer blocks existing Google-linked profiles from self-merging on
// their first SSO sign-in — same email, same resolve_profile() match, no
// separate migration step. Every eligible domain (sil.org and the
// SIL-affiliate domains in is_eligible_staff_email()) is provisioned in the
// SIL SSO hub.

export default function Home() {
  const { session, profile, loading, authError, refreshProfile } = useAuth()
  const navigate = useNavigate()
  const [signInError, setSignInError] = useState(null)

  if (loading) return <LoadingScreen />

  if (session && profile) {
    navigate(profile.role === 'admin' ? '/admin/catalog' : '/catalog')
    return null
  }

  if (session && authError) {
    return (
      <div className="min-h-screen flex flex-col items-center justify-center text-center px-4">
        <p className="text-gray-600 mb-4 max-w-sm">We couldn't load your profile. {REDIRECT_HINT}</p>
        <button onClick={refreshProfile} className="text-brand underline text-sm">Try again</button>
      </div>
    )
  }

  async function handleSignIn(signIn) {
    setSignInError(null)
    try {
      await signIn()
    } catch (err) {
      setSignInError(err)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 flex flex-col items-center justify-center px-4">
      <div className="max-w-md w-full bg-white rounded-2xl shadow-lg p-10 text-center">
        <img src="/sil-logo.png" alt="SIL" className="h-14 mx-auto mb-6" />
        <h1 className="font-display text-3xl font-bold text-brand mb-2">
          License Manager
        </h1>
        <p className="text-gray-500 mb-8 text-sm">Request and manage software license subscriptions</p>

        <button
          onClick={() => handleSignIn(signInWithSSO)}
          className="w-full flex items-center justify-center gap-3 bg-white border border-gray-300 rounded-lg px-6 py-3 text-sm font-medium text-gray-700 hover:bg-gray-50 shadow-xs transition"
        >
          <KeyRound size={18} />
          Sign in with SSO
        </button>

        {signInError && (
          <p className="mt-4 text-xs text-red-600">{REDIRECT_HINT}</p>
        )}

        <p className="mt-6 text-xs text-gray-400">
          Restricted to SIL staff.
        </p>
      </div>
    </div>
  )
}

function LoadingScreen() {
  return (
    <div className="min-h-screen flex items-center justify-center text-gray-400">
      Loading…
    </div>
  )
}
