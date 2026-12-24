--!strict
-- Ruang yang sedang dilihat HP: memasang gambar arenanya, cahaya siang atau malam, dan kilau batas. Hanya satu arena digambar pada satu waktu.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Skill = require(ReplicatedStorage:WaitForChild("Skill")) :: any
local Arena = require(ReplicatedStorage:WaitForChild("Arena")) :: any

local Pentas = {}
Pentas.__index = Pentas

-- warna lantai polos, dipakai selama gambar arenanya belum ada
local POLOS = { hutan = Color3.fromRGB(92, 128, 84), es = Color3.fromRGB(188, 212, 228), gurun = Color3.fromRGB(214, 180, 126) } :: { [string]: Color3 }

function Pentas.baru(lapor: (string) -> ()): any
	return setmetatable({ lapor = lapor, giliran = 0, model = nil, medan = nil, jam = 14, gerakLalu = 0 }, Pentas)
end

-- lantai dan pelindung tak terlihat dari server ditampakkan supaya arena tetap bisa dimainkan tanpa gambar
local function tampakkan(fisik: Instance, nama: string)
	for _, p in fisik:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Lantai" or string.sub(p.Name, 1, 6) == "Padat_") then
			p.Material = Enum.Material.SmoothPlastic
			p.Color = if p.Name == "Lantai" then POLOS[nama] else POLOS[nama]:Lerp(Color3.new(0.25, 0.25, 0.3), 0.4)
			p.Transparency = 0
		end
	end
end

function Pentas.pasangJam(self: any)
	if self.model then
		Arena.aturJam(self.model, self.jam, Lighting)
	end
end

function Pentas.aturJam(self: any, jam: number)
	self.jam = jam
	self:pasangJam()
end

function Pentas.ganti(self: any, medan: any, nomor: number)
	self.giliran += 1
	local giliran = self.giliran
	if self.model then
		self.model:Destroy()
	end
	self.medan = medan
	-- model kosong bertanda arena cukup untuk mengatur cahayanya sebelum gambarnya jadi
	local kosong = Instance.new("Model")
	kosong.Name = "ArenaKosong"
	kosong:SetAttribute("Arena", medan.nama)
	self.model = kosong
	self:pasangJam()
	local function masih(): boolean
		return self.giliran == giliran
	end
	task.spawn(function()
		local kunci = Skill.STATUS_ARENA .. medan.nama
		if ReplicatedStorage:GetAttribute(kunci) == nil or ReplicatedStorage:GetAttribute(kunci) == "memuat" then
			self.lapor("Memuat arena...")
		end
		while masih() and (ReplicatedStorage:GetAttribute(kunci) == nil or ReplicatedStorage:GetAttribute(kunci) == "memuat") do
			ReplicatedStorage:GetAttributeChangedSignal(kunci):Wait()
		end
		if not masih() then
			return
		end
		local gagal = ReplicatedStorage:GetAttribute(kunci)
		if gagal == "siap" then
			local aset = ReplicatedStorage:WaitForChild("ArenaAset_" .. medan.nama)
			local batas = os.clock() + 30
			while #aset:GetDescendants() < (aset:GetAttribute("Jumlah") or 0) and os.clock() < batas do
				task.wait(0.2)
			end
			local model, kurang = Arena.gambar(medan.nama, aset, medan.cf, { lapor = function(u: number)
				if masih() then
					self.lapor(`Memasang arena {math.floor(u * 100)}%`)
				end
			end })
			if model then
				-- pemain bisa saja sudah pindah arena selama gambarnya dipasang
				if not masih() then
					model:Destroy()
					return
				end
				if #kurang > 0 then
					warn("Arena: bentuk tidak ketemu:", table.concat(kurang, ", "))
				end
				model.Parent = Workspace
				self.model = model
				self:pasangJam()
				return
			end
			gagal = "gagal: patokan ukuran tidak ketemu"
		end
		if masih() then
			local fisik = Workspace:WaitForChild("Ruang" .. nomor, 30)
			if fisik and masih() then
				tampakkan(fisik, medan.nama)
			end
			self.lapor(`Gambar arena {gagal}`)
		end
	end)
end

function Pentas.gambar(self: any, posisi: { Vector3 }, kini: number)
	local m = self.model
	if not m or not m.Parent then
		return
	end
	Arena.kilauBatas(m, posisi, kini, self.jam)
	if kini - self.gerakLalu > 1 / 30 or kini < self.gerakLalu then
		self.gerakLalu = kini
		Arena.gerakkan(m, kini)
	end
end

return Pentas
