--!strict
-- Pemain dan bot di ruang ini seperti yang diketahui HP: tim, darah, status. Badannya sendiri dicari lewat Tokoh.
local Tokoh = require(script.Parent.Tokoh) :: any
local Status = require(script.Parent.efek.Status) :: any
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Data")) :: any

local Petarung = {}
Petarung.__index = Petarung

function Petarung.baru(saya: number): any
	return setmetatable({ saya = saya, daftar = {} :: { [number]: any } }, Petarung)
end

function Petarung.kosong(self: any)
	table.clear(self.daftar)
end

function Petarung.kabar(self: any, k: any, kini: number)
	if k.j == "petarung" then
		self.daftar[k.s] = { id = k.s, tim = k.tim, darah = k.h, maks = Data.PETARUNG.DARAH, status = {}, jatuh = if k.jatuh then kini else nil }
		return
	end
	local b = self.daftar[k.s]
	if not b then
		return
	end
	if k.j == "kena" then
		b.darah = k.h
		Status.beri(b, k.st, kini, k.d)
	elseif k.j == "jatuh" then
		b.jatuh, b.status, b.tanda = kini, {}, nil
	elseif k.j == "bangun" then
		b.jatuh, b.darah, b.status, b.tanda = nil, b.maks, {}, nil
	elseif k.j == "pulih" then
		b.darah = k.h
		b.pulih = if k.n then kini else b.pulih
	elseif k.j == "tanda" then
		Status.tandai(b, k)
	elseif k.j == "pergi" then
		self.daftar[k.s] = nil
	end
end

-- Perisai menyala sampai waktunya habis atau tertembus
function Petarung.perisai(self: any, k: any)
	local b = self.daftar[k.s]
	if b then
		b.status.Perisai = if k.n > 0 then k.u else nil
	end
end

-- Lawan = tim lain. Di latihan semua satu tim, jadi tidak ada lawan.
function Petarung.lawan(self: any): { any }
	local saya = self.daftar[self.saya]
	local hasil = {}
	for id, b in self.daftar do
		if saya and b.tim ~= saya.tim then
			table.insert(hasil, b)
		end
	end
	return hasil
end

-- letak tengah badan, atau nil kalau badannya belum ada
function Petarung.letak(b: any): Vector3?
	local _, akar = Tokoh.badan(b.id)
	return if akar then akar.Position else nil
end

function Petarung.gambar(self: any, kit: any, kini: number)
	for id, b in self.daftar do
		local _, akar = Tokoh.badan(id)
		if akar and not b.jatuh then
			local p = akar.Position
			local kaki = p - Vector3.new(0, 3, 0)
			Status.gambar(kit, b, CFrame.new(kaki) * (akar.CFrame - p), Vector3.new(p.X, kit.tinggi(p.X, p.Z), p.Z), 0.95, kini)
		end
	end
end

return Petarung
