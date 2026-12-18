import { useRegisterSW } from 'virtual:pwa-register/react'

// Pairs with vite.config.js's registerType: 'prompt' — the service worker
// fetches new builds in the background but won't activate one until the user
// clicks Refresh here, so an update never interrupts them mid-task.
export default function UpdateToast() {
  const {
    needRefresh: [needRefresh, setNeedRefresh],
    updateServiceWorker,
  } = useRegisterSW({
    onRegisteredSW(_url, registration) {
      // The browser only checks sw.js for a new version on navigation, so a
      // tab left open for hours would otherwise never learn about an update.
      if (registration) {
        setInterval(() => registration.update(), 60 * 60 * 1000)
      }
    },
  })

  if (!needRefresh) return null

  return (
    <div className="fixed bottom-4 right-4 z-50 flex items-center gap-3 rounded-xl border border-gray-200 bg-white px-4 py-3 shadow-lg">
      <span className="text-sm text-gray-700">A new version is available.</span>
      <button
        onClick={() => updateServiceWorker(true)}
        className="rounded-lg bg-brand px-3 py-1.5 text-sm font-medium text-white transition hover:bg-brand-dark"
      >
        Refresh
      </button>
      <button
        onClick={() => setNeedRefresh(false)}
        aria-label="Dismiss"
        className="text-gray-400 hover:text-gray-600"
      >
        &times;
      </button>
    </div>
  )
}
