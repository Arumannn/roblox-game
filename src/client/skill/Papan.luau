--!strict
-- Tulisan di dunia dan di layar: darah boneka dan petarung, darah sendiri, angka luka, nama combo.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Papan = {}
Papan.__index = Papan

local GELAP, PUTIH, EMAS = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1), Color3.fromRGB(255, 216, 90)
local ANGKA = 14
local TULISAN = { Terbakar = "terbakar", Lambat = "lambat", Beku = "beku", Licin = "licin", Retak = "retak", Kabur = "kabur", Basah = "basah", Sunyi = "bungkam", Teguh = "teguh", Gesit = "gesit", Perisai = "perisai" }

function Papan.buat(kelas: string, sifat: { [string]: any }, induk: Instance?): any
	local x = Instance.new(kelas) :: any
	for k, v in sifat do
		x[k] = v
	end
	x.Parent = induk
	return x
end
local buat = Papan.buat

-- papan darah kecil yang melayang; dipakai ulang untuk siapa saja yang sedang ada
local function papanDarah(self: any, i: number): any
	local a = buat("Attachment", {}, self.jangkar)
	local p = buat("BillboardGui", { Size = UDim2.fromOffset(104, 32), AlwaysOnTop = false, MaxDistance = 170, LightInfluence = 0, Adornee = a, ResetOnSpawn = false }, self.gui.Parent)
	local dasar = buat("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = GELAP, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, p)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, dasar)
	local isi = buat("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, dasar)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, isi)
	local teks = buat("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, TextColor3 = PUTIH, TextStrokeTransparency = 0.4, Font = Enum.Font.GothamBold, TextSize = 13, Text = "" }, p)
	self.darah[i] = { a = a, p = p, isi = isi, teks = teks }
	return self.darah[i]
end

local function warnaDarah(u: number): Color3
	return if u > 0.5 then Color3.fromRGB(139, 227, 106) elseif u > 0.25 then Color3.fromRGB(255, 207, 74) else Color3.fromRGB(255, 106, 74)
end

function Papan.baru(): any
	local layar = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = buat("ScreenGui", { Name = "SkillPapan", ResetOnSpawn = false, DisplayOrder = 6, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets }, layar)
	local jangkar = buat("Part", { Name = "SkillPapan", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.identity }, Workspace)
	local self = setmetatable({ jangkar = jangkar, darah = {}, angka = {}, giliran = 0, gui = gui, nama = nil, namaSejak = -9 }, Papan)
	for i = 1, ANGKA do
		local a = buat("Attachment", {}, jangkar)
		local p = buat("BillboardGui", { Size = UDim2.fromOffset(120, 44), AlwaysOnTop = true, MaxDistance = 140, LightInfluence = 0, Adornee = a, Enabled = false, ResetOnSpawn = false }, layar)
		local t = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextStrokeTransparency = 0.2, Font = Enum.Font.GothamBlack, TextSize = 26, Text = "" }, p)
		self.angka[i] = { a = a, p = p, t = t, sejak = -9 }
	end
	-- alas gelap di belakang nama combo, supaya tetap terbaca di atas cahaya jurus yang terang
	self.alasNama = buat("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.fromOffset(380, 70), BackgroundColor3 = GELAP, BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 14) }, self.alasNama)
	self.nama = buat("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 68), Size = UDim2.fromOffset(420, 46), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextSize = 34, TextColor3 = EMAS, TextStrokeTransparency = 0.25, Text = "", TextTransparency = 1,
	}, gui)
	self.oleh = buat("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108), Size = UDim2.fromOffset(420, 20), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = PUTIH, TextStrokeTransparency = 0.4, Text = "", TextTransparency = 1,
	}, gui)
	-- darah sendiri di bawah tengah layar
	local dasar = buat("Frame", { Name = "DarahSendiri", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(220, 18), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false }, gui)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, dasar)
	local isi = buat("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, dasar)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, isi)
	local teks = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PUTIH, TextStrokeTransparency = 0.3, Text = "", ZIndex = 2 }, dasar)
	self.sendiri = { dasar = dasar, isi = isi, teks = teks }
	-- Gema: garis emas tipis di bawah darah, terisi tiap combo
	local g = buat("Frame", { Name = "Gema", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.fromOffset(220, 6), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false }, gui)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, g)
	local gi = buat("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = EMAS, BorderSizePixel = 0 }, g)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, gi)
	-- dua garis: 60 untuk Bintang dan empat elemen, ujungnya untuk lima elemen
	buat("Frame", { Name = "Batas", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.6, 0.5), Size = UDim2.new(0, 2, 1, 4), BackgroundColor3 = PUTIH, BorderSizePixel = 0, ZIndex = 2 }, g)
	self.gema = { dasar = g, isi = gi, nilai = 0, tampil = 0, sejak = -9 }
	-- uap Kabut Panas yang menutup pandangan, di bawah semua tombol
	local layarUap = buat("ScreenGui", { Name = "SkillUap", ResetOnSpawn = false, DisplayOrder = 1, IgnoreGuiInset = true, Enabled = false }, layar)
	self.uap = buat("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(232, 236, 240), BackgroundTransparency = 1, BorderSizePixel = 0 }, layarUap)
	buat("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.55, 0), NumberSequenceKeypoint.new(1, 0.45) }) }, self.uap)
	self.layarUap, self.kabut = layarUap, 0
	return self
end

function Papan.luka(self: any, p: Vector3, luka: number, kini: number)
	self.giliran = self.giliran % ANGKA + 1
	local q = self.angka[self.giliran]
	local geser = ({ -1.1, 1.1, 0 })[self.giliran % 3 + 1]
	q.p0, q.sejak, q.besar = p + Vector3.new(geser, 0.4, 0), kini, luka >= 9
	q.t.Text = if luka == math.floor(luka) then tostring(luka) else string.format("%.1f", luka)
	q.t.TextColor3 = if q.besar then EMAS else PUTIH
	q.p.Enabled = true
end

function Papan.combo(self: any, nama: string, oleh: string, kini: number)
	self.nama.Text, self.oleh.Text, self.namaSejak = nama, oleh, kini
end

function Papan.isiGema(self: any, n: number, kini: number)
	self.gema.nilai, self.gema.sejak = n, kini
end

local function statusnya(b: any, kini: number): string
	local teks = {}
	for _, nama in { "Perisai", "Beku", "Terbakar", "Lambat", "Retak", "Licin", "Kabur", "Basah", "Sunyi", "Teguh", "Gesit" } do
		if (b.status[nama] or 0) > kini then
			table.insert(teks, TULISAN[nama])
		end
	end
	return table.concat(teks, ", ")
end

-- sasaran: { { b = darah dan statusnya, p = letak papan, nama = teks atau nil } }; saya = petarung sendiri atau nil
function Papan.gambar(self: any, kini: number, sasaran: { any }, saya: any)
	for i = 1, math.max(#sasaran, #self.darah) do
		local q, d = sasaran[i], self.darah[i] or papanDarah(self, i)
		if d.p.Enabled ~= (q ~= nil) then
			d.p.Enabled = q ~= nil
		end
		if not q then
			continue
		end
		local b = q.b
		d.a.WorldPosition = q.p
		local u = math.clamp(b.darah / b.maks, 0, 1)
		if d.nilai ~= u then
			d.nilai = u
			d.isi.Size, d.isi.BackgroundColor3 = UDim2.fromScale(u, 1), warnaDarah(u)
		end
		local t = statusnya(b, kini)
		t = q.bocor or (if t ~= "" then t else q.nama or "")
		if d.teks.Text ~= t then
			d.teks.Text = t
		end
	end
	local s = self.sendiri
	s.dasar.Visible = saya ~= nil
	if saya then
		local u = math.clamp(saya.darah / saya.maks, 0, 1)
		local t = statusnya(saya, kini)
		s.isi.Size, s.isi.BackgroundColor3 = UDim2.fromScale(u, 1), warnaDarah(u)
		s.teks.Text = if saya.jatuh then "Tumbang" elseif t ~= "" then `{math.ceil(saya.darah)}, {t}` else tostring(math.ceil(saya.darah))
	end
	local g = self.gema
	g.dasar.Visible = saya ~= nil
	g.tampil += (g.nilai - g.tampil) * 0.12
	g.isi.Size = UDim2.fromScale(math.clamp(g.tampil / 100, 0, 1), 1)
	-- berdenyut selama cukup untuk jurus besar
	local cukup = if g.nilai >= 60 then 0.25 + 0.25 * math.sin(kini * 5) else 0
	g.isi.BackgroundColor3 = EMAS:Lerp(PUTIH, math.max(cukup, math.clamp(1 - (kini - g.sejak) / 0.6, 0, 1)))
	-- uapnya menebal dan menipis perlahan
	local tebal = if saya and not saya.jatuh and (saya.status.Kabur or 0) > kini then 0.72 + 0.06 * math.sin(kini * 2.3) else 0
	self.kabut += (tebal - self.kabut) * 0.08
	self.layarUap.Enabled = self.kabut > 0.02
	self.uap.BackgroundTransparency = 1 - self.kabut
	for _, q in self.angka do
		if q.p.Enabled then
			local u = (kini - q.sejak) / 0.8
			if u >= 1 then
				q.p.Enabled = false
			else
				q.a.WorldPosition = q.p0 + Vector3.new(0, 2.6 * (1 - (1 - u) ^ 2), 0)
				q.t.TextTransparency = u ^ 3
				q.t.TextStrokeTransparency = 0.2 + 0.8 * u ^ 3
				q.t.TextSize = (if q.besar then 32 else 24) * (1 + 0.5 * math.max(0, 1 - u * 5))
			end
		end
	end
	local v = kini - self.namaSejak
	local pudar = if v < 1.6 then math.clamp((v - 1.2) / 0.4, 0, 1) else 1
	self.alasNama.Size = UDim2.fromOffset(math.max(180, self.nama.TextBounds.X) + 48, 70)
	self.alasNama.BackgroundTransparency = 0.45 + 0.55 * pudar
	self.nama.TextTransparency, self.oleh.TextTransparency = pudar, pudar
	self.nama.TextStrokeTransparency, self.oleh.TextStrokeTransparency = 0.25 + 0.75 * pudar, 0.4 + 0.6 * pudar
	self.nama.TextSize = 34 * (1 + 0.35 * math.max(0, 1 - v * 6))
end

return Papan
