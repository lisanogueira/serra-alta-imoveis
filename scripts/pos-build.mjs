// Depois do build: app.html vira index.html, e 404.html devolve o site (rotas do React).
import { renameSync, copyFileSync, existsSync } from 'node:fs';
if (existsSync('dist/app.html')) renameSync('dist/app.html', 'dist/index.html');
copyFileSync('dist/index.html', 'dist/404.html');
