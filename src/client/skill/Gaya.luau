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
	angin_dua = g("t_pusar", "7fa396", 0.05, "7fd0bd", 0.7),
	angin_piring = g("t_piring", "ffffff", 0.6, "cdf5e8", 0.9),
	cahaya_angin = g("t_cahaya", "dff6ec", 0.5, "9fe8d2", 0.5, 0.45),
	lingkar_angin = g("t_lingkar", "f2fffa", 0.9, "c8fff0", 1.1),
	daun = { polos("7f9c48", S), polos("6f9a4c", S) },
	-- es
	es = g("t_es", "ffffff", 0.42, "ffffff", 0.75, 0),
	es_terang = g("t_es", "ffffff", 0.75, "ffffff", 1.1, 0),
	es_pusar = g("t_pusar", "8fdcff", 0.8, "7fd6ff", 1.1),
	es_pusar_tua = g("t_pusar", "3f9fe8", 0.7, "4aaef0", 1.0),
	es_tebas = g("t_tebas_angin", "9fe2ff", 0.9, "9fe2ff", 1.1),
	beku = g("t_beku", "ffffff", 0.25, "ffffff", 0.75),
	cahaya_es = g("t_cahaya", "8fe0ff", 0.9, "6fd0ff", 0.8, 0.3),
	lingkar_es = g("t_lingkar", "7fdcff", 1.4, "8fe4ff", 1.3),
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
