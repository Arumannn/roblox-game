--!strict
-- Menggerakkan tokoh sendiri: menghadap bidikan saat meracik, melesat, meluncur, dan terbang.
local Workspace = game:GetService("Workspace")

local Laju = {}
Laju.__index = Laju

function Laju.baru(): any
	return setmetatable({ akar = nil, dorong = nil, putar = nil, gerak = nil, hadap = nil }, Laju)
end

local function siapkan(self: any, akar: BasePart)
	if self.akar == akar then
		return
	end
	self.akar = akar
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

function Laju.menghadap(self: any, arah: Vector3?)
	self.hadap = arah
end

function Laju.maju(self: any, akar: BasePart?, h: Humanoid?, kini: number)
	if not akar or not h or h.Health <= 0 then
		self.gerak = nil
		return
	end
	siapkan(self, akar)
	local g = self.gerak
	if g and kini >= g.sampai then
		self.gerak, g = nil, nil
		-- berhenti tanpa terlempar jauh
		akar.AssemblyLinearVelocity *= 0.35
	end
	self.dorong.Enabled = g ~= nil
	local hadap = self.hadap
	if g then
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
			if g.api and not g.lompat then
				g.lompat = true
				akar.AssemblyLinearVelocity += Vector3.new(0, 34, 0)
			end
			hadap = g.arah
		end
	end
	local datar = hadap and Vector3.new(hadap.X, 0, hadap.Z)
	local pakai = datar ~= nil and datar.Magnitude > 0.05
	self.putar.Enabled = pakai
	h.AutoRotate = not pakai
	if pakai and datar then
		self.putar.CFrame = CFrame.lookAt(Vector3.zero, datar)
	end
end

return Laju
