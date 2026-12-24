--!nocheck
-- Adegan klip: siapa menekan apa, kapan, dan dari mana dilihat. Ditulis dalam koordinat lapangan hutan lama; G memindahkannya ke arena luas.
local roblox = require("@lune/roblox")
local V = roblox.Vector3.new

local function G(P, x, z)
	return P.medan.dunia(x + 4, z - 12)
end
local function kamera(dari, ke, fov, geser)
	return function(P, t)
		local a, b = G(P, dari[1], dari[3]) + V(0, dari[2], 0), G(P, ke[1], ke[3]) + V(0, ke[2], 0)
		if geser then
			a += V(geser[1], geser[2], geser[3]) * t
		end
		return { { a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, fov or 55 }
	end
end
local function tekan(t, id, elemen, peran, x, z, y)
	return { t, function(P)
		P:tekan(id, elemen, peran, G(P, x, z) + V(0, y or 3, 0))
	end }
end
local function bidik(t, id, x, z, y)
	return { t, function(P)
		P.pemain[id].tuju = G(P, x, z) + V(0, y or 3, 0)
	end }
end
-- ketuk dua kali = keluar secepatnya
local function cepat(t, id, elemen, peran, x, z, y)
	local a = tekan(t, id, elemen, peran, x, z, y)
	return a, { t + 0.35, function(P)
		P:tekan(id, elemen, "serang")
	end }
end

local BELAKANG = { -13, 7.5, 69 }
local TENGAH = { -4, 3.5, 34 }
local function satu(id, judul, lama, elemen, peran, x, z, kam, tambahan)
	local a, b = cepat(0.25, 1, elemen, peran, x, z)
	local aksi = { a, b }
	for _, q in tambahan or {} do
		table.insert(aksi, q)
	end
	return { id = id, judul = judul, lama = lama, pemain = { { 1, -4, 56, 0 } }, aksi = aksi, kamera = kam or kamera(BELAKANG, TENGAH, 55) }
end

return {
	satu("bola-api", "Api: serang", 3.0, "api", "serang", -3, 34),
	satu("tembok-api", "Api: tahan", 3.0, "api", "tahan", -4, 40),
	satu("hujan-api", "Api: area", 4.4, "api", "area", -7, 33),
	satu("lompatan-api", "Api: gerak", 2.4, "api", "gerak", -4, 20, kamera({ -24, 7, 58 }, { -6, 3, 40 }, 55)),
	satu("slash-angin", "Angin: serang", 2.4, "angin", "serang", -3, 30),
	satu("pelindung-angin", "Angin: tahan", 3.0, "angin", "tahan", -4, 40),
	satu("tornado", "Angin: area", 5.0, "angin", "area", -5, 30, kamera({ -20, 9, 71 }, { -4, 7, 36 }, 58)),
	satu("terbang", "Angin: gerak", 4.6, "angin", "gerak", 4, 14, kamera({ -20, 8, 62 }, { -2, 7, 40 }, 60)),
	satu("tombak-es", "Es: serang", 2.4, "es", "serang", -3, 34),
	satu("dinding-es", "Es: tahan", 3.0, "es", "tahan", -4, 43),
	satu("duri-es", "Es: area", 3.2, "es", "area", -7, 33),
	satu("seluncur-es", "Es: gerak", 3.0, "es", "gerak", -16, 20, kamera({ -26, 8, 60 }, { -8, 2.5, 38 }, 58)),
	{
		id = "slash-api", judul = "Tembok Api + Slash Angin", lama = 6.4, pemain = { { 1, -4, 58, 0 } },
		aksi = { cepat(0.2, 1, "api", "tahan", -4, 45), select(2, cepat(0.2, 1, "api", "tahan", -4, 45)), tekan(2.0, 1, "angin", "serang", -4, 30), { 2.35, function(P) P:tekan(1, "angin", "serang") end } },
		kamera = kamera({ -17, 9, 71 }, { -4, 3, 36 }, 58),
	},
	{
		id = "tornado-beku", judul = "Tornado + Tombak Es", lama = 8.0, pemain = { { 1, -4, 58, 0 } },
		aksi = { cepat(0.2, 1, "angin", "area", -5, 30), select(2, cepat(0.2, 1, "angin", "area", -5, 30)), tekan(1.7, 1, "es", "serang", -5, 30, 5), { 2.05, function(P) P:tekan(1, "es", "serang") end } },
		kamera = kamera({ -23, 10, 72 }, { -5, 8.5, 36 }, 60),
	},
	{
		id = "retak-suhu", judul = "Bola Api, lalu Es sebelum waktunya habis", lama = 4.4, pemain = { { 1, -4, 56, 0 } },
		aksi = { tekan(0.2, 1, "api", "serang", 5, 30), tekan(0.8, 1, "es", "serang", 5, 30) },
		kamera = kamera({ -11, 6.5, 65 }, { 0, 3.5, 36 }, 52),
	},
	{
		id = "aurora", judul = "Api, Angin, Es dalam satu racikan", lama = 10.4, pemain = { { 1, -4, 60, 0 } },
		aksi = { tekan(0.2, 1, "api", "serang", -4, 30), tekan(0.8, 1, "angin", "serang", -4, 30), tekan(1.4, 1, "es", "serang", -4, 30) },
		kamera = function(P, t)
			local u = math.clamp((t - 1.8) / 2.5, 0, 1)
			u = u * u * (3 - 2 * u)
			return kamera({ -16 - 26 * u, 8 + 6 * u, 72 + 16 * u }, { -4, 4 + 19 * u, 40 - 6 * u }, 56 + 6 * u)(P, t)
		end,
	},
	{
		id = "berdua", judul = "Berdua: temanmu memasang tembok, kamu menebasnya", lama = 5.6, pemain = { { 1, -13, 57, -12 }, { 2, 6, 58, 12 } },
		aksi = { cepat(0.2, 2, "api", "tahan", -3, 44), select(2, cepat(0.2, 2, "api", "tahan", -3, 44)), tekan(1.6, 1, "angin", "serang", 0, 32), { 1.95, function(P) P:tekan(1, "angin", "serang") end } },
		kamera = kamera({ -8, 11, 77 }, { -3, 3, 38 }, 58),
	},
	{
		id = "malam", judul = "Malam: Tembok Api + Slash Angin", malam = 1, lama = 5.0, pemain = { { 1, -4, 58, 0 } },
		aksi = { cepat(0.1, 1, "api", "tahan", -4, 45), select(2, cepat(0.1, 1, "api", "tahan", -4, 45)), tekan(1.2, 1, "angin", "serang", -4, 30), { 1.55, function(P) P:tekan(1, "angin", "serang") end } },
		kamera = kamera({ -17, 9, 71 }, { -4, 3, 36 }, 58),
	},
	{
		id = "malam-dua", judul = "Malam: Tornado + Tombak Es", malam = 1, lama = 5.0, pemain = { { 1, -4, 58, 0 } },
		aksi = { cepat(0.1, 1, "angin", "area", -5, 30), select(2, cepat(0.1, 1, "angin", "area", -5, 30)), tekan(1.0, 1, "es", "serang", -5, 30, 5), { 1.35, function(P) P:tekan(1, "es", "serang") end } },
		kamera = kamera({ -23, 10, 72 }, { -5, 8.5, 36 }, 60),
	},
}
