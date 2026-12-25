--!nocheck
-- Tes 30 skill bab 4: pemulih, lompatan, penyambung, gelang, hantaman langit, dan penjaga: lune run tests/skill-bab4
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
local function berjarak(x, a, b)
	local p, q = x.D.pemain[a], x.D.pemain[b]
	return V(p.X - q.X, 0, p.Z - q.Z).Magnitude
end
-- lepas satu skill dari { 0, 30 } ke lawan di { 0, z }
local function coba(kode, z, detik, ke)
	local x = arena({ { 0, 30 }, { 0, z } })
	local e = x:lepas(1, kode, ke or { 0, z })
	x:maju(detik)
	return x, e
end
local function terluka(x, id, darah)
	x:s(id).darah = darah
end

-- ---------- daun ----------
do
	local x = arena({ { 0, 30 }, { 0, 20 }, { 6, 26 } })
	terluka(x, 1, 60) terluka(x, 2, 60) terluka(x, 3, 60)
	x:lepas(1, "api:semanggi", { 0, 26 })
	x:maju(6.5)
	cek("Api Unggun memulihkan setim", x:s(1).darah == 70 and x:s(3).darah == 70, x:s(1).darah)
	cek("bukan lawan", x:s(2).darah == 60)

	x = arena({ { 0, 30 }, { 0, 20 }, { 20, 26 } })
	terluka(x, 3, 50)
	x.D:beriStatus(x:s(3), { { "Lambat", 5 }, { "Terbakar", 5, 1 } }, x.t)
	x:lepas(1, "angin:semanggi", { 0, 20 })
	cek("Napas Segar membersihkan teman", x:s(3).status.Lambat == nil and x:s(3).status.Terbakar == nil and x:s(3).darah == 55, x:s(3).darah)

	x = arena({ { 0, 30 }, { 0, -30 }, { 40, 30 } })
	terluka(x, 1, 50) terluka(x, 2, 50)
	local e = x:lepas(1, "es:semanggi", { 0, 18 })
	x:maju(1)
	local titik = {}
	for i = 1, 3 do
		titik[i] = e.asal + x.P.Lintas.jerat(e.angka.embun, i)
	end
	x.D.pemain[1] = titik[1] + V(0, 3, 0)
	x:maju(0.3)
	cek("Embun pulih 5 sekali", x:s(1).darah == 55, x:s(1).darah)
	x.D.pemain[2] = titik[2] + V(0, 3, 0)
	x:maju(0.3)
	cek("lawan juga bisa mencurinya", x:s(2).darah == 55)
	x.D.pemain[1] = titik[3] + V(0, 3, 0)
	x:maju(0.8)
	cek("habis tiga butir selesai", x:s(1).darah == 60 and x.D.jurus[e.id] == nil)

	x = arena({ { 0, 30 }, { 0, -30 }, { 20, 30 } })
	x.D:kenakan(x:s(3), 200, {}, x.t, nil, 0, 0)
	cek("teman tumbang", x:s(3).jatuh ~= nil)
	x:lepas(1, "petir:semanggi", { 20, 30 })
	x:maju(0.6)
	cek("Kejut Jantung membangunkannya", x:s(3).jatuh == nil and x:s(3).darah == 45, x:s(3).darah)
	x.D:kenakan(x:s(3), 200, {}, x.t + 1, nil, 0, 0)
	x:maju(1)
	terluka(x, 1, 50)
	x:lepas(1, "petir:semanggi", { 20, 30 })
	x:maju(0.6)
	cek("sekali per ronde, lalu hanya untuk diri", x:s(3).jatuh ~= nil and x:s(1).darah == 58, x:s(1).darah)
	x.D:bersihkan(x.t)
	x:lepas(1, "petir:semanggi", { 20, 30 })
	x:maju(0.6)
	cek("ronde baru boleh lagi", x:s(3).jatuh == nil)

	x = arena({ { 0, 30 }, { 0, -20 } })
	terluka(x, 1, 60)
	x:lepas(1, "tanah:semanggi", { 0, 20 })
	x:maju(1.6)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(5)
	cek("Batu Hangat melindungi dan menghangatkan", luka(x, 1) == 0 and x:s(1).darah >= 70, x:s(1).darah)
end

-- ---------- dua puncak ----------
do
	local x, e = coba("api:bintang4", -10, 0.3)
	cek("Roket Api menuju titik bidik", e.ke and math.abs(e.ke.Z - x.P.medan.dunia(0, -10).Z) < 0.5 and luka(x, 2) == 0)
	x.D.pemain[1] = e.ke
	x:maju(1.3)
	cek("meledak saat mendarat", luka(x, 2) == 8, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, -30 } })
	x:lepas(1, "angin:bintang4", { 0, -30 })
	x:maju(0.4)
	local function lempar()
		return x:hitung("kena", function(k)
			return k.s == 1 and k.y ~= nil
		end)
	end
	cek("Lompat Awan melompat", lempar() == 1, lempar())
	x:lepas(1, "angin:bintang4", { 0, -30 })
	x:maju(0.4)
	x:lepas(1, "angin:bintang4", { 0, -30 })
	x:maju(0.4)
	cek("dua kali lagi di udara", lempar() == 3 and #x.D.urut == 0, lempar())

	x, e = coba("es:bintang4", -30, 0.6)
	cek("Tangga Es empat anak tangga", #e.angka.padat == 4 and x.D.jurus[e.id] ~= nil)
	local naik = true
	for i = 2, 4 do
		naik = naik and e.angka.padat[i][7] > e.angka.padat[i - 1][7]
	end
	cek("makin jauh makin tinggi", naik)

	x = coba("petir:bintang4", -30, 0.1)
	cek("Langkah Kilat melesat", x:s(1).status.Melesat and x:s(1).status.Melesat.sampai - x.t > 2.5)

	x, e = coba("tanah:bintang4", -30, 0.2)
	x.D.pemain[1] = e.ke
	x:maju(1.4)
	cek("Ketapel Batu menghantam 7", luka(x, 2) == 7, luka(x, 2))
end

-- ---------- simpul ----------
do
	local x = arena({ { 0, 30 }, { 0, -12 } })
	x:lepas(1, "es:puncak", { 40, 30 })
	x:lepas(1, "tanah:puncak", { 0, -4 })
	x:maju(1.4)
	local n = luka(x, 2)
	x:lepas(1, "api:sabit2", { 0, -8 })
	x:maju(1.2)
	cek("Sumbu Api meledakkan benda sendiri", anak(x, "ledaksumbu") == 1 and luka(x, 2) >= n + 8 and x:hitung("habis", function(k)
		return k.s == "sumbu"
	end) == 1, luka(x, 2))
	x = coba("api:sabit2", 0, 1)
	cek("tanpa benda, meledak di depan", anak(x, "ledaksumbu") == 1 and luka(x, 2) >= 8, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, -30 }, { 30, 10 } })
	x:lepas(1, "angin:sabit2", { 30, 10 })
	x:maju(0.05)
	local s = x:hitung("seret", function(k)
		return k.s == 3
	end)
	cek("Tali Angin menarik teman", s == 1 and luka(x, 3) == 0)
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "angin:sabit2", { 0, -10 })
	cek("atau menyentak lawan", x:hitung("seret", function(k)
		return k.s == 2
	end) + #x.D.kabar > 0 and x:s(2).seretKe ~= nil)
	x = arena({ { 0, 30 }, { 0, -60 } })
	local t = x:lepas(1, "angin:area", { 0, -30 })
	x:maju(0.4)
	x.D.tuju[1] = x.P.medan.dunia(40, 20)
	x:lepas(1, "angin:sabit2", { 40, 20 })
	x:maju(2)
	cek("atau mengemudikan tornado sendiri", x.D:letak(t, x.t).X > x.P.medan.dunia(12, 0).X, x.D:letak(t, x.t))

	x = arena({ { 0, 30 }, { 0, 0 } })
	x:lepas(1, "es:sabit2", { 0, 0 })
	x:maju(1)
	cek("Jembatan Es: lawan licin, sendiri gesit", dapat(x, 2, "Licin") > 0 and dapat(x, 1, "Gesit") > 0 and luka(x, 2) == 0)

	x = arena({ { 0, 30 }, { 0, 0 }, { 50, 50 }, { 14, -4 } })
	x:lepas(1, "petir:sabit2", { 0, 0 })
	x:maju(0.6)
	cek("Rantai Petir meloncat", luka(x, 2) == 9 and luka(x, 4) == 6, luka(x, 4))
	x = arena({ { 0, 30 }, { 14, -6 } })
	x:lepas(1, "petir:puncak", { 0, 0 })
	x:maju(1)
	n = luka(x, 2)
	x.t += 0
	x:lepas(1, "petir:sabit2", { 0, -20 })
	x:maju(0.6)
	cek("juga lewat benda sendiri", luka(x, 2) > n, luka(x, 2))

	x = coba("tanah:sabit2", 0, 0.8)
	cek("Retakan menunggu satu detik", luka(x, 2) == 0)
	x:maju(0.5)
	cek("lalu menyembur 9", luka(x, 2) == 9 and dapat(x, 2, "Terangkat") == 1, luka(x, 2))
	x = coba("tanah:sabit2", 0, 1.4, { 30, 0 })
	cek("hanya di garisnya", luka(x, 2) == 0)
end

-- ---------- lingkaran ganda ----------
do
	local x = arena({ { 0, 30 }, { 8, -20 } })
	x:lepas(1, "api:lingkaran2", { 0, -20 })
	x:maju(0.9)
	cek("Cincin Kobar belum sampai ke dalam", luka(x, 2) == 0)
	x:maju(3.4)
	cek("lalu menyempit dan membakar", luka(x, 2) >= 3.4 and dapat(x, 2, "Terbakar") >= 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:taruh(2, 0, -20, 8)
	x:lepas(1, "es:lingkaran2", { 0, -20 })
	x:maju(2)
	cek("Cincin Beku bisa dilompati", luka(x, 2) == 0)
	x = coba("es:lingkaran2", -20, 2.2)
	cek("kena sekali, membeku", luka(x, 2) == 9 and dapat(x, 2, "Beku") == 1, luka(x, 2))

	x = arena({ { 0, 30 }, { 9, -20 } })
	x:lepas(1, "angin:lingkaran2", { 0, -20 })
	x:maju(4.2)
	cek("Angin Silang mengoyang dan melukai", luka(x, 2) >= 5 and luka(x, 2) <= 8 and x:hitung("seret") >= 5, luka(x, 2))

	x = coba("petir:lingkaran2", 10, 1.6)
	cek("Gelombang Kejut dua kali 4,5", luka(x, 2) == 9, luka(x, 2))
	x = coba("petir:lingkaran2", -30, 1.6)
	cek("tidak sampai jauh", luka(x, 2) == 0)

	x = arena({ { 0, 30 }, { 0, 10 }, { 60, 0 }, { 0, -40 } })
	local e = x:lepas(1, "tanah:lingkaran2", { 0, 10 })
	local d1, d2 = (x.D.pemain[1] - e.asal), (x.D.pemain[2] - e.asal)
	cek("Cincin Tembok mengurung berdua", V(d1.X, 0, d1.Z).Magnitude < 11.5 and V(d2.X, 0, d2.Z).Magnitude < 11.5, d1)
	x:maju(0.6)
	x:lepas(4, "tanah:serang", { 0, 20 })
	x:maju(1.2)
	cek("temboknya menahan peluru dari luar", luka(x, 1) == 0)
end

-- ---------- gada ----------
do
	local x = coba("api:permata", -20, 3)
	cek("Palu Matahari penuh 12", luka(x, 2) >= 12 and dapat(x, 2, "Terbakar") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, "api:permata", { 0, -20 })
	x:maju(0.9)
	x:lepas(1, "api:permata", { 0, -20 })
	x:maju(0.4)
	local cepat = 0
	for _, k in x.kabar do
		if k.j == "kena" and k.s == 2 then
			cepat = math.max(cepat, k.l)
		end
	end
	cek("dijatuhkan lebih cepat, lebih ringan", cepat > 5 and cepat < 9, cepat)
	x = coba("angin:permata", -50, 1)
	cek("Kapak Langit membelah sampai jauh", luka(x, 2) == 11, luka(x, 2))
	x = coba("angin:permata", -50, 1, { 40, -40 })
	cek("hanya di garisnya", luka(x, 2) == 0)
	x = coba("es:permata", -20, 1.2)
	cek("Bongkah Langit 11 dan melambat", luka(x, 2) == 11 and dapat(x, 2, "Lambat") == 1, luka(x, 2))
	x:maju(3)
	cek("bongkahnya tinggal", #x.D.urut == 1)
	x = coba("petir:permata", -20, 1.3)
	cek("Tombak Guntur 13", luka(x, 2) == 13 and dapat(x, 2, "Tersetrum") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(2, "tanah:tahan", { 0, -10 })
	x:maju(0.5)
	x:lepas(1, "tanah:permata", { 0, -14 })
	x:maju(1.5)
	cek("Palu Gunung 13 dan meremukkan tembok", luka(x, 2) == 13 and x:hitung("habis", function(k)
		return k.s == "remuk"
	end) == 1, luka(x, 2))
end

-- ---------- gerbang ----------
do
	local x = coba("api:gerbang", -25, 4.5)
	cek("Serigala Bara mengejar, menggigit, meledak", luka(x, 2) >= 11 and #x.D.urut == 0, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "api:gerbang", { 0, -10 })
	x:maju(0.6)
	x.D.pemain[2] = x.P.medan.dunia(25, 10) + V(0, 3, 0)
	x:maju(3)
	cek("berbelok ikut lawannya", luka(x, 2) >= 11, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "angin:gerbang", { 0, -10 })
	x:maju(2)
	cek("Elang menunggu", luka(x, 2) == 0)
	for _ = 1, 5 do
		x:lepas(1, "es:serang", { 0, -10 })
		x:maju(1.4)
	end
	cek("lalu menukik tiga kali", luka(x, 2) == 5 * 7 + 9 or luka(x, 2) == 4 * 7 + 9, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "es:gerbang", { 6, 22 })
	x:maju(0.6)
	x:lepas(1, "es:serang", { 0, -10 })
	x:maju(1.5)
	cek("Penjaga Es meniru tembakan", luka(x, 2) > 7 and x:hitung("lahir", function(k)
		return k.k == "es:serang"
	end) == 2, luka(x, 2))

	x = coba("petir:gerbang", 22, 7)
	cek("Bola Penjaga menyengat enam kali", luka(x, 2) == 9, luka(x, 2))
	x = coba("petir:gerbang", -20, 7)
	cek("hanya yang dekat", luka(x, 2) == 0)

	local e
	x, e = coba("tanah:gerbang", 0, 3)
	cek("Golem berjalan", (x.D:letak(e, x.t) - x.P.medan.dunia(0, 21)).Magnitude > 6, x.D:letak(e, x.t))
	x:maju(5.5)
	cek("dan menghentak", luka(x, 2) >= 4, luka(x, 2))
	x, e = coba("tanah:gerbang", -20, 2)
	x:lepas(2, "tanah:serang", { 0, 30 })
	x:maju(1)
	cek("golem menahan tembakan", luka(x, 1) == 0 and e.tahan < 110, e.tahan)
end

assert(gagal == 0, `{gagal} tes gagal`)
print(`LULUS semua, {lulus} tes bab 4`)
