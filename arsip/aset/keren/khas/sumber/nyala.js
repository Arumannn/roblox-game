// Aturan siang dan malam untuk semua bagian bercahaya. Dipakai di pembuat model (node) dan film (peramban); rumus yang sama dipakai skrip Roblox.
// Tiap bagian bercahaya punya jenis, warna malam (menyala), warna siang (bahan biasa), dan jam menyala.
export const JENIS = {
  jamur: { nyala: [17.3, 18.2], siang: '#f6ecd8', kasar: 0.9, pantul: 0.38, bahan: 'SmoothPlastic' }, lampu: { nyala: [17.5, 18.2], siang: '#d9b57c', kasar: 0.3, bahan: 'Glass' }, jendela: { nyala: [17.6, 18.4], siang: null, kasar: 0.2, bahan: 'Glass' },
  bunga: { nyala: [17.8, 18.6], siang: 'sendiri', kasar: 0.8, bahan: 'SmoothPlastic' }, bulan: { nyala: [18.0, 19.0], siang: '#e9e9df', kasar: 0.6, bahan: 'Marble' }, kristal: { nyala: [18.0, 19.0], siang: 'bening', kasar: 0.12, bahan: 'Glass', tembus: 0.12 },
  rune: { nyala: [18.1, 19.1], siang: null, kasar: 0.95, bahan: 'Slate' }, air: { nyala: [18.2, 19.2], siang: 'bening', kasar: 0.1, bahan: 'Glass' }, pasir: { nyala: [18.0, 19.0], siang: '#f0c06a', kasar: 0.9, bahan: 'Sand' },
  sihir: { nyala: [18.2, 19.3], siang: 'bening', kasar: 0.5, bahan: 'Neon', tembus: 0.9 }, kunang: { nyala: [17.9, 18.8], siang: 'sendiri', kasar: 0.9, bahan: 'Neon', tembus: 1 }, api: { nyala: [0, 0], siang: 'sendiri', kasar: 0.9, bahan: 'Neon', tetap: 1 } };
export const RUNE = { langit: '#d8ccb2', hutan: '#a9a2b6', es: '#cbd9ec', gurun: '#ecd29c', laut: '#bcdccf', umum: '#c8bfa6' }, JENDELA = { langit: '#48647a', hutan: '#3d5a50', es: '#56708e', gurun: '#5e3e34', laut: '#2c5464', umum: '#4c5c64' };
const hal = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a || 1))); return t * t * (3 - 2 * t); };
// seberapa menyala (0..1) pada jam tertentu; redup = nyala terkecil (di dalam gua atau terowongan)
export const nyala = (jenis, jam, redup = 0) => { const J = JENIS[jenis]; if (J.tetap) return 1; const j = ((jam % 24) + 24) % 24, geser = 23.6 - J.nyala[1] - 0, pagi = [24 - J.nyala[1], 24 - J.nyala[0]]; void geser; const k = j >= 12 ? hal(J.nyala[0], J.nyala[1], j) : 1 - hal(pagi[0], pagi[1], j); return Math.max(redup, k); };
