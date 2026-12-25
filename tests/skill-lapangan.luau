--!nocheck
-- Lapangan tes: Dunia (server) yang asli dengan petarung diam di dua tim, tanpa gambar.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local Panggung = require("./skill-panggung")
local V = roblox.Vector3.new
local AKAR = if fs.isFile("default.project.json") then "." else ".."

-- petarung 1 dan 3 tim a, 2 dan 4 tim b; semua diam di tempat
local A = {}
A.__index = A
local function arena(tempat)
	local P = Panggung.baru(AKAR, { latihan = false })
	local x = setmetatable({ P = P, D = P.dunia, kabar = {}, t = 1000 }, A)
	for id, q in tempat do
		x.D:tambahPetarung(id, if id % 2 == 1 then "a" else "b", false)
		x:taruh(id, q[1], q[2])
	end
	x:maju(0.05)
	return x
end
function A:taruh(id, x, z, naik)
	self.D.pemain[id] = self.P.medan.dunia(x, z) + V(0, 3 + (naik or 0), 0)
end
function A:maju(detik)
	for _ = 1, math.floor(detik * 30 + 0.5) do
		self.t += 1 / 30
		self.D:maju(1 / 30, self.t)
		for _, k in self.D:ambilKabar() do
			table.insert(self.kabar, k)
		end
	end
end
function A:lepas(id, kode, ke)
	local R = self.P.Racik
	local hasil = if type(kode) == "table" then R.campur(kode) else R.dasar(kode)
	assert(hasil, "tidak ada racikannya")
	local dari = self.D.pemain[id]
	return self.D:lepas(hasil, id, dari, self.P.medan.dunia(ke[1], ke[2]) + V(0, 3, 0), V(0, 0, -1), self.t)
end
function A:s(id)
	return self.D:cari(id)
end
function A:hitung(j, syarat)
	local n = 0
	for _, k in self.kabar do
		if k.j == j and (not syarat or syarat(k)) then
			n += 1
		end
	end
	return n
end
function A:combo()
	for _, k in self.kabar do
		if k.j == "lahir" and k.dari then
			return self.P.Racik.dariKode(k.k).nama, k
		end
	end
	return nil
end

return arena
