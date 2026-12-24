--!strict
-- Meracik: tekanan tombol jadi satu jurus. Waktu dan isi ulang ditentukan di sini, bukan di HP.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any

local A = Data.ATURAN
local Cast = {}
Cast.__index = Cast

function Cast.baru(): any
	return setmetatable({ siap = {} :: { [string]: number }, racik = nil }, Cast)
end

-- Hasil: "mulai", "tambah", "cepat", atau nil dengan alasan ditolak.
function Cast.tekan(self: any, elemen: string, peran: string, kini: number): (string?, string?)
	local kunci = Data.kunci(elemen, peran)
	if not Data.SKILL[kunci] then
		return nil, "tidak ada"
	end
	local r = self.racik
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
		self.racik = { skill = { kunci }, elemen = { elemen }, mulai = kini, keluar = kini + A.JENDELA, cepat = false }
		return "mulai"
	end
	if #r.elemen >= A.MAKS_ELEMEN then
		return nil, "penuh"
	end
	local coba = table.clone(r.skill)
	table.insert(coba, kunci)
	if not Racik.hasil(coba) then
		return nil, "tidak ada resep"
	end
	r.skill = coba
	table.insert(r.elemen, elemen)
	r.cepat = false
	r.keluar = math.max(kini + A.JENDELA, r.mulai + A.CAST_MIN[#r.elemen])
	return "tambah"
end

-- Dipanggil tiap langkah; mengembalikan jurus kalau sudah waktunya keluar.
function Cast.maju(self: any, kini: number): any?
	local r = self.racik
	if not r or kini < r.keluar then
		return nil
	end
	self.racik = nil
	local lama = A.ISI_ULANG[#r.elemen]
	for _, e in r.elemen do
		self.siap[e] = kini + lama
	end
	return Racik.hasil(r.skill)
end

function Cast.batal(self: any)
	self.racik = nil
end

return Cast
