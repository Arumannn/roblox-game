--!strict
-- Potongan kecil yang membawa ciri tiap elemen: lidah api, goresan angin, kristal es. Semua bentuk jurus tersusun dari ini.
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

-- Tempat rebah mengikuti miringnya tanah, supaya cincin dan retakan selebar r tidak tenggelam di lereng
function Hiasan.datar(kit: any, p: Vector3, r: number, naik: number): CFrame
	r = math.max(r, 1)
	local k, l = kit.tinggi(p.X + r, p.Z), kit.tinggi(p.X - r, p.Z)
	local d, b = kit.tinggi(p.X, p.Z + r), kit.tinggi(p.X, p.Z - r)
	local atas = V((l - k) / (2 * r), 1, (b - d) / (2 * r)).Unit
	local kanan = atas:Cross(Vector3.zAxis).Unit
	local y = math.max(kit.tinggi(p.X, p.Z), (k + l + d + b) / 4)
	return CFrame.fromMatrix(V(p.X, y + naik, p.Z), kanan, atas)
end

-- Tiap fungsi: kit, tempat berpijak (arah atas = +Y), besar (tinggi kira-kira dalam stud), waktu, nomor
function Hiasan.api(kit: any, cf: CFrame, s: number, t: number, i: number)
	local g = acak(i)
	local kedip = 1 + 0.16 * sin(t * 13 + i * 2.1) + 0.09 * sin(t * 21 + i * 4.7)
	local goyang = PUTAR(0.13 * sin(t * 7 + i), g * 6.28 + t * 1.4, 0.16 * sin(t * 6 + i * 1.7))
	local h, l = s / 2.35 * kedip, s / 2.35 * (1.02 + 0.2 * g)
	kit:utuh("lidah", if i % 3 == 0 then "api_tua" else "api", cf * goyang, V(l, h, l))
	-- inti kuning lebih pendek, berdiri di sela lidah luar
	local a = g * 6.28 + 2
	local jarak = l * 0.36
	kit:utuh("lidah", "api_inti", cf * CFrame.new(cos(a) * jarak, 0, sin(a) * jarak) * goyang, V(l * 0.56, h * 0.56, l * 0.56))
end

function Hiasan.angin(kit: any, cf: CFrame, s: number, t: number, i: number)
	local a = t * (5 + 2 * acak(i)) + i * 2.4
	local r = s * 0.34
	kit:utuh("pita", if i % 2 == 0 then "angin" else "angin_dua", cf * CFrame.new(0, s * (0.2 + 0.6 * acak(i + 9)), 0) * PUTAR(0.25 * sin(t * 3 + i), a, 0.2), V(r, r * 1.5, r))
end

function Hiasan.es(kit: any, cf: CFrame, s: number, t: number, i: number)
	local g = acak(i)
	local miring = PUTAR(rad(16) * (g - 0.5) * 2, g * 6.28, rad(16) * (acak(i + 3) - 0.5) * 2)
	local h, l = s / 2.95, s / 2.95 * (0.95 + 0.4 * g)
	kit:utuh("kristal", "es", cf * miring, V(l, h, l))
	if i % 2 == 0 then
		local a = g * 6.28 + 1
		kit:utuh("kristal", "es_inti", cf * CFrame.new(cos(a) * l * 0.85, -0.1, sin(a) * l * 0.85) * PUTAR(sin(a) * 0.34, 0, -cos(a) * 0.34), V(l * 0.42, h * 0.46, l * 0.42))
	end
end

-- Serpihan yang melayang (di tornado, ekor, dan ledakan)
Hiasan.layang = {
	api = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		kit:utuh("lidah", if i % 2 == 0 then "api" else "api_inti", cf * PUTAR(-1.25, 0, 0.3 * sin(t * 9 + i)), V(s, s * (1 + 0.15 * sin(t * 15 + i)), s) * 0.55)
	end,
	angin = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		kit:utuh("sabit", "angin", cf * PUTAR(0, -1.57, 0.4), V(s, s * 0.8, s) * 0.7)
	end,
	es = function(kit: any, cf: CFrame, s: number, t: number, i: number)
		kit:utuh("serpih", if i % 3 == 0 then "es_inti" else "es", cf * PUTAR(t * 3 + i, i * 1.3, t * 2.2 + i), V(s, s, s) * 1.5)
	end,
}

Hiasan.CORAK = {
	api = { utama = "api", dua = "api_inti", tanda = "tanda_api", partikel = "percik", halus = "nyala", cahaya = Color3.fromRGB(255, 130, 50), bunyi = "api", pecah = "ledak" },
	angin = { utama = "angin", dua = "angin_dua", tanda = "tanda_angin", partikel = "daun", halus = "gores", cahaya = Color3.fromRGB(190, 240, 225), bunyi = "angin", pecah = "angin" },
	es = { utama = "es", dua = "es_inti", tanda = "tanda_es", partikel = "keping", halus = "kabut", cahaya = Color3.fromRGB(130, 215, 255), bunyi = "es", pecah = "pecah" },
}

return Hiasan
