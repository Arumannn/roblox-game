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

return Kitab
