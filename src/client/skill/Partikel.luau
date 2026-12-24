--!strict
-- Resep partikel. Hanya dipakai sekali semprot, jadi jumlahnya kecil dan tetap di bawah batas HP.
-- ukuran dan tembus: { awal, tengah, akhir }. warna: { awal, akhir }.
export type Resep = {
	gambar: string, warna: { string }, ukuran: { number }, tembus: { number }, umur: { number }, laju: { number }, sebar: number,
	tarik: number, rem: number, putar: number, terang: number,
}

local Partikel: { [string]: Resep } = {
	asap = { gambar = "asap", warna = { "4a403e", "2c2828" }, ukuran = { 1.6, 3.4, 5 }, tembus = { 0.35, 0.55, 1 }, umur = { 0.7, 1.3 }, laju = { 3, 8 }, sebar = 55, tarik = 5, rem = 2, putar = 60, terang = 0 },
	uap = { gambar = "asap", warna = { "f2f6f8", "dfe8ee" }, ukuran = { 1.6, 3.6, 5.2 }, tembus = { 0.45, 0.65, 1 }, umur = { 0.6, 1.2 }, laju = { 3, 9 }, sebar = 60, tarik = 3, rem = 2.5, putar = 50, terang = 0 },
	percik = { gambar = "percik", warna = { "ffd36a", "ff5a14" }, ukuran = { 0.5, 0.35, 0 }, tembus = { 0, 0.1, 1 }, umur = { 0.4, 0.9 }, laju = { 10, 26 }, sebar = 65, tarik = -30, rem = 1.5, putar = 0, terang = 0.8 },
	nyala = { gambar = "nyala", warna = { "ffb13c", "ff4a10" }, ukuran = { 1.5, 1.1, 0 }, tembus = { 0.05, 0.2, 1 }, umur = { 0.3, 0.6 }, laju = { 3, 8 }, sebar = 30, tarik = 14, rem = 2, putar = 0, terang = 0.6 },
	debu = { gambar = "asap", warna = { "d9d2bd", "c9c3ad" }, ukuran = { 1.2, 2.6, 3.6 }, tembus = { 0.55, 0.7, 1 }, umur = { 0.5, 1 }, laju = { 4, 10 }, sebar = 75, tarik = 1, rem = 3, putar = 40, terang = 0 },
	daun = { gambar = "daun", warna = { "7fae4a", "a7c25a" }, ukuran = { 0.55, 0.55, 0.3 }, tembus = { 0, 0, 1 }, umur = { 0.8, 1.5 }, laju = { 6, 14 }, sebar = 80, tarik = -4, rem = 1.4, putar = 320, terang = 0 },
	gores = { gambar = "gores", warna = { "ffffff", "e8f4ee" }, ukuran = { 2.4, 3.2, 1 }, tembus = { 0.1, 0.3, 1 }, umur = { 0.2, 0.4 }, laju = { 10, 22 }, sebar = 70, tarik = 0, rem = 3, putar = 0, terang = 0.1 },
	keping = { gambar = "keping", warna = { "ffffff", "a8e6ff" }, ukuran = { 0.8, 0.65, 0.2 }, tembus = { 0, 0.1, 1 }, umur = { 0.5, 1.1 }, laju = { 6, 16 }, sebar = 80, tarik = -9, rem = 2, putar = 180, terang = 0.25 },
	kabut = { gambar = "asap", warna = { "e6f7ff", "c8ecfb" }, ukuran = { 1.4, 3, 4.2 }, tembus = { 0.5, 0.7, 1 }, umur = { 0.6, 1.2 }, laju = { 2, 6 }, sebar = 80, tarik = -1, rem = 2.5, putar = 30, terang = 0 },
	kerlip = { gambar = "percik", warna = { "ffffff", "ffe9a8" }, ukuran = { 0.9, 0.5, 0 }, tembus = { 0, 0, 1 }, umur = { 0.25, 0.5 }, laju = { 8, 18 }, sebar = 180, tarik = 0, rem = 4, putar = 0, terang = 0.9 },
}

return Partikel
