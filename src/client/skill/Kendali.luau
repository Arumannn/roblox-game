--!strict
-- Tombol skill. HP: ketuk = simbol pertama, tahan lalu geser = lima lainnya. Komputer: 1 sampai 5, atau tahan angka lalu Q E R F G.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local buat = (require(script.Parent.Papan) :: any).buat

local TAHAN = 0.18 -- detik sebelum kipas pilihan terbuka
local UKURAN, JARAK = 66, 126
local GELAP, PUTIH = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1)
local WARNA = { api = Color3.fromRGB(226, 88, 24), angin = Color3.fromRGB(116, 158, 146), es = Color3.fromRGB(52, 142, 190), petir = Color3.fromRGB(206, 158, 20), tanah = Color3.fromRGB(150, 102, 58) }
-- gambar di tombol: { nama, { geser x, y, ukuran } ... }
local GAMBAR = { api = { "ikon_api", { 0, 6, 36 } }, es = { "ikon_es", { 0, 6, 36 } }, angin = { "ikon_angin", { 0, 6, 38 } }, petir = { "ikon_petir", { 0, 6, 36 } }, tanah = { "ikon_tanah", { 0, 6, 38 } } }
-- arah tombol elemen dari tombol lompat, dan arah pilihan dari tombol elemen
local LINGKAR = { Vector2.new(-112, 6), Vector2.new(-88, -80), Vector2.new(-4, -116), Vector2.new(-188, -40), Vector2.new(-156, -130) }
-- pilihan berjajar tiap 30 derajat, mulai dari sudut ini untuk tiap tombol supaya tidak keluar layar
-- isinya simbol kedua sampai keenam dari bekal; simbol pertama keluar saat tombolnya diketuk
local BANYAK, JARAK_SUDUT, AWAL = 5, 30, { 184, 188, 206, 188, 200 }
local HURUF = { "Q", "E", "R", "F", "G" }
local function arahPilihan(tombol: number, i: number): Vector2
	local a = math.rad(AWAL[tombol] - (i - 1) * JARAK_SUDUT)
	return Vector2.new(math.cos(a), -math.sin(a))
end
local KUNCI = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5 }
local PILIH = { [Enum.KeyCode.Q] = 2, [Enum.KeyCode.E] = 3, [Enum.KeyCode.R] = 4, [Enum.KeyCode.F] = 5, [Enum.KeyCode.G] = 6, [Enum.KeyCode.T] = 7 } -- T = Bintang

local Kendali = {}
Kendali.__index = Kendali

local function bulatkan(x: Instance)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, x)
end

-- tekan(elemen, peran) dipanggil saat pilihan sudah pasti
function Kendali.baru(tekan: (string, string) -> (), waktu: () -> number): any
	local layar = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = buat("ScreenGui", { Name = "SkillTombol", ResetOnSpawn = false, DisplayOrder = 7, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, layar)
	local self = setmetatable({ tekan = tekan, waktu = waktu, gui = gui, tombol = {}, siap = {}, racik = nil, pegang = nil, pesanSejak = -9, terlihat = true, padaKunci = nil, bekal = table.move(Data.PERAN, 1, Data.BEKAL, 1, {}) }, Kendali)
	for i, e in Data.ELEMEN do
		local t = buat("TextButton", { Name = e, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(UKURAN, UKURAN), BackgroundColor3 = WARNA[e], BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "", ZIndex = 2 }, gui)
		bulatkan(t)
		local garis = buat("UIStroke", { Color = PUTIH, Thickness = 2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, t)
		local id = Nomor.gambar[GAMBAR[e][1]]
		for j, g in GAMBAR[e] do
			if id and j > 1 then
				buat("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, g[1], 0, g[2]), Size = UDim2.fromOffset(g[3], g[3]), BackgroundTransparency = 1, Image = "rbxassetid://" .. id, ZIndex = 3 }, t)
			end
		end
		local nama = buat("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = PUTIH, TextStrokeTransparency = 0.6, Text = Data.NAMA_ELEMEN[e], ZIndex = 3 }, t)
		local tutup = buat("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GELAP, BackgroundTransparency = 0.35, Visible = false, ZIndex = 4 }, t)
		bulatkan(tutup)
		local hitung = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = PUTIH, Text = "", ZIndex = 5 }, tutup)
		local jadi = buat("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -4, if i == 3 then 0.16 else 0.5, 0), Size = UDim2.fromOffset(124, 24), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255, 224, 122), Text = "", Visible = false, ZIndex = 6 }, t)
		buat("UICorner", { CornerRadius = UDim.new(0, 8) }, jadi)
		self.tombol[i] = { e = e, t = t, garis = garis, nama = nama, tutup = tutup, hitung = hitung, jadi = jadi }
		t.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				self:mulaiPegang(i, input)
			end
		end)
	end
	self.pilihan = {}
	for i = 1, BANYAK do
		local p = buat("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(66, 50), BackgroundColor3 = GELAP, BackgroundTransparency = 0.1, Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, TextColor3 = PUTIH, Text = "", Visible = false, ZIndex = 20 }, gui)
		buat("UICorner", { CornerRadius = UDim.new(0, 14) }, p)
		local g = buat("UIStroke", { Color = PUTIH, Thickness = 2, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
		self.pilihan[i] = { p = p, nomor = i, garis = g }
	end
	self.pesan = buat("TextLabel", { Name = "Pesan", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -38), Size = UDim2.fromOffset(250, 28), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = PUTIH, Text = "", Visible = false, ZIndex = 8 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 8) }, self.pesan)

	UserInputService.InputChanged:Connect(function(input: InputObject)
		local g = self.pegang
		if g and g.input and (input == g.input or (g.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			g.kini = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local g = self.pegang
		if g and g.input and (input == g.input or (g.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			self:lepasPegang()
		elseif g and g.kunci and input.KeyCode == g.kunci then
			self:lepasPegang()
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, dipakai: boolean)
		if dipakai then
			return
		end
		local i = KUNCI[input.KeyCode]
		if i and self.padaKunci then
			self.padaKunci(i)
		elseif i and self.tombol[i] then
			self.pegang = { i = i, mulai = os.clock(), kunci = input.KeyCode }
		elseif PILIH[input.KeyCode] and self.pegang and self.pegang.kunci then
			local g = self.pegang
			self.pegang = nil
			self.tekan(self.tombol[g.i].e, self.bekal[PILIH[input.KeyCode]] or Data.BINTANG)
		end
	end)
	return self
end

function Kendali.mulaiPegang(self: any, i: number, input: InputObject)
	if self.pegang then
		return -- satu jari satu skill
	end
	local p = Vector2.new(input.Position.X, input.Position.Y)
	self.pegang = { i = i, mulai = os.clock(), input = input, awal = p, kini = p }
end

-- pilihan yang sedang dituju jari, dihitung dari arah gesernya
function Kendali.tujuan(self: any): any
	local g = self.pegang
	if not g or not g.input then
		return nil
	end
	local d = g.kini - g.awal
	if d.Magnitude < 26 then
		return nil
	end
	local terbaik, nilai = nil, 0.75
	for _, k in self.pilihan do
		local v = d.Unit:Dot(arahPilihan(g.i, k.nomor))
		if v > nilai then
			terbaik, nilai = k, v
		end
	end
	return terbaik
end

function Kendali.lepasPegang(self: any)
	local g = self.pegang
	local tujuan = self:tujuan()
	self.pegang = nil
	local e = self.tombol[g.i].e
	if tujuan then
		self.tekan(e, self.bekal[tujuan.nomor + 1])
	elseif os.clock() - g.mulai < TAHAN + 0.12 then
		self.tekan(e, self:ulangan(e) or self.bekal[1])
	end
	-- ditahan lalu dilepas tanpa memilih = batal
end

-- Skill dua babak (Kumparan, Batu Pijak, Pulang Kilat): sampai waktunya habis, mengetuk elemennya menjalankan babak keduanya
function Kendali.pakaiUlang(self: any, kunci: string?, sampai: number)
	self.ulang = if kunci then { kunci = kunci, sampai = sampai } else nil
	if kunci then
		self:beriPesan(`Ketuk {Data.NAMA_ELEMEN[Data.SKILL[kunci].elemen]} lagi untuk melepas {Data.SKILL[kunci].nama}`)
	end
end
-- peran skill yang babak keduanya masih menunggu di elemen ini
function Kendali.ulangan(self: any, elemen: string): string?
	local u = self.ulang
	local s = if u and self.waktu() < u.sampai then Data.SKILL[u.kunci] else nil
	return if s and s.elemen == elemen then s.peran else nil
end

function Kendali.beriPesan(self: any, teks: string)
	self.pesan.Text, self.pesan.Visible, self.pesanSejak = teks, true, os.clock()
end

-- pusat dan jari-jari tombol lompat bawaan Roblox, supaya tombol skill mengikutinya di semua ukuran layar
function Kendali.lompat(self: any): (Vector2, number)
	local g = self.gui
	local asal = g.AbsolutePosition
	local t = Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
	local j = t and t:FindFirstChild("JumpButton", true)
	if j and j:IsA("GuiObject") and j.AbsoluteSize.X > 0 then
		return j.AbsolutePosition + j.AbsoluteSize / 2 - asal, j.AbsoluteSize.Y / 2
	end
	return g.AbsoluteSize - Vector2.new(60, 56), 35
end

-- Tombol tahan-geser bisa disembunyikan saat mantranya digambar; pesan di bawah layar tetap jalan.
-- padaKunci(i) menerima tombol angka komputer selama tombolnya disembunyikan
function Kendali.sembunyi(self: any, ya: boolean, padaKunci: ((number) -> ())?)
	self.pegang = nil
	self.padaKunci = if ya then padaKunci else nil
	self.terlihat = not ya
	for _, b in self.tombol do
		b.t.Visible = not ya
	end
	for _, k in self.pilihan do
		k.p.Visible = false
	end
end

function Kendali.gambar(self: any)
	local kini = self.waktu()
	if self.pesan.Visible and os.clock() - self.pesanSejak > 1.6 then
		self.pesan.Visible = false
	end
	if not self.terlihat then
		return
	end
	local pusat = self:lompat()
	local sesudah = if self.racik and kini < self.racik.u then self.racik else nil
	for i, b in self.tombol do
		local p = pusat + LINGKAR[i]
		b.t.Position = UDim2.fromOffset(p.X, p.Y)
		local sisa = (self.siap[b.e] or 0) - kini
		local dalam = sesudah and table.find(sesudah.elemen, b.e)
		b.tutup.Visible = sisa > 0 and not dalam
		local lagi = self:ulangan(b.e) ~= nil
		b.tutup.Visible = b.tutup.Visible or lagi
		b.hitung.TextColor3 = if lagi then Color3.fromRGB(255, 224, 122) else PUTIH
		if lagi then
			b.hitung.Text = "Lagi"
		elseif sisa > 0 then
			b.hitung.Text = tostring(math.ceil(sisa))
		end
		-- sedang meracik: tombol lain menunjukkan jurus yang akan terjadi
		local nama = ""
		if sesudah and not dalam and sisa <= 0 then
			local coba = table.clone(sesudah.k)
			table.insert(coba, Data.kunci(b.e, self.bekal[1]))
			local h = Racik.campur(coba)
			nama = if h then h.nama else ""
		elseif sesudah and dalam == #sesudah.elemen then
			nama = "Ketuk lagi: keluar"
		end
		b.jadi.Visible = nama ~= "" and self.pegang == nil
		b.jadi.Text = nama
		b.garis.Transparency = if dalam then 0 else 0.45
		b.garis.Thickness = if dalam then 4 else 2
	end
	local g = self.pegang
	local buka = g ~= nil and (os.clock() - g.mulai > TAHAN or self:tujuan() ~= nil)
	local tujuan = if buka then self:tujuan() else nil
	for _, k in self.pilihan do
		k.p.Visible = buka
		if buka then
			local b = self.tombol[g.i]
			local pos = pusat + LINGKAR[g.i] + arahPilihan(g.i, k.nomor) * JARAK
			k.p.Position = UDim2.fromOffset(pos.X, pos.Y)
			local s = Data.SKILL[Data.kunci(b.e, self.bekal[k.nomor + 1])]
			local teks = s.nama
			if g.kunci then
				teks = HURUF[k.nomor] .. ": " .. teks
			end
			k.p.Text = teks
			k.p.BackgroundColor3 = if tujuan == k then WARNA[b.e] else GELAP
			k.garis.Transparency = if tujuan == k then 0 else 0.6
		end
	end
end

return Kendali
