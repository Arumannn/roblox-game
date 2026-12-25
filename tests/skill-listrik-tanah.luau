--!nocheck
-- Tes sifat listrik dan tanah, combo arenanya, dan racikannya: lune run tests/skill-listrik-tanah
-- Server yang asli dengan petarung diam. TIDAK teruji di sini: rupa, dan badan yang sungguh terlempar di Roblox.
local roblox = require("@lune/roblox")
local arena = require("./skill-lapangan")
local V = roblox.Vector3.new

local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama} ({tostring(pesan)})`, 2)
	end
	lulus += 1
	print("ok", nama)
end
local function luka(x, id)
	local n = 0
	for _, k in x.kabar do
		if k.j == "kena" and k.s == id then
			n += k.l
		end
	end
	return math.floor(n * 10 + 0.5) / 10
end
local function dapat(x, id, status)
	return x:hitung("kena", function(k)
		return k.s == id and table.find(k.st, status) ~= nil
	end)
end

-- ---------- listrik ----------
do
	local x = arena({ { 0, 30 }, { 0, -10 }, { 40, 40 }, { 12, -18 } })
	x:lepas(1, "petir:serang", { 0, -10 })
	x:maju(0.1)
	cek("Tombak Petir hampir seketika, lalu meloncat ke lawan berikutnya", luka(x, 2) == 7 and luka(x, 4) == 4, `{luka(x, 2)} {luka(x, 4)}`)
	cek("kilatnya dikirim untuk digambar", x:hitung("sambar") == 2, x:hitung("sambar"))

	x = arena({ { 0, 30 }, { 0, 16 } })
	x:lepas(1, "petir:tahan", { 0, 17 })
	x:maju(1)
	cek("Pagar Petir menyetrum yang menyentuhnya", luka(x, 2) == 4 and dapat(x, 2, "Tersetrum") == 1 and x:s(2).putus ~= nil, luka(x, 2))

	x = arena({ { 0, 40 }, { 0, -10 } })
	x:lepas(1, "petir:area", { 0, -10 })
	x:maju(0.6)
	cek("Sambaran memberi tanda dulu", luka(x, 2) == 0)
	x:maju(0.3)
	cek("lalu jatuh", luka(x, 2) == 9, luka(x, 2))
	x = arena({ { 0, 40 }, { 0, -10 } })
	x:lepas(1, "petir:area", { 0, -10 })
	x:maju(0.4)
	x:taruh(2, 14, -10)
	x:maju(1)
	cek("yang keluar dari tandanya lolos", luka(x, 2) == 0)

	x = arena({ { 0, 40 }, { 20, -4 } })
	x:lepas(1, "petir:puncak", { 0, -4 })
	x:maju(1)
	x:lepas(1, "petir:area", { 0, -8 })
	x:maju(2)
	cek("Menara Petir mengulang sambaran ke lawan terdekat, separuh lukanya", luka(x, 2) == 4.5, luka(x, 2))
	cek("elemen sama tidak jadi combo", x:combo() == nil)

	x = arena({ { 0, 30 }, { 0, 16 }, { 60, 0 }, { 5, 17 } })
	x:lepas(1, "petir:silang", { 0, 0 })
	x:maju(0.5)
	cek("Cakar Kilat kena dua lawan dan mempercepat isi ulang dua kali", luka(x, 2) == 7 and luka(x, 4) == 7 and #x.D.percepat == 2 and x.D.percepat[1][2] == "petir", #x.D.percepat)
end

-- ---------- tanah ----------
do
	local x = arena({ { 0, 40 }, { 0, -20 } })
	local e = x:lepas(1, "tanah:serang", { 0, -20 })
	local tinggi = 0
	for _ = 1, 60 do
		x:maju(1 / 30)
		tinggi = math.max(tinggi, x.D.jurus[e.id] and x.D:letak(e, x.t).Y - x.P.medan.asal.Y or 0)
	end
	cek("Bola Batu melengkung lalu mendarat tepat di bidikan", luka(x, 2) == 8 and tinggi > 8, `{luka(x, 2)} setinggi {tinggi}`)
	x = arena({ { 0, 40 }, { 0, -40 } })
	x:lepas(1, "tanah:serang", { 0, -8 })
	x:maju(3.6)
	cek("jatuh di depan lawan, memantul sekali", x:hitung("belok") == 1 and x:hitung("habis") == 1, x:hitung("belok"))

	-- dinding menahan peluru lawan sampai roboh, peluru kawan lewat
	x = arena({ { 0, 30 }, { 0, -30 }, { 0, 50 } })
	local d = x:lepas(1, "tanah:tahan", { 0, 14 })
	x:maju(1)
	x.D.jurus[d.id].habis = math.huge
	for _ = 1, 6 do
		x:lepas(2, "tanah:serang", { 0, 13 })
		x:maju(0.3)
	end
	x:maju(2)
	cek("Tembok Tanah menahan peluru lawan, lalu roboh", luka(x, 1) == 0 and x:hitung("tahan") == 6 and x.D.jurus[d.id] == nil, `{luka(x, 1)} {x:hitung("tahan")}`)
	x = arena({ { 0, 30 }, { 0, 4 } })
	d = x:lepas(1, "tanah:tahan", { 0, 14 })
	x:maju(1)
	x:lepas(2, "tanah:silang", { 0, 30 })
	x:maju(0.2)
	cek("Tinju Batu merobohkan tembok lawan sekali pukul", x:hitung("habis", function(k)
		return k.s == "remuk" and k.id == d.id
	end) == 1)
	x = arena({ { 0, 30 }, { 0, -20 }, { 0, 44 } })
	x:lepas(1, "tanah:tahan", { 0, 14 })
	x:maju(1)
	x:lepas(3, "tanah:serang", { 0, -20 })
	x:maju(3)
	cek("peluru kawan lewat di atas atau menembus", x:hitung("tahan") == 0)

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "tanah:area", { 0, -10 })
	x:maju(1)
	cek("Hentakan Tanah mengangkat", luka(x, 2) == 7 and dapat(x, 2, "Terangkat") == 1)
	x:lepas(1, "tanah:gerak", { 0, 0 })
	x:maju(0.5)
	cek("Pilar Naik melempar pemiliknya ke atas dan tetap berdiri", dapat(x, 1, "Terangkat") == 1 and x.D.urut[#x.D.urut].bentuk == "tugu")
	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "tanah:puncak", { 0, 0 })
	x:maju(3)
	cek("Panggung Batu mengangkat siapa pun di atasnya sekali", dapat(x, 2, "Terangkat") == 1 and luka(x, 2) == 0, dapat(x, 2, "Terangkat"))
end

-- ---------- combo arena ----------
-- pemilik 1 memasang di {0, z}, memicu ke arah lawan 2
local function combo(berdiri, pemicu, lawan, pasang, lama)
	local x = arena({ { 0, 40 }, { 0, lawan }, { 60, 60 }, { 60, -60 } })
	x:lepas(1, berdiri, { 0, pasang })
	x:maju(1)
	if string.find(pemicu, "gerak") then
		-- badannya dibawa menembus bendanya
		x:lepas(1, pemicu, { 0, lawan })
		for i = 0, 20 do
			x:taruh(1, 0, math.max(-10, 40 - i * (if pemicu == "petir:gerak" then 6.6 else 2.5)))
			x:maju(0.034)
		end
	else
		x:lepas(1, pemicu, { 0, if string.find(pemicu, "area") or string.find(pemicu, "puncak") then pasang else lawan })
	end
	x:maju(lama or 7)
	return x, x:combo()
end
do
	local x, nama = combo("api:tahan", "petir:area", 10, 14)
	cek("Api Biru: ledakan dan bakaran biru", nama == "Api Biru" and luka(x, 2) >= 18, `{nama} {luka(x, 2)}`)
	x, nama = combo("api:tahan", "petir:area", -14, 14)
	cek("lidah kilatnya menjangkau yang di luar ledakan", nama == "Api Biru" and luka(x, 2) == 9, luka(x, 2))
	x, nama = combo("api:tahan", "tanah:serang", -30, 14)
	cek("Bola Lava meninggalkan genangan", nama == "Bola Lava" and x:hitung("lahir", function(k)
		return k.k == "G.lava|api+tanah"
	end) == 1, nama)
	x, nama = combo("angin:area", "petir:serang", 4, 26)
	cek("Badai Petir menyambar sekelilingnya", nama == "Badai Petir" and x:hitung("sambar") >= 3 and luka(x, 2) >= 8, `{nama} {x:hitung("sambar")} {luka(x, 2)}`)
	x, nama = combo("es:tahan", "petir:serang", -10, 20)
	local sinar = x:hitung("sambar")
	cek("Prisma Kilat: satu kilat masuk, lima sinar keluar", nama == "Prisma Kilat" and sinar == 6 and luka(x, 2) == 18, `{nama} {sinar} {luka(x, 2)}`)
	x, nama = combo("es:tahan", "tanah:serang", -10, 20)
	cek("Bongkah Salju membawa lawan sampai menabrak", nama == "Bongkah Salju" and dapat(x, 2, "Tertarik") >= 1 and luka(x, 2) >= 6, `{nama} {luka(x, 2)}`)
	x, nama = combo("petir:tahan", "api:area", 14, 18)
	cek("Kembang Ledak: tujuh ledakan kecil, paling banyak tiga kena", nama == "Kembang Ledak" and luka(x, 2) >= 5 and luka(x, 2) <= 18.1, `{nama} {luka(x, 2)}`)
	x, nama = combo("petir:tahan", "es:area", 14, 18)
	cek("Petir Membeku", nama == "Petir Membeku" and dapat(x, 2, "Beku") == 1 and luka(x, 2) == 18, `{nama} {luka(x, 2)}`)
	x, nama = combo("petir:tahan", "angin:serang", -10, 18)
	cek("Jaring Kilat mengikat dan memutus mantra", nama == "Jaring Kilat" and dapat(x, 2, "Terikat") == 1 and dapat(x, 2, "Tersetrum") == 1 and x:s(2).ikat ~= nil, nama)
	x, nama = combo("petir:puncak", "tanah:area", -14, 18)
	cek("Arus Tanah muncul lagi di bawah kaki lawan", nama == "Arus Tanah" and x:hitung("titik") == 1 and luka(x, 2) == 18 and dapat(x, 2, "Terangkat") == 1, `{nama} {luka(x, 2)}`)
	x, nama = combo("tanah:tahan", "api:area", 10, 18)
	cek("Letusan Batu", nama == "Letusan Batu" and luka(x, 2) >= 17, `{nama} {luka(x, 2)}`)
	x, nama = combo("tanah:tahan", "es:puncak", 13, 16)
	cek("Tembok Duri tetap berdiri dan menusuk", nama == "Tembok Duri" and luka(x, 2) >= 10 and x:hitung("lahir", function(k)
		return k.dari ~= nil
	end) == 1, `{nama} {luka(x, 2)}`)
	x, nama = combo("tanah:tahan", "angin:serang", -20, 18)
	cek("Badai Kerikil lurus dan jauh", nama == "Badai Kerikil" and luka(x, 2) == 18 and dapat(x, 2, "Retak") == 1, `{nama} {luka(x, 2)}`)
	x, nama = combo("angin:area", "tanah:serang", 4, 26)
	cek("Badai Pasir menutup pandangan", nama == "Badai Pasir" and dapat(x, 2, "Kabur") >= 1, `{nama}`)
	for _, w in { { "api:tahan", "petir:gerak", "Terjang Api Biru" }, { "tanah:tahan", "petir:gerak", "Terjang Magnet" }, { "petir:puncak", "api:gerak", "Terjang Kembang" } } do
		x, nama = combo(w[1], w[2], -30, 18)
		cek(`{w[3]}: badan yang melesat sangat cepat tetap memicu`, nama == w[3], nama)
	end

	-- magnet mengembalikan peluru lawan
	x = arena({ { 0, 40 }, { 0, -30 } })
	x:lepas(1, "tanah:tahan", { 0, 20 })
	x:maju(1)
	x:lepas(1, "petir:area", { 0, 20 })
	x:maju(1.5)
	cek("Tembok Magnet berdiri", x:combo() == "Tembok Magnet")
	x:lepas(2, "es:serang", { 0, 40 })
	x:maju(2.5)
	cek("peluru lawan ditelan lalu kembali ke pemiliknya", luka(x, 1) == 0 and luka(x, 2) == 7, `{luka(x, 1)} {luka(x, 2)}`)
end

-- ---------- racikan ----------
local function racik(a, b, lawan, lama, ke)
	local x = arena({ { 0, 40 }, { 0, lawan }, { 60, 60 } })
	local e = x:lepas(1, { a, b }, { 0, ke or lawan })
	x:maju(lama or 7)
	return x, e.hasil.nama, e
end
do
	local x, nama = racik("petir:serang", "api:serang", -20)
	cek("Kilat Surya menyilaukan dan membakar", nama == "Kilat Surya" and dapat(x, 2, "Kabur") == 1 and dapat(x, 2, "Terbakar") >= 1, nama)
	x, nama = racik("api:serang", "petir:tahan", 0, 7, 6)
	cek("Obor Badai menyambar yang dekat", nama == "Obor Badai" and x:hitung("sambar") >= 4, `{nama} {x:hitung("sambar")}`)
	x = arena({ { 0, 40 }, { 0, 0 }, { 60, 60 }, { 5, 0 } })
	x:lepas(1, { "api:serang", "petir:area" }, { 0, 0 })
	for i = 1, 40 do
		x:taruh(2, math.sin(i) * 4, 0)
		x:maju(0.1)
	end
	cek("Medan Percikan hanya meledak di bawah yang bergerak", luka(x, 2) >= 8 and luka(x, 4) <= 3, `{luka(x, 2)} {luka(x, 4)}`)
	x, nama = racik("tanah:serang", "api:serang", 20, 7, 24)
	cek("Bom Lava memantul lalu meninggalkan lava", nama == "Bom Lava" and x:hitung("lahir") == 2, `{nama} {x:hitung("belok")} {x:hitung("lahir")}`)
	x, nama = racik("api:serang", "tanah:area", 0)
	cek("Kolam Lava", nama == "Kolam Lava" and luka(x, 2) >= 10, luka(x, 2))
	x = arena({ { 0, 40 }, { 0, 0 }, { 60, 60 }, { 0, -20 } })
	x:lepas(4, "es:tahan", { 0, 0 })
	x:maju(1)
	x:lepas(1, { "petir:serang", "es:serang" }, { 0, 0 })
	x:maju(1.5)
	cek("Jarum Kilat menembus tembok dan beberapa lawan", luka(x, 2) == 19 and luka(x, 4) == 19, `{luka(x, 2)} {luka(x, 4)}`)
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, { "petir:serang", "es:tahan" }, { 0, 10 })
	x:maju(1)
	x:lepas(1, "es:serang", { 0, -20 })
	x:maju(0.25)
	cek("Tembok Prisma memecah peluru sendiri jadi tiga", x:hitung("lahir") == 4, x:hitung("lahir"))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, { "es:serang", "petir:gerak" }, { 0, -20 })
	x:taruh(1, 0, 0)
	x:taruh(2, 3, 28)
	x:maju(1.5)
	cek("Kedip Cermin: cermin yang ditinggal meledak", luka(x, 2) == 14, luka(x, 2))
	x, nama = racik("es:serang", "tanah:tahan", 6, 7, 32)
	cek("Benteng Es melindungi yang di dalamnya", nama == "Benteng Es", nama)
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, { "es:serang", "tanah:tahan" }, { 0, 29 })
	x:maju(1)
	x:lepas(2, "api:serang", { 0, 30 })
	x:maju(2)
	cek("api lawan di kubah es dan batu mencurinya jadi Duri Obsidian", x:combo() == "Duri Obsidian", x:combo())
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, { "es:serang", "tanah:tahan" }, { 0, 29 })
	x:maju(1)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(2)
	cek("peluru lawan yang elemennya sama berhenti di kubahnya", luka(x, 1) == 0, luka(x, 1))
	x, nama = racik("angin:serang", "petir:serang", 0)
	cek("Slash Kilat: sabit, lalu kilat di jalurnya", nama == "Slash Kilat" and luka(x, 2) == 19 and x:hitung("jalur") == 1, luka(x, 2))
	x = arena({ { 0, 40 }, { 0, 0 } })
	x:lepas(1, { "angin:serang", "petir:tahan" }, { 0, 0 })
	x:maju(1)
	x:taruh(2, 11.4, 0)
	x:maju(0.3)
	cek("Sangkar Badai menyetrum yang mencoba keluar", dapat(x, 2, "Tersetrum") == 1 and dapat(x, 2, "Terpental") == 1, luka(x, 2))
	x, nama = racik("angin:serang", "petir:area", 10)
	cek("Awan Guntur mengejar dan menyambar", nama == "Awan Guntur" and luka(x, 2) >= 9, luka(x, 2))
	x = arena({ { 0, 20 }, { 0, 0 } })
	x:lepas(1, { "angin:serang", "petir:gerak" }, { 0, -20 })
	x:maju(0.1)
	x:lepas(2, "petir:serang", { 0, 20 })
	x:maju(0.2)
	cek("Langkah Badai tidak bisa kena", luka(x, 1) == 0)
	x, nama = racik("tanah:serang", "angin:serang", 0)
	cek("Ketapel Angin: tiga batu beruntun", nama == "Ketapel Angin" and x:hitung("lahir") == 3 and luka(x, 2) >= 18, `{x:hitung("lahir")} {luka(x, 2)}`)
	x, nama = racik("tanah:serang", "angin:tahan", 0)
	cek("Batu Melayang: perisai, lalu tiga lontaran", nama == "Batu Melayang" and x:hitung("perisai") >= 1 and luka(x, 2) >= 18, luka(x, 2))
	x, nama = racik("petir:serang", "tanah:serang", -60, 3)
	cek("Meriam Magnet paling jauh", nama == "Meriam Magnet" and luka(x, 2) == 19, luka(x, 2))
	x, nama = racik("petir:serang", "tanah:tahan", 0)
	cek("Paku Bumi mengikat ke pakunya", nama == "Paku Bumi" and dapat(x, 2, "Terikat") == 1 and x:s(2).ikat[3] == 9, luka(x, 2))
	x, nama = racik("petir:serang", "tanah:area", 6, 7, 0)
	cek("Lantai Magnet menarik", nama == "Lantai Magnet" and dapat(x, 2, "Tertarik") >= 3)
	x = arena({ { 0, 40 }, { 0, -10 } })
	x:lepas(1, { "tanah:serang", "angin:serang", "api:serang" }, { 0, -10 })
	x:maju(1.2)
	cek("Meteor memberi tanda dulu", luka(x, 2) == 0)
	x:maju(4)
	cek("lalu jatuh dan meninggalkan kawah menyala", luka(x, 2) >= 34 and x:hitung("lahir") == 2, luka(x, 2))
end
print(lulus .. " tes lulus")
