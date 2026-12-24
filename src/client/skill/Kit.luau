--!strict
-- Alat gambar di HP: potongan dipinjam dari simpanan tiap bingkai lalu dikembalikan, jadi tidak ada yang dibuat ulang terus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Isi = require(bersama:WaitForChild("Isi")) :: any
local Arena = require(bersama:WaitForChild("Arena")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local Pasang = require(ReplicatedStorage:WaitForChild("Hutan"):WaitForChild("Pasang")) :: any
local Gaya = require(script.Parent.Gaya) :: any
local Partikel = require(script.Parent.Partikel) :: any

local JAUH = CFrame.new(0, 3000, 0) -- tempat menunggu potongan yang tidak dipakai
local LAMPU = 3
-- pengganti kalau bentuknya gagal dimuat, supaya skill tetap bisa dicoba
local GANTI = { bola = "Ball", paruh = "Ball", permata = "Ball", bara = "Ball" }
local BAWAAN = { asap = "rbxasset://textures/particles/smoke_main.dds", nyala = "rbxasset://textures/particles/fire_main.dds" }

local Kit = {}
Kit.__index = Kit

local function warna(hex: string): Color3
	return Color3.fromHex(hex)
end

local function urutanAngka(t: { number }): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, t[1]), NumberSequenceKeypoint.new(0.5, t[2]), NumberSequenceKeypoint.new(1, t[3]) })
end

function Kit.baru(): any
	local wadah = Instance.new("Folder")
	wadah.Name = "SkillGambar"
	wadah.Parent = Workspace
	local jangkar = Instance.new("Part")
	jangkar.Name = "Jangkar"
	jangkar.Anchored = true
	jangkar.CanCollide = false
	jangkar.CanQuery = false
	jangkar.CanTouch = false
	jangkar.Transparency = 1
	jangkar.Size = Vector3.one
	jangkar.CFrame = CFrame.identity
	jangkar.Parent = wadah
	local self = setmetatable({
		wadah = wadah, jangkar = jangkar, tinggi = Arena.tinggi, kini = 0, malam = 0, contoh = {} :: { [string]: any },
		simpan = {} :: { [string]: any }, daftar = {} :: { any }, semprot = {} :: { [string]: any }, lampu = {} :: { any }, minta = {} :: { any }, sisaLampu = {} :: { any },
		suara = {} :: { [string]: any }, dengungan = {} :: { [number]: any }, guncang = 0, bolehGetar = true, jumlah = 0,
	}, Kit)
	for nama, r in Partikel do
		local daftar = {}
		for i = 1, 3 do
			local a = Instance.new("Attachment")
			a.Parent = jangkar
			local p = Instance.new("ParticleEmitter")
			local id = Nomor.gambar[r.gambar]
			p.Texture = if id then "rbxassetid://" .. id else BAWAAN[r.gambar] or "rbxasset://textures/particles/sparkles_main.dds"
			p.Enabled = false
			p.Color = ColorSequence.new(warna(r.warna[1]), warna(r.warna[2]))
			p.Size = urutanAngka(r.ukuran)
			p.Transparency = urutanAngka(r.tembus)
			p.Lifetime = NumberRange.new(r.umur[1], r.umur[2])
			p.Speed = NumberRange.new(r.laju[1], r.laju[2])
			p.SpreadAngle = Vector2.new(r.sebar, r.sebar)
			p.Acceleration = Vector3.new(0, r.tarik, 0)
			p.Drag = r.rem
			p.Rotation = NumberRange.new(-180, 180)
			p.RotSpeed = NumberRange.new(-r.putar, r.putar)
			p.LightEmission = r.terang
			p.LightInfluence = 1 - r.terang
			p.Parent = a
			daftar[i] = { a, p }
		end
		self.semprot[nama] = { daftar = daftar, giliran = 0 }
	end
	for i = 1, LAMPU do
		local a = Instance.new("Attachment")
		a.Parent = jangkar
		local l = Instance.new("PointLight")
		l.Shadows = false
		l.Enabled = false
		l.Parent = a
		self.lampu[i] = { a, l }
	end
	return self
end

-- Mengambil contoh tiap bentuk dari aset yang dimuat server. Mengembalikan jumlah yang tidak ketemu.
function Kit.muat(self: any, aset: Instance?): number
	local patokan = aset and Pasang.patokan(aset)
	local kurang = 0
	for nama, info in Isi do
		local asli = if patokan then Pasang.cari(aset, "s_" .. nama) else nil
		local part: BasePart
		local putar = CFrame.identity
		if asli then
			part = asli:Clone() :: BasePart
			part:ClearAllChildren()
			putar = patokan.luruskan * asli.CFrame.Rotation
		else
			kurang += 1
			local p = Instance.new("Part")
			p.Shape = (Enum.PartType :: any)[GANTI[nama] or "Block"]
			part = p
		end
		part.Name = nama
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = nama == "boneka"
		self.contoh[nama] = { part = part, putar = putar, balik = putar:Inverse(), info = info, ganti = asli == nil }
	end
	-- potongan pengganti yang sudah terlanjur dibuat dibuang
	for _, s in self.daftar do
		for _, p in s.part do
			p:Destroy()
		end
	end
	self.simpan, self.daftar = {}, {}
	return kurang
end

local function dandani(p: BasePart, rupa: string, malam: number)
	local g = Gaya[rupa][if malam > 0.5 then 2 else 1]
	p.Material = g.bahan
	p.Color = g.warna
	p.Transparency = g.tembus
	p.Reflectance = g.kilau
end

function Kit.utuh(self: any, mesh: string, rupa: string, cf: CFrame, skala: Vector3)
	local c = self.contoh[mesh]
	if not c then
		return
	end
	local u, t = c.info.ukuran, c.info.tengah
	local x, y, z = u[1] * skala.X, u[2] * skala.Y, u[3] * skala.Z
	if x < 0.02 or y < 0.005 or z < 0.02 then
		return
	end
	local kunci = mesh .. "|" .. rupa
	local s = self.simpan[kunci]
	if not s then
		s = { n = 0, part = {}, cf = {}, ukuran = {}, contoh = c, rupa = rupa, terakhir = 0 }
		self.simpan[kunci] = s
		table.insert(self.daftar, s)
	end
	local n = s.n + 1
	s.n = n
	local p = s.part[n]
	if not p then
		p = c.part:Clone()
		dandani(p, rupa, self.malam)
		if c.ganti and (mesh == "cincin" or mesh == "corong" or mesh == "tirai") then
			p.Transparency = 0.8
		end
		p.CFrame = JAUH
		p.Parent = self.wadah
		s.part[n] = p
	end
	local lama = s.ukuran[n]
	-- ukuran hanya diganti kalau bedanya terasa
	if not lama or math.abs(lama.X - x) > lama.X * 0.03 or math.abs(lama.Y - y) > lama.Y * 0.03 or math.abs(lama.Z - z) > lama.Z * 0.03 then
		local baru = Vector3.new(x, y, z)
		s.ukuran[n] = baru
		local b = c.balik:VectorToWorldSpace(baru)
		p.Size = Vector3.new(math.max(0.05, math.abs(b.X)), math.max(0.05, math.abs(b.Y)), math.max(0.05, math.abs(b.Z)))
	end
	s.cf[n] = cf * CFrame.new(t[1] * skala.X, t[2] * skala.Y, t[3] * skala.Z) * c.putar
end

function Kit.partikel(self: any, nama: string, p: Vector3, n: number, arah: Vector3)
	local s = self.semprot[nama]
	s.giliran = s.giliran % 3 + 1
	local a, e = s.daftar[s.giliran][1], s.daftar[s.giliran][2]
	local atas = if arah.Magnitude > 1e-3 then arah.Unit else Vector3.yAxis
	local kanan = if math.abs(atas.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis:Cross(atas).Unit
	a.WorldCFrame = CFrame.fromMatrix(p, kanan, atas)
	e:Emit(n)
end

-- lama = detik; tanpa lama berarti hanya untuk bingkai ini
function Kit.cahaya(self: any, p: Vector3, w: Color3, kuat: number, jauh: number, lama: number?)
	if self.malam < 0.3 then
		return
	end
	if lama then
		table.insert(self.sisaLampu, { p = p, w = w, k = kuat, j = jauh, sampai = self.kini + lama })
	else
		table.insert(self.minta, { p = p, w = w, k = kuat, j = jauh })
	end
end

local function buatSuara(self: any, nama: string, ulang: boolean): (Attachment?, Sound?)
	local id = Nomor.suara[nama]
	if not id then
		return nil, nil
	end
	local a = Instance.new("Attachment")
	a.Parent = self.jangkar
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. id
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 18
	s.RollOffMaxDistance = 160
	s.Looped = ulang
	s.Parent = a
	return a, s
end

function Kit.bunyi(self: any, nama: string, p: Vector3, keras: number)
	local s = self.suara[nama]
	if not s then
		s = { daftar = {}, giliran = 0 }
		for i = 1, 3 do
			local a, b = buatSuara(self, nama, false)
			if a then
				s.daftar[i] = { a, b }
			end
		end
		self.suara[nama] = s
	end
	if #s.daftar == 0 then
		return
	end
	s.giliran = s.giliran % #s.daftar + 1
	local a, b = s.daftar[s.giliran][1], s.daftar[s.giliran][2]
	a.WorldPosition = p
	b.Volume = keras * 0.7
	b.PlaybackSpeed = 0.94 + math.random() * 0.12
	b.TimePosition = 0
	b:Play()
end

-- suara tornado yang terus berputar; p = nil mematikannya
function Kit.dengung(self: any, id: number, p: Vector3?)
	local d = self.dengungan[id]
	if not p then
		if d then
			d[1]:Destroy()
			self.dengungan[id] = nil
		end
		return
	end
	if not d then
		local a, s = buatSuara(self, "pusar", true)
		if not a then
			return
		end
		d = { a, s }
		s.Volume = 0.5
		s:Play()
		self.dengungan[id] = d
	end
	d[1].WorldPosition = p
end

function Kit.getar(self: any, kuat: number, p: Vector3)
	local kamera = Workspace.CurrentCamera
	local jauh = (kamera.CFrame.Position - p).Magnitude
	self.guncang = math.max(self.guncang, kuat * math.clamp(1.3 - jauh / 90, 0, 1))
end

function Kit.mulai(self: any, kini: number)
	self.kini = kini
	for _, s in self.daftar do
		s.n = 0
	end
	table.clear(self.minta)
end

function Kit.selesai(self: any)
	local parts, cfs = {}, {}
	for _, s in self.daftar do
		for i = 1, s.n do
			table.insert(parts, s.part[i])
			table.insert(cfs, s.cf[i])
		end
		for i = s.n + 1, s.terakhir do
			table.insert(parts, s.part[i])
			table.insert(cfs, JAUH)
		end
		s.terakhir = s.n
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	self.jumlah = #parts
	-- hanya beberapa lampu terdekat yang menyala, dan hanya malam
	for i = #self.sisaLampu, 1, -1 do
		local l = self.sisaLampu[i]
		if self.kini > l.sampai then
			table.remove(self.sisaLampu, i)
		else
			table.insert(self.minta, l)
		end
	end
	local mata = Workspace.CurrentCamera.CFrame.Position
	table.sort(self.minta, function(a, b)
		return (a.p - mata).Magnitude / a.k < (b.p - mata).Magnitude / b.k
	end)
	for i, l in self.lampu do
		local q = self.minta[i]
		l[2].Enabled = q ~= nil
		if q then
			l[1].WorldPosition = q.p
			l[2].Color = q.w
			l[2].Brightness = q.k
			l[2].Range = q.j
		end
	end
end

function Kit.aturMalam(self: any, malam: number)
	self.malam = malam
	for _, s in self.daftar do
		for _, p in s.part do
			dandani(p, s.rupa, malam)
		end
	end
end

return Kit
