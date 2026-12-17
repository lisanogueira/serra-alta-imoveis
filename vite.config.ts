import { defineConfig } from 'vite'; import react from '@vitejs/plugin-react';
// No GitHub Pages (npm run build:pages) o site fica em /serra-alta-imoveis/; na Vercel e no domínio próprio, na raiz.
export default defineConfig(({ mode }) => ({ base: mode === 'pages' ? '/serra-alta-imoveis/' : '/', plugins: [react()] }));
