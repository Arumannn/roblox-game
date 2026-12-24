--!strict
-- Aturan combo: dari urutan skill jadi satu jurus. Dipakai server untuk memutuskan dan HP untuk pratinjau.
local Data = require(script.Parent.Data)
local Resep = require(script.Parent.Resep)

local Racik = {}

export type Bahan = { elemen: string, bentuk: string }
export type Hasil = {
	kode: string, -- "api:tahan" untuk skill dasar, "slash|api+angin" untuk combo; dari kode ini HP bisa menyusun ulang
	nama: string,
	bentuk: string,
	elemen: { string }, -- urut menurut kejadian
	angka: any,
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

-- Bentuk combo dua elemen: skill bergerak yang pertama; kalau semua diam, skill pertama.
function Racik.bentuk(bahan: { Bahan }): string
	for _, b in bahan do
		if Data.BERGERAK[b.bentuk] then
			return b.bentuk
		end
	end
	return bahan[1].bentuk
end

local function berelemen(daftar: { Bahan }): { string }
	local e = {}
	for _, b in daftar do
		table.insert(e, b.elemen)
	end
	return e
end

local STATUS = {
	Terbakar = { "Terbakar", 3, 2 },
	Retak = { "Retak", 4 },
	Tertarik = { "Tertarik", 0.6 },
	Beku = { "Beku", 1.2 },
}

-- Angka combo dari kerangka bentuknya dan status resepnya
local function angkaDua(bentuk: string, status: { string }): any
	local a = salin(Data.COMBO2[bentuk])
	a.statusAkhir = {}
	for _, nama in status do
		local s = STATUS[nama]
		if nama == "Tertarik" then
			-- hanya tornado yang menarik terus; bentuk lain cukup dengan bekunya
			if bentuk ~= "tornado" then
				continue
			end
		elseif nama == "Beku" and a.akhir then
			-- pelan-pelan membeku: lambat dulu, beku saat pecah
			table.insert(a.status, { "Lambat", 1.5 })
			table.insert(a.statusAkhir, s)
			continue
		elseif nama == "Terbakar" then
			local sisa = Data.BAKAR_COMBO
			if a.akhir then
				a.akhir -= sisa
			else
				a.luka -= sisa
			end
			if bentuk == "slash" then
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

-- Jurus tiga elemen dirancang satu per satu.
local TIGA: { [string]: any } = {
	["angin+api+es"] = {
		bentuk = "tornado",
		angka = {
			jarak = 80, laju = 10, lama = 6, r = 24, tinggi = 58, ledak = 24, luka = 0,
			detak = { 0.95, 3, 6 }, akhir = 15,
			status = { { "Tertarik", 0.6 }, { "Terbakar", 1, 0 } }, statusAkhir = { { "Beku", 1.2 } },
		},
	},
}

function Racik.dasar(kunci: string): Hasil?
	local s = Data.SKILL[kunci]
	if not s then
		return nil
	end
	return { kode = kunci, nama = s.nama, bentuk = s.bentuk, elemen = { s.elemen }, angka = s }
end

local simpanan: { [string]: Hasil } = {}

function Racik.combo(bentuk: string, elemen: { string }): Hasil?
	local kode = bentuk .. "|" .. table.concat(elemen, "+")
	if simpanan[kode] then
		return simpanan[kode]
	end
	local kunci = Racik.kunci(elemen)
	local r = Resep[kunci]
	if not r then
		return nil
	end
	local hasil: Hasil
	if r.jumlah == 2 then
		local nama = r.versi and r.versi[bentuk]
		if not nama then
			return nil
		end
		hasil = { kode = kode, nama = nama, bentuk = bentuk, elemen = table.clone(elemen), angka = angkaDua(bentuk, r.status) }
	else
		local t = TIGA[kunci]
		if not t then
			return nil
		end
		hasil = { kode = t.bentuk .. "|" .. table.concat(elemen, "+"), nama = r.nama, bentuk = t.bentuk, elemen = table.clone(elemen), angka = t.angka }
	end
	simpanan[kode] = hasil
	return hasil
end

-- Dari bahan berurutan (satu sampai tiga elemen berbeda) jadi jurus; nil kalau tidak ada resepnya.
function Racik.hasil(kunciSkill: { string }): Hasil?
	if #kunciSkill == 1 then
		return Racik.dasar(kunciSkill[1])
	end
	local bahan: { Bahan } = {}
	for _, k in kunciSkill do
		local s = Data.SKILL[k]
		if not s then
			return nil
		end
		table.insert(bahan, { elemen = s.elemen, bentuk = s.bentuk })
	end
	return Racik.combo(Racik.bentuk(bahan), berelemen(bahan))
end

-- Dua jurus bertemu di dunia. "lama" sudah lebih dulu ada. nil kalau tidak ada elemen baru atau resepnya.
-- Digabung langsung dari tangan, dalam satu racikan. Skill yang tinggal di dunia (tembok, lantai, tornado) tidak bisa:
-- skill itu harus berdiri dulu di arena, lalu dikenai skill lain. Bentuk slash juga hanya lahir di arena, jadi Slash Api
-- selalu berarti Tembok Api yang ditebas Slash Angin.
function Racik.campur(kunciSkill: { string }): Hasil?
	if #kunciSkill == 1 then
		return Racik.dasar(kunciSkill[1])
	end
	local urut, slash = {}, {}
	for _, k in kunciSkill do
		local s = Data.SKILL[k]
		if not s or Data.TINGGAL[s.bentuk] then
			return nil
		end
		table.insert(if s.bentuk == "slash" then slash else urut, k)
	end
	table.move(slash, 1, #slash, #urut + 1, urut)
	return Racik.hasil(urut)
end

function Racik.temu(lama: Hasil, baru: Hasil): Hasil?
	local elemen, ada = table.clone(lama.elemen), {}
	for _, e in elemen do
		ada[e] = true
	end
	local tambah = false
	for _, e in baru.elemen do
		if not ada[e] then
			table.insert(elemen, e)
			tambah = true
		end
	end
	if not tambah or #elemen > Data.ATURAN.MAKS_ELEMEN then
		return nil
	end
	local bentuk = if Data.BERGERAK[lama.bentuk] or not Data.BERGERAK[baru.bentuk] then lama.bentuk else baru.bentuk
	return Racik.combo(bentuk, elemen)
end

function Racik.dariKode(kode: string): Hasil?
	local bentuk, elemen = string.match(kode, "^(%a+)|([%a%+]+)$")
	if bentuk and elemen then
		return Racik.combo(bentuk, string.split(elemen, "+"))
	end
	return Racik.dasar(kode)
end

return Racik
