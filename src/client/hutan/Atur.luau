--!strict
-- Pengaturan yang bisa diganti dari tombol: rumput, bayangan, dan jumlah pohon.
local Lighting = game:GetService("Lighting")

local Atur = {}
Atur.__index = Atur

Atur.PILIHAN = {
	rumput = { "penuh", "setengah", "mati" },
	bayangan = { "nyala", "mati" },
	pohon = { "15", "30", "5" },
}

function Atur.baru(hasil: any)
	return setmetatable({ hasil = hasil, kini = { rumput = "penuh", bayangan = "nyala", pohon = "15" } }, Atur)
end

local function tampil(urut: { { MeshPart } }, wadah: Folder, boleh: (number) -> boolean)
	for i, parts in urut do
		local induk = if boleh(i) then wadah else nil
		for _, part in parts do
			if part.Parent ~= induk then
				part.Parent = induk
			end
		end
	end
end

function Atur.pakai(self: any, jenis: string, nilai: string)
	self.kini[jenis] = nilai
	local h = self.hasil
	if jenis == "rumput" then
		tampil(h.urut.rumput, h.kelompok.rumput, function(i)
			return nilai == "penuh" or (nilai == "setengah" and i % 2 == 0)
		end)
	elseif jenis == "bayangan" then
		Lighting.GlobalShadows = nilai == "nyala"
	elseif jenis == "pohon" then
		-- lima pohon pertama di daftar adalah yang paling dekat dengan sudut foto
		tampil(h.urut.pohon, h.kelompok.pohon, function(i)
			return nilai ~= "5" or i <= 5
		end)
		h.kelompok.tambahan.Parent = if nilai == "30" then h.kelompok.induk else nil
	end
end

function Atur.ganti(self: any, jenis: string)
	local daftar = Atur.PILIHAN[jenis]
	local i = table.find(daftar, self.kini[jenis]) or 1
	self:pakai(jenis, daftar[i % #daftar + 1])
end

return Atur
