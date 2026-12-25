--!strict
-- Meracik: tekanan tombol jadi satu jurus. Waktu dan isi ulang ditentukan di sini, bukan di HP.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any

local A = Data.ATURAN
local Cast = {}
Cast.__index = Cast

-- skill yang akan berdiri di arena tidak bisa ditambah elemen lain, jadi tidak perlu menunggu
local function berdiri(kunci: string): boolean
	local s = Data.SKILL[kunci]
	return s.kelas == "J" or Data.TINGGAL[s.bentuk] == true
end

function Cast.mulai(kunci: string, elemen: string, kini: number): any
	return { skill = { kunci }, elemen = { elemen }, mulai = kini, keluar = kini + (if berdiri(kunci) then A.SEGERA else A.JENDELA), cepat = false }
end

function Cast.baru(): any
	return setmetatable({ siap = {} :: { [string]: number }, racik = nil }, Cast)
end

-- Hasil: "mulai", "tambah", "tumpuk" (simbolnya ditambah goresan), "cepat", "sambung" (yang lama keluar dulu, yang ini menyusul), atau nil dengan alasan ditolak.
function Cast.tekan(self: any, elemen: string, peran: string, kini: number): (string?, string?)
	local kunci = Data.kunci(elemen, peran)
	if not Data.SKILL[kunci] then
		return nil, "tidak ada"
	end
	-- gema diisi Ruang; tanpa itu (di tes) semuanya dianggap terbayar
	local gema = self.gema or A.GEMA.maks
	if peran == Data.BINTANG and gema < A.GEMA.perlu.bintang then
		return nil, "gema"
	end
	local r = self.racik
	if r and r.elemen[#r.elemen] == elemen and not r.cepat and Data.INDUK[peran] and r.skill[#r.skill] == Data.kunci(elemen, Data.INDUK[peran]) then
		-- satu goresan lagi di atas simbol induknya: skillnya berganti jadi yang bertumpuk
		local coba = table.clone(r.skill)
		coba[#coba] = kunci
		if not Racik.campur(coba) then
			return nil, "tidak ada resep"
		end
		r.skill, r.tumpuk = coba, nil
		r.keluar = math.max(r.mulai + A.CAST_MIN[#r.elemen], kini + (if berdiri(kunci) then A.SEGERA else A.JENDELA))
		return "tumpuk"
	end
	if r and table.find(r.elemen, elemen) then
		-- mengetuk lagi elemen terakhir: keluar sekarang tanpa menunggu
		if r.elemen[#r.elemen] == elemen and not r.cepat then
			r.cepat = true
			r.keluar = math.max(kini, r.mulai + A.CAST_MIN[#r.elemen])
			return "cepat"
		end
		return nil, "sudah dipakai"
	end
	if (self.siap[elemen] or 0) > kini + A.TOLERANSI then
		return nil, "isi ulang"
	end
	if not r then
		self.racik = Cast.mulai(kunci, elemen, kini)
		return "mulai"
	end
	if r.lanjut then
		return nil, "penuh"
	end
	local coba = table.clone(r.skill)
	table.insert(coba, kunci)
	if #r.elemen >= A.MAKS_ELEMEN or not Racik.campur(coba) then
		-- tidak bisa dicampur di tangan: yang lama keluar secepatnya, lalu yang ini diracik sendiri
		r.cepat = true
		r.lanjut = { kunci = kunci, elemen = elemen }
		r.keluar = math.max(kini, math.min(r.keluar, r.mulai + A.CAST_MIN[#r.elemen]))
		return "sambung"
	end
	if gema < (A.GEMA.perlu[#coba] or 0) then
		return nil, "gema"
	end
	r.skill = coba
	table.insert(r.elemen, elemen)
	r.cepat = false
	r.keluar = math.max(kini + (if berdiri(kunci) then A.SEGERA else A.JENDELA), r.mulai + A.CAST_MIN[#r.elemen])
	return "tambah"
end

-- Goresan kedua sedang digambar di atas simbol yang sama: ditahan sekali saja sampai goresannya selesai
function Cast.tahanTumpuk(self: any, kini: number): boolean
	local r = self.racik
	if not r or r.cepat or r.tumpuk then
		return false
	end
	r.tumpuk = true
	r.keluar = math.max(r.keluar, kini + A.GAMBAR)
	return true
end

-- Pemain memilih elemen berikutnya dan mulai menggambar: racikannya ditahan sebentar, paling banyak sekali per elemen.
function Cast.tahan(self: any, kini: number): boolean
	local r = self.racik
	-- skill yang harus berdiri di arena tidak menunggu campuran, jadi tidak perlu ditahan
	if not r or r.cepat or #r.elemen >= A.MAKS_ELEMEN or Data.TINGGAL[Data.SKILL[r.skill[#r.skill]].bentuk] or r.tahan == #r.elemen then
		return false
	end
	r.tahan = #r.elemen
	r.keluar = math.max(r.keluar, kini + A.GAMBAR)
	return true
end

-- Dipanggil tiap langkah; mengembalikan jurus kalau sudah waktunya keluar.
function Cast.maju(self: any, kini: number): any?
	local r = self.racik
	if not r or kini < r.keluar then
		return nil
	end
	local l = r.lanjut
	self.racik = if l then Cast.mulai(l.kunci, l.elemen, kini) else nil
	local lama = if #r.elemen == 1 then A.KELAS[Data.SKILL[r.skill[1]].kelas] else A.ISI_ULANG[#r.elemen]
	for _, e in r.elemen do
		self.siap[e] = kini + lama
	end
	return Racik.campur(r.skill)
end

function Cast.batal(self: any)
	self.racik = nil
end

return Cast
