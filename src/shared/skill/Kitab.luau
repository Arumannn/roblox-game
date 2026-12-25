--!strict
-- Skill dari simbol bertumpuk, bab demi bab. Kunci "elemen:simbol". Angka yang tidak ditulis berarti nol.
-- Tiap sifat (kait, tungku, jerat, tanda, dan lainnya) dinyalakan satu angka; kodenya di server/skill/Ilmu.
local Kitab: { [string]: any } = {}

local function s(kunci: string, nama: string, kelas: string, bentuk: string, angka: any)
	local e, p = string.match(kunci, "^(%a+):([%a%d]+)$")
	angka.nama, angka.kelas, angka.bentuk, angka.elemen, angka.peran = nama, kelas, bentuk, e, p
	angka.jarak, angka.laju, angka.luka, angka.status = angka.jarak or 0, angka.laju or 0, angka.luka or 0, angka.status or {}
	Kitab[kunci] = angka
end
local BAKAR, SETRUM, PENTAL = { "Terbakar", 3, 1 }, { "Tersetrum", 0.5 }, { "Terpental", 0.3 }

-- ================== Bab 2 ==================
-- Belah ketupat: jatuh dari atas
s("api:ketupat", "Tetes Lava", "S", "jatuh", { jarak = 80, lama = 1.5, tunda = 0.75, r = 6, luka = 9, genang = "lava", status = { BAKAR } })
s("angin:ketupat", "Tekanan Langit", "S", "jatuh", { jarak = 80, lama = 1.3, tunda = 0.5, r = 11, luka = 7, banting = 1.6, status = { { "Lambat", 1.5 } } })
s("es:ketupat", "Stalaktit", "S", "tugu", { jarak = 60, lama = 6.4, tunda = 0.4, r = 4.6, tinggi = 14, jerat = { banyak = 1, sebar = 0, jari = 4.6, luka = 10, tunda = 0.22 }, nilai = 10, status = { { "Retak", 2 } } })
s("petir:ketupat", "Kilat Pemburu", "S", "jatuh", { jarak = 85, lama = 1.9, tunda = 0.5, r = 5, luka = 3, buru = { 3, 0.45, "buru" }, nilai = 9, status = {} })
s("tanah:ketupat", "Batu Runtuh", "B", "tugu", { jarak = 75, lama = 6.8, tunda = 0.8, r = 8.5, tinggi = 6, luka = 10, tahan = 70, padat = { { 6, 6, 6, -4, 0 }, { 5.4, 5, 5.4, 3, -5 }, { 5.4, 5, 5.4, 3, 5 } }, status = { PENTAL } })
-- Plus: dorong
s("api:plus", "Semburan Api", "S", "kipas", { jarak = 19, laju = 60, lama = 1.55, sudut = 26, tinggi = 8, semprot = true, detak = { 0.25, 1.5, 6 }, nilai = 9, status = { BAKAR } })
s("angin:plus", "Hembusan", "R", "kipas", { jarak = 25, laju = 90, lama = 0.45, sudut = 38, tinggi = 9, luka = 2, dorongan = 2.1, geser = 16, status = { PENTAL } })
s("es:plus", "Balok Luncur", "S", "gelombang", { jarak = 48, laju = 42, lama = 48 / 42, lebar = 7, tinggi = 6, luka = 3, bawa = 5, tinggal2 = "balok", nilai = 8, status = {} })
s("petir:plus", "Tangkis Kilat", "R", "kipas", { jarak = 13, laju = 120, lama = 0.5, sudut = 62, tinggi = 8, luka = 4, tangkis = 13, status = { PENTAL } })
s("tanah:plus", "Ombak Tanah", "S", "gelombang", { jarak = 52, laju = 40, lama = 52 / 40, lebar = 16, tinggi = 5, luka = 8, status = { { "Terangkat", 0.8, 44 } } })
-- Sabit: tarik
s("api:sabit", "Kait Api", "S", "rantai", { jarak = 46, lama = 0.75, r = 1.6, luka = 5, kait = { sisa = 5, laju = 72, api = 4 }, status = { BAKAR } })
s("angin:sabit", "Hirup", "S", "kipas", { jarak = 28, laju = 80, lama = 0.95, sudut = 34, tinggi = 10, semprot = true, hirup = 3, status = {} })
s("es:sabit", "Rantai Es", "S", "rantai", { jarak = 50, lama = 0.9, r = 1.6, luka = 3, ikatPemilik = 15, status = { { "Terikat", 3, 15 } } })
s("petir:sabit", "Tali Petir", "R", "terjang", { jarak = 62, laju = 130, lama = 0.45, r = 3, tali = true, gaya = "lurus", status = {} })
s("tanah:sabit", "Panggil Batu", "S", "badan", { lama = 0.6, r = 3, panggil = "pulang", nilai = 9, status = {} })
-- Kotak: kurung
s("api:kotak", "Tungku", "B", "tugu", { jarak = 40, lama = 8, tunda = 0.4, r = 3, tinggi = 6, tahan = 40, turet = { 1.15, 46, "percik", 6 }, nilai = 9, status = {} })
s("angin:kotak", "Ruang Hampa", "S", "lantai", { jarak = 50, lama = 3.2, tunda = 0.2, r = 8, tinggi = 13, hampa = 0.14, detak = { 0.4, 0, 7 }, status = { { "Lambat", 0.6 } } })
s("es:kotak", "Peti Es", "B", "tugu", { lama = 2.2, r = 2.8, tinggi = 7.5, tahan = 60, peti = 1.5, status = {} })
s("petir:kotak", "Kurungan Kilat", "B", "kubah", { jarak = 50, lama = 3.3, tunda = 0.35, r = 7.5, tinggi = 9, luka = 6, kurung = true, status = { SETRUM } })
s("tanah:kotak", "Benteng Kecil", "B", "tembok", { jarak = 5, lama = 7, lebar = 15, tinggi = 6, tahan = 90, tebal = 2, padat = { { 5.6, 6, 2.4, 0, -4.9 }, { 5.6, 6, 2.4, 0, 4.9 }, { 9, 5.4, 2.4, 5, -7.6, 90 }, { 9, 5.4, 2.4, 5, 7.6, 90 } }, status = {} })
-- Mata: tipu mata
s("api:mata", "Jejak Bara", "S", "jalur", { lama = 7, r = 2.6, setapak = { lari = 3.2, umur = 4 }, gesit = 3.2, detak = { 0.5, 1, 6 }, nilai = 6, status = { BAKAR } })
s("angin:mata", "Putar Angin", "R", "terjang", { jarak = 46, laju = 80, lama = 0.6, r = 3, kebal = true, kedip = true, gaya = "busur", status = {} })
s("es:mata", "Bayangan Es", "S", "tugu", { lama = 4, r = 2, tinggi = 6, tahan = 8, umpan = true, menghilang = 1, akhir = 4, ledak = 6, status = {}, statusAkhir = { { "Lambat", 1.5 } } })
s("petir:mata", "Pulang Kilat", "S", "tugu", { lama = 5, r = 1.8, tinggi = 1, pulangKe = "kembali", status = {} })
s("tanah:mata", "Gali", "S", "terjang", { jarak = 44, laju = 34, lama = 44 / 34, r = 3, kebal = true, kedip = true, akhir = 5, ledak = 7, status = {}, statusAkhir = { { "Terangkat", 0.8, 44 } } })
-- Bidikan: menandai satu lawan
local function cap(kunci: string, nama: string, jenis: string, detik: number, luka: number, isi: number?, status: any?)
	s(kunci, nama, "R", "bola", { jarak = 95, laju = 110, lama = 95 / 110, r = 1.5, ledak = 1.6, kejar = 6, luka = luka, tanda = { jenis, detik, isi }, status = status })
end
cap("api:bidik", "Cap Api", "cap", 6, 3)
cap("angin:bidik", "Bisik Angin", "bisik", 5, 0)
cap("es:bidik", "Kunci Es", "kunci", 6, 2)
cap("petir:bidik", "Tanda Petir", "petir", 8, 3, 3)
cap("tanah:bidik", "Beban Batu", "beban", 4, 2, nil, { { "Berat", 4 } })

-- ================== Bab 3 ==================
-- Perisai: zirah yang menempel di badan
s("api:segilima", "Jubah Api", "S", "badan", { lama = 6, r = 4, jubah = { jari = 13, luka = 3, jeda = 0.8 }, nilai = 3, status = { BAKAR } })
s("angin:segilima", "Kulit Angin", "S", "badan", { lama = 6, r = 3, elak = 1, nilai = 0 })
s("es:segilima", "Zirah Es", "S", "badan", { lama = 8, r = 3, perisai = { 15, 8 }, pecahan = 10, status = { { "Lambat", 2 } } })
s("petir:segilima", "Perisai Statis", "S", "badan", { lama = 8, r = 3, statis = { maks = 12, bagian = 0.6 } })
s("tanah:segilima", "Kulit Batu", "S", "badan", { lama = 3, r = 3, keras = 0.5 })
-- Panah: menguatkan
s("api:matahari", "Tongkat Membara", "S", "badan", { lama = 9, r = 3, bara = { 3, 1.3, 1.35 } })
s("angin:matahari", "Angin Punggung", "S", "badan", { lama = 5, r = 3, gesitKawan = 5 })
s("es:matahari", "Kepala Dingin", "S", "badan", { lama = 3, r = 3, bersih = 3 })
s("petir:matahari", "Arus Cepat", "B", "badan", { lama = 5, r = 3, arus = { 0.5, 0.5 } })
s("tanah:matahari", "Tenaga Bumi", "S", "badan", { lama = 4.5, r = 3, tenaga = { diam = 4, pulih = 10, geser = 1.6 } })
-- Spiral: sedot
s("api:spiral", "Pusar Bara", "B", "lantai", { jarak = 70, lama = 1.9, tunda = 1, r = 12, tinggi = 14, luka = 8, sedotApi = { jari = 28, tambah = 4, maks = 16 }, nilai = 12, status = { PENTAL } })
s("angin:spiral", "Mata Topan", "B", "tornado", { jarak = 62, lama = 3, r = 13, tinggi = 20, detak = { 0.55, 1, 5 }, akhir = 4, ledak = 15, dorongan = 1.7, nilai = 9, status = { { "Tertarik", 0.6 } }, statusAkhir = { PENTAL } })
s("es:spiral", "Napas Beku", "B", "badan", { lama = 4.2, r = 11, napas = { tiap = 0.5, luka = 0.75, beku = 5 }, nilai = 6, status = { { "Lambat", 1 } } })
s("petir:spiral", "Kumparan", "B", "badan", { lama = 3, r = 3, kumpar = { anak = "kumparan", penuh = 2.4 }, nilai = 13 })
s("tanah:spiral", "Pasir Hisap", "S", "lantai", { jarak = 65, lama = 6, tunda = 0.3, r = 10, tinggi = 4, hisap = { tiap = 0.9, luka = 0.85, kali = 6 }, nilai = 5 })
-- Trisula: tiga serentak
s("api:salju", "Tiga Ranjau", "S", "tugu", { jarak = 55, lama = 10, tunda = 0.5, r = 8, tinggi = 2, jerat = { banyak = 3, sebar = 6.5, jari = 3.8, luka = 6, tunda = 0.14 }, dorongan = 1.3, nilai = 10, status = { PENTAL, { "Terbakar", 2, 1 } } })
s("angin:salju", "Tiga Bilah", "S", "badan", { lama = 10, r = 3, bilah = { 3, "bilahangin" }, nilai = 9 })
s("es:salju", "Tiga Cermin", "S", "tugu", { jarak = 20, lama = 8, tunda = 0.3, r = 5, tinggi = 8, pantulan = { banyak = 3, sebar = 5, kali = 1.3 } })
s("petir:salju", "Percik Pantul", "S", "bola", { jarak = 90, laju = 62, lama = 3.4, r = 1.2, ledak = 2.6, luka = 3, mantul = 3, sebarkan = { 3, 15 }, nilai = 9, status = { { "Tersetrum", 0.4 } } })
s("tanah:salju", "Batu Pijak", "S", "tugu", { jarak = 11, lama = 8, tunda = 0.3, r = 6, tinggi = 12, tendang = "tendang", nilai = 7, padat = { { 5.4, 1.7, 5.4, 4.6, -3.4, 12, 3 }, { 5, 1.7, 5, -0.4, 1.2, -20, 6.4 }, { 5.4, 1.7, 5.4, -5.6, -2.6, 35, 9.8 } } })
-- Segitiga ganda: benteng berlapis
s("api:segitiga2", "Benteng Api", "B", "tembok", { jarak = 24, lama = 7, lebar = 21, tinggi = 11, luka = 3, depan = "bentengmaju", nilai = 9, status = { BAKAR } })
s("angin:segitiga2", "Dinding Badai", "B", "tembok", { jarak = 7, laju = 10, lama = 5, lebar = 26, tinggi = 14, luka = 6, sekali = true, sapuDorong = 5, belok = true, nilai = 6, status = {} })
s("es:segitiga2", "Tembok Gletser", "B", "tembok", { jarak = 24, lama = 8, lebar = 21, tinggi = 12, tahan = 90, lapis = { banyak = 3, luka = 2.7, jarak = 24, sudut = 62 }, padat = { { 21, 9, 1.8, -2.6 }, { 19, 10.5, 1.8, 0 }, { 21, 12, 1.8, 2.6 } }, nilai = 8, status = { { "Lambat", 1.5 } } })
s("petir:segitiga2", "Pagar Ganda", "B", "tembok", { jarak = 34, lama = 4.2, lebar = 22, tinggi = 8, tembus = true, luka = 1.5, sekali = true, antara = 5.5, detak = { 0.55, 1.1, 6 }, tetes = 5.5, nilai = 8, status = { SETRUM } })
s("tanah:segitiga2", "Tembok Raksasa", "B", "tembok", { jarak = 42, lama = 8, lebar = 70, tinggi = 20, tahan = 220, raksasa = 35, padat = { { 70, 20, 5, 0 } } })
-- Jam: waktu
s("api:jampasir", "Bom Waktu", "B", "bola", { jarak = 100, laju = 66, lama = 100 / 66, r = 1.5, ledak = 2.4, kejar = 5, bom = { detik = 3, anak = "bomwaktu" }, nilai = 12 })
s("angin:jampasir", "Angin Kemarin", "S", "terjang", { laju = 120, lama = 0.45, r = 3, kebal = true, kedip = true, mundurWaktu = 3, gaya = "lurus" })
s("es:jampasir", "Detik Beku", "B", "lantai", { jarak = 55, lama = 2.3, tunda = 0.2, r = 14, tinggi = 16, hampa = 0.05, detak = { 0.2, 0, 10 }, nilai = 4, status = { { "Tertahan", 0.35 } } })
s("petir:jampasir", "Gema Kilat", "S", "badan", { lama = 2.2, r = 3, gemaUlang = { 2, 0.75 } })
s("tanah:jampasir", "Pasir Waktu", "S", "badan", { lama = 1.4, r = 3, panjangkan = { kali = 2, maks = 9 } })

-- ================== Bab 4 ==================
-- Daun: memulihkan
s("api:semanggi", "Api Unggun", "S", "tugu", { jarak = 14, lama = 6.2, tunda = 0.3, r = 3, tinggi = 5, hangat = { jari = 11, tiap = 1, n = 2 } })
s("angin:semanggi", "Napas Segar", "S", "badan", { lama = 1.3, r = 3, segarkan = { jari = 60, n = 5 } })
s("es:semanggi", "Embun", "S", "tugu", { jarak = 18, lama = 8, tunda = 0.4, r = 7, tinggi = 5, embun = { banyak = 3, sebar = 6, jari = 2.6, n = 5 } })
s("petir:semanggi", "Kejut Jantung", "B", "badan", { lama = 1.8, r = 3, kejut = { jari = 70, darah = 45, diri = 8 } })
s("tanah:semanggi", "Batu Hangat", "S", "tugu", { jarak = 9, lama = 6.3, tunda = 0.3, r = 5, tinggi = 7, tahan = 70, hangat = { jari = 12, tiap = 1, n = 2 }, padat = { { 4.6, 7, 3, -1.6, 0, 0 }, { 4.4, 6, 3, 0.4, -4.6, 38 }, { 4.4, 6, 3, 0.4, 4.6, -38 } } })
-- Dua puncak: naik
s("api:bintang4", "Roket Api", "S", "terjang", { jarak = 60, laju = 48, lama = 1.3, r = 3, akhir = 8, ledak = 8.5, gaya = "lontar", lambung = 26, kebal = false, nilai = 8, status = {}, statusAkhir = { PENTAL } })
s("angin:bintang4", "Lompat Awan", "R", "badan", { lama = 7, r = 3, dorongNaik = 54, awan = { 2, 62 } })
s("es:bintang4", "Tangga Es", "S", "tugu", { jarak = 9, lama = 6.3, tunda = 0.15, r = 7, tinggi = 14, padat = (function()
	-- tujuh anak tangga yang bisa ditapaki tanpa melompat, yang terakhir jadi pijakan lebar
	local isi = {}
	for i = 1, 7 do
		local ujung = i == 7
		isi[i] = { if ujung then 8.5 else 7.4 - 0.25 * i, 1.1, if ujung then 6.4 else 3.4, 8.4 - 2.9 * i - (if ujung then 1.4 else 0), 0, 0, 0.5 + 1.8 * (i - 1) }
	end
	return isi
end)() })
s("petir:bintang4", "Langkah Kilat", "S", "badan", { lama = 3, r = 3, melesat = 3 })
s("tanah:bintang4", "Ketapel Batu", "S", "terjang", { jarak = 78, laju = 58, lama = 1.4, r = 3, akhir = 7, ledak = 7, gaya = "lontar", lambung = 15, nilai = 7, status = {}, statusAkhir = { PENTAL } })
-- Simpul: menyambungkan
s("api:sabit2", "Sumbu Api", "S", "badan", { jarak = 90, lama = 2.4, r = 3, sumbu = { laju = 46, tanpa = 30, anak = "ledaksumbu" }, nilai = 8 })
s("angin:sabit2", "Tali Angin", "S", "badan", { jarak = 70, lama = 4, r = 3, taliAngin = { laju = 58, sisa = 5 }, status = { { "Tertarik", 0.5 } } })
s("es:sabit2", "Jembatan Es", "S", "lantai", { jarak = 0, lama = 6.2, r = 4, tinggi = 4, persegi = { 46, 4 }, jalurEs = 0.35 })
s("petir:sabit2", "Rantai Petir", "S", "rantai", { jarak = 85, lama = 0.6, r = 1.5, luka = 9, loncat = { 26, 6, 3 }, lewatBenda = 9, status = { SETRUM } })
s("tanah:sabit2", "Retakan", "S", "lantai", { jarak = 0, lama = 3, tunda = 1, r = 3.6, tinggi = 6, persegi = { 50, 3.6 }, luka = 9, status = { { "Terangkat", 0.8, 46 } } })
-- Lingkaran ganda: area berlapis. gelang = { mulai, dari, ke, detik, luka, tebal, jeda }
s("api:lingkaran2", "Cincin Kobar", "S", "lantai", { jarak = 75, lama = 4, tunda = 0.3, r = 15, tinggi = 3, gelang = { { 0.35, 15, 1.5, 3.3, 3.4, 1.8, 0.75 } }, nilai = 10, status = { BAKAR } })
s("angin:lingkaran2", "Angin Silang", "S", "lantai", { jarak = 75, lama = 4.2, tunda = 0.3, r = 13, tinggi = 9, detak = { 0.55, 1, 7 }, oleng = 0.4, nilai = 7, status = { { "Lambat", 0.8 } } })
s("es:lingkaran2", "Cincin Beku", "S", "lantai", { jarak = 75, lama = 2.2, tunda = 0.5, r = 14, tinggi = 3, gelang = { { 0.55, 14, 0, 1.15, 9, 1.7 } }, nilai = 9, status = { { "Beku", 1.2 } } })
s("petir:lingkaran2", "Gelombang Kejut", "S", "jatuh", { jarak = 0, lama = 1.35, tunda = 1.3, r = 3, tinggi = 3, gelang = { { 0.05, 1, 27, 1.1, 4.5, 1.8 }, { 0.55, 1, 27, 0.65, 4.5, 1.8 } }, nilai = 9, status = { SETRUM } })
s("tanah:lingkaran2", "Cincin Tembok", "B", "kubah", { jarak = 16, lama = 6.4, tunda = 0.3, r = 13, tinggi = 9, tahan = 130, berdua = 34, padat = (function()
	local isi = {}
	for i = 0, 7 do
		local w = i * math.pi / 4
		isi[i + 1] = { 11, 9, 2.4, math.cos(w) * 13, math.sin(w) * 13, math.deg(w) }
	end
	return isi
end)() })
-- Gada: hantaman besar dari langit
s("api:permata", "Palu Matahari", "B", "jatuh", { jarak = 80, lama = 3.6, tunda = 2.8, r = 9.5, luka = 12, matahari = 5, status = { BAKAR, PENTAL } })
s("angin:permata", "Kapak Langit", "B", "jatuh", { jarak = 0, lama = 1.5, tunda = 0.75, r = 3.6, tinggi = 40, persegi = { 95, 3.6 }, luka = 11 })
s("es:permata", "Bongkah Langit", "B", "tugu", { jarak = 75, lama = 6.9, tunda = 0.9, r = 9, tinggi = 10, luka = 11, tahan = 90, padat = { { 9, 10, 9, 0 } }, status = { { "Lambat", 2 } } })
s("petir:permata", "Tombak Guntur", "B", "jatuh", { jarak = 85, lama = 2.2, tunda = 1, r = 8.5, luka = 13, status = { { "Tersetrum", 0.8 } } })
s("tanah:permata", "Palu Gunung", "B", "jatuh", { jarak = 80, lama = 2.3, tunda = 1.2, r = 13, luka = 13, remuk = true, status = { { "Terangkat", 0.8, 50 } } })
-- Gerbang: penjaga yang bergerak sendiri
s("api:gerbang", "Serigala Bara", "B", "penjaga", { jarak = 6, laju = 25, lama = 6, r = 2, tinggi = 4, buruan = { jari = 110, gigit = 4, ledak = 6.5, luka = 7 }, nilai = 11, status = { BAKAR } })
s("angin:gerbang", "Elang Angin", "B", "badan", { lama = 9, r = 3, elang = { 3, 3, 0.42 }, nilai = 9, status = { { "Lambat", 0.8 } } })
s("es:gerbang", "Penjaga Es", "B", "tugu", { jarak = 11, lama = 8.3, tunda = 0.3, r = 2.4, tinggi = 8, tahan = 45, tiru = { 2, 0.7 }, nilai = 8 })
s("petir:gerbang", "Bola Penjaga", "B", "badan", { lama = 7, r = 3, sengat = { jari = 12, luka = 1.5, jeda = 0.8, kali = 6 }, nilai = 9, status = { { "Tersetrum", 0.3 } } })
s("tanah:gerbang", "Golem", "B", "tugu", { jarak = 9, laju = 7, lama = 8.4, tunda = 0.4, r = 3, tinggi = 10, tahan = 110, golem = { jari = 110, dekat = 7.5, luka = 4, r = 8.5, jeda = 1.8 }, nilai = 8, status = { PENTAL } })

-- ================== Bab 5 ==================
-- Kompas: segel di tanah
s("api:salib", "Segel Pembakar", "S", "lantai", { jarak = 45, lama = 8, tunda = 0.4, r = 10, tinggi = 4, detak = { 1.2, 1, 6 }, segelApi = 2, nilai = 6, status = { { "Terbakar", 1, 0 } } })
s("angin:salib", "Segel Sunyi", "S", "lantai", { jarak = 75, lama = 3.4, tunda = 0.4, r = 12, tinggi = 8, sunyi = 0.3 })
s("es:salib", "Segel Beku", "S", "lantai", { jarak = 60, lama = 8.4, tunda = 0.4, r = 7, tinggi = 3, jerat = { banyak = 1, sebar = 0, jari = 7, luka = 3, tunda = 0.1 }, nilai = 3, status = { { "Beku", 1.3 } } })
s("petir:salib", "Segel Petir", "S", "lantai", { jarak = 60, lama = 6.4, tunda = 0.4, r = 12, tinggi = 6, segelPetir = { jari = 16, luka = 3, jeda = 1.4, kali = 2 }, nilai = 6, status = { { "Tersetrum", 0.4 } } })
s("tanah:salib", "Segel Bumi", "S", "lantai", { jarak = 20, lama = 6.4, tunda = 0.3, r = 10, tinggi = 7, teguh = 0.7 })
-- Jendela: kubah untuk satu tim
s("api:segienam", "Kubah Bara", "B", "kubah", { jarak = 0, lama = 5.4, tunda = 0.3, r = 10, tinggi = 10, kubahBara = 1.5, pagar = { luka = 2, jeda = 1.2 }, status = { BAKAR } })
s("angin:segienam", "Kubah Angin", "B", "kubah", { jarak = 0, lama = 4.4, tunda = 0.2, r = 10, tinggi = 10, lemparBalik = 0.6, belok = true })
s("es:segienam", "Kubah Kristal", "B", "kubah", { jarak = 0, lama = 5.4, tunda = 0.3, r = 10, tinggi = 10, tahan = 90 })
s("petir:segienam", "Sangkar Petir", "B", "kubah", { jarak = 0, lama = 5.4, tunda = 0.3, r = 10, tinggi = 10, kebalPutus = true, pagar = { luka = 2, jeda = 1.2 }, status = { SETRUM } })
s("tanah:segienam", "Kubah Batu", "B", "kubah", { jarak = 0, lama = 5.4, tunda = 0.3, r = 8.5, tinggi = 9, tahan = 200, rapat = true, padat = (function()
	local isi = {}
	for i = 0, 7 do
		local w = i * math.pi / 4
		isi[i + 1] = { 7.4, 8, 2, math.cos(w) * 8.2, math.sin(w) * 8.2, math.deg(w) }
	end
	return isi
end)() })
-- Pusar belah: tiga pusaran kecil. pusar = { banyak, sebar, r, tiap, luka, kali, gaya, putar }
s("api:pusar3", "Tiga Pusar Api", "B", "lantai", { jarak = 70, lama = 4.4, tunda = 0.3, r = 15, tinggi = 9, pusar = { banyak = 3, sebar = 7, r = 4, tiap = 0.5, luka = 1.7, kali = 5, gaya = "buru", laju = 17 }, nilai = 11, status = { BAKAR } })
s("angin:pusar3", "Tiga Tornado", "B", "tornado", { jarak = 70, lama = 4.4, tunda = 0.2, r = 16, tinggi = 18, pusar = { banyak = 3, sebar = 13, r = 5, tiap = 0.5, luka = 1.9, kali = 6, gaya = "silang", putar = 2.1 }, nilai = 11, status = { { "Tertarik", 0.5 } } })
s("es:pusar3", "Tiga Pusar Salju", "B", "lantai", { jarak = 70, lama = 4.4, tunda = 0.3, r = 17, tinggi = 9, pusar = { banyak = 3, sebar = 10.5, r = 7, tiap = 0.5, luka = 1.35, kali = 6, gaya = "diam" }, nilai = 8, status = { { "Kabur", 1.2 }, { "Lambat", 1 } } })
s("petir:pusar3", "Tiga Pusar Plasma", "B", "lantai", { jarak = 70, lama = 4.4, tunda = 0.3, r = 13, tinggi = 9, pusar = { banyak = 3, sebar = 10, r = 2.6, tiap = 0.6, luka = 2.2, kali = 5, gaya = "lingkar", putar = 1.5, busur = 1.6 }, nilai = 11, status = { { "Tersetrum", 0.4 } } })
s("tanah:pusar3", "Tiga Pusar Pasir", "B", "lantai", { jarak = 70, lama = 4.4, tunda = 0.3, r = 16, tinggi = 9, pusar = { banyak = 3, sebar = 9, r = 6.5, tiap = 0.5, luka = 1.5, kali = 6, gaya = "lingkar", putar = 0.55, seret = 9 }, nilai = 9, status = { { "Kabur", 1.2 } } })
-- Cincin segitiga: delapan benda mengitari badan. cincin = { isi, jaga }: tiap benda menghabiskan satu peluru
s("api:cincin", "Mahkota Bara", "S", "badan", { lama = 7, r = 3, lontar = { 8, 0.7, 0.35, 70, "mahkota" }, nilai = 10 })
s("angin:cincin", "Sayap Bilah", "S", "badan", { lama = 7, r = 3, cincin = { isi = 8, jaga = 6.5, balas = "bulu" }, nilai = 8 })
s("es:cincin", "Kristal Mengitar", "S", "badan", { lama = 6, r = 3, kristal = { 8, "kristalputar", 0.075 }, nilai = 10 })
s("petir:cincin", "Cincin Guntur", "S", "badan", { lama = 6, r = 3, cincin = { isi = 8, jaga = 11 }, sengat = { jari = 7, luka = 1.4, jeda = 0.9, kali = 3 }, nilai = 4, status = { { "Tersetrum", 0.3 } } })
s("tanah:cincin", "Sabuk Batu", "S", "badan", { lama = 7, r = 3, cincin = { isi = 8, jaga = 6 }, gilas = { jari = 6.5, luka = 2, jeda = 0.8, kali = 4 }, nilai = 8, status = { PENTAL } })
-- Enam sinar: ke segala arah. sinar = { banyak, lebar, luka, dari }
s("api:sinar8", "Ledakan Fajar", "B", "kipas", { jarak = 20, laju = 72, lama = 0.7, sudut = 180, tinggi = 12, luka = 9, dorongan = 1.3, keliling = true, nilai = 12, status = { BAKAR, PENTAL } })
s("angin:sinar8", "Letupan Angin", "S", "kipas", { jarak = 22, laju = 95, lama = 0.6, sudut = 180, tinggi = 12, luka = 4, dorongan = 2.2, keliling = true, status = { PENTAL } })
s("es:sinar8", "Bunga Es", "B", "kipas", { jarak = 36, laju = 50, lama = 1.5, sudut = 180, tinggi = 6, keliling = true, sinar = { banyak = 8, lebar = 2.6, luka = 11, dari = 2 }, nilai = 11, status = { { "Lambat", 2 } } })
s("petir:sinar8", "Bintang Listrik", "B", "rantai", { jarak = 44, lama = 0.7, r = 1.7, luka = 12, cabang = { 8, 45, 22.5 }, keliling = true, status = { SETRUM } })
s("tanah:sinar8", "Duri Bumi", "B", "tugu", { jarak = 0, laju = 60, lama = 3.6, tunda = 0.1, r = 16, tinggi = 8, tahan = 70, keliling = true, sinar = { banyak = 8, lebar = 2.4, luka = 11, dari = 4 }, nilai = 11, status = { { "Terangkat", 0.8, 46 } }, padat = (function()
	local isi = {}
	for i = 0, 7 do
		local w = i * math.pi / 4
		isi[i + 1] = { 2.4, 6, 10, -math.cos(w) * 10, math.sin(w) * 10, -math.deg(w) }
	end
	return isi
end)() })
-- Bintang: jurus sebesar arena. utuh = tidak bergabung dengan apa pun; kemudi = arahnya mengikuti bidikan pemiliknya
s("api:bintang", "Naga Api", "J", "penjaga", { jarak = 9, laju = 40, lama = 4.8, r = 5, tinggi = 14, utuh = true, kemudi = 2.7, naga = { luka = 11, jeda = 1.2, kali = 2, tebal = 5 }, nilai = 25, status = { BAKAR, PENTAL } })
s("angin:bintang", "Topan Raksasa", "J", "tornado", { jarak = 60, laju = 13, lama = 5.6, r = 19, tinggi = 75, utuh = true, kemudi = 0, detak = { 0.8, 2.4, 6 }, akhir = 8, ledak = 23, dorongan = 1.7, nilai = 22, status = { { "Tertarik", 0.6 } }, statusAkhir = { PENTAL } })
s("es:bintang", "Zaman Es", "J", "lantai", { jarak = 0, lama = 8.4, tunda = 0.3, r = 170, tinggi = 8, utuh = true, gelang = { { 0.3, 3, 165, 2.4, 12, 3 } }, detak = { 1.6, 1.6, 5 }, zaman = { tiap = 0.5, laju = 68 }, nilai = 20, status = { { "Lambat", 0.8 } } })
s("petir:bintang", "Murka Langit", "J", "badan", { lama = 6.6, r = 3, utuh = true, hujan = { banyak = 14, mulai = 1, jeda = 0.36, tunda = 0.75, r = 5.5, luka = 6, maks = 4, pola = "buru", sebar = 24 }, nilai = 24, status = { SETRUM } })
s("tanah:bintang", "Gempa", "J", "lantai", { jarak = 0, lama = 3.4, tunda = 0.8, r = 5.5, tinggi = 6, persegi = { 150, 5.5 }, utuh = true, luka = 12, gempa = { banyak = 6, mulai = 1.3, jeda = 0.2, r = 6, luka = 10, anak = "tembokgempa" }, nilai = 22, status = { { "Terangkat", 0.9, 52 }, { "Lambat", 1.5 } } })

return Kitab
