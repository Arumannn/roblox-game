--!nocheck
-- Tes 30 skill bab 3: zirah, penguat, pusaran, tiga serentak, benteng, dan waktu: lune run tests/skill-bab3
-- Server yang asli dengan petarung diam. TIDAK teruji di sini: rupa, dan badan yang sungguh terseret di Roblox.
local e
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


local function belok(x)
	return x:hitung("belok")
end
local function berjarak(x, a, b)
	local p, q = x.D.pemain[a], x.D.pemain[b]
	return V(p.X - q.X, 0, p.Z - q.Z).Magnitude
end

-- ---------- perisai ----------
do
	local x = arena({ { 0, 30 }, { 0, 20 } })
	x:lepas(1, "api:segilima", { 0, 20 })
	x:lepas(2, "api:silang", { 0, 30 })
	x:maju(1)
	cek("Jubah Api membakar yang memukul dari dekat", luka(x, 1) > 0 and luka(x, 2) >= 3 and dapat(x, 2, "Terbakar") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, "api:segilima", { 0, 20 })
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("yang menembak dari jauh aman", luka(x, 1) == 7 and luka(x, 2) == 0)

	x = arena({ { 0, 30 }, { 0, -20 } })
	x:lepas(1, "angin:segilima", { 0, 20 })
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1.2)
	cek("Kulit Angin menghindari satu peluru", luka(x, 1) == 0 and x:hitung("seret") == 1 and x:hitung("ketuk") == 1, luka(x, 1))
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("hanya satu", luka(x, 1) == 7, luka(x, 1))

	x = arena({ { 0, 30 }, { 0, 22 } })
	x:lepas(1, "es:segilima", { 0, 20 })
	x:lepas(2, "tanah:silang", { 0, 30 })
	x:maju(0.6)
	cek("Zirah Es menahan 9", luka(x, 1) == 0 and dapat(x, 2, "Lambat") == 0)
	x:lepas(2, "tanah:silang", { 0, 30 })
	x:maju(0.6)
	cek("tertembus: sisanya masuk, pecahannya melambatkan sekitar", luka(x, 1) == 3 and dapat(x, 2, "Lambat") == 1, luka(x, 1))

	x = arena({ { 0, 30 }, { 0, 10 } })
	x:lepas(1, "petir:segilima", { 0, 10 })
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	local e = x:lepas(1, "es:serang", { 0, 10 })
	x:maju(0.6)
	cek("Perisai Statis menyimpan luka untuk tembakan berikutnya", luka(x, 1) == 7 and luka(x, 2) == 11.2 and e.khusus.luka > 11, luka(x, 2))
	x:lepas(1, "es:serang", { 0, 10 })
	x:maju(0.6)
	cek("simpanannya habis sekali pakai", luka(x, 2) == 18.2, luka(x, 2))

	x = arena({ { 0, 30 }, { 0, 10 } })
	x:lepas(1, "tanah:segilima", { 0, 10 })
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	cek("Kulit Batu: luka separuh dan berat", luka(x, 1) == 3.5 and dapat(x, 1, "Berat") == 1, luka(x, 1))
	x:maju(3)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(0.6)
	cek("sesudah tiga detik kembali biasa", luka(x, 1) == 10.5, luka(x, 1))
end

-- ---------- panah ----------
do
	local x = arena({ { 0, 30 }, { 0, 10 } })
	x:lepas(1, "api:matahari", { 0, 10 })
	local r = {}
	for i = 1, 4 do
		local e = x:lepas(1, "es:serang", { 0, 10 })
		table.insert(r, e.angka.luka)
		x:maju(0.5)
	end
	cek("Tongkat Membara menguatkan tiga tembakan", math.abs(r[1] - 9.1) < 0.01 and r[3] == r[1] and r[4] == 7, table.concat(r, " "))
	x = arena({ { 0, 30 }, { 0, -10 }, { 10, 30 } })
	x:lepas(1, "angin:matahari", { 0, 10 })
	x:maju(0.2)
	cek("Angin Punggung menggesitkan diri dan teman, bukan lawan", dapat(x, 1, "Gesit") == 1 and dapat(x, 3, "Gesit") == 1 and dapat(x, 2, "Gesit") == 0)
	x = arena({ { 0, 30 }, { 0, 16 } })
	x:lepas(2, "tanah:bidik", { 0, 30 })
	x:lepas(2, "api:silang", { 0, 30 })
	x:maju(0.6)
	local sakit = x:s(1).status.Terbakar ~= nil and x:s(1).status.Berat ~= nil
	x:lepas(1, "es:matahari", { 0, 10 })
	x:maju(0.1)
	cek("Kepala Dingin membersihkan status buruk", sakit and x:s(1).status.Terbakar == nil and x:s(1).status.Berat == nil and x:hitung("bersih") == 1)
	x.D:kenakan(x:s(1), 1, { { "Beku", 1 } }, x.t)
	cek("dan kebal beku", x:s(1).status.Beku == nil)
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "petir:matahari", { 0, 10 })
	local n = 0
	for _ = 1, 165 do
		x:maju(1 / 30)
		n += #x.D.percepat
		table.clear(x.D.percepat)
	end
	cek("Arus Cepat mempercepat kelima elemen", n >= 45 and n <= 50, n)
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:s(1).darah = 50
	x:lepas(1, "tanah:matahari", { 0, 10 })
	x:maju(4.2)
	cek("Tenaga Bumi memulihkan yang diam", x:s(1).darah == 60, x:s(1).darah)
	x:lepas(1, "tanah:matahari", { 0, 10 })
	x:maju(2)
	x:taruh(1, 6, 30)
	x:maju(3)
	cek("bergerak: batal", x:s(1).darah == 60)
end

-- ---------- spiral ----------
do
	local x = coba("api:spiral", -10, 1.6)
	cek("Pusar Bara tanpa api: 8", luka(x, 2) == 8 and x:hitung("titik") == 0, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -10 } })
	x.D:kenakan(x:s(2), 0, { { "Terbakar", 6, 1 } }, x.t)
	x:lepas(1, "api:spiral", { 0, -10 })
	x:maju(1.6)
	cek("menyedot api di badan lawan jadi ledakan lebih besar", luka(x, 2) == 12 and x:s(2).status.Terbakar == nil and x:hitung("titik") == 1, luka(x, 2))
	x, e = coba("angin:spiral", -10, 0.5)
	cek("Mata Topan diam di titik bidiknya", math.abs(e.asal.Z - x.P.medan.dunia(0, -10).Z) < 0.1, e.asal)
	x:maju(3)
	cek("melukai lalu melempar keluar", luka(x, 2) == 9 and dapat(x, 2, "Terpental") == 1 and dapat(x, 2, "Tertarik") >= 4, luka(x, 2))
	x = coba("es:spiral", 22, 2)
	cek("Napas Beku belum membekukan", dapat(x, 2, "Beku") == 0 and dapat(x, 2, "Lambat") >= 3)
	x:maju(1)
	cek("yang lama di dekatnya membeku", dapat(x, 2, "Beku") == 1)
	x, e = coba("petir:spiral", 0, 0.6)
	cek("Kumparan ditahan di tangan, boleh ditekan lagi", x.D.gratis[1].kunci == "petir:spiral" and x:hitung("gratis") == 1 and luka(x, 2) == 0)
	x:lepas(1, "petir:spiral", { 0, 0 })
	x:maju(0.8)
	local kecil = luka(x, 2)
	x = coba("petir:spiral", 0, 4)
	cek("makin lama ditahan makin kuat, dan lepas sendiri di akhir", kecil > 4 and kecil < 9 and luka(x, 2) == 13 and x.D.gratis[1] == nil, `{kecil} {luka(x, 2)}`)
	x = coba("tanah:spiral", -10, 6.5)
	cek("Pasir Hisap makin menenggelamkan", luka(x, 2) >= 4.5 and luka(x, 2) <= 5.4 and dapat(x, 2, "Terikat") == 2 and dapat(x, 2, "Berat") >= 3, luka(x, 2))
end

-- ---------- trisula ----------
do
	local x = coba("api:salju", -30, 3, { 0, 0 })
	cek("Tiga Ranjau menunggu", luka(x, 2) == 0)
	local q = x.D.urut[#x.D.urut]
	local p = q.asal + x.P.Lintas.jerat(q.angka.jerat, 1)
	x.D.pemain[2] = p + V(0, 3, 0)
	x:maju(0.5)
	cek("yang terinjak meledak, dua lainnya tetap", x:hitung("jerat") == 1 and luka(x, 2) >= 6 and dapat(x, 2, "Terpental") == 1, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "angin:salju", { 0, -10 })
	x:maju(0.3)
	for _ = 1, 4 do
		x:lepas(1, "es:serang", { 0, -10 })
		x:maju(0.8)
	end
	cek("Tiga Bilah ikut lepas tiga kali", anak(x, "bilahangin") == 3 and luka(x, 2) == 37, `{anak(x, "bilahangin")} {luka(x, 2)}`)
	x = arena({ { 0, 30 }, { 40, 0 } })
	x:lepas(1, "es:salju", { 0, 14 })
	x:maju(0.6)
	x:lepas(1, "api:serang", { 0, -30 })
	x:maju(1.2)
	cek("Tiga Cermin memantulkan tembakan sendiri ke lawan, bukan bergabung", luka(x, 2) > 4 and belok(x) == 1 and x:combo() == nil, luka(x, 2))
	x:lepas(2, "es:serang", { 0, 14 })
	x:maju(1)
	cek("tembakan lawan tidak dipantulkan", belok(x) == 1)
	x = arena({ { 0, 30 }, { 60, -60 } })
	x:lepas(1, "petir:salju", { -70, 30 })
	x:maju(3.2)
	cek("Percik Pantul: tiga bola, tiap bola memantul", x:hitung("lahir", function(k)
		return k.k == "petir:salju"
	end) == 3 and belok(x) >= 3 and belok(x) <= 9, belok(x))
	x = coba("tanah:salju", 0, 0.8)
	for _ = 1, 3 do
		x:lepas(1, "tanah:salju", { 0, 0 })
		x:maju(0.7)
	end
	cek("Batu Pijak ditendang satu per satu sampai habis", anak(x, "tendang") == 3 and luka(x, 2) == 12 and x.D.gratis[1] == nil, luka(x, 2))
end

-- ---------- segitiga ganda ----------
do
	local x = coba("api:segitiga2", -10, 5.5)
	cek("Benteng Api: lapis depan berjalan sampai ke lawan", anak(x, "bentengmaju") == 1 and dapat(x, 2, "Terbakar") >= 1, luka(x, 2))
	x = coba("angin:segitiga2", 10, 2.5)
	cek("Dinding Badai mendorong terus, lukanya sekali", luka(x, 2) == 6 and x:hitung("seret") >= 4, `{luka(x, 2)} {x:hitung("seret")}`)
	x, e = coba("es:segitiga2", -10, 0.5, { 0, 6 })
	for _ = 1, 3 do
		x.P.M.butuh(x.P.M.server.Sifat).kikis(x.D, e, 30, e.asal, x.t)
		x:maju(0.2)
	end
	cek("Tembok Gletser: tiap lapis yang pecah menembakkan serpihan", x:hitung("ketuk") == 3 and luka(x, 2) == 8.1 and x:hitung("habis") == 1, luka(x, 2))
	x = coba("petir:segitiga2", -4, 4.5, { 0, 0 })
	cek("Pagar Ganda menyetrum yang di antaranya", luka(x, 2) >= 6 and luka(x, 2) <= 9, luka(x, 2))
	x, e = coba("tanah:segitiga2", -20, 0.5, { 0, 0 })
	cek("Tembok Raksasa membelah arena", e.angka.lebar == 70 and e.angka.padat[1][1] == 70, e.angka.lebar)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("dan menahan tembakan", luka(x, 1) == 0 and e.tahan < 220)
	x = arena({ { 60, 30 }, { 60, -20 } })
	e = x:lepas(1, "tanah:segitiga2", { 60, 0 })
	x:maju(0.2)
	local R = x.P.medan
	cek("di pinggir arena lebarnya menyesuaikan", e.angka.lebar < 70 and e.angka.lebar > 30 and not select(2, R.batasi(e.asal + V(e.angka.lebar / 2, 0, 0))) and not select(2, R.batasi(e.asal - V(e.angka.lebar / 2, 0, 0))), e.angka.lebar)
end

-- ---------- jam ----------
do
	local x = arena({ { 0, 30 }, { 0, 0 }, { 30, 60 }, { 20, 0 } })
	x:lepas(1, "api:jampasir", { 0, 0 })
	x:maju(1.5)
	cek("Bom Waktu menempel dulu", luka(x, 2) == 0 and x:s(2).tanda.bom ~= nil)
	x:taruh(4, 2, 0)
	x:maju(0.3)
	cek("pindah ke yang tersentuh", x:s(2).tanda.bom == nil and x:s(4).tanda.bom ~= nil)
	x:taruh(4, 30, 0)
	x:maju(3)
	cek("lalu meledak di yang membawanya", luka(x, 2) == 0 and luka(x, 4) >= 12, luka(x, 4))
	x = arena({ { 0, 30 }, { 0, -20 } })
	x:maju(1)
	for i = 1, 60 do
		x:taruh(1, i * 0.4, 30)
		x:maju(1 / 30)
	end
	x:maju(1.4)
	e = x:lepas(1, "angin:jampasir", { 0, 0 })
	cek("Angin Kemarin kembali ke tempat tiga detik lalu", e.ke and math.abs(e.ke.X - x.P.medan.dunia(5, 30).X) < 3.5, e.ke)
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "es:jampasir", { 0, 0 })
	x:maju(0.4)
	x:lepas(2, "es:serang", { 0, 30 })
	x:maju(1)
	cek("Detik Beku: peluru lawan nyaris berhenti", luka(x, 1) == 0 and dapat(x, 2, "Tertahan") >= 3, luka(x, 1))
	x:maju(2)
	cek("lalu melanjutkan jalannya", luka(x, 1) == 7, luka(x, 1))
	x = arena({ { 0, 30 }, { 0, -10 } })
	x:lepas(1, "es:serang", { 0, -10 })
	x:maju(0.6)
	x:lepas(1, "petir:jampasir", { 0, -10 })
	x:maju(3)
	cek("Gema Kilat mengulang mantra terakhir", luka(x, 2) == 12.3, luka(x, 2))
	x = arena({ { 0, 30 }, { 0, -40 } })
	e = x:lepas(1, "tanah:tahan", { 0, 10 })
	x:maju(3)
	x:lepas(1, "tanah:jampasir", { 0, 0 })
	x:maju(0.1)
	cek("Pasir Waktu memanjangkan benda yang berdiri", math.abs(e.habis - e.mulai - 13) < 0.2 and x:hitung("lama") == 1, e.habis - e.mulai)
	x:maju(8)
	cek("masih berdiri lewat umur biasanya", x.D.jurus[e.id] ~= nil)
end

print(`{lulus} tes lulus`)
