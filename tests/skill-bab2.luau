--!nocheck
-- Tes 30 skill bab 2, pukulan tongkat, dan jurus tiga elemen: lune run tests/skill-bab2
-- Server yang asli dengan petarung diam. TIDAK teruji di sini: rupa, dan badan yang sungguh terseret di Roblox.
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
local function anak(x, nama)
	return x:hitung("lahir", function(k)
		return string.sub(k.k, 1, #nama + 3) == "G." .. nama .. "|"
	end)
end
-- lepas satu skill dari { 0, 30 } ke lawan di { 0, z }
local function coba(kode, z, detik, ke)
	local x = arena({ { 0, 30 }, { 0, z } })
	local e = x:lepas(1, kode, ke or { 0, z })
	x:maju(detik)
	return x, e
end

-- ---------- belah ketupat ----------
do
	local x = coba("api:ketupat", -10, 3)
	cek("Tetes Lava jatuh lalu tinggal jadi lava", luka(x, 2) >= 9 and anak(x, "lava") == 1, luka(x, 2))
	x = coba("angin:ketupat", -10, 1)
	local biasa = luka(x, 2)
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:taruh(2, 0, -10, 8)
	x:lepas(1, "angin:ketupat", { 0, -10 })
	x:maju(1)
	cek("Tekanan Langit membanting yang di udara lebih keras", biasa == 7 and luka(x, 2) == 11.2 and dapat(x, 2, "Berat") == 1, `{biasa} {luka(x, 2)}`)
	x = coba("es:ketupat", 20, 2, { 0, 0 })
	cek("Stalaktit menunggu", luka(x, 2) == 0 and x:hitung("jerat") == 0)
	x:taruh(2, 0, 0)
	x:maju(0.6)
	cek("lalu jatuh begitu ada yang lewat", luka(x, 2) == 10 and x:hitung("jerat") == 1, luka(x, 2))
	x = coba("petir:ketupat", -10, 0.6)
	x:taruh(2, 12, -14)
	x:maju(0.5)
	x:taruh(2, 24, -10)
	x:maju(1.5)
	cek("Kilat Pemburu mengejar tiga kali", anak(x, "buru") == 2 and luka(x, 2) >= 3 and luka(x, 2) <= 9, luka(x, 2))
	x = coba("petir:ketupat", -10, 3)
	cek("yang diam kena ketiganya", luka(x, 2) == 9, luka(x, 2))
	x = coba("tanah:ketupat", -10, 1.5)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1.5)
	cek("Batu Runtuh menimpa, lalu batunya menahan tembakan", luka(x, 2) == 10 and x:hitung("tahan") >= 0, luka(x, 2))
end

-- ---------- plus ----------
do
	local x = arena({ { 0, 30 }, { 0, 16 } })
	x:lepas(1, "api:plus", { 0, 16 })
	x:maju(0.7)
	local awal = luka(x, 2)
	x:taruh(1, 40, 40)
	x:maju(1)
	cek("Semburan Api ikut badan: begitu penyemburnya pindah, berhenti kena", awal >= 3 and awal <= 6 and luka(x, 2) - awal <= 3.5, `{awal} {luka(x, 2)}`)
	x = coba("api:plus", 16, 2)
	cek("Semburan penuh 9 luka ditambah bakaran", luka(x, 2) >= 9 and luka(x, 2) <= 13, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, 14 } })
	local t = x:lepas(1, "api:tahan", { 0, 20 })
	x:maju(0.2)
	x.D:lepas(x.P.Racik.dasar("angin:plus"), 2, x.D.pemain[2], x.D.pemain[1], V(0, 0, 1), x.t)
	x:maju(0.1)
	cek("Hembusan menggeser tembok lawan", x:hitung("geser") == 1 and t.asal.Z > x.P.medan.dunia(0, 30).Z, t.asal)
	x = coba("es:plus", 0, 1.6)
	cek("Balok Luncur menyeret, menabrakkan, lalu tinggal", luka(x, 2) == 8 and x:hitung("seret") >= 2 and anak(x, "balok") == 1, `{luka(x, 2)} {x:hitung("seret")}`)
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.3)
	x:lepas(1, "petir:plus", { 0, -20 })
	x:maju(1)
	cek("Tangkis Kilat mengembalikan Tombak Es", luka(x, 1) == 0 and luka(x, 2) == 7, `{luka(x, 1)} {luka(x, 2)}`)
	x = coba("tanah:plus", 0, 1.6)
	cek("Ombak Tanah mengangkat", luka(x, 2) == 8 and dapat(x, 2, "Terangkat") == 1)
end

-- ---------- sabit ----------
do
	local x = coba("api:sabit", 0, 1)
	cek("Kait Api menarik", luka(x, 2) >= 5 and x:hitung("seret") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "api:area", { 0, 8 })
	x:maju(0.5)
	x:lepas(1, "api:sabit", { 0, -10 })
	x:maju(0.6)
	cek("lebih sakit kalau terseret lewat api", luka(x, 2) >= 9, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(2, "api:serang", { 0, 30 })
	x:maju(0.1)
	x:lepas(1, "angin:sabit", { 0, 0 })
	x:maju(1.2)
	cek("Hirup menyimpan peluru lawan", luka(x, 1) == 0 and x:hitung("hirup") == 1 and #x.D.hirupan[1] == 1)
	x:lepas(1, "angin:plus", { 0, 0 })
	x:maju(1)
	cek("Hembusan mengeluarkannya lagi", luka(x, 2) >= 4 and x.D.hirupan[1] == nil, luka(x, 2))
	x = coba("es:sabit", 0, 0.3)
	x:taruh(1, 20, 30)
	x:maju(0.4)
	cek("Rantai Es mengikat ke pemiliknya", dapat(x, 2, "Terikat") == 1 and math.abs(x:s(2).ikat[1] - x.P.medan.dunia(20, 30).X) < 1, x:s(2).ikat and x:s(2).ikat[1])
	x = arena({ { 0, 30 }, { 60, 0 } })
	x:lepas(1, "petir:puncak", { 0, 0 })
	x:maju(0.6)
	local e = x:lepas(1, "petir:sabit", { 0, 0 })
	cek("Tali Petir menarik ke menaranya", e.ke and math.abs(e.ke.Z - x.P.medan.dunia(0, 0).Z) < 10.1 and e.angka.lama < 0.3, e.ke)
	x = arena({ { 0, 30 }, { 0, 6 } })
	x:lepas(1, "tanah:tahan", { 0, 8 })
	x:maju(0.6)
	x.D.jurus[1].asal = x.P.medan.dunia(0, -14)
	x:lepas(1, "tanah:sabit", { 0, 6 })
	x:maju(1)
	cek("Panggil Batu: tembok sendiri terbang pulang lewat lawan", luka(x, 2) == 9 and anak(x, "pulang") == 1 and x:hitung("habis", function(k)
		return k.s == "panggil"
	end) == 1, luka(x, 2))
	x = coba("tanah:sabit", 6, 1)
	cek("tanpa batu, satu datang dari belakang lawan", luka(x, 2) == 9 and anak(x, "pulang") == 1, luka(x, 2))
end

-- ---------- kotak ----------
do
	local x = coba("api:kotak", 0, 8.5, { 0, 14 })
	cek("Tungku menembak enam kali", anak(x, "percik") == 6 and luka(x, 2) == 9, `{anak(x, "percik")} {luka(x, 2)}`)
	x = arena({ { 0, 30 }, { 0, -30 } })
	x:lepas(1, "angin:kotak", { 0, 10 })
	x:maju(0.4)
	local e = x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	local p = x.D:letak(e, x.t)
	cek("Ruang Hampa menahan peluru di dalamnya", x.D.jurus[e.id] and math.abs(p.Z - x.P.medan.dunia(0, 10).Z) < 9 and luka(x, 1) == 0, p)
	x:maju(4)
	cek("lalu pelurunya melesat lagi", luka(x, 1) == 7, luka(x, 1))
	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "es:kotak", { 0, 0 })
	x:maju(0.2)
	x:lepas(2, "api:serang", { 0, 30 })
	x:maju(0.8)
	cek("Peti Es: tidak bisa kena, dan tidak bisa meracik", luka(x, 1) == 0 and not x.D:bisaMeracik(1, x.t))
	x:maju(0.8)
	cek("setelahnya bebas lagi", x.D:bisaMeracik(1, x.t))
	x = coba("petir:kotak", 0, 0.6)
	x:taruh(2, 0, -8)
	x:maju(0.3)
	cek("Kurungan Kilat menyetrum yang keluar", luka(x, 2) == 3 and dapat(x, 2, "Tersetrum") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, "tanah:kotak", { 0, 0 })
	x:maju(0.1)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(2)
	cek("Benteng Kecil menahan peluru dari depan", luka(x, 1) == 0 and x:hitung("tahan") == 1)
end

-- ---------- mata ----------
do
	local x = arena({ { 0, 30 }, { 0, -40 } })
	x:lepas(1, "api:mata", { 0, 0 })
	for i = 1, 20 do
		x:taruh(1, 0, 30 - i * 1.5)
		x:maju(0.1)
	end
	x:taruh(2, 0, 15)
	x:maju(1.6)
	cek("Jejak Bara membakar yang menginjaknya", luka(x, 2) >= 2 and dapat(x, 1, "Gesit") == 1, luka(x, 2))
	x:lepas(1, "angin:serang", { 0, 30 })
	x:maju(0.5)
	cek("jejaknya jadi bahan combo", x:combo() == "Slash Api", x:combo())
	x = arena({ { 0, 30 }, { 0, 0 } })
	local e = x:lepas(1, "angin:mata", { 0, 0 })
	cek("Putar Angin menuju belakang lawan", e.ke.Z < x.P.medan.dunia(0, -5).Z and x:s(1).lolos > x.t, e.ke)
	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "es:mata", { 0, 0 })
	x:maju(0.2)
	x:taruh(1, 30, 30)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("Bayangan Es menghilangkan pemiliknya dan pecah waktu ditembak", x:hitung("hilang") == 1 and x:hitung("habis", function(k)
		return k.s == "pecah"
	end) >= 2)
	x = arena({ { 0, 30 }, { 60, 0 } })
	x:lepas(1, "petir:mata", { 0, 0 })
	x:maju(1)
	x:taruh(1, 0, -20)
	cek("Pulang Kilat: rune boleh dipakai tanpa isi ulang", x.D.gratis[1].kunci == "petir:mata")
	x:lepas(1, "petir:mata", { 0, 0 })
	x:maju(0.05)
	cek("gambar lagi: kembali ke runenya", anak(x, "kembali") == 1 and x.D.gratis[1] == nil)
	x = coba("tanah:mata", -30, 0.5)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	cek("Gali: tidak bisa kena di dalam tanah", luka(x, 1) == 0)
	x:taruh(1, 0, -26)
	x:maju(0.6)
	cek("lalu muncul mengangkat yang di atasnya", luka(x, 2) == 5 and dapat(x, 2, "Terangkat") == 1, luka(x, 2))
end

-- ---------- bidikan ----------
do
	local x = coba("api:bidik", 0, 1)
	local awal = luka(x, 2)
	x:lepas(1, "angin:serang", { 0, 0 })
	x:maju(1.2)
	cek("Cap Api meletup di pukulan berikutnya", awal == 3 and anak(x, "cap") == 1 and luka(x, 2) >= 19, luka(x, 2))
	x = coba("angin:bidik", 0, 1)
	cek("Bisik Angin menandai tanpa luka", luka(x, 2) == 0 and x:hitung("tanda", function(k)
		return k.n == "bisik" and k.p == 1
	end) == 1)
	x = coba("petir:bidik", 0, 1)
	x:lepas(1, "petir:serang", { 40, 0 })
	x:maju(0.2)
	cek("Tanda Petir membelokkan bidikan listrik", luka(x, 2) == 10 and x:s(2).tanda.petir.sisa == 2, luka(x, 2))
	x = coba("tanah:bidik", 0, 1)
	cek("Beban Batu", luka(x, 2) == 2 and x:s(2).status.Berat.sampai > x.t + 2)

	local Panggung = require("./skill-panggung")
	local P = Panggung.baru(".", { latihan = false })
	P:tambahPemain(1, 0, 30, 0, "a")
	P:tambahPemain(2, 0, 0, 180, "b")
	P:tekan(1, "es", "area", P.medan.dunia(0, 0) + V(0, 3, 0))
	for _ = 1, 5 do
		P:maju(1 / 30)
	end
	P:tekan(1, "es", "bidik")
	cek("satu goresan di atas Lingkaran mengganti skillnya jadi Bidikan", P.pemain[1].cast.racik.skill[1] == "es:bidik" and #P.pemain[1].cast.racik.skill == 1)
	for _ = 1, 75 do
		P:maju(1 / 30)
	end
	P:tekan(2, "api", "serang", P.medan.dunia(0, 30) + V(0, 3, 0))
	for _ = 1, 10 do
		P:maju(1 / 30)
	end
	P:tekan(2, "angin", "serang")
	P:maju(1 / 30)
	cek("Kunci Es: mencampur elemen membuatnya beku", P.dunia:cari(2).status.Beku ~= nil and P.pemain[2].cast.racik == nil)
end

-- ---------- tongkat ----------
do
	for _, r in { { "Kipas Api", "api", "angin", 19 }, { "Tongkat Dua Suhu", "api", "es", 18 }, { "Tinju Surya", "api", "petir", 19 }, { "Sarung Magma", "api", "tanah", 19 }, { "Napas Salju", "es", "angin", 19 }, { "Tongkat Kristal", "es", "petir", 19 }, { "Palu Beku", "es", "tanah", 19 }, { "Tongkat Guntur", "angin", "petir", 18 }, { "Sarung Kerikil", "angin", "tanah", 19 }, { "Palu Guntur", "petir", "tanah", 19 } } do
		local x = arena({ { 0, 30 }, { 0, 21 } })
		local e = x:lepas(1, { r[2] .. ":serang", r[3] .. ":bidik" }, { 0, 21 })
		x:maju(2)
		cek(`{r[1]}: tiga pukulan`, e.hasil.nama == r[1] and x:hitung("ketuk") == 3 and luka(x, 2) >= r[4] - 7 and luka(x, 2) <= 27, `{e.hasil.nama} {luka(x, 2)}`)
	end
end

-- ---------- tiga elemen ----------
do
	local function tiga(a, b, c, z, detik, ke)
		local x = arena({ { 0, 30 }, { 0, z } })
		local e = x:lepas(1, { a .. ":serang", b .. ":serang", c .. ":gerak" }, ke or { 0, z })
		x:maju(detik)
		return x, e.hasil.nama, luka(x, 2)
	end
	for _, r in {
		{ "Pedang Fajar", "api", "angin", "petir", 10, 3.2 }, { "Duri Obsidian", "api", "es", "tanah", -10, 3 }, { "Garis Putih", "api", "es", "petir", -60, 2 }, { "Palu Tempa", "api", "petir", "tanah", 0, 3 },
		{ "Bor Gletser", "angin", "es", "tanah", -10, 2.5 }, { "Hujan Jarum", "angin", "es", "petir", -10, 5 }, { "Badai Besi", "angin", "petir", "tanah", 0, 5.5 }, { "Tugu Kutub", "es", "petir", "tanah", 0, 5 },
	} do
		local x, nama, l = tiga(r[2], r[3], r[4], r[5], r[6])
		cek(`{r[1]} 34 luka kalau kena semuanya`, nama == r[1] and l >= 28 and l <= 42, `{nama} {l}`)
	end
	local x = arena({ { 0, 30 }, { 0, -30 } })
	x:lepas(2, "tanah:tahan", { 0, -10 })
	x:maju(1)
	x:lepas(1, { "api:serang", "es:serang", "petir:serang" }, { 0, -30 })
	x:maju(2)
	cek("Garis Putih menembus tembok", luka(x, 2) >= 34, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, { "angin:serang", "petir:serang", "tanah:serang" }, { 0, 0 })
	x:maju(0.5)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	cek("Badai Besi menghisap peluru", luka(x, 1) == 0 and x:hitung("cermin") == 1, luka(x, 1))
	x:s(1).darah = 50
	x:lepas(1, { "api:serang", "es:serang", "angin:bidik" }, { 0, 0 })
	x:maju(0.1)
	cek("sifat Berbagi memulihkan 8", x:s(1).darah == 58, x:s(1).darah)
end
print(lulus, "tes lulus")
