--!strict
-- Angka dan sifat skill. Asalnya rancangan "Rancangan skill elemen dan combo"; semuanya titik awal, belum diseimbangkan.
-- Jangkauan dan laju disetel untuk arena berjari-jari 80 stud: jarak mulai dua petarung 118 stud, jalan kaki 16 stud per detik.
local Kitab = require(script.Parent.Kitab)
local Simbol = require(script.Parent.Simbol)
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
	-- sifat jurus listrik dan tanah; kodenya di server/skill/Sifat
	loncat: any?, -- { jari, luka, berapa kali }: kilatnya meloncat ke lawan berikutnya
	berat: number?, -- melengkung jatuh, stud per detik kuadrat
	pantul: number?, -- berapa kali memantul di tanah
	remuk: boolean?, -- menghancurkan dinding lawan sekali kena
	padat: any?, -- { { lebar, tinggi, tebal, mundur } }: bagian yang bisa dipijak dan menahan badan
	kedip: boolean?, -- badan hilang selama melesat
	cepat: any?, -- { elemen, detik }: tiap lawan yang kena mempercepat isi ulangnya
	nilai: number?, -- perkiraan luka seluruhnya, untuk yang lukanya tersebar
	tembus: boolean?, -- tembok yang tidak menahan peluru, atau peluru yang menembus tembok
	dorongNaik: number?, -- melempar pemiliknya ke atas
}

Data.ELEMEN = { "api", "angin", "es", "petir", "tanah" }
Data.NAMA_ELEMEN = { api = "Api", angin = "Angin", es = "Es", petir = "Listrik", tanah = "Tanah" }
-- Satu peran per simbol, dibaca dari Simbol. Enam yang pertama ada di sini, sisanya di Kitab; simbol yang skillnya belum ada dilewati.
Data.PERAN = {} :: { string }
-- simbol bertumpuk = simbol induk ditambah satu goresan; menggambarnya mengganti skill induk yang sedang disusun
Data.INDUK = {} :: { [string]: string }
-- keluarga simbol terakhir menentukan cara keluar racikan
Data.KELUARGA = {} :: { [string]: string }
-- jurus yang mengenai benda berdiri menentukan wujud combo arenanya; yang tidak ada di sini tidak memicu apa pun
Data.PEMICU = {} :: { [string]: string }
for i, x in Simbol do
	if i <= 6 or Kitab["api:" .. x.peran] then
		table.insert(Data.PERAN, x.peran)
		Data.KELUARGA[x.peran] = x.keluarga
		if x.dari then
			Data.INDUK[x.peran] = x.dari
		end
		if x.pemicu then
			Data.PEMICU[x.peran] = x.pemicu
		end
	end
end
Data.BEKAL = 6 -- simbol yang dibawa ke pertandingan
Data.BINTANG = "bintang" -- mantra terbesar: selalu ada di luar enam simbol yang dibawa, dibayar dengan Gema
Data.PEMICU_KHUSUS = { ["angin:area"] = "pusaran" }

Data.BERGERAK = { penjaga = true, slash = true, bola = true, tornado = true, terjang = true, gelombang = true, kipas = true, rantai = true }
-- yang berdiri di arena: jadi bahan combo arena, dan paling banyak tiga per pemain
Data.TINGGAL = { tembok = true, lantai = true, tornado = true, tugu = true, kubah = true, jalur = true }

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

-- Listrik: hampir seketika, meloncat, dan memutus mantra yang sedang disusun
T["petir:serang"] = { nama = "Tombak Petir", elemen = "petir", peran = "serang", bentuk = "rantai", jarak = 92, laju = 0, lama = 0.5, r = 1.3, luka = 7, loncat = { 24, 4, 1 }, status = { { "Tersetrum", 0.5 } }, kelas = "R" }
T["petir:tahan"] = { nama = "Pagar Petir", elemen = "petir", peran = "tahan", bentuk = "tembok", jarak = 32, laju = 0, lama = 4, lebar = 20, tinggi = 8, luka = 4, tembus = true, status = { { "Tersetrum", 0.6 } }, kelas = "S" }
T["petir:area"] = { nama = "Sambaran", elemen = "petir", peran = "area", bentuk = "jatuh", jarak = 85, laju = 0, lama = 1.5, tunda = 0.7, r = 7, luka = 9, status = { { "Tersetrum", 0.5 } }, kelas = "S" }
T["petir:gerak"] = { nama = "Kedip Kilat", elemen = "petir", peran = "gerak", bentuk = "terjang", jarak = 28, laju = 200, lama = 0.14, r = 3, luka = 0, kedip = true, status = {}, kelas = "R" }
T["petir:puncak"] = { nama = "Menara Petir", elemen = "petir", peran = "puncak", bentuk = "tugu", jarak = 60, laju = 0, lama = 7, tunda = 0.4, r = 7, tinggi = 13, luka = 6, status = { { "Tersetrum", 0.5 } }, kelas = "S" }
T["petir:silang"] = { nama = "Cakar Kilat", elemen = "petir", peran = "silang", bentuk = "kipas", jarak = 22, laju = 170, lama = 0.4, sudut = 46, tinggi = 7, luka = 7, cepat = { "petir", 1.2 }, status = {}, kelas = "R" }
Data.MENARA = { dekat = 16, jari = 34, bagian = 0.5, jeda = 0.8 } -- jurus listrik yang jatuh sedekat ini diulang ke lawan terdekat

-- Tanah: berat, mengubah medan, dan tinggal lama
T["tanah:serang"] = { nama = "Bola Batu", elemen = "tanah", peran = "serang", bentuk = "bola", jarak = 100, laju = 62, lama = 3.4, r = 2.1, ledak = 6, luka = 8, berat = 50, pantul = 1, status = { { "Terpental", 0.3 } }, kelas = "R" }
T["tanah:tahan"] = { nama = "Tembok Tanah", elemen = "tanah", peran = "tahan", bentuk = "tembok", jarak = 24, laju = 0, lama = 8, lebar = 20, tinggi = 10, luka = 0, tahan = 90, padat = { { 20, 10, 3, 0 }, { 14, 5, 3, 3 } }, status = {}, kelas = "S" }
T["tanah:area"] = { nama = "Hentakan Tanah", elemen = "tanah", peran = "area", bentuk = "lantai", jarak = 78, laju = 0, lama = 2, tunda = 0.45, r = 14, luka = 7, status = { { "Terangkat", 0.8, 44 } }, kelas = "S" }
T["tanah:gerak"] = { nama = "Pilar Naik", elemen = "tanah", peran = "gerak", bentuk = "tugu", jarak = 0, laju = 0, lama = 4, r = 3, tinggi = 12, luka = 0, tahan = 60, dorongNaik = 78, padat = { { 6, 12, 6, 0 } }, status = {}, kelas = "R" }
T["tanah:puncak"] = { nama = "Panggung Batu", elemen = "tanah", peran = "puncak", bentuk = "tugu", jarak = 50, laju = 0, lama = 8, tunda = 0.3, r = 8.5, tinggi = 6, luka = 0, angkat = 58, tahan = 80, padat = { { 16, 6, 16, 0 } }, status = {}, kelas = "S" }
T["tanah:silang"] = { nama = "Tinju Batu", elemen = "tanah", peran = "silang", bentuk = "kipas", jarak = 17, laju = 95, lama = 0.5, sudut = 30, tinggi = 8, luka = 9, remuk = true, status = { { "Terpental", 0.3 } }, kelas = "R" }

for kunci, x in Kitab do
	T[kunci] = x
end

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
	-- sambaran lurus yang hampir seketika
	rantai = { jarak = 100, laju = 0, lama = 0.6, r = 1.6, luka = 19, status = {} },
	-- satu benda berdiri
	tugu = { jarak = 40, laju = 0, lama = 6, tunda = 0.4, r = 9, tinggi = 14, ledak = 12, luka = 10, akhir = 9, status = {} },
	-- jatuh dari langit di titik yang ditandai
	jatuh = { jarak = 80, laju = 0, lama = 2, tunda = 0.8, r = 12, luka = 19, status = {} },
	-- mengurung satu tempat
	kubah = { jarak = 45, laju = 0, lama = 4.5, tunda = 0.3, r = 11, tinggi = 11, luka = 10, akhir = 9, ledak = 11, status = {} },
	-- tiga pukulan tongkat dari dekat; lukanya dibagi tiga
	tongkat = { jarak = 0, laju = 0, lama = 1.35, r = 3, luka = 19, tebas = { 3, 0.38, 12, 62 }, tinggi = 8, nilai = 19, status = {} },
	-- menempel di badan yang meraciknya
	badan = { jarak = 0, laju = 0, lama = 5, r = 3, luka = 0, status = {} },
	-- awan yang mengejar sambil menyambar; nilai = perkiraan luka seluruhnya
	awan = { jarak = 60, laju = 10, lama = 5, r = 9, tinggi = 20, luka = 0, kejar = 2.2, sambar = { 0.75, 3, 13 }, nilai = 19, status = {} },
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
	Tersetrum = "Tersetrum",
	Terikat = "Terikat",
	Berat = "Berat",
	Diam = "Diam",
	Pulih = "Pulih",
	Tertahan = "Tertahan",
	Melesat = "Melesat",
	Sunyi = "Sunyi", -- tidak bisa menumpuk atau meracik
	Teguh = "Teguh", -- tidak bisa didorong, luka berkurang
	Menunggang = "Menunggang", -- duduk di pundak Raksasa Penjaga
	Kukuh = "Kukuh", -- berat karena zirahnya sendiri: tidak bisa lompat
}

Data.PETARUNG = { DARAH = 100, R = 1.6, TINGGI = 5.2 } -- badan pemain dan bot

Data.ATURAN = {
	JENDELA = 1.2, -- waktu menambah elemen
	GAMBAR = 1.7, -- waktu menggambar elemen berikutnya, dihitung sejak elemennya dipilih
	CAST_MIN = { 0.4, 0.9, 1.8, 2.9, 3.9 },
	SEGERA = 0.7, -- skill yang akan berdiri tidak menunggu elemen lain
	KELAS = { R = 4, S = 6, B = 9, J = 15 }, -- isi ulang satu skill
	ISI_ULANG = { [2] = 6, [3] = 8, [4] = 11, [5] = 15 }, -- isi ulang racikan
	MAKS_ELEMEN = 5,
	BATAL_LUKA = { [3] = 20, [4] = 15, [5] = 10 }, -- luka sebanyak ini selama meracik memutus racikannya
	MAKS_BERDIRI = 3, -- benda berdiri per pemain
	SEGEL = 0.7, -- detik benda lawan belum bisa dipakai combo
	GEMA = { arena = 15, racik = { [2] = 10, [3] = 20 }, maks = 100, perlu = { bintang = 60, [4] = 60, [5] = 100 }, latihan = 12 }, -- tenaga untuk mantra Bintang dan racikan besar
	LUKA_ARENA = 18,
	LUKA_RACIK = 19,
	MAKS_KONTROL = 1.5,
	KEBAL_KONTROL = 4,
	RETAK = 1.25,
	BASAH = 1.25, -- listrik ke badan yang basah
	KEBAL_SETRUM = 2, -- mantra yang sama orangnya tidak bisa diputus terus-menerus
	-- toleransi sampainya sentuhan lewat jaringan
	TOLERANSI = 0.15,
}

function Data.kunci(elemen: string, peran: string): string
	return elemen .. ":" .. peran
end

return Data
