import chromium from '@sparticuz/chromium'; import { createRequire } from 'module'; import fs from 'fs';
const require = createRequire(import.meta.url); const { chromium: pw } = require('/opt/node-tools/node_modules/playwright');
const B = {
  sky: ['1-pulau-langit', 'Makhluk pulau langit', '#12456f', '#0c3355', [['burungLayang', 'Burung layang ekor pita'], ['kelinciBersayap', 'Kelinci bersayap'], ['/sh/naga.jpg', 'Naga awan kecil'], ['dandelionRaksasa', 'Dandelion raksasa']]],
  forest: ['2-hutan-bercahaya', 'Makhluk hutan bercahaya', '#0c4148', '#072c36', [['burungHantu', 'Burung hantu bercahaya'], ['katakJamur', 'Katak jamur'], ['ngengatRaksasa', 'Ngengat raksasa'], ['tunasKecil', 'Tunas kecil pemalu']]],
  ice: ['3-negeri-es', 'Makhluk negeri es', '#2b2f7c', '#1c1f5c', [['penguinEs', 'Penguin'], ['/sh/beruang.jpg', 'Beruang kutub'], ['mamutBerbulu', 'Mamut berbulu'], ['bungaEs', 'Bunga es']]],
  desert: ['4-gurun-jam-pasir', 'Makhluk gurun jam pasir', '#7a3522', '#562216', [['rubahTelinga', 'Rubah telinga besar'], ['kadalPasir', 'Kadal pasir'], ['kumbangEmas', 'Kumbang emas'], ['kaktusKecil', 'Kaktus kecil']]],
  sea: ['5-laut-dalam', 'Makhluk laut dalam', '#0a4a6b', '#05324d', [['gurita', 'Gurita'], ['pariManta', 'Pari manta'], ['ikanLentera', 'Ikan lentera'], ['anemon', 'Anemon']]],
};
const M = { sky: 'langit', forest: 'hutan', ice: 'es', desert: 'gurun', sea: 'laut' };
const out = process.argv[2]; fs.mkdirSync(out, { recursive: true }); const only = (process.argv[3] || Object.keys(B).join(',')).split(',');
const font = w => `@font-face{font-family:Br;font-weight:${w};src:url(data:font/woff2;base64,${fs.readFileSync(`node_modules/@fontsource/bricolage-grotesque/files/bricolage-grotesque-latin-${w}-normal.woff2`).toString('base64')})}`;
const b = await pw.launch({ executablePath: await chromium.executablePath(), args: ['--no-sandbox', '--no-zygote'], headless: true }); const p = await b.newPage({ viewport: { width: 1600, height: 1000 } });
for (const k of only) { const [file, title, tile, bg, items] = B[k]; const n = file[0];
  const cell = ([id, name, rare], i) => { const wide = items.length % 2 && rare; const src = `data:image;base64,${fs.readFileSync(`${id.startsWith('/') ? id.slice(1) : 'full/' + M[k] + '-' + id + '.png'}`).toString('base64')}`; return `<figure class="${wide ? 'w' : ''}"><img src="${src}"><figcaption><b>${i + 1}</b><span>${name}</span>${rare ? '<i>Langka</i>' : ''}</figcaption></figure>`; };
  await p.setContent(`<style>${font(600)}${font(800)}*{box-sizing:border-box;margin:0}body{width:1600px;background:${bg};color:#fff;font-family:Br;padding:44px 24px 24px}h1{font-size:104px;font-weight:800;line-height:1;letter-spacing:-.02em;padding:0 16px 38px}main{display:grid;grid-template-columns:1fr 1fr;gap:20px}figure{background:${tile};border-radius:14px;overflow:hidden}figure img{display:block;width:100%;aspect-ratio:1560/1280;object-fit:cover}.w{grid-column:1/3}.w img{aspect-ratio:2370/1230}figcaption{display:flex;align-items:center;gap:22px;padding:18px 26px 22px;font-size:52px;white-space:nowrap;font-weight:600;line-height:1.08;min-height:104px}figcaption b{font-weight:800;color:#ffd98a}figcaption i{font-style:normal;font-size:44px;color:#2a1a00;background:#ffc94d;border-radius:8px;padding:4px 16px 8px;margin-left:auto}</style><h1>${title}</h1><main>${items.map(cell).join('')}</main>`);
  await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(300); await p.screenshot({ path: `${out}/makhluk-keren-${file}.jpg`, type: 'jpeg', quality: 90, fullPage: true }); console.log(file); }
await b.close();
