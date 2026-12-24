--!strict
-- Angka dan sifat skill. Asalnya rancangan "Rancangan skill elemen dan combo"; semuanya titik awal, belum diseimbangkan.
-- Jangkauan dan laju disetel untuk arena berjari-jari 80 stud: jarak mulai dua petarung 118 stud, jalan kaki 16 stud per detik.
local Data = {}

export type Skill = {
	nama: string,
	elemen: string,
	peran: string,
	bentuk: string,
	jarak: number, -- sejauh apa dari pemain (stud)
	laju: number, -- stud per detik; 0 berarti diam
	lama: number, -- detik di dunia
	tunda: number?, -- jeda sebelum kena, untuk tanda di tanah
	lebar: number?, -- slash dan tembok
	tinggi: number?,
	r: number?, -- jari-jari bola, tornado, lantai
	ledak: number?, -- jari-jari ledakan saat kena atau selesai
	luka: number, -- sekali saat kena
	detak: { number }?, -- { tiap berapa detik, luka, berapa kali }
	akhir: number?, -- luka waktu pecah di akhir
	status: { { any } }, -- { nama, detik, luka per detik? }
	statusAkhir: { { any } }?,
	bebas: boolean?, -- terbang bebas, arahnya dari pemain
	jejak: boolean?, -- meninggalkan garis api
	tahan: number?, -- darah dinding penahan peluru
	belok: boolean?, -- membelokkan peluru
	kelas: string, -- "R" ringan, "S" sedang: menentukan isi ulangnya
	sudut: number?, -- kipas: setengah lebarnya, derajat
	ujung: number?, -- kipas: pengali luka di ujung jangkauannya
	pulang: boolean?, -- slash yang kembali ke pemiliknya
	angkat: number?, -- laju lemparan ke atas, untuk kawan juga
}

Data.ELEMEN = { "api", "angin", "es" }
Data.NAMA_ELEMEN = { api = "Api", angin = "Angin", es = "Es" }
-- satu peran per simbol: garis, segitiga, lingkaran, zigzag, puncak, silang
Data.PERAN = { "serang", "tahan", "area", "gerak", "puncak", "silang" }
Data.NAMA_PERAN = { serang = "Serang", tahan = "Tahan", area = "Area", gerak = "Gerak", puncak = "Muncul", silang = "Tebas" }
-- keluarga simbol terakhir menentukan cara keluar racikan
Data.KELUARGA = { serang = "serang", silang = "serang", tahan = "tahan", area = "area", puncak = "area", gerak = "gerak" }
-- jurus yang mengenai benda berdiri menentukan wujud combo arenanya; "tahan" tidak memicu apa pun
Data.PEMICU = { serang = "sapuan", silang = "sapuan", area = "ledakan", puncak = "ledakan", gerak = "terjang" }
Data.PEMICU_KHUSUS = { ["angin:area"] = "pusaran" }

Data.BERGERAK = { slash = true, bola = true, tornado = true, terjang = true, gelombang = true, kipas = true }
-- yang berdiri di arena: jadi bahan combo arena, dan paling banyak tiga per pemain
Data.TINGGAL = { tembok = true, lantai = true, tornado = true, tugu = true }

local T: { [string]: Skill } = {
	["api:serang"] = { nama = "Bola Api", elemen = "api", peran = "serang", bentuk = "bola", jarak = 120, laju = 85, lama = 120 / 85, r = 1.7, ledak = 7, luka = 4, status = { { "Terbakar", 3, 1 } }, kelas = "R" },
	["api:tahan"] = { nama = "Tembok Api", elemen = "api", peran = "tahan", bentuk = "tembok", jarak = 30, laju = 0, lama = 6, lebar = 20, tinggi = 10, luka = 2, status = { { "Terbakar", 3, 1 } }, kelas = "S" },
	["api:area"] = { nama = "Hujan Api", elemen = "api", peran = "area", bentuk = "lantai", jarak = 80, laju = 0, lama = 3.6, tunda = 0.6, r = 15, luka = 0, detak = { 0.45, 1, 7 }, status = { { "Terbakar", 1, 1 } }, kelas = "S" },
	["api:gerak"] = { nama = "Lompatan Api", elemen = "api", peran = "gerak", bentuk = "terjang", jarak = 40, laju = 90, lama = 40 / 90, r = 3, ledak = 8, luka = 3, status = { { "Terpental", 0.3 } }, kelas = "R" },

	["angin:serang"] = { nama = "Slash Angin", elemen = "angin", peran = "serang", bentuk = "slash", jarak = 95, laju = 95, lama = 95 / 95, lebar = 15, tinggi = 5, luka = 7, status = {}, kelas = "R" },
	["angin:tahan"] = { nama = "Pelindung Angin", elemen = "angin", peran = "tahan", bentuk = "tembok", jarak = 6, laju = 0, lama = 5, lebar = 15, tinggi = 10, luka = 0, belok = true, status = {}, kelas = "S" },
	["angin:area"] = { nama = "Tornado", elemen = "angin", peran = "area", bentuk = "tornado", jarak = 72, laju = 16, lama = 4.5, r = 10, tinggi = 28, luka = 0, detak = { 0.5, 1, 7 }, status = { { "Tertarik", 0.5 } }, kelas = "S" },
	["angin:gerak"] = { nama = "Terbang", elemen = "angin", peran = "gerak", bentuk = "terjang", jarak = 0, laju = 42, lama = 4.5, r = 3, luka = 0, bebas = true, status = {}, kelas = "S" },

	["es:serang"] = { nama = "Tombak Es", elemen = "es", peran = "serang", bentuk = "bola", jarak = 130, laju = 115, lama = 130 / 115, r = 1, ledak = 3.5, luka = 7, status = { { "Lambat", 1.5 } }, kelas = "R" },
	["es:tahan"] = { nama = "Dinding Es", elemen = "es", peran = "tahan", bentuk = "tembok", jarak = 22, laju = 0, lama = 6, lebar = 18, tinggi = 10, luka = 0, akhir = 4, ledak = 4, tahan = 30, status = {}, kelas = "S" },
	["es:area"] = { nama = "Duri Es", elemen = "es", peran = "area", bentuk = "lantai", jarak = 80, laju = 0, lama = 1.6, tunda = 0.6, r = 14, luka = 7, status = { { "Lambat", 1.5 } }, kelas = "S" },
	["es:gerak"] = { nama = "Seluncur Es", elemen = "es", peran = "gerak", bentuk = "terjang", jarak = 65, laju = 50, lama = 65 / 50, r = 3, luka = 2, status = { { "Licin", 1 } }, kelas = "R" },
}
Data.SKILL = T

-- Tiang api meletus dari tanah, lalu berdiri menutup pandangan
T["api:puncak"] = { nama = "Pilar Api", elemen = "api", peran = "puncak", bentuk = "tugu", jarak = 80, laju = 0, lama = 3.6, tunda = 0.6, r = 5.5, tinggi = 30, luka = 8, status = { { "Terangkat", 0.8, 44 } }, kelas = "S" }
-- Ujung cambuk dua kali lebih sakit daripada pangkalnya
T["api:silang"] = { nama = "Cambuk Bara", elemen = "api", peran = "silang", bentuk = "kipas", jarak = 26, laju = 150, lama = 0.5, sudut = 34, ujung = 2, tinggi = 7, luka = 3.5, status = { { "Terbakar", 3, 1 } }, kelas = "R" }
-- Kolom angin yang melempar siapa pun ke atas, kawan juga
T["angin:puncak"] = { nama = "Angin Naik", elemen = "angin", peran = "puncak", bentuk = "lantai", jarak = 80, laju = 0, lama = 5.5, tunda = 0.4, r = 8, tinggi = 26, luka = 0, angkat = 74, status = {}, kelas = "S" }
-- Pergi, lalu kembali dari belakang musuh
T["angin:silang"] = { nama = "Tebas Ganda", elemen = "angin", peran = "silang", bentuk = "slash", jarak = 48, laju = 88, lama = 96 / 88, lebar = 13, tinggi = 5, pulang = true, luka = 3.5, status = {}, kelas = "R" }
-- Barisan taring yang merambat ke arah musuh
T["es:puncak"] = { nama = "Taring Es", elemen = "es", peran = "puncak", bentuk = "gelombang", jarak = 66, laju = 60, lama = 66 / 60, lebar = 6, tinggi = 4, luka = 8, status = { { "Terangkat", 0.8, 40 } }, kelas = "S" }
-- Kena tiga kali berturut-turut, musuh membeku
T["es:silang"] = { nama = "Sabit Beku", elemen = "es", peran = "silang", bentuk = "kipas", jarak = 20, laju = 130, lama = 0.45, sudut = 62, tinggi = 7, luka = 6, status = { { "Lambat", 1.5 } }, kelas = "R" }
Data.SABIT_BEKU = { 3, 8 } -- berapa kali kena, dalam berapa detik

-- Kerangka combo dua elemen per bentuk. Total lukanya 19; kalau combonya membakar, 6 di antaranya datang dari Terbakar.
Data.BAKAR_COMBO = 6
Data.COMBO2 = {
	slash = { jarak = 125, laju = 85, lama = 125 / 85, lebar = 24, tinggi = 11, luka = 19, status = {} },
	bola = { jarak = 130, laju = 80, lama = 130 / 80, r = 2.6, ledak = 12, luka = 19, status = {} },
	tornado = { jarak = 77, laju = 14, lama = 5.5, r = 14, tinggi = 36, ledak = 15, luka = 0, detak = { 0.9, 2, 5 }, akhir = 9, status = { { "Tertarik", 0.6 } } },
	tembok = { jarak = 30, laju = 0, lama = 7, lebar = 26, tinggi = 12, ledak = 7, luka = 10, akhir = 9, tahan = 60, status = {} },
	lantai = { jarak = 80, laju = 0, lama = 5, tunda = 0.4, r = 18, luka = 0, detak = { 0.8, 2, 5 }, akhir = 9, ledak = 18, status = {} },
	terjang = { jarak = 50, laju = 95, lama = 50 / 95, r = 5, ledak = 11, luka = 10, akhir = 9, status = { { "Terpental", 0.3 } } },
	-- ombak setinggi orang yang menyapu lurus
	gelombang = { jarak = 66, laju = 44, lama = 66 / 44, lebar = 30, tinggi = 9, luka = 19, status = {} },
	-- menyebar dari satu titik; makin dekat makin sakit
	kipas = { jarak = 50, laju = 75, lama = 50 / 75 + 0.25, sudut = 32, dekat = 0.4, tinggi = 9, luka = 19, status = {} },
	-- meledak di tempat bendanya berdiri
	letus = { jarak = 0, laju = 0, lama = 1.4, tunda = 0.2, r = 14, tinggi = 12, luka = 19, status = {} },
} :: { [string]: any }

Data.STATUS = {
	Terbakar = "Terbakar",
	Lambat = "Lambat",
	Beku = "Beku",
	Licin = "Licin",
	Tertarik = "Tertarik",
	Terpental = "Terpental",
	Retak = "Retak",
	Terangkat = "Terangkat",
	Kabur = "Kabur",
	Basah = "Basah",
	Gesit = "Gesit",
	Perisai = "Perisai",
}

Data.PETARUNG = { DARAH = 100, R = 1.6, TINGGI = 5.2 } -- badan pemain dan bot

Data.ATURAN = {
	JENDELA = 1.2, -- waktu menambah elemen
	GAMBAR = 1.7, -- waktu menggambar elemen berikutnya, dihitung sejak elemennya dipilih
	CAST_MIN = { 0.4, 0.9, 1.8 },
	SEGERA = 0.7, -- skill yang akan berdiri tidak menunggu elemen lain
	KELAS = { R = 4, S = 6 }, -- isi ulang satu skill
	ISI_ULANG = { [2] = 6, [3] = 8 }, -- isi ulang racikan
	MAKS_ELEMEN = 3, -- empat dan lima elemen menyusul
	MAKS_BERDIRI = 3, -- benda berdiri per pemain
	SEGEL = 0.7, -- detik benda lawan belum bisa dipakai combo
	GEMA = { arena = 15, racik = { [2] = 10, [3] = 20 }, maks = 100 }, -- tenaga untuk mantra Bintang dan racikan besar
	LUKA_ARENA = 18,
	LUKA_RACIK = 19,
	MAKS_KONTROL = 1.5,
	KEBAL_KONTROL = 4,
	RETAK = 1.25,
	-- toleransi sampainya sentuhan lewat jaringan
	TOLERANSI = 0.15,
}

function Data.kunci(elemen: string, peran: string): string
	return elemen .. ":" .. peran
end

return Data
