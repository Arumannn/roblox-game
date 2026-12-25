--!strict
-- Potongan yang membawa ciri tiap elemen dan bisa berpindah tempat saat jurus bergabung: lidah api, angin berdaun, kristal es.
local Hiasan = {}

local sin, cos, rad = math.sin, math.cos, math.rad
local V = Vector3.new
local PUTAR = CFrame.Angles

-- acak tetap: angka yang sama untuk nomor yang sama, jadi tidak berkedip antar gambar
function Hiasan.acak(n: number): number
	local x = sin(n * 127.1 + 311.7) * 43758.5453
	return x - math.floor(x)
end
local acak = Hiasan.acak

function Hiasan.lunak(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- muncul memantul sedikit melewati ukuran penuh lalu diam
function Hiasan.kenyal(t: number): number
	t = math.clamp(t, 0, 1)
	local u = t - 1
	return 1 + 2.4 * u * u * u + 1.4 * u * u
end

-- Tempat rebah di lantai. Lantai arena rata, jadi tidak perlu dimiringkan.
function Hiasan.datar(kit: any, p: Vector3, naik: number): CFrame
	return CFrame.new(p.X, kit.tinggi(p.X, p.Z) + naik, p.Z)
end

-- Gambar yang menempel di tanah: lingkaran sihir, bekas, cahaya. pudar 1 = penuh.
function Hiasan.alas(kit: any, rupa: string, p: Vector3, r: number, putar: number, pudar: number, naik: number?)
	if r > 0.2 and pudar > 0.02 then
		kit:utuh("alas", rupa, Hiasan.datar(kit, p, (naik or 0.12) + r * 0.008) * PUTAR(0, putar, 0), V(r, 1, r), pudar)
	end
end

-- Tiap fungsi: kit, tempat berpijak (arah atas = +Y), besar (tinggi kira-kira dalam stud), waktu, nomor
function Hiasan.api(kit: any, cf: CFrame, s: number, t: number, i: number)
	local g = acak(i)
	local kedip = 1 + 0.12 * sin(t * 11 + i * 2.1) + 0.07 * sin(t * 19 + i * 4.7)
	local h, l = s / 2.4 * kedip, s / 2.4 * (1.05 + 0.25 * g)
	kit:utuh("lidah", "api", cf * PUTAR(0.10 * sin(t * 5 + i), g * 6.28 + t * (2.4 + g), 0.12 * sin(t * 4.4 + i * 1.7)), V(l, h, l), 0.7)
end

function Hiasan.angin(kit: any, cf: CFrame, s: number, t: number, i: number)
	local a = t * (6 + 3 * acak(i)) + i * 2.4
	local r = s * 0.55
	kit:utuh("rok", if i % 2 == 0 then "angin_pusar" else "angin_dua", cf * CFrame.new(0, s * (0.05 + 0.5 * acak(i + 9)), 0) * PUTAR(0.2 * sin(t * 3 + i), a, 0.15), V(r, r * 1.4, r), 0.8)
end

function Hiasan.es(kit: any, cf: CFrame, s: number, t: number, i: number)
	local g = acak(i)
	local miring = PUTAR(rad(13) * (g - 0.5) * 2, g * 6.28, rad(13) * (acak(i + 3) - 0.5) * 2)
	local h, l = s / 2.95, s / 2.95 * (0.95 + 0.4 * g)
	kit:utuh("kristal", "es", cf * CFrame.new(0, -0.12 * s, 0) * miring, V(l, h, l))
	if i % 2 == 0 then
		local a = g * 6.28 + 1
		kit:utuh("kristal", "es_terang", cf * CFrame.new(cos(a) * l * 0.95, -0.1, sin(a) * l * 0.95) * PUTAR(sin(a) * 0.42, 0, -cos(a) * 0.42), V(l * 0.46, h * 0.5, l * 0.46))
	end
end

-- Kilat dari a ke b: batang patah-patah yang bentuknya berganti 20 kali per detik, dengan selubung cahaya. tebal 1 = kilat biasa.
function Hiasan.sambung(kit: any, a: Vector3, b: Vector3, tebal: number, t: number, benih: number, pudar: number?, halo: string?)
	local d = b - a
	local jauh = d.Magnitude
	if jauh < 0.3 then
		return
	end
	local ganti = math.floor(t * 20)
	local n = math.clamp(math.ceil(jauh / 26), 1, 4)
	local arah = d / jauh
	local f = CFrame.lookAt(a, a + (if math.abs(arah.Y) > 0.98 then arah + V(0.03, 0, 0) else arah)) * PUTAR(-math.pi / 2, 0, 0)
	local l = math.min(jauh / n, 14) * (0.55 + 0.45 * tebal)
	for k = 1, n do
		local g = benih * 7.3 + ganti * 3.7 + k * 1.9
		local balik = acak(g + 2) > 0.5
		local cf = f * CFrame.new(0, jauh * (if balik then k else k - 1) / n, 0) * PUTAR(if balik then math.pi else 0, acak(g) * 6.283, 0)
		local s = V(l, jauh / n, l)
		kit:utuh("petir", "kilat_inti", cf, s, pudar)
		kit:utuh("selubung", halo or "kilat_halo", cf, V(l * 0.72, s.Y, l * 0.72), (pudar or 1) * (0.75 + 0.25 * acak(g + 5)))
	end
end

function Hiasan.petir(kit: any, cf: CFrame, s: number, t: number, i: number)
	-- busur pendek yang menggelepar dari tanah
	if acak(math.floor(t * 9) + i * 3.1) > 0.35 then
		local a = acak(i + math.floor(t * 9)) * 6.28
		Hiasan.sambung(kit, cf.Position, (cf * CFrame.new(cos(a) * s * 0.35, s, sin(a) * s * 0.35)).Position, 0.35, t, i)
	end
end

function Hiasan.tanah(kit: any, cf: CFrame, s: number, t: number, i: number)
	local g = acak(i)
	local b = s * (0.30 + 0.16 * g)
	kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", cf * CFrame.new(0, b * 0.45, 0) * PUTAR(g * 3, i * 1.9, 0.4 * g), V(b, b * (0.9 + 0.4 * acak(i + 7)), b * 0.9))
end

-- Serpihan yang melayang (di tornado, ekor, dan ledakan)
Hiasan.layang = {
	api = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		kit:utuh("lidah", "api", cf * PUTAR(-1.25, 0, 0.3 * sin(t * 9 + i)) * PUTAR(0, t * 6 + i, 0), V(s, s * (1 + 0.15 * sin(t * 15 + i)), s) * 0.6)
	end,
	angin = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		-- daun dan ranting yang ikut tersedot
		local b = 0.32 + 0.22 * acak(i)
		kit:utuh("serpih", "daun", cf * PUTAR(t * 7 + i, i * 1.7, t * 5), V(b * 0.7, b * 1.7, b * 0.35) * math.min(1.6, s))
	end,
	es = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		kit:utuh("serpih", if i % 3 == 0 then "es_terang" else "es", cf * PUTAR(t * 3 + i, i * 1.3, t * 2.2 + i), V(s, s, s) * 1.35)
	end,
	petir = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		if acak(math.floor(t * 11) + i * 2.3) > 0.45 then
			local d = (cf * PUTAR(i, t * 3, i * 2)).UpVector * s * 1.7
			Hiasan.sambung(kit, cf.Position - d, cf.Position + d, 0.3, t, i)
		end
	end,
	tanah = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		local b = s * (0.34 + 0.22 * acak(i))
		kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", cf * PUTAR(t * 3 + i, i * 1.3, t * 2 + i), V(b, b * 0.85, b * 1.1))
	end,
}

-- rupa dan partikel tiap elemen
Hiasan.CORAK = {
	api = { bola = "api_bola", tebas = "api_tebas", pusar = "api_pusar", pusar2 = "api_pusar_inti", lingkar = "lingkar_api", bekas = "gosong", cahayaTanah = "cahaya_api", retak = "retak_api",
		percik = "percik", kecil = "bara", awan = "asap", kilat = "kilat", gelombang = "gelombang", pijar = "pijar_api", cahaya = Color3.fromRGB(255, 130, 50), bunyi = "api", pecah = "ledak" },
	angin = { bola = "angin_piring", tebas = "angin_tebas", pusar = "angin_pusar", pusar2 = "angin_dua", lingkar = "lingkar_angin", bekas = nil, cahayaTanah = "cahaya_angin", retak = "retak_es",
		percik = "gores", kecil = "daun", awan = "debu", kilat = "kilat_es", gelombang = "gelombang_angin", pijar = "pijar_angin", cahaya = Color3.fromRGB(190, 240, 225), bunyi = "angin", pecah = "angin" },
	es = { bola = "es_terang", tebas = "es_tebas", pusar = "es_pusar", pusar2 = "es_pusar_tua", lingkar = "lingkar_es", bekas = "beku", cahayaTanah = "cahaya_es", retak = "retak_es",
		percik = "percik_es", kecil = "keping", awan = "kabut", kilat = "kilat_es", gelombang = "gelombang_es", pijar = "pijar_es", cahaya = Color3.fromRGB(130, 215, 255), bunyi = "es", pecah = "pecah" },
	petir = { bola = "arus", tebas = "petir_tebas", pusar = "petir_pusar", pusar2 = "petir_pusar2", lingkar = "lingkar_petir", bekas = "sambar", cahayaTanah = "cahaya_petir", retak = "retak_petir",
		percik = "percik_petir", kecil = "sengat", awan = "awan_badai", kilat = "kilat_petir", gelombang = "gelombang_petir", pijar = "pijar_petir", cahaya = Color3.fromRGB(255, 220, 90), bunyi = "petir", pecah = "petir" },
	tanah = { bola = "batu", tebas = "tanah_tebas", pusar = "tanah_pusar", pusar2 = "tanah_pusar2", lingkar = "lingkar_tanah", bekas = "rengkah", cahayaTanah = "cahaya_tanah", retak = "retak_tanah",
		percik = "kerikil", kecil = "kerikil", awan = "debu_tanah", kilat = "kilat", gelombang = "gelombang_tanah", pijar = "pijar_tanah", cahaya = Color3.fromRGB(255, 190, 110), bunyi = "tanah", pecah = "tanah" },
} :: { [string]: any }

return Hiasan
