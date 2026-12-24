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
-- kamera pemain di HP: di belakang badan, sedikit di atas kepala, seperti kamera bawaan Roblox
local PEMAIN = kamera({ 0, 9.4, 45.5 }, { 0, 2.6, 16 }, 56)
local function satu(id, judul, lama, elemen, peran, x, z, kam, tambahan)
	local a, b = cepat(0.25, 1, elemen, peran, x, z)
	local aksi = { a, b }
	for _, q in tambahan or {} do
		table.insert(aksi, q)
	end
	return { id = id, judul = judul, lama = lama, pemain = { { 1, -4, 56, 0 } }, aksi = aksi, kamera = kam or kamera(BELAKANG, TENGAH, 55) }
end
-- adegan skill baru di tengah arena; tiga boneka dipindah ke depan pemain
local TEMPAT = { [-101] = { 0, 7 }, [-102] = { -6, 5 }, [-103] = { 6, 4 }, [-104] = { -16, 0 }, [-105] = { 13, -8 } }
local function kumpulkan(P)
	for id, q in TEMPAT do
		local s, b, p = P.dunia:cari(id), P.boneka.daftar[id], G(P, q[1], q[2])
		s.x, s.z, s.rx, s.rz, s.jalan = p.X, p.Z, p.X, p.Z, nil
		b.x, b.z, b.tx, b.tz = p.X, p.Z, p.X, p.Z
	end
end
local function baru(id, judul, lama, elemen, peran, x, z, kam)
	local a, b = cepat(0.25, 1, elemen, peran, x, z)
	return { id = id, judul = judul, lama = lama, pemain = { { 1, 0, 32, 0 } }, aksi = { { 0, kumpulkan }, a, b }, kamera = kam or PEMAIN }
end
-- dua skill beruntun: yang pertama berdiri lalu dikenai, atau dua elemen dalam satu racikan
local function dua(id, judul, lama, a, b, jeda, kam)
	local aksi = { { 0, kumpulkan } }
	for i, q in { a, b } do
		local t = 0.2 + (i - 1) * jeda
		table.insert(aksi, tekan(t, 1, q[1], q[2], q[3], q[4]))
	end
	return { id = id, judul = judul, lama = lama, pemain = { { 1, 0, 32, 0 } }, aksi = aksi, kamera = kam or PEMAIN }
end
-- kamera yang mengikuti pemain dari belakang, untuk jurus gerak
local function ikut(P, t)
	local q = P.pemain[1].cf.Position
	P.pandang = if P.pandang then P.pandang:Lerp(q, 0.16) else q
	local a, b = P.pandang + V(0, 6.2, 14.5), P.pandang + V(0, 0.8, -8)
	return { { a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, 58 }
end
local function malamnya(a)
	a.malam = 1
	return a
end
local LUAS = kamera({ 0, 12, 50 }, { 0, 4.5, 12 }, 62)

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
	-- enam skill baru: dari kamera pemain, lalu sekali dari dekat (id berakhiran -dekat)
	baru("pilar-api", "Api: puncak", 5.0, "api", "puncak", 0, 6),
	baru("cambuk-bara", "Api: lembah", 2.4, "api", "silang", 0, 8),
	baru("angin-naik", "Angin: puncak", 4.8, "angin", "puncak", 0, 6),
	baru("tebas-ganda", "Angin: lembah", 3.0, "angin", "silang", 0, 0),
	baru("taring-es", "Es: puncak", 4.2, "es", "puncak", 0, 0),
	baru("sabit-beku", "Es: lembah", 2.8, "es", "silang", 0, 10),
	baru("pilar-api-dekat", "Api: puncak", 4.4, "api", "puncak", 0, 14, kamera({ 17, 5, 27 }, { 0, 9.5, 14 }, 64)),
	baru("cambuk-bara-dekat", "Api: lembah", 2.2, "api", "silang", 0, 8, kamera({ 15, 6, 30 }, { 1, 3, 20 }, 62)),
	baru("angin-naik-dekat", "Angin: puncak", 4.4, "angin", "puncak", 0, 14, kamera({ 18, 5, 28 }, { 0, 9.5, 14 }, 64)),
	baru("tebas-ganda-dekat", "Angin: lembah", 2.8, "angin", "silang", 0, 0, kamera({ 13, 6, 35 }, { 0, 4, 14 }, 60)),
	baru("taring-es-dekat", "Es: puncak", 3.6, "es", "puncak", 0, 0, kamera({ 13, 5, 31 }, { -1, 2.6, 14 }, 60)),
	baru("sabit-beku-dekat", "Es: lembah", 2.6, "es", "silang", 0, 10, kamera({ 13, 7, 27 }, { 0, 2, 20 }, 64)),
	-- enam combo arena
	dua("arena-slash-api", "Tembok Api kena Slash Angin", 5.0, { "api", "tahan", 0, 20 }, { "angin", "serang", 0, 0 }, 1.0, LUAS),
	dua("arena-kabut-panas", "Tembok Api kena Duri Es", 9.0, { "api", "tahan", 0, 12 }, { "es", "area", 0, 11 }, 1.0, LUAS),
	dua("arena-tornado-api", "Tornado kena Bola Api", 8.6, { "angin", "area", 0, 10 }, { "api", "serang", 0, 6 }, 0.6, LUAS),
	dua("arena-tornado-beku", "Tornado kena Tombak Es", 8.6, { "angin", "area", 0, 10 }, { "es", "serang", 0, 6 }, 0.6, LUAS),
	dua("arena-air-bah", "Dinding Es kena Bola Api", 5.2, { "es", "tahan", 0, 18 }, { "api", "serang", 0, 6 }, 1.0, LUAS),
	dua("arena-slash-serpihan", "Dinding Es kena Slash Angin", 5.2, { "es", "tahan", 0, 18 }, { "angin", "serang", 0, 6 }, 1.0, LUAS),
	dua("air-bah-dekat", "Dinding Es kena Bola Api", 5.2, { "es", "tahan", 0, 18 }, { "api", "serang", 0, 6 }, 1.0, kamera({ 25, 6, 8 }, { 0, 4.5, 10 }, 62)),
	dua("kabut-panas-dekat", "Tembok Api kena Duri Es", 9.0, { "api", "tahan", 0, 12 }, { "es", "area", 0, 11 }, 1.0, kamera({ 24, 7, 30 }, { 0, 5, 12 }, 62)),
	dua("serpihan-dekat", "Dinding Es kena Slash Angin", 5.2, { "es", "tahan", 0, 18 }, { "angin", "serang", 0, 6 }, 1.0, kamera({ 21, 6, 20 }, { 0, 4, 8 }, 64)),
	dua("roda-api-dekat", "Angin lalu Api, garis", 4.6, { "angin", "serang", 0, 6 }, { "api", "serang", 0, 6 }, 0.6, kamera({ 17, 5, 26 }, { 0, 4, 14 }, 62)),
	-- racikan di tangan: elemennya sama, simbol terakhir menentukan wujudnya
	dua("tangan-roda-api", "Angin lalu Api, garis", 4.6, { "angin", "serang", 0, 6 }, { "api", "serang", 0, 6 }, 0.6),
	dua("tangan-gapura", "Angin lalu Api, segitiga", 6.0, { "angin", "serang", 0, 16 }, { "api", "tahan", 0, 16 }, 0.6, LUAS),
	dua("tangan-hujan-percik", "Angin lalu Api, lingkaran", 8.0, { "angin", "serang", 0, 6 }, { "api", "area", 0, 6 }, 0.6, LUAS),
	dua("tangan-sayap-bara", "Api lalu Angin, zigzag", 5.6, { "api", "serang", 0, -10 }, { "angin", "gerak", 0, -10 }, 0.6, ikut),
	dua("tangan-cermin", "Api lalu Es, segitiga", 6.0, { "api", "serang", 0, 16 }, { "es", "tahan", 0, 16 }, 0.6, LUAS),
	dua("tangan-dua-musim", "Api lalu Es, lingkaran", 8.0, { "api", "serang", 0, 6 }, { "es", "area", 0, 6 }, 0.6, LUAS),
	dua("tangan-kontras", "Api lalu Es, zigzag", 3.6, { "api", "serang", 0, -10 }, { "es", "gerak", 0, -10 }, 0.6, ikut),
	dua("tangan-kipas-salju", "Angin lalu Es, garis", 4.0, { "angin", "serang", 0, 6 }, { "es", "serang", 0, 6 }, 0.6),
	dua("tangan-tirai-salju", "Angin lalu Es, segitiga", 6.0, { "angin", "serang", 0, 16 }, { "es", "tahan", 0, 16 }, 0.6, LUAS),
	dua("tangan-pusar-salju", "Angin lalu Es, lingkaran", 7.6, { "angin", "serang", 0, 6 }, { "es", "area", 0, 6 }, 0.6, LUAS),
	dua("tangan-luncur", "Es lalu Angin, zigzag", 5.2, { "es", "serang", 0, -10 }, { "angin", "gerak", 0, -10 }, 0.6, ikut),
	malamnya(baru("pilar-api-malam", "Malam: Api, puncak", 4.0, "api", "puncak", 0, 6)),
	malamnya(dua("air-bah-malam", "Malam: Dinding Es kena Bola Api", 5.2, { "es", "tahan", 0, 18 }, { "api", "serang", 0, 6 }, 1.0, LUAS)),
	malamnya(dua("sayap-bara-malam", "Malam: Api lalu Angin, zigzag", 4.6, { "api", "serang", 0, -10 }, { "angin", "gerak", 0, -10 }, 0.6, ikut)),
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
