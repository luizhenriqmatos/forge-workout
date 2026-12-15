import { defineConfig } from 'vite';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  plugins: [VitePWA({
    registerType: 'prompt',
    injectRegister: null,
    includeAssets: ['favicon.svg', 'icons/icon-192.png', 'icons/icon-512.png', 'icons/apple-touch-icon.png'],
    manifest: {
      id: '/', name: 'FORGE - Meu Treino', short_name: 'FORGE',
      description: 'Diario de musculacao, cargas, series e descanso offline.',
      start_url: '/', scope: '/', display: 'standalone',
      background_color: '#0c1423', theme_color: '#0c1423',
      lang: 'pt-BR', categories: ['fitness', 'health'],
      icons: [
        { src: '/icons/icon-192.png', sizes: '192x192', type: 'image/png', purpose: 'any' },
        { src: '/icons/icon-512.png', sizes: '512x512', type: 'image/png', purpose: 'any' },
        { src: '/icons/icon-512.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' }
      ]
    },
    workbox: {
      navigateFallback: '/index.html',
      globPatterns: ['**/*.{js,css,html,svg,png,ico,webmanifest}'],
      // Never cache Supabase responses, credentials, or user workout data.
      navigateFallbackDenylist: [/^\/auth\//, /^\/api\//],
      runtimeCaching: [],
      cleanupOutdatedCaches: true
    },
    devOptions: { enabled: false }
  })]
});
