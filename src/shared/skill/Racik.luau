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
	sifat: string?, -- tambahan racikan tiga elemen: "Tajam", "Terjaga", "Luas", "Lincah"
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
		if nama == "Tertarik" and kerangka ~= "tornado" then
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
local KERANGKA_KHUSUS = { ["sapuan|es+api"] = "gelombang", ["sapuan|es+angin"] = "kipas" }
-- kerangka tiap cara racikan dua elemen
local KERANGKA_CARA = { serang = "bola", tahan = "tembok", area = "lantai", gerak = "terjang" }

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
}
local SIFAT: { [string]: (any) -> () } = {
	serang = function(a) -- Tajam: satu titik lebih sakit
		a.r, a.ledak, a.akhir = a.r * 0.75, a.ledak * 0.75, a.akhir + 8
	end,
	tahan = function(a) -- Terjaga: perisai untuk yang meracik
		a.perisai = { 15, 6 }
	end,
	area = function(a) -- Luas
		a.r, a.ledak = a.r * 1.25, a.ledak * 1.25
	end,
	gerak = function(a) -- Lincah
		a.gesit = 5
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
		local kerangka = if cara == "serang" and kunci == "angin+es" then "kipas" else KERANGKA_CARA[cara]
		local a = susun(kerangka, r.status, Data.ATURAN.LUKA_RACIK)
		local ubah = UBAH[`R.{cara}|{kunci}`]
		if ubah then
			ubah(a)
		end
		hasil = { kode = kode, nama = nama, bentuk = kerangka, elemen = table.clone(elemen), angka = a, cara = cara }
	else
		local r, t = Resep.TIGA[kunci], TIGA[kunci]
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
	if #h.elemen == 1 then
		return Data.PEMICU_KHUSUS[h.kode] or Data.PEMICU[string.match(h.kode, ":(%a+)$") or ""]
	end
	return if h.cara then Data.PEMICU[h.cara] else nil
end

-- Dua jurus bertemu di arena; "lama" lebih dulu ada. Yang berdiri jadi bahannya, yang mengenai menentukan wujudnya, dan pusaran
-- tetap pusaran. Hasil: jurus baru, dan apakah "lama" yang jadi benda berdirinya. nil kalau tidak bergabung.
function Racik.temu(lama: Hasil, baru: Hasil): (Hasil?, boolean)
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
	if #elemen == #berdiri.elemen or #elemen > Data.ATURAN.MAKS_ELEMEN then
		return nil, false
	end
	if #elemen == 2 then
		return Racik.arena(if berdiri.bentuk == "tornado" then "pusaran" else wujud, elemen[1], elemen[2]), lamaBerdiri
	end
	-- elemen ketiga: keluar sebagai racikan tiga elemen itu
	local cara = kena.cara or Data.KELUARGA[string.match(kena.kode, ":(%a+)$") or ""] or "serang"
	return Racik.tangan(cara, elemen), lamaBerdiri
end

function Racik.dariKode(kode: string): Hasil?
	local jenis, cara, isi = string.match(kode, "^(%a)%.(%a+)|([%a%+]+)$")
	if jenis and cara and isi then
		local e = string.split(isi, "+")
		return if jenis == "A" then Racik.arena(cara, e[1], e[2]) else Racik.tangan(cara, e)
	end
	return Racik.dasar(kode)
end

return Racik
