--!strict
-- Rupa tiap bagian skill, untuk siang dan malam. gambar = nama tampilan di assets/skill (t_*.png);
-- tanpa gambar berarti warna polos. pijar = kuat cahayanya sendiri. Api menyala terus, angin dan es menyala penuh hanya malam.
export type Rupa = { warna: Color3, bahan: Enum.Material, tembus: number, kilau: number, gambar: string?, pijar: number }

local N, S = Enum.Material.Neon, Enum.Material.SmoothPlastic
local function w(hex: string): Color3
	local n = tonumber(hex, 16) :: number
	return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256)
end
local function polos(warna: string, bahan: Enum.Material, tembus: number?, kilau: number?): Rupa
	return { warna = w(warna), bahan = bahan, tembus = tembus or 0, kilau = kilau or 0, pijar = 0 }
end
-- bergambar: warna mengalikan gambarnya
local function g(gambar: string, siang: string, pijarSiang: number, malam: string, pijarMalam: number, tembus: number?): { Rupa }
	local t = tembus or 0.02 -- di atas 0,02 Roblox memakai tepi halus
	return {
		{ warna = w(siang), bahan = S, tembus = t, kilau = 0, gambar = gambar, pijar = pijarSiang },
		{ warna = w(malam), bahan = S, tembus = t, kilau = 0, gambar = gambar, pijar = pijarMalam },
	}
end

local Gaya: { [string]: { Rupa } } = {
	-- api
	api = g("t_api", "ffffff", 0.45, "ffffff", 1.0),
	api_bola = g("t_bola", "ffffff", 0.6, "ffffff", 1.1, 0),
	api_tebas = g("t_tebas_api", "ffffff", 0.6, "ffffff", 1.1),
	api_pusar = g("t_pusar", "ff7a22", 1.7, "ff7a22", 1.5),
	api_pusar_inti = g("t_pusar", "ffd05a", 1.8, "ffc850", 1.6),
	gosong = g("t_gosong", "ffffff", 0.7, "ffffff", 1.0),
	cahaya_api = g("t_cahaya", "ff7a20", 1.5, "ff6a18", 1.1, 0.25),
	lingkar_api = g("t_lingkar", "ff8a2a", 1.8, "ff7a20", 1.5),
	api_inti = g("t_api", "fff0b8", 0.9, "ffe9a8", 1.3),
	uap = g("t_uap", "ffffff", 0.25, "b4bece", 0.35),
	angin_tirai = g("t_uap", "ffffff", 0.6, "d4f6ea", 0.75),
	tirai_salju = g("t_uap", "cdeeff", 0.55, "a8dcf8", 0.7),
	uap_pusar = g("t_pusar", "f6f8fa", 0.35, "9aa6b8", 0.35),
	bongkah = g("t_bola", "8a6a58", 0.25, "6a4c40", 0.55),
	-- air
	air = g("t_air", "ffffff", 0.22, "ffffff", 0.5),
	genangan = g("t_cahaya", "2a7fb4", 0.2, "2a6fa8", 0.35, 0.15),
	busa_tanah = g("t_piring", "ffffff", 0.35, "c4e4f0", 0.45),
	busa_pusar = g("t_pusar", "e8fbff", 0.5, "b8e6f6", 0.7),
	-- angin
	angin_tebas = g("t_tebas_angin", "ffffff", 0.7, "d8fff0", 1.0),
	angin_pusar = g("t_pusar", "ffffff", 0.6, "cdf5e8", 0.8),
	angin_dua = g("t_angin", "ffffff", 0.15, "c8fff0", 0.6),
	rusuk_angin = { polos("4fa394", S, 0.05), polos("8ff0d8", N, 0.1) },
	awan_putih = g("t_uap", "ffffff", 0.5, "bccce4", 0.45, 0),
	angin_padat = g("t_angin", "b4e6d6", 0.3, "a8f0dc", 0.75, 0),
	angin_piring = g("t_piring", "ffffff", 0.6, "cdf5e8", 0.9),
	cahaya_angin = g("t_cahaya", "dff6ec", 0.5, "9fe8d2", 0.5, 0.45),
	lingkar_angin = g("t_lingkar", "f2fffa", 0.9, "c8fff0", 1.1),
	daun = { polos("7f9c48", S), polos("6f9a4c", S) },
	-- es
	es = g("t_es", "ffffff", 0.42, "ffffff", 0.75, 0),
	es_terang = g("t_es", "ffffff", 0.75, "ffffff", 1.1, 0),
	es_zirah = g("t_es", "8cb8e8", 0.2, "8fbcec", 0.45, 0),
	es_tetes = g("t_es", "d8f4ff", 0.6, "c4ecff", 0.9, 0.18),
	es_pusar = g("t_pusar", "8fdcff", 0.8, "7fd6ff", 1.1),
	es_pusar_tua = g("t_pusar", "3f9fe8", 0.7, "4aaef0", 1.0),
	es_tebas = g("t_tebas_angin", "9fe2ff", 0.9, "9fe2ff", 1.1),
	beku = g("t_beku", "ffffff", 0.25, "ffffff", 0.75),
	cahaya_es = g("t_cahaya", "8fe0ff", 0.9, "6fd0ff", 0.8, 0.3),
	lingkar_es = g("t_lingkar", "7fdcff", 1.4, "8fe4ff", 1.3),
	-- listrik
	kilat_inti = { polos("fffdea", N), polos("fffdea", N) },
	kilat_halo = { polos("ffcf30", N, 0.62), polos("ffcf30", N, 0.55) },
	kilat_ungu = { polos("b49aff", N, 0.55), polos("b49aff", N, 0.5) },
	bayang_ungu = { polos("8a5cff", N, 0.3), polos("9a74ff", N, 0.35) },
	bayang_emas = { polos("ffc92e", N, 0.3), polos("ffcc3a", N, 0.35) },
	arus = g("t_arus", "ffffff", 1.5, "ffffff", 1.5),
	arus_es = g("t_arus", "8fe4ff", 1.6, "8fe4ff", 1.6),
	petir_tebas = g("t_tebas_angin", "ffd94a", 1.5, "ffd84a", 1.5),
	petir_pusar = g("t_pusar", "ffd23a", 1.5, "ffd23a", 1.5),
	petir_pusar2 = g("t_pusar", "a58cff", 1.2, "a58cff", 1.3),
	sambar = g("t_sambar", "ffffff", 1.1, "ffffff", 1.4),
	cahaya_petir = g("t_cahaya", "ffc83a", 0.9, "ffc83a", 0.9, 0.35),
	lingkar_petir = g("t_lingkar", "ffd83a", 1.0, "ffdc40", 1.3, 0.35),
	awan_badai = g("t_uap", "57506e", 0.10, "4a4568", 0.45),
	badai_pusar = g("t_pusar", "4c4666", 0.15, "5a5484", 0.55),
	besi = { polos("ffffff", S, 0, 0.35), polos("ffffff", S, 0, 0.35) },
	-- api yang lebih panas
	api_biru = g("t_nyala", "58b4ff", 1.6, "4aa4ff", 1.7),
	api_biru_inti = g("t_nyala", "e4f8ff", 1.4, "dcf4ff", 1.6),
	api_biru_pusar = g("t_pusar", "4aa8ff", 1.7, "4aa8ff", 1.6),
	api_biru_tebas = g("t_tebas_angin", "5ab4ff", 1.8, "5ab4ff", 1.7),
	cahaya_biru = g("t_cahaya", "3a9cff", 1.5, "3a94ff", 1.2, 0.25),
	-- tanah
	batu = g("t_batu", "ffeacc", 0.16, "f6e2ca", 0.16, 0),
	batu_tua = g("t_batu", "b8a088", 0.10, "ae9884", 0.12, 0),
	batu_es = g("t_batu", "b4e0ff", 0.28, "a8d4f0", 0.45, 0),
	rengkah = g("t_rengkah", "ffffff", 0.14, "ffffff", 0.16),
	tanah_tebas = g("t_tebas_angin", "c89a62", 0.3, "c89858", 0.45),
	tanah_pusar = g("t_pusar", "c89a5c", 0.30, "a88450", 0.32),
	tanah_pusar2 = g("t_pusar", "84603a", 0.15, "70543a", 0.25),
	pasir = g("t_uap", "d8b27a", 0.12, "a88a62", 0.22),
	pasir_putar = g("t_piring", "dcb478", 0.14, "c49a62", 0.32),
	pasir_gelap = g("t_piring", "b08850", 0.10, "664a2c", 0.12),
	pasir_gumpal = g("t_batu", "ffd89c", 0.18, "d8b888", 0.2, 0),
	tembaga = { polos("d8843c", S, 0, 0.25), polos("c87834", S, 0, 0.25) },
	emas = g("t_nyala", "ffd878", 1.1, "ffce66", 1.4),
	cahaya_tanah = g("t_cahaya", "e8a040", 0.7, "e09a3a", 0.6, 0.4),
	lingkar_tanah = g("t_lingkar", "f0a84c", 0.9, "ffb048", 1.1, 0.35),
	logam = g("t_batu", "9aa8cc", 0.14, "8e9cc4", 0.18, 0),
	retak_petir = { polos("ffe468", N), polos("ffe05a", N) },
	retak_tanah = { polos("ffb24a", N), polos("ffae44", N) },
	-- lava: celahnya menyala siang malam, keraknya gelap
	lava = g("t_lava", "ffffff", 0.75, "ffffff", 1.0, 0),
	lava_batu = g("t_lava", "c88a62", 0.5, "c08058", 0.6, 0),
	kolam = g("t_kolam", "ffffff", 0.75, "ffffff", 1.0),
	lava_beku = g("t_batu", "6a5c58", 0.10, "5a4e4c", 0.12, 0),
	-- bahan jurus bertumpuk
	es_kaca = g("t_es", "e2f6ff", 0.42, "d0efff", 0.65, 0.55),
	hampa = g("t_pusar", "eafcf6", 0.7, "c8fff0", 0.9, 0.3),
	hampa_isi = g("t_uap", "d4f4ea", 0.35, "a8dccc", 0.4, 0.55),
	obsidian = g("t_es", "6a3540", 0.10, "7a4450", 0.30, 0),
	fajar = g("t_nyala", "fff0b8", 1.7, "ffeaa8", 1.8),
	fajar_tepi = g("t_nyala", "ffb03a", 1.7, "ffa830", 1.8),
	besi_hitam = g("t_batu", "565c78", 0.12, "4e5678", 0.26, 0),
	kutub_biru = g("t_arus", "4a9cff", 1.5, "4a9cff", 1.6),
	kutub_merah = g("t_arus", "ff5a4a", 1.5, "ff5a4a", 1.6),
	-- umum
	lingkar_putih = g("t_lingkar", "ffffff", 1.2, "ffffff", 1.1),
	lingkar_incar = g("t_lingkar", "ffe28a", 1.5, "ffdf80", 1.2),
	aurora = g("t_aurora", "ffffff", 1.1, "ffffff", 1.5),
	putih = { polos("ffffff", N), polos("ffffff", N) },
	retak_api = { polos("ff9a30", N), polos("ff8a24", N) },
	retak_es = { polos("dff6ff", N), polos("bfeeff", N) },
	kayu = { polos("ffffff", S), polos("ffffff", S) },
	panah = { polos("8a6242", S), polos("8a6242", S) },
	penembak = { polos("c9483a", S), polos("ff5a40", N) },
}

return Gaya
