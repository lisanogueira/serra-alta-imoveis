// Baixa as fotos dos imóveis do site atual (agil.net) para public/imoveis/<código>/<n>.webp.
// Uso: node scripts/baixar-fotos.mjs
import { mkdir, writeFile, readFile } from 'node:fs/promises';
const list = JSON.parse(await readFile(new URL('./fotos.json', import.meta.url), 'utf8'));
let ok = 0;
for (const { code, n, url } of list) {
  const res = await fetch(url);
  if (!res.ok) { console.error('falhou', code, n, res.status); continue; }
  await mkdir(`public/imoveis/${code}`, { recursive: true });
  await writeFile(`public/imoveis/${code}/${n}.webp`, Buffer.from(await res.arrayBuffer()));
  ok++;
}
console.log(`${ok}/${list.length} fotos baixadas`);
