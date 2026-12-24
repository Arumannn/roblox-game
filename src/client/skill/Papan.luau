--!strict
-- Tulisan di dunia dan di layar: darah boneka, angka luka, nama combo.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Papan = {}
Papan.__index = Papan

local GELAP, PUTIH, EMAS = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1), Color3.fromRGB(255, 216, 90)
local ANGKA = 14
local TULISAN = { Terbakar = "terbakar", Lambat = "lambat", Beku = "beku", Licin = "licin", Retak = "retak" }

function Papan.buat(kelas: string, sifat: { [string]: any }, induk: Instance?): any
	local x = Instance.new(kelas) :: any
	for k, v in sifat do
		x[k] = v
	end
	x.Parent = induk
	return x
end
local buat = Papan.buat

function Papan.baru(boneka: any): any
	local layar = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = buat("ScreenGui", { Name = "SkillPapan", ResetOnSpawn = false, DisplayOrder = 6, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets }, layar)
	local jangkar = buat("Part", { Name = "SkillPapan", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.identity }, Workspace)
	local self = setmetatable({ boneka = boneka, darah = {}, angka = {}, giliran = 0, gui = gui, nama = nil, namaSejak = -9 }, Papan)
	for id, b in boneka.daftar do
		local a = buat("Attachment", {}, jangkar)
		local p = buat("BillboardGui", { Size = UDim2.fromOffset(92, 30), AlwaysOnTop = false, MaxDistance = 110, LightInfluence = 0, Adornee = a, ResetOnSpawn = false }, layar)
		local dasar = buat("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 18), BackgroundColor3 = GELAP, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, p)
		buat("UICorner", { CornerRadius = UDim.new(1, 0) }, dasar)
		local isi = buat("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(139, 227, 106), BorderSizePixel = 0 }, dasar)
		buat("UICorner", { CornerRadius = UDim.new(1, 0) }, isi)
		local teks = buat("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, TextColor3 = PUTIH, TextStrokeTransparency = 0.4, Font = Enum.Font.GothamBold, TextSize = 13, Text = "" }, p)
		self.darah[id] = { a = a, p = p, isi = isi, teks = teks, b = b }
	end
	for i = 1, ANGKA do
		local a = buat("Attachment", {}, jangkar)
		local p = buat("BillboardGui", { Size = UDim2.fromOffset(120, 44), AlwaysOnTop = true, MaxDistance = 140, LightInfluence = 0, Adornee = a, Enabled = false, ResetOnSpawn = false }, layar)
		local t = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextStrokeTransparency = 0.2, Font = Enum.Font.GothamBlack, TextSize = 26, Text = "" }, p)
		self.angka[i] = { a = a, p = p, t = t, sejak = -9 }
	end
	-- alas gelap di belakang nama combo, supaya tetap terbaca di atas cahaya jurus yang terang
	self.alasNama = buat("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108), Size = UDim2.fromOffset(380, 70), BackgroundColor3 = GELAP, BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 14) }, self.alasNama)
	self.nama = buat("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 112), Size = UDim2.fromOffset(420, 46), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextSize = 34, TextColor3 = EMAS, TextStrokeTransparency = 0.25, Text = "", TextTransparency = 1,
	}, gui)
	self.oleh = buat("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 152), Size = UDim2.fromOffset(420, 20), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = PUTIH, TextStrokeTransparency = 0.4, Text = "", TextTransparency = 1,
	}, gui)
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

function Papan.gambar(self: any, kini: number)
	for _, d in self.darah do
		local b = d.b
		d.a.WorldPosition = self.boneka:kepala(b)
		local tampil = not b.jatuh
		if d.p.Enabled ~= tampil then
			d.p.Enabled = tampil
		end
		if d.nilai ~= b.darah then
			d.nilai = b.darah
			local u = math.clamp(b.darah / b.maks, 0, 1)
			d.isi.Size = UDim2.fromScale(u, 1)
			d.isi.BackgroundColor3 = if u > 0.5 then Color3.fromRGB(139, 227, 106) elseif u > 0.25 then Color3.fromRGB(255, 207, 74) else Color3.fromRGB(255, 106, 74)
		end
		local teks = {}
		for _, nama in { "Beku", "Terbakar", "Lambat", "Retak", "Licin" } do
			if (b.status[nama] or 0) > kini then
				table.insert(teks, TULISAN[nama])
			end
		end
		local t = table.concat(teks, ", ")
		if d.teks.Text ~= t then
			d.teks.Text = t
		end
	end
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
