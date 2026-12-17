// Copia o build do modo "pages" para a raiz do repositório, que é o que o GitHub Pages publica.
import { rmSync, cpSync, copyFileSync, writeFileSync } from 'node:fs';
rmSync('assets', { recursive: true, force: true });
cpSync('dist/assets', 'assets', { recursive: true });
copyFileSync('dist/index.html', 'index.html');
copyFileSync('dist/404.html', '404.html');
copyFileSync('public/favicon.svg', 'favicon.svg');
writeFileSync('.nojekyll', '');
