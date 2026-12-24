--!strict
-- Dibuat oleh assets/skill/sumber/mesh.py: ukuran asli (stud), titik tengah kotaknya, dan jumlah segitiga tiap bentuk.
export type Mesh = { ukuran: { number }, tengah: { number }, segitiga: number }
local isi: { [string]: Mesh } = {
	lidah = { ukuran = { 0.8399, 2.3663, 0.8039 }, tengah = { 0.0331, 1.1685, 0.0244 }, segitiga = 300 },
	bola = { ukuran = { 2.1021, 2.0, 2.0324 }, tengah = { 0.0, 0.0, 0.0192 }, segitiga = 624 },
	paruh = { ukuran = { 2.0, 1.05, 2.0 }, tengah = { 0.0, 0.475, 0.0 }, segitiga = 384 },
	bara = { ukuran = { 0.7964, 2.0036, 0.7581 }, tengah = { 0.0505, 1.0001, 0.0336 }, segitiga = 260 },
	sabit = { ukuran = { 1.9406, 0.111, 0.7583 }, tengah = { 0.0, 0.0, -0.6208 }, segitiga = 544 },
	pita = { ukuran = { 2.0182, 0.3212, 1.532 }, tengah = { -0.0078, 0.15, -0.2656 }, segitiga = 408 },
	corong = { ukuran = { 2.0096, 3.0, 2.011 }, tengah = { -0.0309, 1.5, -0.0395 }, segitiga = 1080 },
	kristal = { ukuran = { 0.9158, 2.95, 0.7808 }, tengah = { -0.0019, 1.475, -0.0128 }, segitiga = 48 },
	gugus = { ukuran = { 2.069, 2.9, 2.1773 }, tengah = { -0.0039, 1.264, -0.0159 }, segitiga = 168 },
	tombak = { ukuran = { 0.7853, 0.7034, 3.1 }, tengah = { 0.0054, -0.1017, -0.55 }, segitiga = 120 },
	serpih = { ukuran = { 0.5156, 1.1, 0.5134 }, tengah = { 0.0278, 0.05, -0.0011 }, segitiga = 24 },
	lempeng = { ukuran = { 1.9734, 0.2, 1.9636 }, tengah = { 0.0115, 0.0, -0.0096 }, segitiga = 54 },
	retak = { ukuran = { 1.6635, 0.064, 1.6011 }, tengah = { -0.005, 0.0, -0.0346 }, segitiga = 560 },
	cincin = { ukuran = { 2.0, 0.012, 2.0 }, tengah = { 0.0, 0.006, 0.0 }, segitiga = 448 },
	permata = { ukuran = { 0.9505, 1.37, 0.9749 }, tengah = { 0.0248, -0.065, 0.0 }, segitiga = 56 },
	tirai = { ukuran = { 2.0668, 1.0124, 1.1096 }, tengah = { 0.0761, 0.4466, -0.5548 }, segitiga = 800 },
	boneka = { ukuran = { 4.1188, 5.6273, 2.4327 }, tengah = { 0.0, 2.8063, 0.0 }, segitiga = 3040 },
	kayubakar = { ukuran = { 4.4219, 1.6493, 4.3252 }, tengah = { 0.0716, 0.6043, -0.0164 }, segitiga = 1940 },
}
return isi
