--!strict
-- Memasang pose skill ke tokoh pemain. Sendinya digerakkan di tiap HP, di atas animasi bawaan Roblox.
-- Jalan untuk sendi baru (AnimationConstraint) maupun lama (Motor6D).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Racik = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Racik")) :: any
local Pose = require(script.Parent.Pose) :: any

local Tokoh = {}
Tokoh.__index = Tokoh

local DIPAKAI = {}
for _, n in Pose.BAGIAN do
	DIPAKAI[n] = true
end

local function cariSendi(c: Model): { [string]: any }
	local sendi = {}
	for _, x in c:GetDescendants() do
		local bagian: Instance?
		if x:IsA("Motor6D") then
			bagian = x.Part1
		elseif x:IsA("AnimationConstraint") then
			bagian = x.Attachment1 and x.Attachment1.Parent
		end
		if bagian and DIPAKAI[bagian.Name] and bagian.Parent == c then
			sendi[bagian.Name] = x
		end
	end
	return sendi
end

function Tokoh.baru(waktu: () -> number): any
	local self = setmetatable({ waktu = waktu, isi = {} :: { [number]: any } }, Tokoh)
	RunService.PreSimulation:Connect(function()
		self:pasang()
	end)
	return self
end

function Tokoh.ambil(self: any, id: number): any
	local d = self.isi[id]
	if not d then
		d = {}
		self.isi[id] = d
	end
	return d
end

function Tokoh.kosong(self: any)
	table.clear(self.isi)
end

function Tokoh.lupa(self: any, id: number)
	self.isi[id] = nil
end

function Tokoh.badan(id: number): (Model?, BasePart?, Humanoid?)
	local c: Model? = nil
	if id < 0 then
		-- bot bernomor negatif, badannya dibuat server
		local wadah = Workspace:FindFirstChild("SkillBot")
		c = (wadah and wadah:FindFirstChild(tostring(id))) :: Model?
	else
		local player = Players:GetPlayerByUserId(id)
		c = if player then player.Character else nil
	end
	local akar = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if akar and akar:IsA("BasePart") and h then
		return c, akar, h
	end
	return nil, nil, nil
end

-- k = daftar kunci skill yang sedang diracik, t = mulai, u = saat keluar
function Tokoh.racik(self: any, id: number, k: { string }, t: number, u: number)
	local d = self:ambil(id)
	local tambah = if d.racik then d.racik.tambah else {}
	for i = #tambah + 1, #k do
		tambah[i] = self.waktu()
	end
	local h = Racik.campur(k)
	d.racik = { k = k, t = t, u = u, tambah = tambah, nama = h and Pose.nama(h.kode, h.bentuk) }
end

function Tokoh.lepas(self: any, id: number, kode: string)
	local d = self:ambil(id)
	local h = Racik.dariKode(kode)
	-- saat keluarnya diambil dari jadwal racikan supaya ancang-ancangnya tidak terpotong
	local t0 = if d.racik then d.racik.u else self.waktu()
	d.racik = nil
	if h then
		d.jurus = { nama = Pose.nama(h.kode, h.bentuk), t0 = t0 }
	end
end

function Tokoh.batal(self: any, id: number)
	self:ambil(id).racik = nil
end

-- Badan tidak terlihat sampai waktu ini, misalnya selama jadi kilat
function Tokoh.hilang(self: any, id: number, sampai: number)
	self:ambil(id).hilang = sampai
end

local function tembuskan(c: Model, nilai: number)
	for _, x in c:GetDescendants() do
		if x:IsA("BasePart") or x:IsA("Decal") then
			(x :: any).LocalTransparencyModifier = nilai
		end
	end
end

function Tokoh.pasang(self: any)
	local kini = self.waktu()
	for id, d in self.isi do
		if d.hilang then
			local c = Tokoh.badan(id)
			local selesai = kini > d.hilang
			if c then
				tembuskan(c, if selesai then 0 else 1)
			end
			if selesai then
				d.hilang = nil
			end
		end
		if not d.racik and not d.jurus then
			continue
		end
		local c, _, h = Tokoh.badan(id)
		if not c or not h then
			continue
		end
		if d.model ~= c then
			d.model, d.sendi = c, cariSendi(c)
			d.cari = kini
		elseif not next(d.sendi) and kini - (d.cari or 0) > 1 then
			-- tokohnya belum lengkap waktu pertama dicari
			d.sendi, d.cari = cariSendi(c), kini
		end
		local racik, jurus
		if d.racik and not (d.jurus and kini - d.jurus.t0 < 0.4) then -- gerak melepas jurus sebelumnya diselesaikan dulu
			racik = { t = kini - d.racik.t, n = #d.racik.k }
			if d.racik.nama then
				jurus = { nama = d.racik.nama, t = kini - d.racik.u }
			end
			if kini > d.racik.u + 2 then
				d.racik = nil -- kabar lepasnya hilang
			end
		elseif d.jurus then
			jurus = { nama = d.jurus.nama, t = kini - d.jurus.t0 }
			local _, akhir = Pose.lama(d.jurus.nama)
			if jurus.t > akhir then
				d.jurus = nil
				continue
			end
		end
		local s, bobot = Pose.hitung(racik, jurus)
		if bobot <= 0 then
			continue
		end
		-- sambil berjalan di tanah, kaki dan pinggul tetap ikut animasi jalan
		local jalan = h.FloorMaterial ~= Enum.Material.Air and h.MoveDirection.Magnitude > 0.1
		for nama, sudut in s do
			local j = d.sendi[nama]
			if j and j.Parent and not (jalan and (Pose.KAKI[nama] or nama == "LowerTorso")) then
				j.Transform = j.Transform:Lerp(Pose.cframe(sudut), bobot)
			end
		end
	end
end

return Tokoh
