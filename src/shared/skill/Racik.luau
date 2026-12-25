--!strict
-- Aturan combo. Combo arena: benda yang berdiri dikenai skill elemen lain. Racikan: beberapa elemen dilukis beruntun di tangan. Dipakai server untuk memutuskan dan HP untuk pratinjau.
local Data = require(script.Parent.Data)
local Resep = require(script.Parent.Resep)

local Racik = {}

export type Hasil = {
	-- "api:tahan" skill dasar, "A.sapuan|api+angin" combo arena (berdiri+pemicu), "R.serang|es+api" racikan tangan (cara menurut
	-- simbol terakhir); dari kode ini HP bisa menyusun ulang jurusnya
	kode: string,
	nama: string,
	bentuk: string,
	elemen: { string }, -- urut menurut kejadian
	angka: any,
	cara: string?, -- keluarga simbol pemicunya, dipakai saat jurus ini mengenai benda lain
	pemicu: string?, -- untuk yang ditinggalkan jurus lain
	sifat: string?, -- tambahan racikan tiga elemen: "Tajam", "Terjaga", "Luas", "Lincah", "Berbagi"
}

local function salin(t: any): any
	if type(t) ~= "table" then
		return t
	end
	local u = {}
	for k, v in t do
		u[k] = salin(v)
	end
	return u
end

function Racik.kunci(elemen: { string }): string
	local urut = table.clone(elemen)
	table.sort(urut)
	return table.concat(urut, "+")
end

-- { nama, detik, kuat }
local STATUS: { [string]: { any } } = {
	Terbakar = { "Terbakar", 3, 2 },
	Retak = { "Retak", 4 },
	Tertarik = { "Tertarik", 0.6 },
	Beku = { "Beku", 1.2 },
	Lambat = { "Lambat", 1.5 },
	Terpental = { "Terpental", 0.3 },
	Basah = { "Basah", 4 },
	Kabur = { "Kabur", 1.5 },
	Tersetrum = { "Tersetrum", 0.6 },
	Terikat = { "Terikat", 2, 6 }, -- kuat = sejauh apa masih boleh bergerak dari tempatnya terikat
	Terangkat = { "Terangkat", 0.8, 46 },
	Licin = { "Licin", 1.5 },
}

-- Angka combo dari kerangka bentuknya, status resepnya, dan jumlah lukanya
local function susun(kerangka: string, status: { string }, luka: number): any
	local a = salin(Data.COMBO2[kerangka])
	a.statusAkhir = {}
	local kurang = 19 - luka -- kerangkanya ditulis untuk 19 luka
	if a.akhir then
		a.akhir -= kurang
	else
		a.luka -= kurang
	end
	for _, nama in status do
		local s = STATUS[nama]
		if not s then
			continue -- Perisai untuk yang meracik, bukan untuk yang kena
		elseif nama == "Tertarik" and kerangka ~= "tornado" then
			-- hanya tornado yang menarik terus; bentuk lain cukup dengan status lainnya
			continue
		elseif nama == "Beku" and a.akhir then
			-- pelan-pelan membeku: lambat dulu, beku saat pecah
			table.insert(a.status, STATUS.Lambat)
			table.insert(a.statusAkhir, s)
			continue
		elseif nama == "Terbakar" then
			local sisa = Data.BAKAR_COMBO
			if a.akhir then
				a.akhir -= sisa
			elseif a.luka > 0 then
				a.luka -= sisa
			end
			if kerangka == "slash" then
				a.jejak = true
			end
		end
		if a.akhir and nama == "Retak" then
			table.insert(a.statusAkhir, s)
		end
		local ada = false
		for _, x in a.status do
			ada = ada or x[1] == nama
		end
		if not ada then
			table.insert(a.status, s)
		end
	end
	return a
end

-- kerangka tiap wujud combo arena
local KERANGKA = { sapuan = "slash", ledakan = "letus", terjang = "terjang", pusaran = "tornado" }
local KERANGKA_KHUSUS = {
	["sapuan|es+api"] = "gelombang", ["sapuan|es+angin"] = "kipas", ["sapuan|api+tanah"] = "bola", ["sapuan|es+petir"] = "rantai", ["sapuan|es+tanah"] = "bola",
	["sapuan|tanah+angin"] = "kipas", ["ledakan|tanah+es"] = "tembok", ["ledakan|tanah+petir"] = "tembok",
}
-- kerangka tiap cara racikan dua elemen
local KERANGKA_CARA = { serang = "bola", tahan = "tembok", area = "lantai", gerak = "terjang", bantu = "tongkat" }
local KERANGKA_RACIK = {
	["serang|angin+es"] = "kipas", ["tahan|api+petir"] = "tugu", ["tahan|es+tanah"] = "kubah", ["serang|angin+petir"] = "slash", ["tahan|angin+petir"] = "kubah",
	["area|angin+petir"] = "awan", ["tahan|angin+tanah"] = "badan", ["tahan|petir+tanah"] = "tugu",
}

-- Yang tidak cukup dengan kerangkanya. fn mengubah angkanya di tempat.
local UBAH: { [string]: (any) -> () } = {
	-- uap yang mengepul lama: menutup pandangan dan melukai pelan
	["A.ledakan|api+es"] = function(a)
		a.r, a.lama, a.tunda, a.luka, a.detak, a.status = 17, 6, 0.3, 0, { 0.6, 2, 9 }, { { "Kabur", 1.2 } }
	end,
	-- roda yang menggelinding di tanah dan berbelok ke musuh
	["R.serang|angin+api"] = function(a)
		a.jarak, a.laju, a.lama, a.r, a.ledak, a.guling, a.kejar = 120, 46, 120 / 46, 3.4, 11, true, 1.5
	end,
	["R.tahan|angin+api"] = function(a)
		a.kawan = { "Gesit", 3 }
	end,
	["R.area|angin+api"] = function(a)
		a.tumbuh, a.r = 8, 20 -- jari-jari awalnya 8, lalu melebar
	end,
	["R.gerak|angin+api"] = function(a)
		a.bebas, a.laju, a.lama, a.luka, a.akhir, a.jatuhkan = true, 44, 3.2, 0, nil, { 0.4, 3, 6 } -- tiap 0,4 detik, 3 luka, jari-jari 6
	end,
	["R.tahan|api+es"] = function(a)
		a.cermin = true
	end,
	["R.area|api+es"] = function(a)
		a.musim = true -- bergantian membakar dan melambatkan tiap detik
	end,
	["R.gerak|api+es"] = function(a)
		a.laju, a.lama, a.jarak = 62, 62 / 62, 62
	end,
	["R.serang|angin+es"] = function(a)
		a.sudut, a.jarak, a.laju, a.lama, a.dekat = 40, 46, 62, 46 / 62 + 0.25, nil
	end,
	["R.tahan|angin+es"] = function(a)
		a.tirai = true -- peluru lawan yang lewat melambat
	end,
	["R.area|angin+es"] = function(a)
		a.status = { { "Lambat", 1.5 }, { "Licin", 1.5 } }
	end,
	["R.gerak|angin+es"] = function(a)
		a.bebas, a.laju, a.lama, a.luka, a.akhir, a.r = true, 50, 3, 19, nil, 4
	end,

	-- ---------- listrik dan tanah di arena ----------
	-- apinya menyala biru, lidah kilatnya menjangkau yang di luar ledakan
	["A.ledakan|api+petir"] = function(a)
		a.r, a.lama, a.tunda, a.luka, a.status, a.loncat = 14, 2.6, 0.25, 9, { { "Terbakar", 3, 3 }, { "Tersetrum", 0.6 } }, { 28, 9, 3 }
	end,
	-- batu meleleh, pecah, dan genangannya tinggal
	["A.sapuan|api+tanah"] = function(a)
		a.laju, a.lama, a.r, a.ledak, a.berat, a.luka, a.status, a.genang, a.nilai = 72, 3, 3, 11, 42, 12, { { "Terbakar", 3, 1 }, { "Lambat", 1.5 } }, "lava", 18
	end,
	-- tornado yang menggelap dan menyambar sekelilingnya
	["A.pusaran|angin+petir"] = function(a)
		a.detak, a.sambar, a.akhir, a.nilai = { 0.9, 1, 5 }, { 0.8, 2, 28 }, 5, 18
	end,
	-- menelan peluru lawan dan menutup pandangan
	["A.pusaran|angin+tanah"] = function(a)
		a.telan, a.r = true, 16
		a.status = { { "Tertarik", 0.6 }, { "Kabur", 1.5 } }
	end,
	-- kilat pecah jadi lima sinar di dalam kristal
	["A.sapuan|es+petir"] = function(a)
		a.cabang, a.jarak = { 5, 20 }, 74 -- banyak sinar, derajat antar sinar
	end,
	-- bongkah yang makin besar dan membawa musuh sampai menabrak
	["A.sapuan|es+tanah"] = function(a)
		a.guling, a.tumbuh, a.r, a.laju, a.lama, a.jarak, a.ledak, a.seret, a.luka, a.nilai = true, 2.6, 6.5, 46, 2.3, 106, 11, 6, 12, 18
	end,
	-- tujuh ledakan kecil beruntun
	["A.ledakan|petir+api"] = function(a)
		a.rentet, a.luka, a.status, a.r, a.lama, a.nilai = { 7, 0.15, 5, 7.5, 3 }, 0, { { "Terbakar", 3, 1 } }, 13, 2.2, 18 -- banyak, jeda, luka, jari-jari, paling banyak kena
	end,
	-- ranting kristal yang tetap tajam sesudah meledak
	["A.ledakan|petir+es"] = function(a)
		a.r, a.lama, a.sentuh = 12, 3.6, true
	end,
	["A.sapuan|petir+angin"] = function(a)
		a.lebar, a.tinggi, a.laju, a.lama, a.jarak = 22, 10, 72, 1.4, 100
	end,
	-- masuk ke tanah, lalu muncul lagi di bawah kaki lawan
	["A.ledakan|petir+tanah"] = function(a)
		a.luka, a.r, a.lama, a.susul, a.nilai = 0, 10, 2, { 60, 3, 0.75, 7, 18 }, 18 -- jangkauan, banyak, jeda, jari-jari, luka
	end,
	["A.ledakan|tanah+api"] = function(a)
		a.r, a.lama, a.tunda, a.genang = 17, 1.8, 0.45, "bara"
	end,
	-- temboknya tetap berdiri, dua sisinya berduri
	["A.ledakan|tanah+es"] = function(a)
		a.luka, a.akhir, a.tahan, a.tebal, a.padat, a.lebar = 10, 8, 90, 3.6, { { 22, 11, 3, 0 } }, 22
	end,
	-- memberondong lurus dan menghabiskan perisai
	["A.sapuan|tanah+angin"] = function(a)
		a.sudut, a.jarak, a.laju, a.lama, a.dekat, a.kikis = 15, 74, 92, 74 / 92 + 0.3, nil, true
	end,
	-- peluru lawan tersedot, lalu dilempar balik
	["A.ledakan|tanah+petir"] = function(a)
		a.magnet, a.tahan, a.status, a.padat, a.lebar, a.r = 13, 90, { { "Tersetrum", 0.5 } }, { { 20, 10, 3, 0 } }, 20, 13
	end,

	-- ---------- listrik dan tanah diracik di tangan ----------
	["R.serang|api+petir"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.ledak = 135, 1, 135, 2, 14
	end,
	["R.tahan|api+petir"] = function(a)
		a.luka, a.akhir, a.sambar, a.status, a.statusAkhir, a.nilai = 4, 3, { 1, 2, 24 }, { { "Terbakar", 3, 1 } }, { { "Kabur", 1.5 } }, 19
	end,
	-- meledak di bawah siapa pun yang bergerak
	["R.area|api+petir"] = function(a)
		a.gerakan, a.detak, a.akhir, a.status, a.statusAkhir, a.nilai, a.r = true, { 0.5, 2, 9 }, 3, { { "Terbakar", 1, 0 } }, {}, 19, 17
	end,
	["R.gerak|api+petir"] = function(a)
		a.jarak, a.laju, a.lama, a.luka, a.akhir, a.ledak, a.status = 70, 118, 70 / 118, 4, 9, 14, { { "Terbakar", 3, 2 } }
	end,
	["R.serang|api+tanah"] = function(a)
		a.berat, a.pantul, a.laju, a.lama, a.r, a.ledak, a.genang = 52, 2, 58, 4.5, 2.7, 13, "lava"
	end,
	["R.tahan|api+tanah"] = function(a)
		a.luka, a.akhir, a.detak, a.tetes, a.tahan, a.status, a.padat, a.nilai = 5, 6, { 0.9, 1, 5 }, 7, 80, { { "Terbakar", 3, 1 } }, { { 24, 9, 3, 0 } }, 19
	end,
	-- lantai lava yang mengeras jadi pijakan
	["R.area|api+tanah"] = function(a)
		a.lama, a.detak, a.akhir, a.keras, a.status, a.nilai = 7, { 0.7, 2, 6 }, nil, 4.6, { { "Terbakar", 1, 1 }, { "Lambat", 1 } }, 19
	end,
	["R.gerak|api+tanah"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.genang = 46, 1.7, 78, 5.5, "lava"
	end,
	-- setipis benang, menembus tembok dan beberapa lawan
	["R.serang|es+petir"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.ledak, a.tembus = 210, 150 / 210, 150, 0.9, 0, true
	end,
	["R.tahan|es+petir"] = function(a)
		a.prisma, a.tahan = true, 40
	end,
	["R.area|es+petir"] = function(a)
		a.gerakan, a.detak, a.akhir, a.status, a.statusAkhir, a.r = true, { 0.6, 2, 6 }, 7, { { "Licin", 1 }, { "Tersetrum", 0.5 } }, { { "Tersetrum", 0.6 } }, 18
	end,
	["R.gerak|es+petir"] = function(a)
		a.kedip, a.laju, a.lama, a.jarak, a.luka, a.akhir, a.tinggal, a.nilai = true, 200, 0.18, 36, 5, nil, "cermin", 19
	end,
	["R.serang|es+tanah"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.ledak, a.kikis, a.remuk = 96, 130 / 96, 130, 2, 9, true, true
	end,
	["R.tahan|es+tanah"] = function(a)
		a.tahan, a.r, a.luka, a.akhir, a.lama, a.status, a.jarak, a.nilai = 110, 9, 9, 10, 6, { { "Terpental", 0.3 } }, 10, 19
	end,
	["R.area|es+tanah"] = function(a)
		a.detak, a.tunda = { 0.75, 2, 5 }, 0.4
		a.status = { { "Lambat", 1.2 } }
	end,
	["R.gerak|es+tanah"] = function(a)
		a.laju, a.lama, a.jarak, a.r = 62, 1.2, 74, 5.5
	end,
	-- sabit angin, lalu kilat menyambar jalurnya
	["R.serang|angin+petir"] = function(a)
		a.luka, a.jalur, a.lebar, a.jarak, a.laju, a.lama, a.nilai = 9, { 0.45, 10, 7 }, 18, 96, 96, 1, 19 -- jeda, luka, setengah lebar
	end,
	-- yang mencoba keluar tersetrum
	["R.tahan|angin+petir"] = function(a)
		a.kurung, a.r, a.lama, a.luka, a.akhir, a.status, a.nilai = true, 12, 4, 6, 7, { { "Tersetrum", 0.6 } }, 19
	end,
	["R.gerak|angin+petir"] = function(a)
		a.kebal, a.laju, a.lama, a.jarak, a.r, a.luka, a.akhir, a.kedip = true, 88, 0.75, 66, 4.5, 12, 7, true
		a.status = { { "Tersetrum", 0.6 } }
	end,
	["R.serang|angin+tanah"] = function(a)
		a.salvo, a.luka, a.ledak, a.r, a.laju, a.lama, a.berat, a.status, a.nilai = { 3, 0.24, 1.22 }, 19 / 3, 7, 1.8, 74, 2.4, 34, { { "Terpental", 0.3 } }, 19 -- banyak, jeda, makin cepat
	end,
	["R.tahan|angin+tanah"] = function(a)
		a.perisai, a.lama, a.lontar, a.nilai = { 15, 5 }, 5, { 3, 1.2, 0.9, 60, "batu" }, 19 -- banyak, mulai, jeda, jangkauan, anaknya
	end,
	["R.area|angin+tanah"] = function(a)
		a.kikis, a.detak, a.akhir, a.r, a.lama, a.status, a.nilai = true, { 0.45, 2, 7 }, 5, 17, 3.8, { { "Lambat", 0.8 } }, 19
	end,
	["R.gerak|angin+tanah"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.kabut = 44, 2, 88, 5, { "Kabur", 1.5 }
	end,
	["R.serang|petir+tanah"] = function(a)
		a.laju, a.lama, a.jarak, a.r, a.ledak, a.status = 185, 150 / 185, 150, 2, 7, { { "Tersetrum", 0.6 }, { "Terpental", 0.3 } }
	end,
	["R.tahan|petir+tanah"] = function(a)
		a.r, a.tinggi, a.jarak, a.lama, a.ikat = 13, 15, 60, 4, true
		a.status = { { "Terikat", 2.5, 9 }, { "Tersetrum", 0.6 } }
	end,
	["R.area|petir+tanah"] = function(a)
		a.tarik, a.r, a.status = true, 18, { { "Tertarik", 1 } }
	end,
	["R.gerak|petir+tanah"] = function(a)
		a.laju, a.lama, a.jarak = 105, 0.8, 84
		a.status = { { "Tersetrum", 0.6 } }
	end,

	-- ---------- tongkat: tiga pukulan dari dekat ----------
	["R.bantu|angin+api"] = function(a)
		a.tebas = { 3, 0.38, 18, 40 } -- banyak, jeda, jangkauan, setengah sudut
	end,
	["R.bantu|api+es"] = function(a)
		a.gilir = { { { "Terbakar", 2, 1 } }, { { "Lambat", 1.5 } }, { { "Retak", 4 } } } -- status pukulan ke-1, 2, 3
	end,
	["R.bantu|api+petir"] = function(a)
		a.gilir = { { { "Kabur", 1.2 } }, { { "Kabur", 1.2 } }, { { "Kabur", 2 }, { "Terbakar", 3, 2 } } }
	end,
	["R.bantu|api+tanah"] = function(a)
		a.lubang = "lubang"
		a.status = { { "Terbakar", 2, 1 } }
	end,
	["R.bantu|angin+es"] = function(a)
		a.tebas = { 3, 0.42, 17, 44 }
		a.gilir = { { { "Lambat", 1.5 } }, { { "Lambat", 1.5 } }, { { "Beku", 1.1 } } }
	end,
	["R.bantu|es+petir"] = function(a)
		a.loncat = { 20, 3, 2 }
		a.status = {}
	end,
	["R.bantu|es+tanah"] = function(a)
		a.tebas = { 3, 0.44, 13, 60 }
		a.gilir = { { { "Lambat", 1.5 } }, { { "Lambat", 1.5 } }, { { "Beku", 1.2 } } }
	end,
	["R.bantu|angin+petir"] = function(a)
		a.gilir = { {}, {}, { { "Terangkat", 0.8, 46 }, { "Tersetrum", 0.6 } } }
		a.susulan = 5 -- luka sambaran sesudah pukulan terakhir
		a.luka -= 5
	end,
	["R.bantu|angin+tanah"] = function(a)
		a.tebas, a.kikis = { 3, 0.36, 17, 34 }, true
	end,
	["R.bantu|petir+tanah"] = function(a)
		a.tebas = { 3, 0.44, 13, 180 } -- menyetrum tanah di sekelilingnya
		a.gilir = { { { "Tersetrum", 0.5 } }, {}, { { "Terpental", 0.3 }, { "Tersetrum", 0.5 } } }
	end,
}

-- Yang ditinggalkan jurus lain di arena
local ANAK: { [string]: any } = {
	lava = { nama = "Genangan Lava", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 4, r = 8, luka = 0, detak = { 0.8, 1, 4 }, status = { { "Terbakar", 1, 0 }, { "Lambat", 0.8 } } } },
	bara = { nama = "Kawah Bara", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 3, r = 9, luka = 0, detak = { 0.8, 1, 3 }, status = { { "Terbakar", 1, 0 } } } },
	kawah = { nama = "Kawah Meteor", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 5, r = 13, luka = 0, detak = { 0.9, 2, 5 }, status = { { "Terbakar", 1, 0 } } } },
	-- cermin yang ditinggal Kedip Cermin: meledak sesaat kemudian
	cermin = { nama = "Cermin Tinggal", bentuk = "jatuh", angka = { jarak = 0, laju = 0, lama = 1.7, tunda = 0.9, r = 11, luka = 14, status = { { "Tersetrum", 0.6 } } } },
	-- lubang lava bekas pukulan Sarung Magma
	lubang = { nama = "Lubang Lava", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 2.4, r = 4.5, luka = 0, detak = { 0.6, 1, 3 }, status = { { "Terbakar", 1, 0 } } } },
	-- Bab 2
	buru = { nama = "Kilat Pemburu", bentuk = "jatuh", pemicu = "ledakan", angka = { jarak = 0, laju = 0, lama = 0.8, tunda = 0.5, r = 5, luka = 3, status = { { "Tersetrum", 0.4 } } } },
	percik = { nama = "Percik Tungku", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 70, laju = 72, lama = 1, r = 0.9, ledak = 2.6, luka = 1.5, status = { { "Terbakar", 2, 0 } } } },
	balok = { nama = "Balok Es", bentuk = "tugu", angka = { jarak = 0, laju = 0, lama = 4, r = 3.5, tinggi = 6, luka = 0, tahan = 40, padat = { { 7, 6, 5, 0 } }, status = {} } },
	pulang = { nama = "Batu Pulang", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 120, laju = 82, lama = 1.5, r = 2.2, ledak = 0, luka = 9, tembus = true, status = { { "Terpental", 0.3 } } } },
	kembali = { nama = "Pulang Kilat", bentuk = "terjang", pemicu = "terjang", angka = { jarak = 0, laju = 200, lama = 0.16, r = 3, luka = 0, kedip = true, kebal = true, gaya = "lurus", status = {} } },
	cap = { nama = "Letupan Cap", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 0.7, tunda = 0.08, r = 8, tinggi = 12, luka = 9, status = { { "Terbakar", 3, 1 }, { "Terpental", 0.3 } } } },
	-- Bab 3
	kumparan = { nama = "Kumparan", bentuk = "bola", pemicu = "ledakan", angka = { jarak = 110, laju = 78, lama = 1.5, r = 3.2, ledak = 9, luka = 13, status = { { "Tersetrum", 0.6 } } } },
	bilahangin = { nama = "Tiga Bilah", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 100, laju = 118, lama = 0.9, r = 1.3, ledak = 1.8, kejar = 4, luka = 3, status = {} } },
	tendang = { nama = "Batu Pijak", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 90, laju = 84, lama = 1.1, r = 2.3, ledak = 5, luka = 4, status = { { "Terpental", 0.3 } } } },
	bentengmaju = { nama = "Benteng Api", bentuk = "tembok", angka = { jarak = 0, laju = 8, lama = 5, lebar = 21, tinggi = 8, luka = 4, status = { { "Terbakar", 3, 1 } } } },
	bomwaktu = { nama = "Bom Waktu", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 1, tunda = 0.05, r = 11, tinggi = 14, luka = 12, status = { { "Terbakar", 3, 1 }, { "Terpental", 0.3 } } } },
	-- Bab 4
	ledaksumbu = { nama = "Sumbu Api", bentuk = "lantai", angka = { jarak = 0, laju = 0, lama = 0.9, tunda = 0.05, r = 9, tinggi = 12, luka = 8, status = { { "Terbakar", 3, 1 }, { "Terpental", 0.3 } } } },
	-- Bab 5
	mahkota = { nama = "Bara Mahkota", bentuk = "bola", angka = { jarak = 95, laju = 78, lama = 1.2, r = 0.9, ledak = 2, kejar = 4, luka = 1.25, status = { { "Terbakar", 2, 0 } } } },
	bulu = { nama = "Bulu Angin", bentuk = "bola", angka = { jarak = 100, laju = 95, lama = 1.05, r = 0.9, ledak = 1.8, kejar = 5, luka = 2, status = {} } },
	kristalputar = { nama = "Kristal Mengitar", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 100, laju = 108, lama = 0.93, r = 1, ledak = 1.8, kejar = 2.5, luka = 1.7, status = { { "Lambat", 1 } } } },
	tembokgempa = { nama = "Tembok Gempa", bentuk = "tembok", angka = { jarak = 0, laju = 0, lama = 4.5, lebar = 11, tinggi = 9, luka = 0, tahan = 50, padat = { { 11, 9, 3, 0 } }, status = {} } },
	-- bilah besi yang dilepas Badai Besi
	bilah = { nama = "Bilah Besi", bentuk = "bola", pemicu = "sapuan", angka = { jarak = 90, laju = 105, lama = 0.9, r = 1.3, ledak = 2.5, luka = 34 / 8, status = {} } },
	-- batu yang dilepas Batu Melayang
	batu = { nama = "Batu Lontar", bentuk = "bola", angka = { jarak = 90, laju = 88, lama = 1.1, r = 1.8, ledak = 5, luka = 19 / 3, status = { { "Terpental", 0.3 } } } },
}

-- Jurus tiga elemen dirancang satu per satu.
local TIGA: { [string]: any } = {
	["angin+api+es"] = {
		bentuk = "tornado",
		angka = {
			jarak = 80, laju = 10, lama = 6, r = 24, tinggi = 58, ledak = 24, luka = 0,
			detak = { 0.95, 3, 6 }, akhir = 16,
			status = { { "Tertarik", 0.6 }, { "Terbakar", 1, 0 } }, statusAkhir = { { "Beku", 1.2 } },
		},
	},
	["angin+api+tanah"] = {
		bentuk = "jatuh",
		angka = {
			jarak = 85, laju = 0, lama = 3, tunda = 1.35, r = 19, ledak = 19, luka = 34, genang = "kawah", remuk = true,
			status = { { "Terpental", 0.3 }, { "Terbakar", 2, 0 } },
		},
	},
}
-- tiga elemen, bagian kedua. persegi = { panjang, lebar } mulai dari asalnya ke arah bidikan
TIGA["angin+api+petir"] = { bentuk = "badan", angka = { jarak = 0, laju = 0, lama = 2.9, r = 3, tinggi = 14, luka = 34 / 6, tebas = { 6, 0.42, 30, 66 }, nilai = 34, status = { { "Terbakar", 2, 0 }, { "Tersetrum", 0.5 } } } }
TIGA["api+es+tanah"] = { bentuk = "lantai", angka = { jarak = 75, laju = 0, lama = 2.1, tunda = 0.6, r = 17, tinggi = 10, luka = 19, akhir = 12, ledak = 20, status = { { "Retak", 4 } }, statusAkhir = {}, nilai = 34 } }
TIGA["api+es+petir"] = { bentuk = "jatuh", angka = { jarak = 0, laju = 0, lama = 1.7, tunda = 0.85, r = 3, persegi = { 150, 4.5 }, luka = 34, status = { { "Retak", 4 } } } }
TIGA["api+petir+tanah"] = { bentuk = "lantai", angka = { jarak = 45, laju = 0, lama = 2.6, r = 18, tinggi = 12, luka = 0, pukul = { { 0.7, 9, 8 }, { 1.35, 13.5, 11 }, { 2, 18, 15 } }, nilai = 34, status = { { "Retak", 4 }, { "Terangkat", 0.8, 44 } } } }
TIGA["angin+es+tanah"] = { bentuk = "bola", angka = { jarak = 130, laju = 62, lama = 130 / 62, r = 3.2, ledak = 0, luka = 34, tembus = true, remuk = true, kikis = true, status = { { "Retak", 4 } } } }
TIGA["angin+es+petir"] = { bentuk = "lantai", angka = { jarak = 85, laju = 0, lama = 4.4, tunda = 0.5, r = 27, tinggi = 14, luka = 0, detak = { 0.3, 2.85, 12 }, nilai = 34, status = { { "Tersetrum", 0.4 }, { "Lambat", 1 } } } }
TIGA["angin+petir+tanah"] = { bentuk = "badan", angka = { jarak = 0, laju = 0, lama = 5, r = 3, luka = 0, perisai = { 20, 5 }, serap = 10, lontar = { 8, 1, 0.42, 75, "bilah" }, nilai = 34, status = {} } }
TIGA["es+petir+tanah"] = { bentuk = "tugu", angka = { jarak = 60, laju = 0, lama = 4.8, tunda = 0.5, r = 4, tinggi = 12, luka = 0, kutub = { 11, 20, 0.8, 34 / 5, 5 }, nilai = 34, status = { { "Tersetrum", 0.4 } } } } -- setengah jarak tugu, jangkauan, tiap, luka, berapa kali

-- Empat dan lima elemen: jurus sebesar arena, dibayar dengan Gema, dan tidak bergabung dengan apa pun lagi.
TIGA["angin+api+es+tanah"] = { bentuk = "jatuh", angka = { jarak = 85, laju = 0, lama = 4.2, tunda = 1.9, r = 15, luka = 22, remuk = true, belah = { jeda = 1, geser = 16, r = 18, luka = 24 }, nilai = 46, status = { { "Terpental", 0.3 } } } }
TIGA["angin+api+petir+tanah"] = { bentuk = "badan", angka = { jarak = 0, laju = 0, lama = 6.4, r = 3, luka = 0, hujan = { banyak = 12, mulai = 1, jeda = 0.38, tunda = 0.95, r = 8, luka = 9.2, maks = 5, pola = "tuju", sebar = 13 }, nilai = 46, status = { { "Terpental", 0.3 }, { "Terbakar", 2, 0 } } } }
TIGA["angin+api+es+petir"] = { bentuk = "penjaga", angka = { jarak = 75, laju = 20, lama = 5.4, tunda = 0.9, r = 6, tinggi = 90, luka = 0, kemudi = 0, tiang = { tiap = 0.4, luka = 5.1, kali = 9 }, nilai = 46, status = { { "Terbakar", 1, 0 }, { "Tersetrum", 0.3 } } } }
TIGA["angin+es+petir+tanah"] = { bentuk = "lantai", angka = { jarak = 80, laju = 0, lama = 4.8, tunda = 0.4, r = 26, tinggi = 14, luka = 0, pedang = { gelombang = 5, isi = 9, mulai = 1.3, jeda = 0.6, r = 5.6, luka = 9.2, sebar = 25 }, nilai = 46, status = { { "Retak", 4 }, { "Lambat", 1 } } } }
TIGA["api+es+petir+tanah"] = { bentuk = "badan", angka = { jarak = 0, laju = 0, lama = 8.4, r = 5, luka = 0, perisai = { 30, 8.4 }, tunggang = { tiap = 1.55, mulai = 1.2, kali = 5, luka = 11.5, r = 11, jauh = 10 }, nilai = 46, status = { { "Terangkat", 0.8, 44 } } } }
TIGA["angin+api+es+petir+tanah"] = { bentuk = "badan", angka = { jarak = 0, laju = 0, lama = 8, r = 3, luka = 0, lindung = { 25, 7.5 }, hujan = { banyak = 22, mulai = 1.3, jeda = 0.24, tunda = 0.9, r = 8, luka = 8.7, maks = 5, pola = "arena", sebar = 60, puncak = { r = 18, luka = 14.5 } }, nilai = 58, status = { { "Terpental", 0.3 }, { "Terbakar", 2, 0 } } } }
for kunci, x in TIGA do
	if #string.split(kunci, "+") > 3 then
		x.angka.utuh = true
	end
end

-- Sifat dari simbol terakhir, berlaku untuk jurus apa pun
local function kali(a: any, k: number, nama: { string })
	for _, n in nama do
		if a[n] then
			a[n] *= k
		end
	end
end
local SIFAT: { [string]: (any) -> () } = {
	serang = function(a) -- Tajam: satu titik lebih sakit
		kali(a, if a.persegi or a.tebas then 1 else 0.75, { "r", "ledak" })
		if a.tebas then
			a.luka += 8 / a.tebas[1]
		elseif a.akhir then
			a.akhir += 8
		elseif a.luka > 0 then
			a.luka += 8
		elseif a.detak then
			a.detak[2] += 8 / a.detak[3]
		elseif a.pukul then
			for _, p in a.pukul do
				p[2] *= 0.75
			end
			a.pukul[#a.pukul][3] += 8
		elseif a.kutub then
			a.kutub[4] += 8 / a.kutub[5]
		end
		local b = a.hujan or a.tiang or a.pedang or a.tunggang or a.belah
		if b then
			b.luka += 8 / (b.maks or b.kali or b.gelombang or 1)
			if b.r then
				b.r *= 0.85
			end
			if a.belah then
				a.luka -= 8 -- tambahannya sudah di belahannya
			end
		end
	end,
	tahan = function(a) -- Terjaga: perisai untuk yang meracik
		a.perisai = { 15 + (if a.perisai then a.perisai[1] else 0), 6 }
	end,
	area = function(a) -- Luas
		kali(a, 1.25, { "r", "ledak", "serap" })
		if a.persegi then
			a.persegi[2] *= 1.4
		elseif a.tebas then
			a.tebas[3] *= 1.25
		elseif a.pukul then
			for _, p in a.pukul do
				p[2] *= 1.25
			end
		elseif a.kutub then
			a.kutub[2] *= 1.25
		end
		kali(a.hujan or a.pedang or a.tunggang or a.belah or {}, 1.25, { "r", "sebar", "geser" })
	end,
	gerak = function(a) -- Lincah
		a.gesit = 5
	end,
	bantu = function(a) -- Berbagi: yang meracik dan kawannya pulih sedikit
		a.bagi = 8
	end,
}

function Racik.dasar(kunci: string): Hasil?
	local s = Data.SKILL[kunci]
	if not s then
		return nil
	end
	return { kode = kunci, nama = s.nama, bentuk = s.bentuk, elemen = { s.elemen }, angka = s }
end

local simpanan: { [string]: Hasil } = {}

function Racik.arena(wujud: string, berdiri: string, pemicu: string): Hasil?
	local pasangan = berdiri .. "+" .. pemicu
	local kode = `A.{wujud}|{pasangan}`
	if simpanan[kode] then
		return simpanan[kode]
	end
	local r = Resep.ARENA[pasangan]
	local nama = r and r.wujud[wujud]
	if not nama then
		return nil
	end
	local kerangka = KERANGKA_KHUSUS[wujud .. "|" .. pasangan] or KERANGKA[wujud]
	local a = susun(kerangka, r.status, Data.ATURAN.LUKA_ARENA)
	if UBAH[kode] then
		UBAH[kode](a)
	end
	simpanan[kode] = { kode = kode, nama = nama, bentuk = if kerangka == "letus" then "lantai" else kerangka, elemen = { berdiri, pemicu }, angka = a }
	return simpanan[kode]
end

-- cara = keluarga simbol terakhir; elemen urut menurut dilukisnya
function Racik.tangan(cara: string, elemen: { string }): Hasil?
	local kode = `R.{cara}|{table.concat(elemen, "+")}`
	if simpanan[kode] then
		return simpanan[kode]
	end
	local kunci = Racik.kunci(elemen)
	local hasil: Hasil
	if #elemen == 2 then
		local r = Resep.DUA[kunci]
		local nama = r and r.cara[cara]
		if not nama then
			return nil
		end
		local kerangka = KERANGKA_RACIK[cara .. "|" .. kunci] or KERANGKA_CARA[cara]
		local a = susun(kerangka, r.status, Data.ATURAN.LUKA_RACIK)
		local ubah = UBAH[`R.{cara}|{kunci}`]
		if ubah then
			ubah(a)
		end
		if a.tebas then
			a.luka /= a.tebas[1]
		end
		hasil = { kode = kode, nama = nama, bentuk = if kerangka == "tongkat" then "badan" else kerangka, elemen = table.clone(elemen), angka = a, cara = cara }
	else
		local r, t = Resep.TIGA[kunci] or Resep.BESAR[kunci], TIGA[kunci]
		if not r or not t or not SIFAT[cara] then
			return nil
		end
		local a = salin(t.angka)
		SIFAT[cara](a)
		hasil = { kode = kode, nama = r.nama, bentuk = t.bentuk, elemen = table.clone(elemen), angka = a, cara = cara, sifat = Resep.CARA_TIGA[cara] }
	end
	simpanan[kode] = hasil
	return hasil
end

-- Yang ditinggalkan jurus lain: genangan lava, kawah, cermin
function Racik.anak(nama: string, elemen: { string }): Hasil
	local kode = `G.{nama}|{table.concat(elemen, "+")}`
	if not simpanan[kode] then
		local x = ANAK[nama]
		simpanan[kode] = { kode = kode, nama = x.nama, bentuk = x.bentuk, elemen = table.clone(elemen), angka = salin(x.angka), pemicu = x.pemicu }
	end
	return simpanan[kode]
end

function Racik.berdiri(hasil: Hasil): boolean
	return Data.TINGGAL[hasil.bentuk] == true
end

-- Dilukis beruntun di tangan. Skill yang berdiri (tembok, lantai, tornado, tugu) hanya boleh jadi yang terakhir: kalau di depan,
-- skill itu keluar sendiri dan berdiri di arena, lalu bisa dikenai skill berikutnya. Jadi Slash Api selalu berarti Tembok Api
-- yang ditebas angin.
function Racik.campur(kunciSkill: { string }): Hasil?
	if #kunciSkill == 1 then
		return Racik.dasar(kunciSkill[1])
	end
	local elemen, ada, cara = {}, {}, nil
	for i, k in kunciSkill do
		local s = Data.SKILL[k]
		if not s or ada[s.elemen] or (i < #kunciSkill and Data.TINGGAL[s.bentuk]) then
			return nil
		end
		ada[s.elemen] = true
		table.insert(elemen, s.elemen)
		cara = Data.KELUARGA[s.peran]
	end
	return Racik.tangan(cara, elemen)
end

-- bagaimana jurus ini memicu benda berdiri: "sapuan", "ledakan", "terjang", "pusaran", atau nil
function Racik.pemicu(h: Hasil): string?
	if h.bentuk == "tornado" then
		return "pusaran"
	end
	if h.pemicu then
		return h.pemicu
	elseif #h.elemen == 1 then
		return Data.PEMICU_KHUSUS[h.kode] or Data.PEMICU[string.match(h.kode, ":([%a%d]+)$") or ""]
	end
	return if h.cara then Data.PEMICU[h.cara] else nil
end

-- Gema yang dibayar saat jurus ini dilepas dari tangan
function Racik.harga(h: Hasil): number
	local perlu = Data.ATURAN.GEMA.perlu
	return perlu[#h.elemen] or (if #h.elemen == 1 and Data.SKILL[h.kode].kelas == "J" then perlu.bintang else 0)
end

-- Dua jurus bertemu di arena; "lama" lebih dulu ada. Yang berdiri jadi bahannya, yang mengenai menentukan wujudnya, dan pusaran
-- tetap pusaran. Hasil: jurus baru, dan apakah "lama" yang jadi benda berdirinya. nil kalau tidak bergabung.
function Racik.temu(lama: Hasil, baru: Hasil): (Hasil?, boolean)
	if lama.angka.utuh or baru.angka.utuh then
		return nil, false
	end
	local bl, bb = Racik.berdiri(lama), Racik.berdiri(baru)
	local lamaBerdiri: boolean
	if bl and bb then
		-- dua-duanya tinggal di arena: tornado yang berjalan mengenai yang diam, selain itu yang baru mengenai yang lama
		lamaBerdiri = not (lama.bentuk == "tornado" and baru.bentuk ~= "tornado")
	elseif bl or bb then
		lamaBerdiri = bl
	else
		return nil, false
	end
	local berdiri, kena = if lamaBerdiri then lama else baru, if lamaBerdiri then baru else lama
	local wujud = Racik.pemicu(kena)
	if not wujud then
		return nil, false
	end
	local elemen, ada = table.clone(berdiri.elemen), {}
	for _, e in elemen do
		ada[e] = true
	end
	for _, e in kena.elemen do
		if not ada[e] then
			table.insert(elemen, e)
		end
	end
	-- di atas tiga elemen, yang berdiri harus sudah tiga elemen dan disusul satu skill biasa: satu tembok saja tidak cukup
	if #elemen == #berdiri.elemen or #elemen > Data.ATURAN.MAKS_ELEMEN or (#elemen > 3 and #kena.elemen > 1) then
		return nil, false
	end
	if #elemen == 2 then
		return Racik.arena(if berdiri.bentuk == "tornado" then "pusaran" else wujud, elemen[1], elemen[2]), lamaBerdiri
	end
	-- elemen ketiga dan seterusnya: keluar sebagai racikan sebanyak elemen itu
	local cara = kena.cara or Data.KELUARGA[string.match(kena.kode, ":([%a%d]+)$") or ""] or "serang"
	return Racik.tangan(cara, elemen), lamaBerdiri
end

function Racik.dariKode(kode: string): Hasil?
	local jenis, cara, isi = string.match(kode, "^(%a)%.(%a+)|([%a%+]+)$")
	if jenis and cara and isi then
		local e = string.split(isi, "+")
		if jenis == "G" then
			return if ANAK[cara] then Racik.anak(cara, e) else nil
		end
		return if jenis == "A" then Racik.arena(cara, e[1], e[2]) else Racik.tangan(cara, e)
	end
	return Racik.dasar(kode)
end

return Racik
