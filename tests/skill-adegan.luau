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
local function tiga(id, judul, lama, a, b, c)
	local x = dua(id, judul, lama, { a, "serang", 0, 4 }, { b, "serang", 0, 4 }, 0.6, kamera({ 4, 12, 52 }, { 0, 11, 8 }, 66))
	table.insert(x.aksi, tekan(1.4, 1, c, "serang", 0, 4))
	return x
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

local daftar = {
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
	-- listrik dan tanah
	baru("k2-tombak-petir", "Listrik: serang", 1.7, "petir", "serang", 0, 7),
	baru("k2-pagar-petir", "Listrik: tahan", 2.4, "petir", "tahan", 0, 14, LUAS),
	baru("k2-sambaran", "Listrik: area", 2.6, "petir", "area", 0, 4, LUAS),
	baru("k2-kedip", "Listrik: gerak", 1.8, "petir", "gerak", 0, -10, ikut),
	baru("k2-menara", "Listrik: puncak", 3.2, "petir", "puncak", 0, 10, kamera({ 15, 6, 29 }, { 0, 6, 10 }, 62)),
	baru("k2-cakar", "Listrik: lembah", 1.9, "petir", "silang", 0, 10),
	baru("k2-bola-batu", "Tanah: serang", 2.0, "tanah", "serang", 0, 6),
	baru("k2-tembok-tanah", "Tanah: tahan", 2.4, "tanah", "tahan", 0, 16, kamera({ 17, 7, 34 }, { 0, 4, 16 }, 62)),
	baru("k2-hentakan", "Tanah: area", 2.8, "tanah", "area", 0, 6, LUAS),
	baru("k2-pilar-naik", "Tanah: gerak", 2.6, "tanah", "gerak", 0, 6, kamera({ 15, 7, 47 }, { 0, 9, 30 }, 66)),
	baru("k2-panggung", "Tanah: puncak", 2.6, "tanah", "puncak", 0, 8, LUAS),
	baru("k2-tinju", "Tanah: lembah", 1.9, "tanah", "silang", 0, 10, kamera({ 14, 5, 32 }, { 0, 3, 18 }, 62)),
	dua("k2-api-biru", "Tembok Api disambar Sambaran", 4.6, { "api", "tahan", 0, 8 }, { "petir", "area", 0, 7 }, 1.0, LUAS),
	dua("k2-bola-lava", "Tembok Api ditembus Bola Batu", 4.2, { "api", "tahan", 0, 20 }, { "tanah", "serang", 0, 2 }, 1.0, LUAS),
	dua("k2-badai-petir", "Tornado kena Tombak Petir", 5.6, { "angin", "area", 0, 8 }, { "petir", "serang", 0, 4 }, 0.6, LUAS),
	dua("k2-badai-pasir", "Tornado kena Bola Batu", 5.2, { "angin", "area", 0, 8 }, { "tanah", "serang", 0, 4 }, 0.6, LUAS),
	dua("k2-prisma", "Dinding Es kena Tombak Petir", 3.4, { "es", "tahan", 0, 18 }, { "petir", "serang", 0, 4 }, 1.0, LUAS),
	dua("k2-jaring", "Pagar Petir kena Slash Angin", 4.0, { "petir", "tahan", 0, 18 }, { "angin", "serang", 0, 4 }, 1.0, LUAS),
	dua("k2-duri", "Tembok Tanah kena Duri Es", 4.2, { "tanah", "tahan", 0, 14 }, { "es", "area", 0, 12 }, 1.0, kamera({ 19, 8, 34 }, { 0, 4, 12 }, 62)),
	dua("k2-letusan", "Tembok Tanah kena Hujan Api", 4.8, { "tanah", "tahan", 0, 8 }, { "api", "area", 0, 7 }, 1.0, LUAS),
	dua("k2-kilat-surya", "Api lalu Listrik, garis", 3.0, { "api", "serang", 0, 6 }, { "petir", "serang", 0, 6 }, 0.6, LUAS),
	dua("k2-sangkar", "Angin lalu Listrik, segitiga", 5.4, { "angin", "serang", 0, 6 }, { "petir", "tahan", 0, 6 }, 0.6, LUAS),
	dua("k2-kolam", "Api lalu Tanah, lingkaran", 5.0, { "api", "serang", 0, 6 }, { "tanah", "area", 0, 6 }, 0.6, LUAS),
	dua("k2-benteng", "Es lalu Tanah, segitiga", 4.6, { "es", "serang", 0, 24 }, { "tanah", "tahan", 0, 24 }, 0.6, kamera({ 20, 10, 48 }, { 0, 4, 24 }, 62)),
	dua("k2-kereta", "Listrik lalu Tanah, zigzag", 3.6, { "petir", "serang", 0, -10 }, { "tanah", "gerak", 0, -10 }, 0.6, ikut),
	malamnya(tiga("k2-meteor", "Malam: Api, Angin, Tanah", 7.4, "api", "angin", "tanah")),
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

-- ---------- Bab 2: simbol bertumpuk, pukulan tongkat, dan jurus tiga elemen ----------
local Muat = require("./skill-muat")
local fs = require("@lune/fs")
local M = Muat.baru(if fs.isFile("default.project.json") then "." else "..")
local Data = M.butuh(M.RS.Skill.Data)
local NAMA_SIMBOL = {}
for _, s in M.butuh(M.RS.Skill.Simbol) do
	NAMA_SIMBOL[s.peran] = s.nama
end
local DEKAT = kamera({ 14, 7, 38 }, { 0, 3, 17 }, 62)
local DEPAN = kamera({ 0, 10.5, 47 }, { 0, 5, 14 }, 60)
local DIRI = kamera({ 9, 9, 52 }, { 0, 2.5, 27 }, 60)
-- berjalan sesudah jurusnya keluar, untuk yang ditinggal di belakang pemain
local function sambilJalan(a, x, z, laju, t)
	table.insert(a.aksi, { t or 0.75, function(P)
		P:ke(1, x + 4, z - 12, laju)
	end })
	return a
end
-- kunci, lama, x, z, kamera (nil = kamera pemain)
for _, q in {
	{ "api:ketupat", 2.7, 0, 14, DEPAN, 15 }, { "angin:ketupat", 2.3, 0, 14, DEPAN, 15 }, { "es:ketupat", 2.4, 0, 14, DEPAN, 15 }, { "petir:ketupat", 2.9, 0, 14, DEPAN, 15 }, { "tanah:ketupat", 2.7, 0, 14, DEPAN, 15 },
	{ "api:plus", 2.4, 0, 14, DEKAT, 21 }, { "angin:plus", 1.8, 0, 14, DEKAT, 21 }, { "es:plus", 2.4, 0, 6, DEKAT }, { "petir:plus", 1.7, 0, 18, DEKAT, 23 }, { "tanah:plus", 2.2, 0, 6, DEKAT },
	{ "api:sabit", 2.0, 0, 7, DEKAT }, { "angin:sabit", 2.1, 0, 10, DEKAT }, { "es:sabit", 2.0, 0, 7, DEKAT }, { "petir:sabit", 1.7, 0, -14, ikut }, { "tanah:sabit", 2.0, 0, 7, DEKAT },
	{ "api:kotak", 4.0, 0, 20, DEPAN }, { "angin:kotak", 3.0, 0, 14, DEPAN, 15 }, { "es:kotak", 3.2, 0, 6, DIRI }, { "petir:kotak", 3.4, 0, 14, DEPAN, 15 }, { "tanah:kotak", 2.4, 0, 6, DIRI },
	{ "api:mata", 3.0, 0, 6, DIRI }, { "angin:mata", 1.8, 0, -8, ikut }, { "es:mata", 3.6, 0, 6, DIRI }, { "petir:mata", 3.6, 0, 6, DIRI }, { "tanah:mata", 2.6, 0, -8, ikut },
	{ "api:bidik", 1.9, 0, 15, DEKAT, 16 }, { "angin:bidik", 1.9, 0, 15, DEKAT, 16 }, { "es:bidik", 1.9, 0, 15, DEKAT, 16 }, { "petir:bidik", 1.9, 0, 15, DEKAT, 16 }, { "tanah:bidik", 1.9, 0, 15, DEKAT, 16 },
} do
	local e, peran = string.match(q[1], "(%a+):(%w+)")
	local a = baru("k3-" .. e .. "-" .. peran, `{Data.NAMA_ELEMEN[e]}: {NAMA_SIMBOL[peran]}`, q[2], e, peran, q[3], q[4], q[5])
	if q[6] then
		-- jurus jarak dekat: bonekanya digeser ke depan pemain
		table.insert(a.aksi, 2, { 0, function(P)
			for id, x in { [-101] = 0, [-102] = -5, [-103] = 5 } do
				local s, b, p = P.dunia:cari(id), P.boneka.daftar[id], G(P, x, q[6] - math.abs(x) * 0.3)
				s.x, s.z, s.rx, s.rz = p.X, p.Z, p.X, p.Z
				b.x, b.z, b.tx, b.tz = p.X, p.Z, p.X, p.Z
			end
		end })
	end
	table.insert(daftar, a)
end
for _, a in daftar do
	if a.id == "k3-api-mata" then
		sambilJalan(a, 8, 12, 20)
	elseif a.id == "k3-es-mata" then
		sambilJalan(a, 9, 16, 9)
	elseif a.id == "k3-petir-mata" then
		sambilJalan(a, 10, 14, 14)
		table.insert(a.aksi, tekan(2.6, 1, "petir", "mata", 0, 6))
	elseif a.id == "k3-angin-kotak" then
		-- peluru lawan yang masuk ke ruangnya hampir berhenti
		table.insert(a.aksi, { 0, function(P)
			P:tambahPemain(2, 4, -26, 180, "b")
		end })
	end
end
local function tongkat(id, a, b)
	local x = dua("k3-tongkat-" .. id, `{Data.NAMA_ELEMEN[a]} lalu {Data.NAMA_ELEMEN[b]}, bidikan`, 2.8, { a, "serang", 0, 20 }, { b, "bidik", 0, 20 }, 0.6, DEKAT)
	table.insert(x.aksi, 2, { 0, function(P)
		for k, q in { [-101] = { 0, 22 }, [-102] = { -5, 20 }, [-103] = { 5, 20 } } do
			local s, d, p = P.dunia:cari(k), P.boneka.daftar[k], G(P, q[1], q[2])
			s.x, s.z, s.rx, s.rz = p.X, p.Z, p.X, p.Z
			d.x, d.z, d.tx, d.tz = p.X, p.Z, p.X, p.Z
		end
	end })
	return x
end
for _, a in {
	tongkat("kipas-api", "angin", "api"), tongkat("dua-suhu", "api", "es"), tongkat("magma", "api", "tanah"), tongkat("palu-beku", "es", "tanah"), tongkat("palu-guntur", "petir", "tanah"), tongkat("guntur", "angin", "petir"),
	tiga("k3-pedang", "Api, Angin, Listrik", 4.6, "api", "angin", "petir"), tiga("k3-obsidian", "Api, Es, Tanah", 5.2, "api", "es", "tanah"), tiga("k3-sinar", "Api, Es, Listrik", 4.2, "api", "es", "petir"),
	tiga("k3-palu-tempa", "Api, Listrik, Tanah", 5.0, "api", "petir", "tanah"), tiga("k3-bor", "Angin, Es, Tanah", 3.8, "angin", "es", "tanah"), malamnya(tiga("k3-hujan-jarum", "Malam: Angin, Es, Listrik", 6.0, "angin", "es", "petir")),
	tiga("k3-badai-besi", "Angin, Listrik, Tanah", 6.2, "angin", "petir", "tanah"), malamnya(tiga("k3-kutub", "Malam: Es, Listrik, Tanah", 6.0, "es", "petir", "tanah")),
} do
	if not string.find(a.id, "tongkat") then
		a.kamera = if a.id == "k3-hujan-jarum" or a.id == "k3-pedang" then kamera({ 3, 11, 50 }, { 0, 10, 8 }, 66) else kamera({ 2, 10, 46 }, { 0, 6, 8 }, 62)
	end
	table.insert(daftar, a)
end

-- ---------- Bab 3: zirah, penguat, pusaran, tiga serentak, benteng, dan waktu ----------
local function musuh(x, z)
	return { 0, function(P)
		P:tambahPemain(2, x + 4, z - 12, 180, "b")
	end }
end
local function jalan(t, x, z, laju, id)
	return { t, function(P)
		P:ke(id or 1, x + 4, z - 12, laju)
	end }
end
local function serang(t, id, elemen, x, z, y, peran)
	local a, b = cepat(t, id, elemen, peran or "serang", x, z, y)
	return { a, b }
end
local SAMPING = kamera({ 7, 6.6, 42.5 }, { 0.5, 3, 24 }, 60)
local LEBAR = kamera({ 3, 9.5, 46 }, { 0, 3.5, 12 }, 58)
local ZIRAH = kamera({ 7, 5.6, 40 }, { 0, 3, 30 }, 58)
-- kunci, lama, x, z, kamera, tambahan
for _, q in {
	{ "api:segilima", 3.6, 0, 6, PEMAIN, { jalan(1.0, 0, 14, 12) } },
	{ "angin:segilima", 3.4, 0, 6, ZIRAH, { musuh(0, 12), serang(1.0, 2, "es", 0, 32) } },
	{ "es:segilima", 3.8, 0, 6, ZIRAH, { musuh(0, 12), serang(0.9, 2, "tanah", 0, 32), serang(2.0, 2, "es", 0, 32) } },
	{ "petir:segilima", 8.8, 0, 6, ZIRAH, { musuh(0, 12), serang(4.8, 2, "tanah", 0, 32), serang(5.7, 2, "es", 0, 32), serang(7.2, 1, "petir", 0, 12) } },
	{ "tanah:segilima", 3.0, 0, 6, ZIRAH, { musuh(0, 12), serang(0.8, 2, "tanah", 0, 32) } },
	{ "api:matahari", 9.0, 0, 7, SAMPING, { serang(7.1, 1, "api", 0, 7) } },
	{ "angin:matahari", 3.2, 0, 7, ikut, { jalan(0.9, -12, 0, 26), jalan(1.7, 14, -6, 26) } },
	{ "es:matahari", 2.4, 0, 7, SAMPING, {} },
	{ "petir:matahari", 4.4, 0, 7, SAMPING, { serang(1.0, 1, "api", 0, 7), serang(1.8, 1, "es", -6, 5), serang(2.6, 1, "petir", 6, 4) } },
	{ "tanah:matahari", 5.6, 0, 7, SAMPING, {} },
	{ "api:spiral", 3.2, 0, 7, LEBAR }, { "angin:spiral", 4.4, 0, 6, LEBAR }, { "es:spiral", 3.4, 0, 20, LEBAR, { jalan(0.6, 0, 18, 12) } },
	{ "petir:spiral", 4.4, 0, 7, SAMPING, { tekan(3.0, 1, "petir", "spiral", 0, 7) } }, { "tanah:spiral", 5.0, 0, 6, LEBAR },
	{ "api:salju", 3.6, 0, 14, LEBAR, { musuh(-14, 14), jalan(1.4, 0, 14, 16, 2) } },
	{ "angin:salju", 4.4, 0, 7, SAMPING, { serang(1.1, 1, "es", 0, 7), serang(2.0, 1, "api", -6, 5), serang(2.9, 1, "es", 6, 4) } },
	{ "es:salju", 3.6, 0, 16, LEBAR, { serang(1.2, 1, "api", 0, -10), serang(2.1, 1, "petir", 0, -10) } },
	{ "petir:salju", 2.8, 0, 7, LEBAR },
	{ "tanah:salju", 4.4, 0, 16, LEBAR, { tekan(1.6, 1, "tanah", "salju", 0, 7), tekan(2.3, 1, "tanah", "salju", -6, 5), tekan(3.0, 1, "tanah", "salju", 6, 4) } },
	{ "api:segitiga2", 4.4, 0, 14, LEBAR }, { "angin:segitiga2", 3.6, 0, 20, LEBAR },
	{ "es:segitiga2", 4.4, 0, 16, LEBAR, { musuh(2, -14), serang(1.2, 2, "tanah", 0, 30, 6), serang(2.1, 2, "tanah", 0, 30, 6) } },
	{ "petir:segitiga2", 3.6, 0, 6, LEBAR }, { "tanah:segitiga2", 3.6, 0, 0, kamera({ 0, 24, 66 }, { 0, 6, 4 }, 74) },
	{ "api:jampasir", 5.0, 0, 7, LEBAR },
	{ "angin:jampasir", 4.2, 0, 7, kamera({ -5, 8, 45 }, { -7, 2, 24 }, 62) },
	{ "es:jampasir", 4.4, 0, 16, LEBAR, { musuh(2, 0), serang(1.0, 2, "es", 0, 32), serang(1.6, 2, "api", 0, 32) } },
	{ "petir:jampasir", 4.8, 0, 7, SAMPING }, { "tanah:jampasir", 3.6, 0, 7, LEBAR },
} do
	local e, peran = string.match(q[1], "(%a+):(%w+)")
	local a = baru("k4-" .. e .. "-" .. peran, `{Data.NAMA_ELEMEN[e]}: {NAMA_SIMBOL[peran]}`, q[2], e, peran, q[3], q[4], q[5])
	for _, x in q[6] or {} do
		for _, y in if type(x[1]) == "table" then x else { x } do
			table.insert(a.aksi, y)
		end
	end
	if q[1] == "angin:jampasir" then
		-- berjalan dulu, baru kembali ke tempat yang tadi
		a.aksi = { { 0, kumpulkan }, jalan(0, -15, 24, 13), tekan(2.3, 1, e, peran, 0, 7) }
	elseif q[1] == "petir:jampasir" then
		-- ada mantra yang diulang
		a.aksi = { { 0, kumpulkan }, tekan(0.1, 1, "api", "serang", 0, 7), select(2, cepat(0.1, 1, "api", "serang", 0, 7)), tekan(1.1, 1, e, peran, 0, 7) }
	elseif q[1] == "tanah:jampasir" then
		a.aksi = { { 0, kumpulkan }, tekan(0.1, 1, "api", "tahan", 0, 14), select(2, cepat(0.1, 1, "api", "tahan", 0, 14)), tekan(1.3, 1, e, peran, 0, 14) }
	end
	if peran == "segilima" and e ~= "api" or q[1] == "es:segitiga2" or q[1] == "es:jampasir" then
		-- bonekanya minggir supaya tembakan lawan sampai
		table.insert(a.aksi, 2, { 0, function(P)
			for id, x in { [-101] = -14, [-102] = -20, [-103] = 14 } do
				local s, b, p = P.dunia:cari(id), P.boneka.daftar[id], G(P, x, 2)
				s.x, s.z, s.rx, s.rz = p.X, p.Z, p.X, p.Z
				b.x, b.z, b.tx, b.tz = p.X, p.Z, p.X, p.Z
			end
		end })
	end
	table.insert(daftar, a)
end

-- ---------- Bab 4: pemulih, lompatan, penyambung, gelang, hantaman langit, dan penjaga ----------
local function teman(x, z, rebah)
	return { 0, function(P)
		P:tambahPemain(2, x + 4, z - 12, 0)
		if rebah then
			P.dunia:kenakan(P.dunia:cari(2), 200, {}, P.t, nil, 0, 0)
		end
	end }
end
local TINGGI = kamera({ 9, 13, 50 }, { 0, 6, 14 }, 62)
for _, q in {
	{ "api:semanggi", 3.4, 0, 18, SAMPING, { teman(-4, 26) } }, { "angin:semanggi", 2.2, 0, 7, SAMPING, { teman(-5, 26) } }, { "es:semanggi", 4.0, 0, 18, SAMPING, { jalan(1.6, -5.5, 14, 16) } },
	{ "petir:semanggi", 2.8, 3, 20, SAMPING, { teman(3, 20, true) } }, { "tanah:semanggi", 3.4, 0, 20, SAMPING, { musuh(0, -4), serang(1.4, 2, "tanah", 0, 32) } },
	{ "api:bintang4", 3.0, 0, -10, kamera({ 14, 12, 56 }, { 0, 13, 12 }, 74) }, { "angin:bintang4", 3.4, 0, 7, TINGGI, { tekan(0.75, 1, "angin", "bintang4", 0, 7), tekan(1.35, 1, "angin", "bintang4", 0, 7) } },
	{ "es:bintang4", 4.0, 0, 7, kamera({ 22, 12, 40 }, { 0, 6, 17 }, 60), { jalan(1.0, 0, 5, 13) } }, { "petir:bintang4", 3.0, 0, 7, ikut, { jalan(0.4, -14, 4, 38), jalan(1.2, 16, -4, 38) } },
	{ "tanah:bintang4", 3.0, 0, -16, TINGGI },
	{ "api:sabit2", 3.4, 0, 6, SAMPING, { tekan(-0.9, 1, "tanah", "puncak", 0, 4) } }, { "angin:sabit2", 2.4, -7, 2, SAMPING, { teman(-7, 0) } },
	{ "es:sabit2", 3.4, 0, 0, LEBAR, { musuh(1, 2), jalan(0.8, 0, -8, 24) } }, { "petir:sabit2", 1.8, 0, 7, SAMPING }, { "tanah:sabit2", 3.6, 0, 7, LEBAR },
	{ "api:lingkaran2", 4.6, 0, 6, LEBAR }, { "angin:lingkaran2", 4.0, 0, 6, LEBAR }, { "es:lingkaran2", 3.0, 0, 6, LEBAR }, { "petir:lingkaran2", 2.2, 0, 20, TINGGI, { musuh(6, 14) } },
	{ "tanah:lingkaran2", 3.6, 0, 16, kamera({ 6, 26, 62 }, { 0, 2, 22 }, 58), { musuh(0, 12) } },
	{ "api:permata", 4.4, 0, 6, TINGGI }, { "angin:permata", 2.4, 0, 6, kamera({ 12, 11, 52 }, { -2, 5, 8 }, 66) }, { "es:permata", 3.4, 0, 6, TINGGI }, { "petir:permata", 2.8, 0, 6, TINGGI },
	{ "tanah:permata", 3.2, 0, 6, TINGGI },
	{ "api:gerbang", 3.6, 0, 7, SAMPING }, { "angin:gerbang", 5.6, 0, 7, kamera({ 6, 8, 47 }, { 0, 4.5, 20 }, 62), { serang(1.4, 1, "es", 0, 7), serang(3.2, 1, "api", 0, 7) } },
	{ "es:gerbang", 4.6, -5, 20, SAMPING, { serang(1.4, 1, "api", 0, 7), serang(2.8, 1, "petir", 0, 7) } }, { "petir:gerbang", 4.4, 0, 20, SAMPING, { musuh(4, 22) } },
	{ "tanah:gerbang", 5.4, 0, 20, kamera({ 11, 6.5, 40 }, { 0, 4.5, 18 }, 60), {} },
} do
	local e, peran = string.match(q[1], "(%a+):(%w+)")
	local a = baru("k5-" .. e .. "-" .. peran, `{Data.NAMA_ELEMEN[e]}: {NAMA_SIMBOL[peran]}`, q[2], e, peran, q[3], q[4], q[5])
	for _, x in q[6] or {} do
		for _, y in if type(x[1]) == "table" then x else { x } do
			table.insert(a.aksi, y)
		end
	end
	if q[1] == "api:sabit2" then
		a.aksi = { { 0, kumpulkan }, tekan(0.1, 1, "tanah", "puncak", 0, 0), select(2, cepat(0.1, 1, "tanah", "puncak", 0, 0)), tekan(1.1, 1, e, peran, 0, 0) }
	end
	table.insert(daftar, a)
end

-- ---------- Bab 5: segel, kubah, tiga pusaran, cincin, sinar ke segala arah, Bintang, dan campuran 4 dan 5 elemen ----------
-- kamera pemain HP: di belakang badan, mengikuti, dan mendongak sedikit supaya jurus tinggi kelihatan
local PUNGGUNG = kamera({ 0, 9.5, 48 }, { 0, 7.5, 6 }, 70)
local JAUH = kamera({ 7, 13, 58 }, { -1, 9, 4 }, 70)
local penuhGema = { 0, function(P)
	P.dunia.gema[1] = 100
end }
local function mendekat(x, z)
	-- boneka utama berdiri di sana
	return { 0, function(P)
		for id, q in { [-101] = { 0, 0 }, [-102] = { -5, -2 }, [-103] = { 5, -2 } } do
			local s, b, p = P.dunia:cari(id), P.boneka.daftar[id], G(P, x + q[1], z + q[2])
			s.x, s.z, s.rx, s.rz = p.X, p.Z, p.X, p.Z
			b.x, b.z, b.tx, b.tz = p.X, p.Z, p.X, p.Z
		end
	end }
end
for _, q in {
	{ "api:salib", 4.0, 0, 8, LEBAR, { serang(1.2, 1, "api", 0, 8, 1, "area") } }, { "angin:salib", 3.6, 0, 10, kamera({ 5, 9, 46 }, { 0, 5, 14 }, 60) }, { "es:salib", 4.2, 0, 12, LEBAR, { mendekat(0, -12), musuh(0, -2), jalan(1.3, 0, 11.5, 13, 2) } },
	{ "petir:salib", 3.6, 0, 8, kamera({ 6, 9, 45 }, { 0, 5, 12 }, 60) }, { "tanah:salib", 3.4, 0, 24, kamera({ 10, 10, 54 }, { 0, 3, 27 }, 58) },
	{ "api:segienam", 3.8, 0, 7, kamera({ 9, 9, 56 }, { 0, 4.5, 28 }, 60), { mendekat(0, 22), serang(1.6, 1, "es", 0, 0) } }, { "angin:segienam", 4.0, 0, 7, kamera({ 11, 11, 61 }, { 0, 4, 28 }, 60), { musuh(1, -2), serang(1.3, 2, "es", 0, 32), serang(2.4, 2, "tanah", 0, 32) } },
	{ "es:segienam", 3.8, 0, 7, kamera({ 11, 11, 61 }, { 0, 4, 28 }, 60), { musuh(1, -2), serang(1.4, 2, "es", 0, 32) } }, { "petir:segienam", 3.6, 0, 7, kamera({ 11, 11, 61 }, { 0, 4, 28 }, 60), { mendekat(0, 24) } },
	{ "tanah:segienam", 3.8, 0, 7, kamera({ 11, 11, 59 }, { 0, 4, 28 }, 60), { musuh(1, -2), serang(1.4, 2, "tanah", 0, 32) } },
	{ "api:pusar3", 4.4, 0, 8, LEBAR }, { "angin:pusar3", 4.6, 0, 4, JAUH }, { "es:pusar3", 4.0, 0, 6, kamera({ 3, 13, 48 }, { 0, 2, 10 }, 58) }, { "petir:pusar3", 4.0, 0, 6, LEBAR }, { "tanah:pusar3", 4.4, 0, 6, kamera({ 3, 13, 48 }, { 0, 1, 10 }, 58) },
	{ "api:cincin", 3.8, 0, 7, SAMPING }, { "angin:cincin", 3.6, 0, 7, SAMPING, { musuh(1, 2), serang(1.0, 2, "es", 0, 32), serang(2.0, 2, "api", 0, 32) } }, { "es:cincin", 3.6, 0, 7, SAMPING, { serang(2.0, 1, "es", 0, 7, nil, "cincin") } },
	{ "petir:cincin", 3.6, 0, 7, SAMPING, { musuh(1, 2), serang(1.2, 2, "tanah", 0, 32) } }, { "tanah:cincin", 3.4, 0, 7, SAMPING, { mendekat(0, 27) } },
	{ "api:sinar8", 2.0, 0, 7, kamera({ 6, 14, 62 }, { 0, 2, 24 }, 62), { mendekat(0, 20) } }, { "angin:sinar8", 2.0, 0, 7, kamera({ 6, 14, 62 }, { 0, 2, 24 }, 62), { mendekat(0, 20) } }, { "es:sinar8", 2.9, 0, 7, kamera({ 6, 17, 62 }, { 0, 1, 20 }, 62), { mendekat(0, 14) } },
	{ "petir:sinar8", 2.0, 0, 7, kamera({ 6, 16, 62 }, { 0, 2, 20 }, 62), { mendekat(0, 12) } }, { "tanah:sinar8", 3.0, 0, 7, kamera({ 6, 16, 60 }, { 0, 1, 24 }, 60), { mendekat(0, 20) } },
	{ "api:bintang", 6.6, 0, -10, PUNGGUNG, { penuhGema, mendekat(-6, -6), bidik(1.5, 1, -30, 6), bidik(2.3, 1, -8, -22), bidik(3.0, 1, 30, -4), bidik(3.7, 1, 12, 20), bidik(4.4, 1, -14, 14) } },
	{ "angin:bintang", 7.4, 0, -14, kamera({ 6, 9, 60 }, { -2, 19, -8 }, 74), { penuhGema, bidik(2.6, 1, 22, -4), bidik(4.4, 1, 0, 2) } },
	{ "es:bintang", 6.4, 0, 7, kamera({ 4, 13, 58 }, { 0, 13, 6 }, 72), { penuhGema } },
	{ "petir:bintang", 7.0, 0, -4, kamera({ 3, 7, 57 }, { 0, 15.5, 4 }, 74), { penuhGema } },
	{ "tanah:bintang", 4.6, 0, 0, kamera({ 5, 15, 54 }, { -1, 0, 6 }, 66), { penuhGema } },
} do
	local e, peran = string.match(q[1], "(%a+):(%w+)")
	local a = baru("k6-" .. e .. "-" .. peran, `{Data.NAMA_ELEMEN[e]}: {NAMA_SIMBOL[peran] or "Bintang"}`, q[2], e, peran, q[3], q[4], q[5])
	for _, x in q[6] or {} do
		for _, y in if type(x[1]) == "table" then x else { x } do
			table.insert(a.aksi, if y[1] == 0 then 2 else #a.aksi + 1, y)
		end
	end
	if peran == "bintang" and e == "petir" then
		malamnya(a)
	end
	table.insert(daftar, a)
end
for _, q in {
	{ "bulan", { "angin", "api", "es", "tanah" }, 8.6, 0, 0, JAUH }, { "meteor", { "angin", "api", "petir", "tanah" }, 10.2, 0, -2, kamera({ 4, 10, 60 }, { 0, 17, 0 }, 76), { bidik(6, 1, -14, -4), bidik(7.5, 1, 12, 2) } },
	{ "tombak", { "angin", "api", "es", "petir" }, 9.0, 0, -6, kamera({ 4, 10, 58 }, { 0, 15, 0 }, 74), { bidik(4.6, 1, -14, 4), bidik(6, 1, 14, 0), bidik(7.4, 1, 0, 6) } },
	{ "pedang", { "angin", "es", "petir", "tanah" }, 8.6, 0, -2, kamera({ 5, 12, 60 }, { 0, 14, 0 }, 74) }, { "raksasa", { "api", "es", "petir", "tanah" }, 10.4, 0, 14, kamera({ 11, 16, 66 }, { 0, 7, 26 }, 66), { jalan(7.6, 2, 22, 11) } },
	{ "bintang", { "api", "angin", "es", "petir", "tanah" }, 13.4, 0, 0, kamera({ 4, 10, 62 }, { 0, 20, 0 }, 78), {} },
} do
	local aksi = { { 0, kumpulkan }, penuhGema }
	local nama = {}
	for i, el in q[2] do
		table.insert(aksi, tekan(0.2 + (i - 1) * 0.55, 1, el, "serang", q[4], q[5]))
		table.insert(nama, Data.NAMA_ELEMEN[el])
	end
	for _, x in q[7] or {} do
		table.insert(aksi, x)
	end
	local a = { id = "k6-besar-" .. q[1], judul = table.concat(nama, ", "), lama = q[3], pemain = { { 1, 0, 32, 0 } }, aksi = aksi, kamera = q[6] }
	table.insert(daftar, if q[1] == "bintang" or q[1] == "meteor" then malamnya(a) else a)
end
-- yang siluetnya diperjelas: serigala berlari jauh dulu, golem dilihat dari kamera pemain
do
	local a = baru("k6-ulang-serigala", "Api: gerbang", 4.6, "api", "gerbang", 30, 16, kamera({ 6, 7, 47 }, { 12, 2.5, 20 }, 62))
	table.insert(a.aksi, 2, mendekat(30, 16))
	table.insert(daftar, a)
	a = baru("k6-ulang-golem", "Tanah: gerbang", 6.2, "tanah", "gerbang", 0, 6, kamera({ 4, 9.5, 47 }, { 0, 6, 12 }, 60))
	table.insert(a.aksi, 2, mendekat(0, 2))
	table.insert(daftar, a)
end
return daftar
