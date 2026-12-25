--!strict
-- Menggerakkan tokoh sendiri: menghadap bidikan, melesat, terbang, meluncur di es, berat di pasir, dan akibat status dari lawan.
-- Badan pemain digerakkan HP-nya sendiri, jadi semua ini jalan di sini; server menjaga batas arena dan lukanya.
local Workspace = game:GetService("Workspace")
local Lintas = require(script.Parent.Lintas) :: any

local Laju = {}
Laju.__index = Laju

Laju.JALAN = 16
local PASIR, LAMBAT, GESIT, MELESAT = 11 / 16, 0.6, 1.25, 2.4
local LICIN = 1.5 -- makin kecil makin lama berhenti di atas es
Laju.TUNGGANGAN = 11 -- setinggi pundak Raksasa Penjaga
local LONTAR = { laju = 46, naik = 24, lama = 0.32 }

function Laju.baru(): any
	return setmetatable({ akar = nil, dorong = nil, putar = nil, gerak = nil, hadap = nil, luncur = nil, lalu = 0, boleh = true }, Laju)
end

local function siapkan(self: any, akar: BasePart)
	if self.akar == akar then
		return
	end
	self.akar, self.luncur, self.gerak = akar, nil, nil
	local a = Instance.new("Attachment")
	a.Name = "SkillLaju"
	a.Parent = akar
	local v = Instance.new("LinearVelocity")
	v.Attachment0 = a
	v.RelativeTo = Enum.ActuatorRelativeTo.World
	v.PrimaryTangentAxis = Vector3.xAxis
	v.SecondaryTangentAxis = Vector3.zAxis
	v.MaxForce = 1e6
	v.Enabled = false
	v.Parent = akar
	local o = Instance.new("AlignOrientation")
	o.Mode = Enum.OrientationAlignmentMode.OneAttachment
	o.Attachment0 = a
	o.MaxTorque = 1e6
	o.Responsiveness = 45
	o.Enabled = false
	o.Parent = akar
	self.dorong, self.putar = v, o
end

-- e = jurus terjang milik sendiri
function Laju.terjang(self: any, e: any, kini: number)
	if e.angka.gaya and e.ke then
		-- menuju satu titik lewat jalannya sendiri: memutar, lurus, atau melambung
		self.gerak = { angka = e.angka, dari = self.akar and self.akar.Position or e.asal, ke = e.ke, arah = e.arah, mulai = kini, sampai = kini + e.angka.lama, laju = e.angka.laju }
		return
	end
	self.gerak = { arah = e.arah, laju = e.angka.laju, mulai = kini, sampai = kini + e.angka.lama, bebas = e.angka.bebas, api = e.hasil.kode == "api:gerak" }
end

-- Diseret jurus lawan ke titik ini
function Laju.seret(self: any, ke: Vector3, laju: number, kini: number)
	local d = if self.akar then Vector3.new(ke.X - self.akar.Position.X, 0, ke.Z - self.akar.Position.Z).Magnitude else 0
	if d > 0.5 then
		self.gerak = { ke = ke, laju = laju, arah = Vector3.zAxis, mulai = kini, sampai = kini + d / laju, terpaksa = true }
	end
end

-- Terpental oleh jurus lawan. kali = seberapa jauh, 1 kalau tidak disebut
function Laju.lontar(self: any, arah: Vector3, kini: number, kali: number?)
	local d = Vector3.new(arah.X, 0, arah.Z)
	if d.Magnitude > 0.1 then
		self.gerak = { arah = d.Unit, laju = LONTAR.laju * math.min(kali or 1, 2.2), mulai = kini, sampai = kini + LONTAR.lama, naik = LONTAR.naik, terpaksa = true }
	end
end

-- Dilempar ke atas: Angin Naik, Pilar Api, Taring Es. laju = stud per detik
function Laju.angkat(self: any, laju: number)
	self.lempar = laju
end

-- Terikat: tidak bisa lebih jauh dari jari-jari ini. i = { x, z, r }
function Laju.ikat(self: any, i: { number }, kini: number)
	self.tali = i
end

-- Pindah ruang atau dikembalikan server: semua dorongan berhenti
function Laju.henti(self: any)
	self.gerak, self.luncur, self.lempar = nil, nil, nil
	if self.akar then
		self.akar.AssemblyLinearVelocity = Vector3.zero
	end
end

function Laju.menghadap(self: any, arah: Vector3?)
	self.hadap = arah
end

-- Lari dan tarikan dalam satu kecepatan mendatar. luncur = kecepatan tadi, atau nil kalau baru menginjak es.
function Laju.hitungLuncur(luncur: Vector3, mau: Vector3, dt: number): Vector3
	return luncur + (mau - luncur) * (1 - math.exp(-dt * LICIN))
end

-- keadaan: { medan, beku (juga saat diam di dalam peti), berat, lambat, tertahan, licin, gesit, melesat, tunggang, jatuh, tarik (Vector3 atau nil) }
function Laju.maju(self: any, akar: BasePart?, h: Humanoid?, kini: number, keadaan: any)
	local dt = math.clamp(kini - self.lalu, 0, 0.1)
	self.lalu = kini
	if not akar or not h or h.Health <= 0 then
		self.gerak = nil
		return
	end
	siapkan(self, akar)
	local mati = keadaan.beku or keadaan.jatuh or not self.boleh
	local g = self.gerak
	if g and not g.terpaksa and mati then
		g = nil
	end
	if g and g.bebas and keadaan.berat then
		g = nil -- terlalu berat untuk terbang
	end
	if g and g.ke and g.terpaksa then
		-- seretan selalu menghadap titik tujuannya
		local d = Vector3.new(g.ke.X - akar.Position.X, 0, g.ke.Z - akar.Position.Z)
		if d.Magnitude < 1 then
			g.sampai = 0
		else
			g.arah = d.Unit
		end
	end
	if g and not g.bebas and not g.ke then
		-- terjangan berhenti di batas arena, bukan bergetar menekan dindingnya
		local depan = akar.Position + Vector3.new(g.arah.X, 0, g.arah.Z).Unit * 2
		local _, keluar = keadaan.medan.batasi(depan, 1.5)
		if keluar then
			g = nil
		end
	end
	if self.gerak and (not g or kini >= g.sampai) then
		self.gerak, g = nil, nil
		-- berhenti tanpa terlempar jauh
		akar.AssemblyLinearVelocity *= 0.35
	end

	if keadaan.terikat and self.tali and not keadaan.jatuh then
		local d = Vector3.new(akar.Position.X - self.tali[1], 0, akar.Position.Z - self.tali[2])
		if d.Magnitude > self.tali[3] then
			-- ditarik kembali ke tepi talinya, dan terjangannya berhenti
			self.gerak, g = nil, nil
			local v = akar.AssemblyLinearVelocity
			akar.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0) - d.Unit * math.min(30, (d.Magnitude - self.tali[3]) * 8)
		end
	end

	if keadaan.berat and h.FloorMaterial == Enum.Material.Air then
		-- jatuh seperti batu
		local v = akar.AssemblyLinearVelocity
		akar.AssemblyLinearVelocity = Vector3.new(v.X, math.min(v.Y, -70), v.Z)
		self.lempar = nil
	end
	if self.lempar then
		if not (g and g.bebas) then
			local v = akar.AssemblyLinearVelocity
			h:ChangeState(Enum.HumanoidStateType.Freefall)
			akar.AssemblyLinearVelocity = Vector3.new(v.X, self.lempar, v.Z)
		end
		self.lempar = nil
	end

	local diTanah = h.FloorMaterial ~= Enum.Material.Air
	local bidang = if diTanah then keadaan.medan.bidang(akar.Position) else nil
	local laju = if mati then 0 else Laju.JALAN * (if bidang == "pasir" then PASIR else 1) * (if keadaan.tertahan then 0.12 elseif keadaan.lambat then LAMBAT else 1) * (if keadaan.melesat then MELESAT elseif keadaan.gesit then GESIT else 1)
	if h.WalkSpeed ~= laju then
		h.WalkSpeed = laju
	end
	-- menunggang raksasa: badannya terangkat ke pundaknya lewat tinggi pinggul, jadi tetap mengikuti naik turunnya tanah
	if keadaan.tunggang and not self.pinggul then
		self.pinggul = h.HipHeight
	elseif not keadaan.tunggang and self.pinggul then
		h.HipHeight, self.pinggul, self.naikTunggang = self.pinggul, nil, 0
	end
	if self.pinggul then
		self.naikTunggang = math.min(Laju.TUNGGANGAN, (self.naikTunggang or 0) + 16 * dt)
		h.HipHeight = self.pinggul + self.naikTunggang
	end
	local tahanLompat = mati or keadaan.berat == true or keadaan.tertahan == true or keadaan.tunggang == true
	if self.beku ~= tahanLompat then
		self.beku = tahanLompat
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, not tahanLompat)
	end
	if self.jatuh ~= (keadaan.jatuh == true) then
		-- tumbang: badannya lemas, lalu berdiri lagi
		self.jatuh = keadaan.jatuh == true
		h.PlatformStand = self.jatuh
	end

	local licin = diTanah and (bidang == "licin" or keadaan.licin) and not keadaan.jatuh
	local tarik: Vector3? = if keadaan.jatuh then nil else keadaan.tarik
	local hadap = if mati then nil else self.hadap
	if g then
		self.luncur = nil
		-- terbang mengatur tiga arah; terjang hanya mendatar, naik turunnya ikut tanah
		self.dorong.VelocityConstraintMode = if g.bebas or g.angka then Enum.VelocityConstraintMode.Vector else Enum.VelocityConstraintMode.Plane
		if g.bebas then
			-- terbang: analog menentukan arah, kamera menentukan naik turunnya
			local d = h.MoveDirection
			local pandang = Workspace.CurrentCamera.CFrame.LookVector
			local datar = Vector3.new(pandang.X, 0, pandang.Z)
			local maju = if datar.Magnitude > 0.01 then math.max(0, d:Dot(datar.Unit)) else 0
			local naik = if kini - g.mulai < 0.7 then 16 else pandang.Y * maju * g.laju + (if h.Jump then 12 else 0)
			self.dorong.VectorVelocity = d * g.laju + Vector3.new(0, naik, 0)
			hadap = if d.Magnitude > 0.1 then d else hadap
		elseif g.angka then
			-- mengejar titik jalannya sedikit di depan
			local di = Lintas.jalan(g.angka, g.dari, g.ke, (kini + 0.05 - g.mulai) / g.angka.lama)
			local v = (di - akar.Position) / 0.05
			self.dorong.VectorVelocity = if v.Magnitude > g.laju * 2 + 40 then v.Unit * (g.laju * 2 + 40) else v
			hadap = Vector3.new(g.ke.X - akar.Position.X, 0, g.ke.Z - akar.Position.Z)
		else
			local a = Vector3.new(g.arah.X, 0, g.arah.Z).Unit * g.laju
			self.dorong.PlaneVelocity = Vector2.new(a.X, a.Z)
			if (g.api or g.naik) and not g.lompat then
				g.lompat = true
				akar.AssemblyLinearVelocity += Vector3.new(0, g.naik or 34, 0)
			end
			if not g.terpaksa then
				hadap = g.arah
			end
		end
	elseif licin or tarik then
		self.dorong.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		local v = akar.AssemblyLinearVelocity
		local tadi = self.luncur or Vector3.new(v.X, 0, v.Z)
		local mau = h.MoveDirection * laju * (if licin then 1.15 else 1) + (tarik or Vector3.zero)
		self.luncur = if licin then Laju.hitungLuncur(tadi, mau, dt) else mau
		self.dorong.PlaneVelocity = Vector2.new(self.luncur.X, self.luncur.Z)
	else
		self.luncur = nil
	end
	self.dorong.Enabled = g ~= nil or self.luncur ~= nil

	local datar = hadap and Vector3.new(hadap.X, 0, hadap.Z)
	local pakai = datar ~= nil and datar.Magnitude > 0.05
	self.putar.Enabled = pakai
	h.AutoRotate = not pakai and not mati
	if pakai and datar then
		self.putar.CFrame = CFrame.lookAt(Vector3.zero, datar)
	end
end

return Laju
