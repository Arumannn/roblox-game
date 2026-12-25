--!strict
-- Menggerakkan tokoh sendiri: menghadap bidikan, melesat, terbang, meluncur di es, berat di pasir, dan akibat status dari lawan.
-- Badan pemain digerakkan HP-nya sendiri, jadi semua ini jalan di sini; server menjaga batas arena dan lukanya.
local Workspace = game:GetService("Workspace")

local Laju = {}
Laju.__index = Laju

Laju.JALAN = 16
local PASIR, LAMBAT, GESIT = 11 / 16, 0.6, 1.25
local LICIN = 1.5 -- makin kecil makin lama berhenti di atas es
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
	self.gerak = { arah = e.arah, laju = e.angka.laju, mulai = kini, sampai = kini + e.angka.lama, bebas = e.angka.bebas, api = e.hasil.kode == "api:gerak" }
end

-- Terpental oleh jurus lawan
function Laju.lontar(self: any, arah: Vector3, kini: number)
	local d = Vector3.new(arah.X, 0, arah.Z)
	if d.Magnitude > 0.1 then
		self.gerak = { arah = d.Unit, laju = LONTAR.laju, mulai = kini, sampai = kini + LONTAR.lama, naik = LONTAR.naik, terpaksa = true }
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

-- keadaan: { medan, beku, lambat, licin, gesit, jatuh, tarik (Vector3 atau nil) }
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
	if g and not g.bebas then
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
	local laju = if mati then 0 else Laju.JALAN * (if bidang == "pasir" then PASIR else 1) * (if keadaan.lambat then LAMBAT else 1) * (if keadaan.gesit then GESIT else 1)
	if h.WalkSpeed ~= laju then
		h.WalkSpeed = laju
	end
	if self.beku ~= mati then
		self.beku = mati
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, not mati)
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
		self.dorong.VelocityConstraintMode = if g.bebas then Enum.VelocityConstraintMode.Vector else Enum.VelocityConstraintMode.Plane
		if g.bebas then
			-- terbang: analog menentukan arah, kamera menentukan naik turunnya
			local d = h.MoveDirection
			local pandang = Workspace.CurrentCamera.CFrame.LookVector
			local datar = Vector3.new(pandang.X, 0, pandang.Z)
			local maju = if datar.Magnitude > 0.01 then math.max(0, d:Dot(datar.Unit)) else 0
			local naik = if kini - g.mulai < 0.7 then 16 else pandang.Y * maju * g.laju + (if h.Jump then 12 else 0)
			self.dorong.VectorVelocity = d * g.laju + Vector3.new(0, naik, 0)
			hadap = if d.Magnitude > 0.1 then d else hadap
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
