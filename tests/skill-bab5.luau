--!nocheck
-- Tes 30 skill bab 5 dan racikan 4 dan 5 elemen: lune run tests/skill-bab5
-- Server yang asli dengan petarung diam. TIDAK teruji di sini: rupa, dan badan yang sungguh terlempar di Roblox.
local roblox = require("@lune/roblox")
local arena = require("./skill-lapangan")
local V = roblox.Vector3.new

local lulus, gagal = 0, 0
local function cek(nama, syarat, pesan)
	if not syarat then
		gagal += 1
		print(`GAGAL: {nama} ({tostring(pesan)})`)
		return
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
local function jarakKe(x, id, a, b)
	local p, q = x.D.pemain[id], x.P.medan.dunia(a, b)
	return V(p.X - q.X, 0, p.Z - q.Z).Magnitude
end
-- lepas satu skill dari { 0, 30 } ke lawan di { 0, z }; bidikannya tetap di lawan itu
local function coba(kode, z, detik, ke)
	local x = arena({ { 0, 30 }, { 0, z } })
	x.D.tuju[1] = x.P.medan.dunia(0, z) + V(0, 3, 0)
	local e = x:lepas(1, kode, ke or { 0, z })
	x:maju(detik)
	return x, e
end

-- ---------- segel ----------
do
	local x, e = coba("api:salib", 10, 8.2)
	cek("Segel Pembakar melukai yang di atasnya", luka(x, 2) >= 6, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -50 } })
	x:lepas(1, "api:salib", { 0, 10 })
	x:maju(0.6)
	e = x:lepas(1, "api:puncak", { 0, 10 })
	cek("api di atas segelnya menyala dua kali lebih lama", math.abs(e.angka.lama - 7.2) < 0.01 and e.khusus and e.khusus.lama == e.angka.lama, e.angka.lama)
	e = x:lepas(1, "api:puncak", { 30, 10 })
	cek("di luar segel tetap biasa", e.angka.lama == 3.6, e.angka.lama)

	x = coba("angin:salib", 10, 1)
	cek("Segel Sunyi membungkam yang di atasnya", dapat(x, 2, "Sunyi") > 0 and luka(x, 2) == 0)

	x = arena({ { 0, 30 }, { 0, 10 }, { 40, 40 }, { 2, 13 } })
	x:lepas(1, "es:salib", { 0, 10 })
	x:maju(1)
	cek("Segel Beku membekukan yang masuk", dapat(x, 2, "Beku") == 1 and luka(x, 2) == 3)
	x = arena({ { 0, 30 }, { 0, -40 } })
	x:lepas(1, "es:salib", { 0, 0 })
	x:maju(2)
	x:taruh(2, 0, 0)
	x:maju(0.5)
	cek("Segel Beku menunggu sampai ada yang masuk", dapat(x, 2, "Beku") == 1)
	x:taruh(4 - 2, 0, -40)
	x:maju(5)
	cek("dan hanya sekali", dapat(x, 2, "Beku") == 1)

	x = arena({ { 0, 30 }, { 0, 10 } })
	x:lepas(1, "petir:salib", { 0, 10 })
	x:maju(1)
	cek("Segel Petir diam selama lawan tidak menggambar", luka(x, 2) == 0)
	x.P.Bab5.menggambar(x.D, 2, x.t)
	x:maju(0.5)
	cek("Segel Petir menyambar yang menggambar", luka(x, 2) == 3 and dapat(x, 2, "Tersetrum") == 1, luka(x, 2))
	x.P.Bab5.menggambar(x.D, 1, x.t)
	x:maju(0.5)
	cek("pemiliknya sendiri aman", luka(x, 1) == 0)

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "tanah:salib", { 0, 30 })
	x:maju(0.8)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(2)
	cek("di Segel Bumi luka berkurang dan tidak terpental", luka(x, 1) > 0 and luka(x, 1) <= 5.7 and dapat(x, 1, "Terpental") == 0, luka(x, 1))
end

-- ---------- kubah ----------
do
	local x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "api:segienam", { 0, 0 })
	x:maju(0.6)
	x:lepas(1, "es:serang", { 0, -10 })
	x:maju(1)
	cek("menembak dari Kubah Bara ikut membakar", dapat(x, 2, "Terbakar") > 0)
	x = arena({ { 0, 30 }, { 0, 19.6 } })
	x:lepas(1, "api:segienam", { 0, 0 })
	x:maju(1)
	cek("lawan yang menembus dinding Kubah Bara terbakar", luka(x, 2) > 0)

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "angin:segienam", { 0, 0 })
	x:maju(0.5)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(2.5)
	cek("Kubah Angin melempar peluru lawan keluar lagi", luka(x, 1) == 0 and x:hitung("habis", function(k) return k.s == "telan" end) == 1, luka(x, 1))

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "es:segienam", { 0, 0 })
	x:maju(0.5)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("Kubah Kristal menahan dari luar", luka(x, 1) == 0 and x:hitung("tahan") == 1)
	x:lepas(1, "es:serang", { 0, -10 })
	x:maju(1)
	cek("dari dalam tetap bisa menembak", luka(x, 2) == 7, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "petir:segienam", { 0, 0 })
	x:maju(0.5)
	x:lepas(2, "petir:serang", { 0, 30 })
	x:maju(0.5)
	cek("di dalam Sangkar Petir mantra tidak bisa diputus", dapat(x, 1, "Tersetrum") == 0 and luka(x, 1) > 0, luka(x, 1))

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "tanah:segienam", { 0, 0 })
	x:maju(0.6)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:lepas(1, "tanah:serang", { 0, -10 })
	x:maju(2)
	cek("Kubah Batu tertutup rapat dari dua arah", luka(x, 1) == 0 and luka(x, 2) == 0, `{luka(x, 1)} {luka(x, 2)}`)
end

-- ---------- tiga pusaran ----------
do
	local x = coba("api:pusar3", 0, 4.6)
	cek("Tiga Pusar Api mengejar lawan", luka(x, 2) >= 9, luka(x, 2))
	x = arena({ { 0, 30 }, { 24, 0 } })
	x:lepas(1, "api:pusar3", { 0, 0 })
	x:maju(4.6)
	cek("juga yang di luar lingkarannya", luka(x, 2) >= 5, luka(x, 2))
	x = coba("angin:pusar3", 0, 4.6)
	cek("Tiga Tornado bersilang melukai dan menarik", luka(x, 2) >= 7 and luka(x, 2) <= 12 and dapat(x, 2, "Tertarik") > 2, luka(x, 2))
	x = arena({ { 0, 30 }, { 9, 5 } })
	x:lepas(1, "es:pusar3", { 0, 0 })
	x:maju(4.6)
	cek("Tiga Pusar Salju menutup pandangan", dapat(x, 2, "Kabur") > 0, luka(x, 2))
	x = coba("petir:pusar3", 5, 4.6, { 0, 0 })
	cek("busur di antara bola plasma menyetrum", dapat(x, 2, "Tersetrum") > 0 and luka(x, 2) <= 11, luka(x, 2))
	x = coba("tanah:pusar3", 9, 4.6, { 0, 0 })
	cek("Tiga Pusar Pasir menyeret pelan", luka(x, 2) >= 6 and x:hitung("seret") > 2, luka(x, 2))
end

-- ---------- cincin ----------
do
	local x = coba("api:cincin", 0, 6)
	cek("Mahkota Bara melepas delapan bara", anak(x, "mahkota") == 8 and luka(x, 2) >= 8, `{anak(x, "mahkota")} {luka(x, 2)}`)

	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "angin:cincin", { 0, 0 })
	x:maju(0.3)
	for _ = 1, 3 do
		x:lepas(2, "tanah:serang", { 0, 30 })
		x:maju(0.6)
	end
	x:maju(1.5)
	cek("Sayap Bilah menahan satu peluru tiap bulu dan membalas", luka(x, 1) == 0 and anak(x, "bulu") == 3 and luka(x, 2) == 6, `{luka(x, 1)} {anak(x, "bulu")} {luka(x, 2)}`)

	x = arena({ { 0, 30 }, { 0, 0 } })
	x.D.tuju[1] = x.P.medan.dunia(0, 0) + V(0, 3, 0)
	x:lepas(1, "es:cincin", { 0, 0 })
	x:maju(1)
	cek("Kristal Mengitar menunggu diketuk", anak(x, "kristalputar") == 0)
	x:lepas(1, "es:cincin", { 0, 0 })
	x:maju(1)
	cek("diketuk lagi: delapan kristal sekaligus", anak(x, "kristalputar") == 8 and luka(x, 2) >= 6, luka(x, 2))
	x = coba("es:cincin", 0, 7)
	cek("tidak diketuk: ditembakkan sendiri di akhir", anak(x, "kristalputar") == 8)

	x = arena({ { 0, 30 }, { 0, 0 }, { 60, 60 }, { 4, 34 } })
	x:lepas(1, "petir:cincin", { 0, 0 })
	x:maju(0.3)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(5)
	cek("Cincin Guntur menjatuhkan peluru dan menyengat yang dekat", luka(x, 1) == 0 and math.abs(luka(x, 4) - 4.2) < 0.1, `{luka(x, 1)} {luka(x, 4)}`)
	x = arena({ { 0, 30 }, { 0, 25 } })
	x:lepas(1, "tanah:cincin", { 0, 0 })
	x:maju(6)
	cek("Sabuk Batu memukul yang dekat", luka(x, 2) == 8, luka(x, 2))
end

-- ---------- sinar ----------
do
	for _, q in { { "api:sinar8", 9 }, { "angin:sinar8", 4 } } do
		local x = arena({ { 0, 30 }, { 0, 44 }, { 50, 50 }, { -12, 30 } })
		x:lepas(1, q[1], { 0, 0 })
		x:maju(0.7)
		cek(`{x.P.Data.SKILL[q[1]].nama} mengenai semua arah`, luka(x, 2) >= q[2] and luka(x, 4) >= q[2] and dapat(x, 2, "Terpental") == 1, `{luka(x, 2)} {luka(x, 4)}`)
	end
	local x = arena({ { 0, 30 }, { 0, 0 }, { 50, 50 }, { 11, 4 } })
	x:lepas(1, "es:sinar8", { 0, 0 })
	x:maju(1.4)
	cek("Bunga Es mengenai yang di jalur kelopaknya, sela-selanya aman", luka(x, 2) == 11 and luka(x, 4) == 0, `{luka(x, 2)} {luka(x, 4)}`)
	x = arena({ { 0, 30 }, { 0, 0 }, { 50, 50 }, { 0, 58 } })
	x:lepas(1, "petir:sinar8", { 0, 0 })
	x:maju(0.5)
	cek("Bintang Listrik menyambar depan dan belakang", luka(x, 2) == 12 and luka(x, 4) == 12, `{luka(x, 2)} {luka(x, 4)}`)
	x = arena({ { 0, 30 }, { 0, 20 }, { 50, 50 }, { 0, 42 } })
	x:lepas(1, "tanah:sinar8", { 0, 0 })
	x:maju(1)
	cek("Duri Bumi melempar ke atas", luka(x, 2) == 11 and dapat(x, 4, "Terangkat") == 1, luka(x, 2))
	x:maju(1)
	x:lepas(1, "es:serang", { 0, 30 })
	x:maju(0.5)
	cek("durinya berdiri dan bisa jadi bahan combo", x:combo() ~= nil)
	x = arena({ { 0, 30 }, { 0, -60 } })
	x:lepas(1, "api:tahan", { 0, 16 })
	x:maju(0.5)
	x:lepas(1, "petir:sinar8", { 0, 0 })
	x:maju(0.5)
	cek("Bintang Listrik meledakkan benda di dekatnya", x:combo() == "Api Biru", x:combo())
end

-- ---------- bintang ----------
do
	local x = coba("api:bintang", -30, 5)
	cek("Naga Api menyapu lawannya", luka(x, 2) >= 22 and luka(x, 2) <= 30, luka(x, 2))
	x = arena({ { 0, 30 }, { -40, 10 } })
	x.D.tuju[1] = x.P.medan.dunia(0, -40) + V(0, 3, 0)
	x:lepas(1, "api:bintang", { 0, -40 })
	x:maju(0.6)
	x.D.tuju[1] = x.P.medan.dunia(-40, 10) + V(0, 3, 0)
	x:maju(3)
	cek("Naga berbelok mengikuti geseran jari", luka(x, 2) > 0, luka(x, 2))

	x = coba("angin:bintang", 0, 6)
	cek("Topan Raksasa mengejar bidikan lalu melempar", luka(x, 2) >= 14 and luka(x, 2) <= 24 and dapat(x, 2, "Tertarik") > 0, luka(x, 2))
	x = arena({ { 0, 30 }, { 40, -40 }, { 20, 40 } })
	x:lepas(1, "es:bintang", { 0, 0 })
	x:maju(9)
	cek("Zaman Es sampai ke seluruh arena, teman tidak terpeleset", luka(x, 2) >= 16 and luka(x, 2) <= 21 and dapat(x, 2, "Licin") > 5 and dapat(x, 3, "Licin") == 0, luka(x, 2))
	x = coba("petir:bintang", -30, 7)
	cek("Murka Langit menyambar yang diam", luka(x, 2) == 24, luka(x, 2))
	cek("empat belas tanda", x:hitung("ketuk") == 14)
	x = coba("tanah:bintang", -30, 4)
	cek("Gempa membelah arena dan memunculkan tembok", luka(x, 2) == 22 and anak(x, "tembokgempa") == 6 and dapat(x, 2, "Terangkat") > 0, `{luka(x, 2)} {anak(x, "tembokgempa")}`)
	x = arena({ { 0, 30 }, { 0, -60 } })
	x:lepas(1, "es:bintang", { 0, 0 })
	x:maju(0.5)
	x:lepas(1, "api:serang", { 0, -60 })
	x:maju(0.5)
	cek("jurus Bintang tidak larut jadi combo", x:combo() == nil)
	for _ = 1, 3 do
		x:lepas(1, "tanah:tahan", { 0, 0 })
	end
	cek("dan tidak dihitung benda berdiri", x:hitung("habis", function(k) return k.s == "penuh" end) == 0)
end

-- ---------- empat dan lima elemen ----------
do
	local function kode(cara, ...)
		local isi = {}
		for _, e in { ... } do
			table.insert(isi, e .. ":serang")
		end
		isi[#isi] = string.match(isi[#isi], "^%a+") .. ":" .. cara
		return isi
	end
	local x = coba(kode("gerak", "api", "angin", "es", "tanah"), -30, 5)
	cek("Bulan Pecah: dua ledakan", luka(x, 2) == 46, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -30 } })
	x:lepas(1, kode("gerak", "api", "angin", "es", "tanah"), { 0, -30 })
	x:maju(1.6)
	x:taruh(2, 20, -30)
	x:maju(3)
	cek("yang lolos dari ledakan pertama kena belahannya", luka(x, 2) == 24, luka(x, 2))
	x = coba(kode("gerak", "api", "angin", "petir", "tanah"), -30, 7)
	cek("Hujan Meteor: paling banyak lima kena satu orang", luka(x, 2) >= 36 and luka(x, 2) <= 50, luka(x, 2))
	cek("dua belas meteor", x:hitung("ketuk") == 12)
	x = coba(kode("gerak", "api", "angin", "es", "petir"), -30, 6)
	cek("Tombak Langit melukai terus selama diseret", luka(x, 2) >= 40 and luka(x, 2) <= 52, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -30 } })
	x.D.tuju[1] = x.P.medan.dunia(20, -30) + V(0, 3, 0)
	x:lepas(1, kode("gerak", "api", "angin", "es", "petir"), { 20, -30 })
	x:maju(1.2)
	x.D.tuju[1] = x.P.medan.dunia(0, -30) + V(0, 3, 0)
	x:maju(3)
	cek("tiangnya ikut diseret", luka(x, 2) > 5, luka(x, 2))
	x = coba(kode("gerak", "angin", "es", "petir", "tanah"), -30, 5)
	cek("Seribu Pedang: lima gelombang", luka(x, 2) >= 27 and luka(x, 2) <= 58 and x:hitung("ketuk") == 5, luka(x, 2))
	x = coba(kode("gerak", "api", "es", "petir", "tanah"), 22, 8.6)
	cek("Raksasa Penjaga meninju lima kali", x:hitung("ketuk") == 5 and luka(x, 2) >= 46, luka(x, 2))
	cek("penunggangnya terlindungi", x:hitung("perisai", function(k) return k.s == 1 and k.n == 30 end) == 1 and dapat(x, 1, "Menunggang") == 1)
	x = arena({ { 0, 30 }, { 0, -30 }, { 20, 30 } })
	x.D.tuju[1] = x.P.medan.dunia(0, -30) + V(0, 3, 0)
	x:lepas(1, kode("gerak", "api", "angin", "es", "petir", "tanah"), { 0, -30 })
	x:maju(8.2)
	cek("Hujan Bintang menghujani arena", luka(x, 2) >= 40 and luka(x, 2) <= 66, luka(x, 2))
	cek("teman terlindungi", x:hitung("perisai", function(k) return k.s == 3 and k.n == 25 end) == 1)

	-- kelima cara keluarnya memberi sifat yang sama dengan racikan tiga elemen
	local R = x.P.Racik
	local nama = {}
	for _, cara in { "serang", "tahan", "area", "gerak", "matahari" } do
		local h = R.campur(kode(cara, "api", "angin", "es", "petir", "tanah"))
		table.insert(nama, h.sifat)
		assert(R.dariKode(h.kode).nama == "Hujan Bintang")
	end
	cek("simbol terakhir memberi sifatnya", table.concat(nama, " ") == "Tajam Terjaga Luas Lincah Berbagi", table.concat(nama, " "))
	cek("harga Gema", R.harga(R.campur(kode("serang", "api", "angin", "es", "tanah"))) == 60 and R.harga(R.campur(kode("serang", "api", "angin", "es", "petir", "tanah"))) == 100 and R.harga(R.dasar("api:bintang")) == 60 and R.harga(R.dasar("api:serang")) == 0)

	-- lewat arena: hasil tiga elemen yang masih berdiri dikenai elemen keempat
	x = arena({ { 0, 30 }, { 0, -60 } })
	x:lepas(1, { "api:serang", "angin:serang", "es:area" }, { 0, 0 })
	x:maju(1)
	x:lepas(1, "tanah:serang", { 0, 0 })
	x:maju(2)
	cek("rantai di arena sampai empat elemen", x:hitung("lahir", function(k) return k.dari and R.dariKode(k.k).nama == "Bulan Pecah" end) == 1)
end

-- ---------- meracik: harga, batal, dan bungkam ----------
do
	local Panggung = require("./skill-panggung")
	local AKAR = if require("@lune/fs").isFile("default.project.json") then "." else ".."
	local function ruang(latihan)
		local P = Panggung.baru(AKAR, { latihan = latihan })
		return P
	end
	local P = ruang(true)
	local C = P.Cast.baru()
	C.gema = 59
	cek("Bintang ditolak kalau Gemanya kurang", select(2, C:tekan("api", "bintang", 0)) == "gema")
	C.gema = 60
	cek("Bintang keluar dengan 60 Gema", C:tekan("api", "bintang", 0) == "mulai")
	C = P.Cast.baru()
	C.gema = 60
	local t = 0
	for i, e in { "api", "angin", "es", "tanah" } do
		t += 0.6
		assert(C:tekan(e, "serang", t) == (if i == 1 then "mulai" else "tambah"))
	end
	cek("elemen kelima butuh 100 Gema", select(2, C:tekan("petir", "serang", t + 0.5)) == "gema")
	local h = C:maju(t + 3)
	cek("empat elemen keluar bersama dan mengisi ulang 11 detik", h and h.nama == "Bulan Pecah" and math.abs(C.siap.api - t - 3 - 11) < 0.01, h and h.nama)
end

print(if gagal == 0 then `LULUS semua, {lulus} tes bab 5` else `{gagal} GAGAL, {lulus} lulus`)
if gagal > 0 then
	error("ada yang gagal")
end
