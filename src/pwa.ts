import { registerSW } from 'virtual:pwa-register';

export function setupPWA() {
  if (!('serviceWorker' in navigator)) return;
  const updateSW = registerSW({
    immediate: true,
    onNeedRefresh() {
      // No automatic reload while the user may be recording a set.
      const event = new CustomEvent('forge:update-available', { detail: { update: () => updateSW(true) } });
      window.dispatchEvent(event);
    },
    onOfflineReady() {
      window.dispatchEvent(new CustomEvent('forge:offline-ready'));
    }
  });
}
