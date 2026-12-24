--!strict
-- Angka dan sifat skill. Asalnya rancangan "Rancangan skill elemen dan combo"; semuanya titik awal, belum diseimbangkan.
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
	["api:serang"] = { nama = "Bola Api", elemen = "api", peran = "serang", bentuk = "bola", jarak = 70, laju = 60, lama = 70 / 60, r = 1.5, ledak = 5, luka = 4, status = { { "Terbakar", 3, 1 } } },
	["api:tahan"] = { nama = "Tembok Api", elemen = "api", peran = "tahan", bentuk = "tembok", jarak = 20, laju = 0, lama = 6, lebar = 16, tinggi = 9, luka = 2, status = { { "Terbakar", 3, 1 } } },
	["api:area"] = { nama = "Hujan Api", elemen = "api", peran = "area", bentuk = "lantai", jarak = 45, laju = 0, lama = 3.6, tunda = 0.6, r = 11, luka = 0, detak = { 0.45, 1, 7 }, status = { { "Terbakar", 1, 1 } } },
	["api:gerak"] = { nama = "Lompatan Api", elemen = "api", peran = "gerak", bentuk = "terjang", jarak = 28, laju = 70, lama = 0.4, r = 3, ledak = 6, luka = 3, status = { { "Terpental", 0.3 } } },

	["angin:serang"] = { nama = "Slash Angin", elemen = "angin", peran = "serang", bentuk = "slash", jarak = 60, laju = 75, lama = 60 / 75, lebar = 12, tinggi = 4, luka = 7, status = {} },
	["angin:tahan"] = { nama = "Pelindung Angin", elemen = "angin", peran = "tahan", bentuk = "tembok", jarak = 6, laju = 0, lama = 5, lebar = 12, tinggi = 9, luka = 0, belok = true, status = {} },
	["angin:area"] = { nama = "Tornado", elemen = "angin", peran = "area", bentuk = "tornado", jarak = 40, laju = 10, lama = 4, r = 8, tinggi = 24, luka = 0, detak = { 0.5, 1, 7 }, status = { { "Tertarik", 0.5 } } },
	["angin:gerak"] = { nama = "Terbang", elemen = "angin", peran = "gerak", bentuk = "terjang", jarak = 0, laju = 32, lama = 4, r = 3, luka = 0, bebas = true, status = {} },

	["es:serang"] = { nama = "Tombak Es", elemen = "es", peran = "serang", bentuk = "bola", jarak = 80, laju = 85, lama = 80 / 85, r = 1, ledak = 2.5, luka = 7, status = { { "Lambat", 1.5 } } },
	["es:tahan"] = { nama = "Dinding Es", elemen = "es", peran = "tahan", bentuk = "tembok", jarak = 15, laju = 0, lama = 6, lebar = 14, tinggi = 10, luka = 0, akhir = 4, ledak = 4, tahan = 30, status = {} },
	["es:area"] = { nama = "Duri Es", elemen = "es", peran = "area", bentuk = "lantai", jarak = 45, laju = 0, lama = 1.6, tunda = 0.6, r = 10, luka = 7, status = { { "Lambat", 1.5 } } },
	["es:gerak"] = { nama = "Seluncur Es", elemen = "es", peran = "gerak", bentuk = "terjang", jarak = 45, laju = 40, lama = 45 / 40, r = 3, luka = 2, status = { { "Licin", 1 } } },
}
Data.SKILL = T

-- Kerangka combo dua elemen per bentuk. Total lukanya 19; kalau combonya membakar, 6 di antaranya datang dari Terbakar.
Data.BAKAR_COMBO = 6
Data.COMBO2 = {
	slash = { jarak = 90, laju = 65, lama = 90 / 65, lebar = 18, tinggi = 9, luka = 19, status = {} },
	bola = { jarak = 80, laju = 60, lama = 80 / 60, r = 2, ledak = 8, luka = 19, status = {} },
	tornado = { jarak = 50, laju = 10, lama = 5, r = 11, tinggi = 30, ledak = 11, luka = 0, detak = { 0.9, 2, 5 }, akhir = 9, status = { { "Tertarik", 0.6 } } },
	tembok = { jarak = 20, laju = 0, lama = 7, lebar = 20, tinggi = 11, ledak = 5, luka = 10, akhir = 9, tahan = 60, status = {} },
	lantai = { jarak = 45, laju = 0, lama = 5, tunda = 0.4, r = 13, luka = 0, detak = { 0.8, 2, 5 }, akhir = 9, ledak = 13, status = {} },
	terjang = { jarak = 36, laju = 72, lama = 0.5, r = 4, ledak = 8, luka = 10, akhir = 9, status = { { "Terpental", 0.3 } } },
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
