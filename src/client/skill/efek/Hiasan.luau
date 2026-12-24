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

-- Tempat rebah mengikuti miringnya tanah, supaya gambar selebar r tidak tenggelam di lereng
function Hiasan.datar(kit: any, p: Vector3, r: number, naik: number): CFrame
	r = math.max(r, 1)
	local k, l = kit.tinggi(p.X + r, p.Z), kit.tinggi(p.X - r, p.Z)
	local d, b = kit.tinggi(p.X, p.Z + r), kit.tinggi(p.X, p.Z - r)
	local atas = V((l - k) / (2 * r), 1, (b - d) / (2 * r)).Unit
	local kanan = atas:Cross(Vector3.zAxis).Unit
	local y = math.max(kit.tinggi(p.X, p.Z), (k + l + d + b) / 4)
	return CFrame.fromMatrix(V(p.X, y + naik, p.Z), kanan, atas)
end

-- Gambar yang menempel di tanah: lingkaran sihir, bekas, cahaya. pudar 1 = penuh.
function Hiasan.alas(kit: any, rupa: string, p: Vector3, r: number, putar: number, pudar: number, naik: number?)
	if r > 0.2 and pudar > 0.02 then
		kit:utuh("alas", rupa, Hiasan.datar(kit, p, r, (naik or 0.12) + r * 0.028) * PUTAR(0, putar, 0), V(r, 1, r), pudar)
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
}

-- rupa dan partikel tiap elemen
Hiasan.CORAK = {
	api = { bola = "api_bola", tebas = "api_tebas", pusar = "api_pusar", pusar2 = "api_pusar_inti", lingkar = "lingkar_api", bekas = "gosong", cahayaTanah = "cahaya_api", retak = "retak_api",
		percik = "percik", kecil = "bara", awan = "asap", kilat = "kilat", gelombang = "gelombang", pijar = "pijar_api", cahaya = Color3.fromRGB(255, 130, 50), bunyi = "api", pecah = "ledak" },
	angin = { bola = "angin_piring", tebas = "angin_tebas", pusar = "angin_pusar", pusar2 = "angin_dua", lingkar = "lingkar_angin", bekas = nil, cahayaTanah = "cahaya_angin", retak = "retak_es",
		percik = "gores", kecil = "daun", awan = "debu", kilat = "kilat_es", gelombang = "gelombang_angin", pijar = "pijar_angin", cahaya = Color3.fromRGB(190, 240, 225), bunyi = "angin", pecah = "angin" },
	es = { bola = "es_terang", tebas = "es_tebas", pusar = "es_pusar", pusar2 = "es_pusar_tua", lingkar = "lingkar_es", bekas = "beku", cahayaTanah = "cahaya_es", retak = "retak_es",
		percik = "percik_es", kecil = "keping", awan = "kabut", kilat = "kilat_es", gelombang = "gelombang_es", pijar = "pijar_es", cahaya = Color3.fromRGB(130, 215, 255), bunyi = "es", pecah = "pecah" },
} :: { [string]: any }

return Hiasan
