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
}

Data.ELEMEN = { "api", "angin", "es" }
Data.NAMA_ELEMEN = { api = "Api", angin = "Angin", es = "Es" }
Data.PERAN = { "serang", "tahan", "area", "gerak" }
Data.NAMA_PERAN = { serang = "Serang", tahan = "Tahan", area = "Area", gerak = "Gerak" }

-- skill yang bergerak menentukan bentuk combo dua elemen
Data.BERGERAK = { slash = true, bola = true, tornado = true, terjang = true }
-- yang tinggal di dunia dan bisa ditimpa skill lain
Data.TINGGAL = { tembok = true, lantai = true, tornado = true }

local T: { [string]: Skill } = {
	["api:serang"] = { nama = "Bola Api", elemen = "api", peran = "serang", bentuk = "bola", jarak = 120, laju = 85, lama = 120 / 85, r = 1.7, ledak = 7, luka = 4, status = { { "Terbakar", 3, 1 } } },
	["api:tahan"] = { nama = "Tembok Api", elemen = "api", peran = "tahan", bentuk = "tembok", jarak = 30, laju = 0, lama = 6, lebar = 20, tinggi = 10, luka = 2, status = { { "Terbakar", 3, 1 } } },
	["api:area"] = { nama = "Hujan Api", elemen = "api", peran = "area", bentuk = "lantai", jarak = 80, laju = 0, lama = 3.6, tunda = 0.6, r = 15, luka = 0, detak = { 0.45, 1, 7 }, status = { { "Terbakar", 1, 1 } } },
	["api:gerak"] = { nama = "Lompatan Api", elemen = "api", peran = "gerak", bentuk = "terjang", jarak = 40, laju = 90, lama = 40 / 90, r = 3, ledak = 8, luka = 3, status = { { "Terpental", 0.3 } } },

	["angin:serang"] = { nama = "Slash Angin", elemen = "angin", peran = "serang", bentuk = "slash", jarak = 95, laju = 95, lama = 95 / 95, lebar = 15, tinggi = 5, luka = 7, status = {} },
	["angin:tahan"] = { nama = "Pelindung Angin", elemen = "angin", peran = "tahan", bentuk = "tembok", jarak = 6, laju = 0, lama = 5, lebar = 15, tinggi = 10, luka = 0, belok = true, status = {} },
	["angin:area"] = { nama = "Tornado", elemen = "angin", peran = "area", bentuk = "tornado", jarak = 72, laju = 16, lama = 4.5, r = 10, tinggi = 28, luka = 0, detak = { 0.5, 1, 7 }, status = { { "Tertarik", 0.5 } } },
	["angin:gerak"] = { nama = "Terbang", elemen = "angin", peran = "gerak", bentuk = "terjang", jarak = 0, laju = 42, lama = 4.5, r = 3, luka = 0, bebas = true, status = {} },

	["es:serang"] = { nama = "Tombak Es", elemen = "es", peran = "serang", bentuk = "bola", jarak = 130, laju = 115, lama = 130 / 115, r = 1, ledak = 3.5, luka = 7, status = { { "Lambat", 1.5 } } },
	["es:tahan"] = { nama = "Dinding Es", elemen = "es", peran = "tahan", bentuk = "tembok", jarak = 22, laju = 0, lama = 6, lebar = 18, tinggi = 10, luka = 0, akhir = 4, ledak = 4, tahan = 30, status = {} },
	["es:area"] = { nama = "Duri Es", elemen = "es", peran = "area", bentuk = "lantai", jarak = 80, laju = 0, lama = 1.6, tunda = 0.6, r = 14, luka = 7, status = { { "Lambat", 1.5 } } },
	["es:gerak"] = { nama = "Seluncur Es", elemen = "es", peran = "gerak", bentuk = "terjang", jarak = 65, laju = 50, lama = 65 / 50, r = 3, luka = 2, status = { { "Licin", 1 } } },
}
Data.SKILL = T

-- Kerangka combo dua elemen per bentuk. Total lukanya 19; kalau combonya membakar, 6 di antaranya datang dari Terbakar.
Data.BAKAR_COMBO = 6
Data.COMBO2 = {
	slash = { jarak = 125, laju = 85, lama = 125 / 85, lebar = 24, tinggi = 11, luka = 19, status = {} },
	bola = { jarak = 130, laju = 80, lama = 130 / 80, r = 2.6, ledak = 12, luka = 19, status = {} },
	tornado = { jarak = 77, laju = 14, lama = 5.5, r = 14, tinggi = 36, ledak = 15, luka = 0, detak = { 0.9, 2, 5 }, akhir = 9, status = { { "Tertarik", 0.6 } } },
	tembok = { jarak = 30, laju = 0, lama = 7, lebar = 26, tinggi = 12, ledak = 7, luka = 10, akhir = 9, tahan = 60, status = {} },
	lantai = { jarak = 80, laju = 0, lama = 5, tunda = 0.4, r = 18, luka = 0, detak = { 0.8, 2, 5 }, akhir = 9, ledak = 18, status = {} },
	terjang = { jarak = 50, laju = 95, lama = 50 / 95, r = 5, ledak = 11, luka = 10, akhir = 9, status = { { "Terpental", 0.3 } } },
} :: { [string]: any }

Data.STATUS = {
	Terbakar = "Terbakar",
	Lambat = "Lambat",
	Beku = "Beku",
	Licin = "Licin",
	Tertarik = "Tertarik",
	Terpental = "Terpental",
	Retak = "Retak",
}

Data.PETARUNG = { DARAH = 100, R = 1.6, TINGGI = 5.2 } -- badan pemain dan bot

Data.ATURAN = {
	JENDELA = 1.2, -- waktu menambah elemen
	GAMBAR = 1.7, -- waktu menggambar elemen berikutnya, dihitung sejak elemennya dipilih
	CAST_MIN = { 0.4, 0.9, 1.8 },
	ISI_ULANG = { 5, 6, 8 },
	MAKS_ELEMEN = 3, -- empat dan lima elemen menyusul
	MAKS_AKTIF = 3,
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
