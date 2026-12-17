import { defineConfig } from 'vite'; import react from '@vitejs/plugin-react';
// A página de entrada é app.html (o index.html da raiz é o site já montado, servido pelo GitHub Pages).
// npm run dev abre /app.html. No modo "pages" o site fica em /serra-alta-imoveis/ e as fotos vêm de public/imoveis.
export default defineConfig(({ mode }) => ({
  base: mode === 'pages' ? '/serra-alta-imoveis/' : '/',
  publicDir: mode === 'pages' ? false : 'public',
  server: { open: '/app.html' },
  build: { rollupOptions: { input: 'app.html' } },
  plugins: [react()],
}));
