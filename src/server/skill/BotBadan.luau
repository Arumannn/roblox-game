--!strict
-- Badan bot: tokoh R15 yang digerakkan server menurut pikirannya (Bot). Licin, pasir, lambat, beku, terjangan, dan terpental
-- memakai Laju yang sama dengan pemain.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Laju = require(bersama:WaitForChild("Laju")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any

local BotBadan = {}
BotBadan.__index = BotBadan

local KULIT = Color3.fromRGB(58, 52, 86)
-- dipakai kalau tokohnya tidak membawa skrip Animate
local ANIMASI = { idle = 507766388, run = 507767714, jump = 507765000, fall = 507767968 }

local function wadah(): Folder
	local w = Workspace:FindFirstChild("SkillBot")
	if not w then
		w = Instance.new("Folder")
		w.Name = "SkillBot"
		w.Parent = Workspace
	end
	return w :: Folder
end

local function rupa(contoh: Player?): HumanoidDescription
	local h = contoh and contoh.Character and contoh.Character:FindFirstChildOfClass("Humanoid")
	local ok, d = pcall(function()
		return (h :: any):GetAppliedDescription():Clone()
	end)
	local hasil = if ok and d then d else Instance.new("HumanoidDescription")
	for _, bagian in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		(hasil :: any)[bagian] = KULIT
	end
	return hasil
end

local function idAnimasi(model: Model, nama: string): string
	local a = model:FindFirstChild("Animate")
	local g = a and a:FindFirstChild(nama)
	local x = g and g:FindFirstChildOfClass("Animation")
	return if x and x.AnimationId ~= "" then x.AnimationId else "rbxassetid://" .. ANIMASI[nama]
end

-- contoh = pemain yang rupanya ditiru, dengan kulit gelap. Menunggu selama tokohnya dibuat; nil kalau gagal.
function BotBadan.baru(id: number, contoh: Player?): any?
	local d, model: Model? = rupa(contoh), nil
	for coba = 1, 3 do
		local ok, hasil = pcall(function()
			return (Players :: any):CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
		end)
		if ok then
			model = hasil
			break
		end
		warn("Bot: gagal membuat tokoh, percobaan", coba, hasil)
		d = rupa(nil) -- pakaian pemain yang gagal dimuat tidak boleh menggagalkan duelnya
		task.wait(coba)
	end
	local h = model and model:FindFirstChildOfClass("Humanoid")
	local akar = model and model:FindFirstChild("HumanoidRootPart")
	if not model or not h or not akar or not akar:IsA("BasePart") then
		return nil
	end
	model.Name = tostring(id)
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- nama dan darahnya digambar Papan
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.UseJumpPower = true
	h.JumpPower = 50
	local gerak: { [string]: AnimationTrack } = {}
	model.Parent = wadah()
	akar:SetNetworkOwner(nil)
	local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
	for nama in ANIMASI do
		local x = Instance.new("Animation")
		x.AnimationId = idAnimasi(model, nama)
		local ok, t = pcall(animator.LoadAnimation, animator, x)
		if ok then
			t.Priority = if nama == "idle" then Enum.AnimationPriority.Core else Enum.AnimationPriority.Movement
			t.Looped = nama ~= "jump"
			gerak[nama] = t
		end
	end
	return setmetatable({ id = id, model = model, h = h, akar = akar, laju = Laju.baru(), animasi = gerak, main = nil :: string?, jurus = 0 }, BotBadan)
end

function BotBadan.taruh(self: any, cf: CFrame)
	self.model:PivotTo(cf)
	self.laju:henti()
	self.akar.AssemblyLinearVelocity = Vector3.zero
end

function BotBadan.buang(self: any)
	self.model:Destroy()
end

local function animasikan(self: any)
	local v = self.akar.AssemblyLinearVelocity
	local cepat = Vector3.new(v.X, 0, v.Z).Magnitude
	local nama = if self.h.FloorMaterial == Enum.Material.Air then (if v.Y > 4 then "jump" else "fall") elseif cepat > 1 then "run" else "idle"
	if self.main ~= nama then
		if self.animasi[self.main] then
			self.animasi[self.main]:Stop(0.15)
		end
		self.main = nama
		if self.animasi[nama] then
			self.animasi[nama]:Play(0.15)
		end
	end
	if nama == "run" and self.animasi.run then
		self.animasi.run:AdjustSpeed(cepat / Laju.JALAN)
	end
end

-- Sesudah ruangnya melangkah: jalankan keinginan pikirannya dan akibat jurus lawan
function BotBadan.langkah(self: any, ruang: any, kini: number)
	local dunia = ruang.dunia
	local a, s = ruang.anggota[self.id], dunia:cari(self.id)
	if not a or not s then
		return
	end
	local p = self.akar.Position
	if not ruang.medan.didalam(p) then
		self:taruh(ruang.medan.aman(p))
		return
	end
	local function punya(nama: string): boolean
		local x = s.status[nama]
		return x ~= nil and x.sampai > kini
	end
	if s.vx * s.vx + s.vz * s.vz > 1 then
		self.laju:lontar(Vector3.new(s.vx, 0, s.vz), kini, math.sqrt(s.vx * s.vx + s.vz * s.vz) / 26)
		s.vx, s.vz = 0, 0
	end
	if s.lemparan and s.lemparan ~= self.lemparan then
		self.lemparan = s.lemparan
		self.laju:angkat(s.lompat)
	end
	local seret = s.seretKe
	if seret and seret.nomor ~= self.seretan then
		self.seretan = seret.nomor
		self.laju:seret(Vector3.new(seret.x, p.Y, seret.z), seret.laju, kini)
	end
	if s.ikat then
		self.laju:ikat(s.ikat, kini)
	end
	local tarik: Vector3? = nil
	for _, e in dunia.urut do
		if e.pemilik == self.id and e.bentuk == "terjang" and e.id > self.jurus then
			self.jurus = e.id
			self.laju:terjang(e, kini)
		elseif not tarik and e.bentuk == "tornado" and e.pemilik ~= self.id and punya("Tertarik") then
			tarik = Lintas.tarik(dunia:letak(e, kini), e.angka.r, p)
		end
	end
	self.h:Move(a.bot.arah, false)
	self.h.Jump = a.bot.lompat
	self.laju.boleh = not ruang.laga or ruang.laga.fase ~= "siap"
	self.laju:menghadap(if a.cast.racik and a.tuju then a.tuju - p else nil)
	self.laju:maju(self.akar, self.h, kini, {
		medan = ruang.medan, beku = punya("Beku") or punya("Diam"), berat = punya("Berat") or punya("Kukuh"), terikat = punya("Terikat"), tertahan = punya("Tertahan"), lambat = punya("Lambat"), licin = punya("Licin"), gesit = punya("Gesit"), melesat = punya("Melesat"), tunggang = punya("Menunggang"), jatuh = s.jatuh ~= nil, tarik = tarik,
	})
	animasikan(self)
end

return BotBadan
