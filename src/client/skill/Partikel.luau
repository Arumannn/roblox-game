--!strict
-- Resep partikel. ukuran dan tembus: { awal, tengah, akhir }. warna: { awal, akhir }.
-- buku = gambarnya 4 x 4 bingkai yang diputar sekali seumur partikel. arah: "searah" gerak, "rebah" di tanah, atau menghadap kamera.
-- terang 1 = menambah cahaya, 0 = menutup seperti asap. sinar = ikut cahaya sekitar. ikut = menempel di pemancarnya.
export type Resep = {
	gambar: string, warna: { string }, ukuran: { number }, tembus: { number }, umur: { number }, laju: { number }, sebar: number,
	tarik: number, rem: number, putar: number, terang: number, sinar: number, miring: number, buku: boolean?, arah: string?, ikut: boolean?, masuk: boolean?,
}

local Partikel: { [string]: Resep } = {
	-- api
	kobar = { gambar = "buku_api", buku = true, warna = { "ffffff", "ffffff" }, ukuran = { 5.6, 8.8, 8.0 }, tembus = { 0, 0, 0.1 }, umur = { 0.5, 0.85 }, laju = { 2, 6 }, sebar = 6, tarik = 5, rem = 1, putar = 0, miring = 9, terang = 0.45, sinar = 0 },
	semburan = { gambar = "buku_api", buku = true, arah = "searah", warna = { "ffffff", "ffffff" }, ukuran = { 4.2, 5.8, 3.8 }, tembus = { 0, 0, 0.2 }, umur = { 0.26, 0.46 }, laju = { 5, 13 }, sebar = 16, tarik = 0, rem = 1.5, putar = 0, miring = 0, terang = 0.5, sinar = 0 },
	ledakan = { gambar = "buku_ledak", buku = true, warna = { "ffffff", "ffffff" }, ukuran = { 5, 9, 11 }, tembus = { 0, 0, 0.15 }, umur = { 0.6, 0.85 }, laju = { 1, 5 }, sebar = 180, tarik = 3, rem = 4, putar = 14, miring = 180, terang = 0.12, sinar = 0 },
	asap = { gambar = "buku_asap", buku = true, warna = { "4c4242", "2a2628" }, ukuran = { 2.2, 5, 7.5 }, tembus = { 0.35, 0.4, 0.8 }, umur = { 0.9, 1.6 }, laju = { 3, 8 }, sebar = 30, tarik = 6, rem = 1.6, putar = 30, miring = 180, terang = 0, sinar = 1 },
	bara = { gambar = "percik", warna = { "ffe08a", "ff4a10" }, ukuran = { 0.42, 0.3, 0 }, tembus = { 0, 0, 0.6 }, umur = { 0.7, 1.5 }, laju = { 3, 11 }, sebar = 42, tarik = 7, rem = 1.4, putar = 0, miring = 0, terang = 1, sinar = 0 },
	percik = { gambar = "coret", arah = "searah", warna = { "fff0b0", "ff6a18" }, ukuran = { 2.0, 1.4, 0 }, tembus = { 0, 0, 0.4 }, umur = { 0.25, 0.55 }, laju = { 26, 60 }, sebar = 78, tarik = -55, rem = 3, putar = 0, miring = 0, terang = 1, sinar = 0 },
	pijar_api = { gambar = "t_cahaya", ikut = true, warna = { "ffa040", "ff5a18" }, ukuran = { 5, 5.4, 5 }, tembus = { 0.45, 0.45, 0.6 }, umur = { 0.1, 0.1 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
	-- angin
	gores = { gambar = "coret", arah = "searah", warna = { "ffffff", "d8f0e6" }, ukuran = { 1.6, 3.0, 1.2 }, tembus = { 0.5, 0.35, 1 }, umur = { 0.2, 0.4 }, laju = { 20, 44 }, sebar = 9, tarik = 0, rem = 2, putar = 0, miring = 0, terang = 0.25, sinar = 0.4 },
	debu = { gambar = "buku_asap", buku = true, warna = { "d8cfb4", "c4bb9c" }, ukuran = { 2.0, 4.6, 6.4 }, tembus = { 0.15, 0.25, 0.7 }, umur = { 0.6, 1.1 }, laju = { 4, 12 }, sebar = 70, tarik = 2, rem = 2.6, putar = 40, miring = 180, terang = 0, sinar = 1 },
	daun = { gambar = "daun", warna = { "8fb84e", "b0c860" }, ukuran = { 0.62, 0.62, 0.35 }, tembus = { 0, 0, 0.8 }, umur = { 0.9, 1.7 }, laju = { 7, 18 }, sebar = 60, tarik = -3, rem = 1.2, putar = 360, miring = 180, terang = 0, sinar = 1 },
	pijar_angin = { gambar = "t_cahaya", ikut = true, warna = { "e8fff6", "bff0e0" }, ukuran = { 5, 5.4, 5 }, tembus = { 0.7, 0.7, 0.8 }, umur = { 0.1, 0.1 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
	-- es
	keping = { gambar = "keping", warna = { "ffffff", "a8e6ff" }, ukuran = { 0.85, 0.7, 0.2 }, tembus = { 0, 0.05, 1 }, umur = { 0.6, 1.3 }, laju = { 5, 16 }, sebar = 70, tarik = -8, rem = 2, putar = 180, miring = 180, terang = 0.5, sinar = 0 },
	kabut = { gambar = "buku_asap", buku = true, warna = { "f4fcff", "cfeefc" }, ukuran = { 3.0, 6, 8.5 }, tembus = { 0.25, 0.3, 0.8 }, umur = { 0.8, 1.5 }, laju = { 2, 7 }, sebar = 80, tarik = -1, rem = 2.4, putar = 20, miring = 180, terang = 0.12, sinar = 0.6 },
	percik_es = { gambar = "coret", arah = "searah", warna = { "ffffff", "6fd0ff" }, ukuran = { 1.8, 1.2, 0 }, tembus = { 0, 0, 0.4 }, umur = { 0.25, 0.5 }, laju = { 24, 54 }, sebar = 78, tarik = -45, rem = 3, putar = 0, miring = 0, terang = 0.9, sinar = 0 },
	pijar_es = { gambar = "t_cahaya", ikut = true, warna = { "9fe6ff", "58c0ff" }, ukuran = { 5, 5.4, 5 }, tembus = { 0.5, 0.5, 0.7 }, umur = { 0.1, 0.1 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
	-- uap dan air
	uap = { gambar = "buku_asap", buku = true, warna = { "fffaf4", "e6ecf2" }, ukuran = { 5, 10, 13 }, tembus = { 0.35, 0.2, 0.85 }, umur = { 1.1, 1.9 }, laju = { 2, 6 }, sebar = 60, tarik = 3, rem = 1.4, putar = 18, miring = 180, terang = 0.08, sinar = 0.75 },
	busa = { gambar = "buku_asap", buku = true, warna = { "ffffff", "d2f2fc" }, ukuran = { 1.8, 3.6, 4.4 }, tembus = { 0.05, 0.2, 0.9 }, umur = { 0.45, 0.85 }, laju = { 4, 11 }, sebar = 60, tarik = -14, rem = 1.4, putar = 40, miring = 180, terang = 0.15, sinar = 0.5 },
	tetes = { gambar = "coret", arah = "searah", warna = { "ffffff", "7fd4f4" }, ukuran = { 1.1, 0.9, 0.3 }, tembus = { 0, 0.1, 0.5 }, umur = { 0.5, 0.95 }, laju = { 12, 28 }, sebar = 48, tarik = -70, rem = 0.6, putar = 0, miring = 0, terang = 0.4, sinar = 0.2 },
	-- listrik
	sengat = { gambar = "busur", warna = { "ffffff", "ffe060" }, ukuran = { 3.4, 4.2, 3.0 }, tembus = { 0, 0.1, 0.8 }, umur = { 0.07, 0.15 }, laju = { 0, 4 }, sebar = 180, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 1, sinar = 0 },
	percik_petir = { gambar = "coret", arah = "searah", warna = { "fffbe0", "ffc828" }, ukuran = { 1.9, 1.3, 0 }, tembus = { 0, 0, 0.4 }, umur = { 0.18, 0.42 }, laju = { 34, 78 }, sebar = 100, tarik = -60, rem = 4, putar = 0, miring = 0, terang = 1, sinar = 0 },
	kilat_petir = { gambar = "kilat", warna = { "ffffff", "ffe25a" }, ukuran = { 8, 13, 9 }, tembus = { 0, 0.05, 1 }, umur = { 0.10, 0.15 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 1, sinar = 0 },
	gelombang_petir = { gambar = "gelombang", arah = "rebah", warna = { "ffffff", "ffd43a" }, ukuran = { 3, 17, 22 }, tembus = { 0, 0.2, 1 }, umur = { 0.28, 0.28 }, laju = { 0.02, 0.02 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 0.9, sinar = 0 },
	pijar_petir = { gambar = "t_cahaya", ikut = true, warna = { "ffec8a", "ffce30" }, ukuran = { 5, 5.6, 5 }, tembus = { 0.45, 0.45, 0.6 }, umur = { 0.1, 0.1 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
	awan_badai = { gambar = "buku_asap", buku = true, warna = { "6a6282", "38344a" }, ukuran = { 4, 7.5, 9.5 }, tembus = { 0.25, 0.25, 0.85 }, umur = { 0.9, 1.6 }, laju = { 1, 4 }, sebar = 80, tarik = 0, rem = 1.4, putar = 16, miring = 180, terang = 0, sinar = 0.8 },
	-- tanah
	kerikil = { gambar = "kerikil", warna = { "d0a878", "8a6440" }, ukuran = { 0.75, 0.7, 0.4 }, tembus = { 0, 0, 0.3 }, umur = { 0.6, 1.1 }, laju = { 14, 34 }, sebar = 58, tarik = -78, rem = 0.6, putar = 420, miring = 180, terang = 0, sinar = 1 },
	debu_tanah = { gambar = "buku_asap", buku = true, warna = { "c8a478", "a08058" }, ukuran = { 2.6, 5.8, 8.2 }, tembus = { 0.12, 0.2, 0.75 }, umur = { 0.7, 1.4 }, laju = { 5, 15 }, sebar = 75, tarik = -2, rem = 3, putar = 30, miring = 180, terang = 0, sinar = 1 },
	pasir = { gambar = "coret", arah = "searah", warna = { "e8c894", "b48a58" }, ukuran = { 1.2, 2.2, 0.8 }, tembus = { 0.3, 0.15, 1 }, umur = { 0.25, 0.5 }, laju = { 24, 50 }, sebar = 12, tarik = -4, rem = 1.4, putar = 0, miring = 0, terang = 0, sinar = 1 },
	gelombang_tanah = { gambar = "gelombang", arah = "rebah", warna = { "f0d0a0", "b0804a" }, ukuran = { 3, 17, 22 }, tembus = { 0.05, 0.3, 1 }, umur = { 0.42, 0.42 }, laju = { 0.02, 0.02 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 0.15, sinar = 0.6 },
	pijar_tanah = { gambar = "t_cahaya", ikut = true, warna = { "ffc070", "d89040" }, ukuran = { 5, 5.4, 5 }, tembus = { 0.75, 0.75, 0.85 }, umur = { 0.1, 0.1 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
	bara_biru = { gambar = "percik", warna = { "e8f8ff", "3a8cff" }, ukuran = { 0.5, 0.36, 0 }, tembus = { 0, 0, 0.6 }, umur = { 0.6, 1.3 }, laju = { 4, 13 }, sebar = 42, tarik = 8, rem = 1.4, putar = 0, miring = 0, terang = 1, sinar = 0 },
	-- hantaman
	kilat = { gambar = "kilat", warna = { "ffffff", "ffe2a0" }, ukuran = { 7, 12, 9 }, tembus = { 0, 0.05, 1 }, umur = { 0.13, 0.18 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 1, sinar = 0 },
	kilat_es = { gambar = "kilat", warna = { "ffffff", "8fdcff" }, ukuran = { 7, 12, 9 }, tembus = { 0, 0.05, 1 }, umur = { 0.13, 0.18 }, laju = { 0, 0 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 1, sinar = 0 },
	gelombang = { gambar = "gelombang", arah = "rebah", warna = { "fff4dc", "ffb060" }, ukuran = { 3, 17, 22 }, tembus = { 0, 0.25, 1 }, umur = { 0.36, 0.36 }, laju = { 0.02, 0.02 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 0.8, sinar = 0 },
	gelombang_es = { gambar = "gelombang", arah = "rebah", warna = { "ffffff", "8fdcff" }, ukuran = { 3, 17, 22 }, tembus = { 0, 0.25, 1 }, umur = { 0.36, 0.36 }, laju = { 0.02, 0.02 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 0.8, sinar = 0 },
	gelombang_angin = { gambar = "gelombang", arah = "rebah", warna = { "ffffff", "d8f4ea" }, ukuran = { 3, 17, 22 }, tembus = { 0.1, 0.35, 1 }, umur = { 0.36, 0.36 }, laju = { 0.02, 0.02 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 180, terang = 0.4, sinar = 0 },
	kerlip = { gambar = "kilat", warna = { "ffffff", "ffe9a8" }, ukuran = { 0.4, 1.5, 0 }, tembus = { 0, 0, 0.4 }, umur = { 0.3, 0.7 }, laju = { 5, 16 }, sebar = 180, tarik = 1, rem = 3, putar = 60, miring = 45, terang = 1, sinar = 0 },
	serap = { gambar = "coret", arah = "searah", masuk = true, warna = { "fff6d8", "ffffff" }, ukuran = { 0.4, 1.5, 0.3 }, tembus = { 1, 0.1, 0.3 }, umur = { 0.26, 0.34 }, laju = { 9, 12 }, sebar = 0, tarik = 0, rem = 0, putar = 0, miring = 0, terang = 1, sinar = 0 },
}

return Partikel
