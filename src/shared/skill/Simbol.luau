--!strict
-- Dibuat oleh scripts/buat-simbol.py dari rancangan sihir. Titik di lingkaran berjari-jari 1, y ke bawah, urut seperti digambar jempol.
-- jenis = cara mengenalinya; peran = skill yang dikeluarkannya.
local V = Vector2.new
return {
	{ id = "garis", nama = "garis", jenis = "garis", peran = "serang", titik = { V(-0.72, 0.6), V(0.72, -0.6) } },
	{ id = "segitiga", nama = "segitiga", jenis = "segitiga", peran = "tahan", titik = { V(0, -0.85), V(0.93, 0.72), V(-0.93, 0.72), V(0, -0.85) } },
	{ id = "lingkaran", nama = "lingkaran", jenis = "lingkaran", peran = "area", titik = { V(0.85, 0), V(0.821, 0.22), V(0.736, 0.425), V(0.601, 0.601), V(0.425, 0.736), V(0.22, 0.821), V(0, 0.85), V(-0.22, 0.821), V(-0.425, 0.736), V(-0.601, 0.601), V(-0.736, 0.425), V(-0.821, 0.22), V(-0.85, 0), V(-0.821, -0.22), V(-0.736, -0.425), V(-0.601, -0.601), V(-0.425, -0.736), V(-0.22, -0.821), V(-0, -0.85), V(0.22, -0.821), V(0.425, -0.736), V(0.601, -0.601), V(0.736, -0.425), V(0.821, -0.22), V(0.85, -0) } },
	{ id = "zigzag", nama = "zigzag", jenis = "zigzag", peran = "gerak", titik = { V(0.42, -0.88), V(-0.5, 0.05), V(0.5, -0.05), V(-0.42, 0.88) } },
	{ id = "puncak", nama = "puncak", jenis = "puncak", peran = "puncak", titik = { V(-0.8, 0.6), V(0, -0.65), V(0.8, 0.6) } },
	{ id = "silang", nama = "lembah", jenis = "lembah", peran = "silang", titik = { V(-0.8, -0.6), V(0, 0.65), V(0.8, -0.6) } },
	{ id = "bintang", nama = "bintang", jenis = "bintang", titik = { V(0, -0.98), V(0.576, 0.793), V(-0.932, -0.303), V(0.932, -0.303), V(-0.576, 0.793), V(-0, -0.98) } },
} :: { { id: string, nama: string, jenis: string, peran: string?, titik: { Vector2 } } }
