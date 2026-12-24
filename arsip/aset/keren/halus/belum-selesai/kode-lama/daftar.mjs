// node src/daftar.mjs <folder hasil> : tulis DAFTAR-ASET.md dari daftar-aset.json
import fs from 'fs'; const o = process.argv[2], j = JSON.parse(fs.readFileSync(o + '/daftar-aset.json')), A = j.aset;
const BN = { umum: 'Semua biome', langit: 'Pulau langit', hutan: 'Hutan bercahaya', es: 'Negeri es', gurun: 'Gurun jam pasir', laut: 'Laut dalam' };
const n = x => x.toLocaleString('id-ID'); const L = ['# Daftar aset gaya keren indah', '', `${A.length} aset. Tiap aset satu file di \`model/<nama file>.glb\`. Ukuran dalam stud (lebar x tinggi x dalam). Orang di gambar tingginya sekitar 5 stud.`, '', '| Biome | Rumah | Toko | Pohon | Awan | Lainnya | Jumlah |', '|---|---|---|---|---|---|---|'];
for (const b in BN) { const l = A.filter(a => a.biome === b), c = k => l.filter(a => a.jenis === k).length; const m = c('rumah') + c('toko') + c('pohon') + c('awan'); L.push(`| ${BN[b]} | ${c('rumah') || '-'} | ${c('toko') || '-'} | ${c('pohon') || '-'} | ${c('awan') || '-'} | ${l.length - m} | ${l.length} |`); }
L.push('', 'Di laut dalam, "pohon" artinya karang dan kelp.');
for (const b in BN) { L.push('', `## ${BN[b]}`, '', '| Nama | File | Jenis | Segitiga | Ukuran (stud) | Jumlah bagian |', '|---|---|---|---|---|---|'); for (const a of A.filter(a => a.biome === b)) { const u = a.ukuranStud; L.push(`| ${a.nama} | ${a.id} | ${a.jenis} | ${n(a.segitiga)} | ${n(u.lebar)} x ${n(u.tinggi)} x ${n(u.dalam)} | ${a.meshPart} |`); } }
fs.writeFileSync(o + '/DAFTAR-ASET.md', L.join('\n') + '\n');
