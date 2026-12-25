--!strict
-- Alat gambar di HP: potongan dipinjam dari simpanan tiap bingkai lalu dikembalikan, jadi tidak ada yang dibuat ulang terus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Isi = require(bersama:WaitForChild("Isi")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local Pasang = require(ReplicatedStorage:WaitForChild("Hutan"):WaitForChild("Pasang")) :: any
local Gaya = require(script.Parent.Gaya) :: any
local Partikel = require(script.Parent.Partikel) :: any

local JAUH = CFrame.new(0, 3000, 0) -- tempat menunggu potongan yang tidak dipakai
local LAMPU = 3
local SIMPAN = 20 -- detik potongan yang tidak dipakai lagi disimpan sebelum dibuang
local BATAS_SEMBUR = 420 -- partikel per detik dari semua pemancar sekaligus; lebih dari ini dijarangkan rata
-- pengganti kalau bentuknya gagal dimuat, supaya skill tetap bisa dicoba
local GANTI = { bola = "Ball", permata = "Ball" }
local BAWAAN = { buku_asap = "rbxasset://textures/particles/smoke_main.dds", buku_api = "rbxasset://textures/particles/fire_main.dds", buku_ledak = "rbxasset://textures/particles/fire_main.dds" }

local Kit = {}
Kit.__index = Kit

local function urutanAngka(t: { number }, skala: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, t[1] * skala), NumberSequenceKeypoint.new(0.5, t[2] * skala), NumberSequenceKeypoint.new(1, t[3] * skala) })
end

-- skala dibulatkan ke tangga ukuran, supaya pemancarnya bisa dipakai bergantian
local function tangga(skala: number): number
	return math.clamp(math.round(math.log(math.max(skala, 0.1)) / math.log(1.25)), -5, 5)
end

local function buatPemancar(nama: string, tingkat: number): ParticleEmitter
	local r = Partikel[nama]
	local skala = 1.25 ^ tingkat
	local p = Instance.new("ParticleEmitter")
	local id = Nomor.gambar[r.gambar]
	p.Texture = if id then "rbxassetid://" .. id else BAWAAN[r.gambar] or "rbxasset://textures/particles/sparkles_main.dds"
	p.Enabled = false
	p.Color = ColorSequence.new(Color3.fromHex(r.warna[1]), Color3.fromHex(r.warna[2]))
	p.Size = urutanAngka(r.ukuran, skala)
	p.Transparency = urutanAngka(r.tembus, 1)
	p.Lifetime = NumberRange.new(r.umur[1], r.umur[2])
	p.Speed = NumberRange.new(r.laju[1], r.laju[2])
	p.SpreadAngle = Vector2.new(r.sebar, r.sebar)
	p.Acceleration = Vector3.new(0, r.tarik, 0)
	p.Drag = r.rem
	p.Rotation = NumberRange.new(-r.miring, r.miring)
	p.RotSpeed = NumberRange.new(-r.putar, r.putar)
	p.LightEmission = r.terang
	p.LightInfluence = r.sinar
	if r.buku and id then
		p.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		p.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		p.FlipbookBlendFrames = true
	end
	if r.arah then
		p.Orientation = if r.arah == "searah" then Enum.ParticleOrientation.VelocityParallel else Enum.ParticleOrientation.VelocityPerpendicular
	end
	p.LockedToPart = r.ikut == true
	if r.masuk then
		p.Shape = Enum.ParticleEmitterShape.Sphere
		p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		p.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	end
	return p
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
		wadah = wadah, jangkar = jangkar, medan = nil :: any, tinggi = nil :: any, kini = 0, malam = 0, contoh = {} :: { [string]: any },
		simpan = {} :: { [string]: any }, daftar = {} :: { any }, semprot = {} :: { [string]: any }, pancar = {} :: { [string]: any }, simpanSembur = {} :: { [string]: { any } }, lampu = {} :: { any }, minta = {} :: { any }, sisaLampu = {} :: { any },
		suara = {} :: { [string]: any }, dengungan = {} :: { [number]: any }, periksa = 0, tampilan = nil :: Instance?, irama = nil :: any, guncang = 0, bolehGetar = true, jumlah = 0,
	}, Kit)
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

-- Arena yang sedang dipakai menentukan tinggi lantai dan batas jurus
function Kit.pakaiMedan(self: any, medan: any)
	self.medan, self.tinggi = medan, medan.tinggi
end

-- Mengambil contoh tiap bentuk dari aset yang dimuat server. Mengembalikan jumlah yang tidak ketemu.
function Kit.muat(self: any, aset: Instance?): number
	local patokan = aset and Pasang.patokan(aset)
	local kurang = 0
	self.tampilan = bersama:FindFirstChild("Tampilan")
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

-- Mewarnai satu potongan. s = simpanannya, n = nomor potongannya.
local function dandani(s: any, n: number, malam: number)
	local p = s.part[n]
	local g = Gaya[s.rupa][if malam > 0.5 then 2 else 1]
	local sa = s.sa[n]
	-- bergambar tapi gambarnya belum ada di Roblox: warna polos yang tembus
	s.dasar = if g.gambar and not sa and g.tembus > 0 then 0.6 else g.tembus
	p.Material = g.bahan
	p.Color = g.warna
	p.Reflectance = g.kilau
	p.Transparency = 1 - (1 - s.dasar) * s.pudar[n]
	if sa then
		sa.Color = g.warna
		sa.EmissiveStrength = g.pijar
	end
end

-- pudar: 1 = penuh, 0 = tidak tampak
function Kit.utuh(self: any, mesh: string, rupa: string, cf: CFrame, skala: Vector3, pudar: number?)
	local c = self.contoh[mesh]
	local tampak = math.clamp(pudar or 1, 0, 1)
	if not c or tampak < 0.03 then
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
		s = { n = 0, part = {}, sa = {}, pudar = {}, cf = {}, ukuran = {}, rupa = rupa, dasar = 0, terakhir = 0, kunci = kunci, sejak = nil :: number? }
		self.simpan[kunci] = s
		table.insert(self.daftar, s)
	end
	local n = s.n + 1
	s.n = n
	local p = s.part[n]
	if not p then
		p = c.part:Clone()
		s.part[n], s.pudar[n] = p, tampak
		local gambar = Gaya[rupa][1].gambar
		local contoh = if gambar and not c.ganti and self.tampilan then self.tampilan:FindFirstChild(gambar) else nil
		if contoh then
			local sa = contoh:Clone()
			sa.Parent = p
			s.sa[n] = sa
		end
		dandani(s, n, self.malam)
		p.CFrame = JAUH
		p.Parent = self.wadah
	elseif math.abs(s.pudar[n] - tampak) > 0.03 or (tampak == 1 and s.pudar[n] ~= 1) then
		s.pudar[n] = tampak
		p.Transparency = 1 - (1 - s.dasar) * tampak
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

-- sekali semprot: n butir dari satu titik
function Kit.partikel(self: any, nama: string, p: Vector3, n: number, arah: Vector3, skala: number?)
	local tingkat = tangga(skala or 1)
	local kunci = nama .. tingkat
	local s = self.semprot[kunci]
	if not s then
		s = { daftar = {}, giliran = 0 }
		self.semprot[kunci] = s
	end
	s.giliran = s.giliran % 4 + 1
	local d = s.daftar[s.giliran]
	if not d then
		local a = Instance.new("Attachment")
		a.Parent = self.jangkar
		local e = buatPemancar(nama, tingkat)
		e.Parent = a
		d = { a, e }
		s.daftar[s.giliran] = d
	end
	local atas = if arah.Magnitude > 1e-3 then arah.Unit else Vector3.yAxis
	local kanan = if math.abs(atas.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis:Cross(atas).Unit
	d[1].WorldCFrame = CFrame.fromMatrix(p, kanan, atas)
	d[2]:Emit(n)
end

-- Semburan terus-menerus dari dalam kotak ke arah +Y-nya, laju butir per detik. Diminta tiap bingkai; begitu tidak diminta
-- pemancarnya berhenti dan kembali ke simpanan.
function Kit.sembur(self: any, kunci: string, nama: string, cf: CFrame, kotak: Vector3, laju: number, skala: number?)
	if laju < 0.5 then
		return
	end
	local s = self.pancar[kunci]
	if not s then
		local tingkat = tangga(skala or 1)
		local rak = nama .. tingkat
		local sisa = self.simpanSembur[rak]
		if sisa and #sisa > 0 then
			s = table.remove(sisa)
		else
			local p = Instance.new("Part")
			p.Name = "Sembur"
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Transparency = 1
			local e = buatPemancar(nama, tingkat)
			e.EmissionDirection = Enum.NormalId.Top
			e.Parent = p
			p.Parent = self.wadah
			s = { part = p, e = e, rak = rak, laju = 0, kotak = Vector3.zero, nyala = false }
		end
		self.pancar[kunci] = s
	end
	s.minta, s.cf = laju, cf
	if (s.kotak - kotak).Magnitude > 0.05 * s.kotak.Magnitude then
		s.kotak = kotak
		s.part.Size = Vector3.new(math.max(0.05, kotak.X), math.max(0.05, kotak.Y), math.max(0.05, kotak.Z))
	end
end

-- jeda singkat saat hantaman besar di dekat layar
function Kit.jeda(self: any, lama: number, p: Vector3)
	if self.irama and self.bolehGetar and (Workspace.CurrentCamera.CFrame.Position - p).Magnitude < 90 then
		self.irama:jeda(lama)
	end
end

-- lama = detik; tanpa lama berarti hanya untuk bingkai ini
function Kit.cahaya(self: any, p: Vector3, w: Color3, kuat: number, jauh: number, lama: number?)
	kuat *= 0.45 + 0.55 * self.malam -- siang cukup tipis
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
	local jumlah = #parts
	local total = 0
	for _, s in self.pancar do
		total += s.minta or 0
	end
	local jarang = math.min(1, BATAS_SEMBUR / math.max(total, 1))
	for kunci, s in self.pancar do
		if s.minta then
			table.insert(parts, s.part)
			table.insert(cfs, s.cf)
			local laju = s.minta * jarang
			if math.abs(laju - s.laju) > s.laju * 0.08 then
				s.laju = laju
				s.e.Rate = laju
			end
			if not s.nyala then
				s.nyala = true
				s.e.Enabled = true
			end
			s.minta = nil
		else
			s.nyala = false
			s.e.Enabled = false
			self.pancar[kunci] = nil
			local rak = self.simpanSembur[s.rak]
			if not rak then
				rak = {}
				self.simpanSembur[s.rak] = rak
			end
			s.sejak = self.kini
			table.insert(rak, s)
		end
	end
	self.semburan = total
	self:rapikan()
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	self.jumlah = jumlah
	-- hanya beberapa lampu terdekat yang menyala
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

-- Skill yang sudah lama tidak dipakai meninggalkan potongan dan pemancar yang disembunyikan; sesekali yang berlebih dibuang
function Kit.rapikan(self: any)
	if self.kini < self.periksa then
		return
	end
	self.periksa = self.kini + 5
	for nama, rak in self.simpanSembur do
		for i = #rak, 1, -1 do
			if self.kini - rak[i].sejak > SIMPAN then
				rak[i].part:Destroy()
				table.remove(rak, i)
			end
		end
		if #rak == 0 then
			self.simpanSembur[nama] = nil
		end
	end
	for i = #self.daftar, 1, -1 do
		local s = self.daftar[i]
		if s.n > 0 or s.terakhir > 0 then
			s.sejak = self.kini
		elseif self.kini - (s.sejak or self.kini) > SIMPAN then
			for _, p in s.part do
				p:Destroy()
			end
			table.remove(self.daftar, i)
			self.simpan[s.kunci] = nil
		else
			s.sejak = s.sejak or self.kini
		end
	end
end

function Kit.aturMalam(self: any, malam: number)
	self.malam = malam
	for _, s in self.daftar do
		for n in s.part do
			dandani(s, n, malam)
		end
	end
end

return Kit
