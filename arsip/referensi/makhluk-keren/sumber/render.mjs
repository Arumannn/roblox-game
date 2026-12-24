// node render.mjs <biome> <item,item|all> <outdir> [w h] [parallel]
import chromium from '@sparticuz/chromium';
import { createRequire } from 'module';
import http from 'http'; import fs from 'fs'; import path from 'path';
const require = createRequire(import.meta.url);
const { chromium: pw } = require('/opt/node-tools/node_modules/playwright');
const root = process.cwd();
const srv = http.createServer((q, r) => { const f = path.join(root, path.normalize(decodeURIComponent(new URL(q.url, 'http://x').pathname))); fs.readFile(f, (e, d) => { if (e) { r.statusCode = 404; return r.end(); } r.setHeader('content-type', f.endsWith('.html') ? 'text/html' : 'text/javascript'); r.end(d); }); }).listen(0);
const [biome, list, out, w = 1560, h = 1280, par = 3] = process.argv.slice(2);
const src = fs.readFileSync(biome + '.js', 'utf8'); const all = [...src.matchAll(/^export const (\w+) = \(\) =>/gm)].map(m => m[1]);
const sizes = JSON.parse(fs.existsSync('sizes.json') ? fs.readFileSync('sizes.json') : '{}');
const q = list === 'all' ? all : list.split(','); fs.mkdirSync(out, { recursive: true });
const exe = await chromium.executablePath();
await Promise.all(Array.from({ length: +par }, async () => { while (q.length) { const i = q.shift(); const [W, H] = +w > 1500 && sizes[biome + '/' + i] || [w, h]; const b = await pw.launch({ executablePath: exe, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--no-sandbox', '--no-zygote', '--in-process-gpu'], headless: true });
  const p = await b.newPage({ viewport: { width: +W, height: +H } }); p.on('console', m => { if (!/GPU stall|GL Driver/.test(m.text())) !/checked/.test(m.text()) && console.log(`[${i}]`, m.text().slice(0, 400)); }); p.on('pageerror', e => console.log(`[${i} err]`, e.message)); const t = Date.now();
  try { await p.goto(`http://127.0.0.1:${srv.address().port}/index.html?b=${biome}&i=${i}&w=${W}&h=${H}${process.env.CHK ? '&chk=1' : ''}${process.env.CAM ? '&cam=' + process.env.CAM : ''}`); await p.waitForFunction('window.done===true', null, { timeout: 560000, polling: 500 }); if (!process.env.CHK) await p.screenshot({ path: `${out}/${biome}-${i}.png`, timeout: 300000 }); console.log(i, Date.now() - t, 'ms'); } catch (e) { console.log(i, 'FAIL', e.message.slice(0, 200)); } await b.close(); } }));
srv.close();
