--!nocheck
-- Tes aturan rancangan sihir lukis dan sifat skill barunya: lune run tests/skill-aturan
-- Memakai Dunia (server) yang asli dengan petarung diam di dua tim. TIDAK teruji di sini: rupa, dan badan yang sungguh terlempar di Roblox.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local V = roblox.Vector3.new
local AKAR = if fs.isFile("default.project.json") then "." else ".."

local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama} ({tostring(pesan)})`, 2)
	end
	lulus += 1
	print("ok", nama)
end

-- petarung 1 dan 3 tim a, 2 dan 4 tim b; semua diam di tempat
local A = {}
A.__index = A
local function arena(tempat)
	local P = Panggung.baru(AKAR, { latihan = false })
	local x = setmetatable({ P = P, D = P.dunia, kabar = {}, t = 1000 }, A)
	for id, q in tempat do
		x.D:tambahPetarung(id, if id % 2 == 1 then "a" else "b", false)
		x:taruh(id, q[1], q[2])
	end
	x:maju(0.05)
	return x
end
function A:taruh(id, x, z, naik)
	self.D.pemain[id] = self.P.medan.dunia(x, z) + V(0, 3 + (naik or 0), 0)
end
function A:maju(detik)
	for _ = 1, math.floor(detik * 30 + 0.5) do
		self.t += 1 / 30
		self.D:maju(1 / 30, self.t)
		for _, k in self.D:ambilKabar() do
			table.insert(self.kabar, k)
		end
	end
end
function A:lepas(id, kode, ke)
	local R = self.P.Racik
	local hasil = if type(kode) == "table" then R.campur(kode) else R.dasar(kode)
	assert(hasil, "tidak ada racikannya")
	local dari = self.D.pemain[id]
	return self.D:lepas(hasil, id, dari, self.P.medan.dunia(ke[1], ke[2]) + V(0, 3, 0), V(0, 0, -1), self.t)
end
function A:s(id)
	return self.D:cari(id)
end
function A:hitung(j, syarat)
	local n = 0
	for _, k in self.kabar do
		if k.j == j and (not syarat or syarat(k)) then
			n += 1
		end
	end
	return n
end
function A:combo()
	for _, k in self.kabar do
		if k.j == "lahir" and k.dari then
			return self.P.Racik.dariKode(k.k).nama, k
		end
	end
	return nil
end
local function kena(id)
	return function(k)
		return k.s == id and k.l > 0
	end
end

-- ---------- Gema ----------
do
	local x = arena({ { 0, 30 }, { 40, -40 }, { 6, 34 } })
	x:lepas(1, "api:tahan", { 0, 10 })
	x:maju(1)
	cek("skill biasa tidak mengisi Gema", x.D.gema[1] == 0)
	x:lepas(1, "angin:serang", { 0, 0 })
	x:maju(1)
	cek("combo arena sendirian mengisi 15 Gema", x:combo() == "Slash Api" and x.D.gema[1] == 15 and x.D.gema[3] == 0, x.D.gema[1])
	x:maju(4)
	x:lepas(1, "api:tahan", { 0, 10 })
	x:maju(1)
	x:lepas(3, "angin:serang", { 0, 0 })
	x:maju(1)
	cek("combo berdua mengisi Gema dua-duanya", x.D.gema[1] == 30 and x.D.gema[3] == 15, `{x.D.gema[1]} {x.D.gema[3]}`)
	x:lepas(1, { "api:serang", "es:serang" }, { 0, -40 })
	cek("racikan dua elemen mengisi 10", x.D.gema[1] == 40)
	x:lepas(1, { "api:serang", "angin:serang", "es:serang" }, { 0, -40 })
	cek("racikan tiga elemen mengisi 20", x.D.gema[1] == 60)
	for _ = 1, 5 do
		x:lepas(1, { "api:serang", "angin:serang", "es:serang" }, { 0, -40 })
	end
	cek("Gema penuh di 100", x.D.gema[1] == 100)
end

-- ---------- segel ----------
do
	local function coba(pemicu, tunggu)
		local x = arena({ { 0, 30 }, { 4, 30 }, { -4, 30 } })
		x:lepas(1, "api:tahan", { 0, 14 })
		x:maju(tunggu)
		x:lepas(pemicu, "angin:serang", { 0, -20 })
		x:maju(1.2)
		return x:combo(), x
	end
	cek("tembok lawan yang baru berdiri belum bisa dicuri", coba(2, 0.1) == nil)
	local nama, x = coba(2, 0.9)
	cek("setelah segelnya lepas, combonya milik yang memicu", nama == "Slash Api" and x.D.gema[2] == 15 and x.D.gema[1] == 0, nama)
	cek("tembok kawan dan tembok sendiri tidak bersegel", coba(3, 0.1) == "Slash Api" and coba(1, 0.1) == "Slash Api")
end

-- ---------- paling banyak tiga benda berdiri ----------
do
	local x = arena({ { 0, 40 }, { 60, 0 } })
	local e = {}
	for i = 1, 4 do
		e[i] = x:lepas(1, if i % 2 == 0 then "es:tahan" else "api:tahan", { i * 40 - 100, 30 })
		x:taruh(1, i * 25 - 70, 40)
		x:maju(0.1)
	end
	cek("benda keempat memadamkan yang paling lama", x.D.jurus[e[1].id] == nil and x.D.jurus[e[2].id] and x.D.jurus[e[3].id] and x.D.jurus[e[4].id] and x:hitung("habis", function(k)
		return k.s == "penuh"
	end) == 1)
	x:lepas(2, "api:tahan", { 60, -20 })
	cek("batasnya per pemain", x.D.jurus[e[2].id] ~= nil)
end

-- ---------- simbol terakhir menentukan wujud ----------
do
	local R = arena({}).P.Racik
	local akhir = {}
	for _, p in { "serang", "tahan", "area", "gerak" } do
		akhir[p] = R.campur({ "api:serang", "es:" .. p }).nama
	end
	local beda = {}
	for _, n in akhir do
		beda[n] = true
	end
	local n = 0
	for _ in beda do
		n += 1
	end
	cek("api lalu es: empat simbol terakhir, empat jurus", n == 4)
	cek("urutan elemen dibalik memberi jurus lain", R.campur({ "es:serang", "api:serang" }).nama ~= akhir.serang or R.campur({ "angin:serang", "api:serang" }).nama == "Roda Api")
	cek("puncak keluar seperti area, lembah seperti serang", R.campur({ "api:serang", "es:puncak" }).nama == akhir.area and R.campur({ "api:serang", "es:silang" }).nama == akhir.serang)
end

-- ---------- enam skill baru ----------
do
	local x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "api:puncak", { 0, 0 })
	x:maju(0.5)
	cek("Pilar Api memberi waktu menghindar", x:s(2).darah == 100)
	x:maju(0.3)
	cek("lalu meletus dan melempar", x:s(2).darah == 92 and x:s(2).lompat == 44 and x:s(2).status.Terangkat ~= nil, x:s(2).darah)

	x = arena({ { 0, 30 }, { 0, 21 }, { 0, -40 }, { 6, 8 } })
	x:lepas(1, "api:silang", { 0, 0 })
	x:maju(0.3)
	cek("ujung Cambuk Bara dua kali lebih sakit dari pangkalnya", x:hitung("kena", function(k)
		return k.s == 2 and k.l == 3.5
	end) == 1 and x:hitung("kena", function(k)
		return k.s == 4 and k.l == 7
	end) == 1)

	x = arena({ { 0, 30 }, { 0, 0 }, { 5, 0 } })
	x:lepas(1, "angin:puncak", { 2, 0 })
	x:maju(0.7)
	cek("Angin Naik melempar lawan dan kawan tanpa melukai", x:s(2).lompat == 74 and x:s(3).lompat == 74 and x:s(2).darah == 100 and x:s(3).darah == 100)
	x:taruh(3, 40, 40)
	x:taruh(1, 2, 0)
	x:maju(0.3)
	cek("pemiliknya sendiri juga bisa naik", x:s(1).lompat == 74)
	x:maju(3)
	cek("yang diam di dalamnya dilempar lagi, tapi tidak tanpa jeda", x:s(2).lemparan == 3 or x:s(2).lemparan == 2, x:s(2).lemparan)

	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "angin:silang", { 0, 0 })
	x:maju(1.4)
	cek("Tebas Ganda kena dua kali: pergi dan pulang", x:hitung("kena", kena(2)) == 2 and x:s(2).darah == 93, x:s(2).darah)

	x = arena({ { 0, 40 }, { 0, 0 }, { 30, 0 }, { 0, 20 } })
	x:taruh(4, 0, 20, 6)
	x:lepas(1, "es:puncak", { 0, 0 })
	x:maju(1.2)
	cek("Taring Es mengenai yang di lantai, yang melompat lolos", x:hitung("kena", kena(2)) == 1 and x:hitung("kena", kena(4)) == 0)

	x = arena({ { 0, 30 }, { 0, 16 } })
	for i = 1, 3 do
		x:lepas(1, "es:silang", { 0, 0 })
		x:maju(1)
		if i < 3 then
			assert(x:s(2).status.Beku == nil, "belum boleh beku di kali ke " .. i)
		end
	end
	cek("Sabit Beku membekukan di kena ketiga", x:s(2).status.Beku ~= nil and x:s(2).darah == 82, x:s(2).darah)
	x = arena({ { 0, 30 }, { 0, 16 } })
	for _ = 1, 3 do
		x:lepas(1, "es:silang", { 0, 0 })
		x:maju(9)
	end
	cek("kalau jaraknya lama, hitungannya mulai lagi", x:s(2).status.Beku == nil)
end

-- ---------- sifat combo dan racikan ----------
do
	-- Kabut Panas: hujan es di atas tembok api
	local x = arena({ { 0, 30 }, { 0, 8 } })
	x:lepas(1, "api:tahan", { 0, 10 })
	x:maju(0.5)
	x:lepas(1, "es:area", { 0, 10 })
	x:maju(1.6)
	cek("Kabut Panas membuat lawan di dalamnya kabur pandangannya", x:combo() == "Kabut Panas" and x:s(2).status.Kabur ~= nil, x:combo())

	x = arena({ { 0, 30 }, { 0, -14 }, { 0, -40 } })
	x:lepas(1, "es:tahan", { 0, 12 })
	x:maju(0.5)
	x:lepas(1, "api:serang", { 0, 0 })
	x:maju(1.6)
	cek("Air Bah menyapu yang di belakang dindingnya sampai basah, kawan tidak", x:combo() == "Air Bah" and x:s(2).status.Basah ~= nil and x:s(2).darah < 85 and x:s(3).darah == 100, `{x:combo()} {x:s(2).darah}`)

	x = arena({ { 0, 40 }, { 14, 0 } })
	x:lepas(1, { "angin:serang", "api:serang" }, { 0, 0 })
	x:maju(2.5)
	cek("Roda Api berbelok ke lawan yang tidak dibidik lurus", x:s(2).darah < 100 and x:hitung("belok") > 0, x:s(2).darah)

	x = arena({ { 0, 40 }, { 0, 0 } })
	x:lepas(1, { "api:serang", "es:tahan" }, { 0, 20 })
	x:maju(0.4)
	x:lepas(1, "es:serang", { 0, 0 })
	x:maju(1)
	cek("Cermin Suhu: jurus sendiri yang lewat ikut membakar dan melambatkan", x:hitung("cermin") == 1 and x:s(2).status.Terbakar ~= nil and x:s(2).status.Lambat ~= nil)

	local function waktu(tirai)
		local x = arena({ { 0, 30 }, { 0, -40 } })
		if tirai then
			x:lepas(1, { "angin:serang", "es:tahan" }, { 0, 10 })
		end
		x:maju(0.4)
		x:lepas(2, "angin:serang", { 0, 40 })
		local t = x.t
		while x:s(1).darah == 100 and x.t - t < 4 do
			x:maju(1 / 30)
		end
		return x.t - t
	end
	local biasa, lambat = waktu(false), waktu(true)
	cek("Tirai Salju memperlambat jurus lawan yang lewat", lambat > biasa + 0.15 and lambat < 4, `{biasa} {lambat}`)

	x = arena({ { 0, 40 }, { 0, 0 } })
	x:lepas(1, { "api:serang", "angin:serang", "es:tahan" }, { 0, 0 })
	x:maju(0.1)
	x:lepas(2, "angin:serang", { 0, 40 })
	x:maju(0.8)
	cek("perisai racikan menahan 15 luka pertama", x:s(1).darah == 100 and x:s(1).perisai ~= nil and x:s(1).perisai.sisa == 8, x:s(1).perisai and x:s(1).perisai.sisa)
	x:lepas(2, { "api:serang", "es:serang" }, { 0, 40 })
	x:maju(2)
	cek("sisa lukanya tembus dan perisainya habis", x:s(1).perisai == nil and x:s(1).darah < 100 and x:s(1).darah > 80, x:s(1).darah)

	x = arena({ { 0, 30 }, { 0, 10 }, { 3, 10 } })
	x:lepas(1, { "angin:serang", "api:tahan" }, { 0, 10 })
	x:maju(0.6)
	cek("Gapura Kobar: kawan jadi gesit, lawan terluka", x:s(3).status.Gesit ~= nil and x:s(3).darah == 100 and x:s(2).status.Gesit == nil and x:s(2).darah < 100)

	x = arena({ { 0, 30 }, { 0, 6 } })
	x:lepas(1, { "api:serang", "es:area" }, { 0, 6 })
	x:maju(3.4)
	cek("Dua Musim bergantian membakar dan melambatkan", x:hitung("kena", function(k)
		return k.s == 2 and table.find(k.st, "Terbakar")
	end) > 0 and x:hitung("kena", function(k)
		return k.s == 2 and table.find(k.st, "Lambat")
	end) > 0)
end

-- ---------- 2 lawan 2: kawan tidak pernah kena luka kawannya ----------
do
	local x = arena({ { 0, 30 }, { 60, 60 }, { 0, 10 } })
	for kunci, s in x.P.Data.SKILL do
		x:lepas(1, kunci, { 0, 10 })
		x:maju(s.lama + 1)
	end
	cek("18 skill diarahkan ke kawan, darahnya utuh", x:s(3).darah == 100, x:s(3).darah)
end

print(lulus .. " tes lulus")
