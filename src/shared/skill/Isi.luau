--!strict
-- Dibuat oleh assets/skill/sumber/mesh.py: ukuran asli (stud), titik tengah kotaknya, dan jumlah segitiga tiap bentuk.
export type Mesh = { ukuran: { number }, tengah: { number }, segitiga: number }
local isi: { [string]: Mesh } = {
	lidah = { ukuran = { 0.941, 2.4, 0.9267 }, tengah = { 0.0785, 1.2, 0.0393 }, segitiga = 768 },
	bola = { ukuran = { 2.0, 2.0, 2.0 }, tengah = { 0.0, 0.0, 0.0 }, segitiga = 624 },
	tebas = { ukuran = { 1.989, 0.1, 0.8957 }, tengah = { 0.0, 0.05, -0.5522 }, segitiga = 576 },
	corong = { ukuran = { 2.0, 3.0, 1.989 }, tengah = { 0.0, 1.5, -0.0 }, segitiga = 1680 },
	rok = { ukuran = { 2.0, 0.42, 2.0 }, tengah = { 0.0, 0.21, 0.0 }, segitiga = 512 },
	piring = { ukuran = { 2.0, 0.16, 2.0 }, tengah = { 0.0, 0.08, 0.0 }, segitiga = 448 },
	alas = { ukuran = { 2.0, 0.02, 2.0 }, tengah = { 0.0, 0.01, 0.0 }, segitiga = 84 },
	kristal = { ukuran = { 0.8922, 2.95, 0.7573 }, tengah = { 0.0064, 1.475, -0.0175 }, segitiga = 60 },
	gugus = { ukuran = { 2.069, 2.9, 2.1773 }, tengah = { -0.0039, 1.264, -0.0159 }, segitiga = 180 },
	tombak = { ukuran = { 0.7853, 0.7034, 3.1 }, tengah = { 0.0054, -0.1017, -0.55 }, segitiga = 120 },
	serpih = { ukuran = { 0.5156, 1.1, 0.5134 }, tengah = { 0.0278, 0.05, -0.0011 }, segitiga = 24 },
	retak = { ukuran = { 1.6635, 0.064, 1.6011 }, tengah = { -0.005, 0.0, -0.0346 }, segitiga = 560 },
	permata = { ukuran = { 0.9505, 1.37, 0.9749 }, tengah = { 0.0248, -0.065, 0.0 }, segitiga = 56 },
	tirai = { ukuran = { 2.3532, 1.0999, 1.586 }, tengah = { -0.0018, 0.4501, -0.3842 }, segitiga = 880 },
	tiang = { ukuran = { 2.4238, 6.55, 2.2803 }, tengah = { 0.0, 3.275, 0.1702 }, segitiga = 1536 },
	taring = { ukuran = { 1.8084, 3.1358, 1.5242 }, tengah = { 0.003, 1.3821, -0.1224 }, segitiga = 162 },
	sabit = { ukuran = { 1.989, 0.244, 1.1392 }, tengah = { 0.0, 0.0, -0.4304 }, segitiga = 112 },
	ruas = { ukuran = { 0.923, 0.8778, 1.26 }, tengah = { 0.0, 0.0, 0.01 }, segitiga = 180 },
	ombak = { ukuran = { 2.2, 1.0147, 3.1025 }, tengah = { 0.0, 0.5073, 0.9574 }, segitiga = 2496 },
	roda = { ukuran = { 0.432, 1.9692, 1.98 }, tengah = { 0.0, 0.0, 0.0 }, segitiga = 1536 },
	heliks = { ukuran = { 2.05, 5.229, 1.9739 }, tengah = { 0.0, 2.6145, 0.0 }, segitiga = 576 },
	boneka = { ukuran = { 4.1188, 5.6273, 2.4327 }, tengah = { 0.0, 2.8063, 0.0 }, segitiga = 3040 },
	kayubakar = { ukuran = { 4.4219, 1.6493, 4.3252 }, tengah = { 0.0716, 0.6043, -0.0164 }, segitiga = 1940 },
}
return isi
