import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
import { VitePWA } from 'vite-plugin-pwa'

export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: 'autoUpdate',
      includeAssets: ['icon.svg', 'apple-touch-icon.png'],
      manifest: {
        name: "Summer's Safari",
        short_name: 'Safari',
        description: 'Short daily animal lessons for toddlers, to play together with a grown-up.',
        theme_color: '#bfeaf7',
        background_color: '#bfeaf7',
        display: 'standalone',
        orientation: 'portrait',
        start_url: '/',
        icons: [
          { src: '/icon-192.png', sizes: '192x192', type: 'image/png' },
          { src: '/icon-512.png', sizes: '512x512', type: 'image/png' },
          { src: '/icon-maskable-512.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' },
        ],
      },
      // Everything is saved on the first visit, so every lesson works with no connection.
      workbox: { globPatterns: ['**/*.{js,css,html,svg,png,webp,mp3}'] },
    }),
  ],
})
