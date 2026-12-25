--!strict
-- Layar memilih enam simbol yang dibawa. Satu simbol berlaku untuk kelima elemen, jadi enam simbol = 30 skill.
-- Isinya baru berlaku setelah server mengiyakan, supaya HP dan server selalu membawa simbol yang sama.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local buat = (require(script.Parent.Papan) :: any).buat
local Lukis = require(script.Parent.Lukis) :: any

local GELAP, KARTU, PUTIH, EMAS = Color3.fromRGB(12, 20, 28), Color3.fromRGB(30, 42, 54), Color3.new(1, 1, 1), Color3.fromRGB(255, 224, 122)
local UKURAN = Vector2.new(98, 72) -- satu kartu simbol

local Bekal = {}
Bekal.__index = Bekal

local function bulatkan(x: Instance, jari: number)
	buat("UICorner", { CornerRadius = UDim.new(0, jari) }, x)
end

-- simpan(daftar) dipanggil saat pemain menekan Pakai
function Bekal.baru(induk: Instance, simpan: ({ string }) -> ()): any
	local gui = buat("ScreenGui", { Name = "SkillBekal", ResetOnSpawn = false, DisplayOrder = 10, Enabled = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, induk)
	-- tombol, supaya sentuhan di sela kartu tidak memutar kamera
	local alas = buat("TextButton", { Name = "Alas", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -24, 1, -16), BackgroundColor3 = GELAP, BackgroundTransparency = 0.06, AutoButtonColor = false, Text = "" }, gui)
	buat("UISizeConstraint", { MaxSize = Vector2.new(660, 420) }, alas)
	bulatkan(alas, 14)
	local judul = buat("TextLabel", { Name = "Judul", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -240, 0, 44), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = PUTIH, TextWrapped = true, Text = "" }, alas)
	local function tombol(nama: string, teks: string, kanan: number, warna: Color3, huruf: Color3): any
		local t = buat("TextButton", { Name = nama, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -kanan, 0, 8), Size = UDim2.fromOffset(100, 44), BackgroundColor3 = warna, TextColor3 = huruf, Font = Enum.Font.GothamBold, TextSize = 16, Text = teks, ZIndex = 2 }, alas)
		bulatkan(t, 10)
		return t
	end
	local pakai, tutup = tombol("Pakai", "Pakai", 12, EMAS, GELAP), tombol("Tutup", "Batal", 120, KARTU, PUTIH)
	local self = setmetatable({ gui = gui, judul = judul, pakai = pakai, elemen = Data.ELEMEN[1], isi = {} :: { string }, awal = {} :: { string }, kartu = {}, tab = {} }, Bekal)

	-- baris elemen: hanya mengganti nama skill yang dibaca di kartu
	local baris = buat("Frame", { Name = "Elemen", Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 0, 44), BackgroundTransparency = 1 }, alas)
	buat("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, baris)
	for i, e in Data.ELEMEN do
		local t = buat("TextButton", { Name = e, LayoutOrder = i, Size = UDim2.fromOffset(60, 44), BackgroundColor3 = KARTU, TextColor3 = PUTIH, Font = Enum.Font.GothamBold, TextSize = 15, Text = Data.NAMA_ELEMEN[e] }, baris)
		bulatkan(t, 10)
		self.tab[e] = t
		t.Activated:Connect(function()
			self.elemen = e
			self:segarkan()
		end)
	end

	local wadah = buat("ScrollingFrame", { Name = "Simbol", Position = UDim2.fromOffset(12, 110), Size = UDim2.new(1, -20, 1, -120), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, alas)
	buat("UIGridLayout", { CellSize = UDim2.fromOffset(UKURAN.X, UKURAN.Y), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, wadah)
	buat("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 9) }, wadah)
	for i, peran in Data.PERAN do
		if peran == Data.BINTANG then
			continue -- selalu ada, tidak perlu dipilih
		end
		local t = buat("TextButton", { Name = peran, LayoutOrder = i, BackgroundColor3 = KARTU, AutoButtonColor = false, Text = "" }, wadah)
		bulatkan(t, 10)
		local garis = buat("UIStroke", { Color = EMAS, Thickness = 3, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, t)
		local nama = buat("TextLabel", { Name = "Nama", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -8, 0, 28), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, TextColor3 = PUTIH, Text = "" }, t)
		local nomor = buat("TextLabel", { Name = "Nomor", Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = EMAS, TextColor3 = GELAP, Font = Enum.Font.GothamBlack, TextSize = 13, Text = "", Visible = false }, t)
		bulatkan(nomor, 9)
		local k = { peran = peran, garis = garis, nama = nama, nomor = nomor, pena = Lukis.pena(t, 2) }
		self.kartu[i] = k
		t.Activated:Connect(function()
			self:ketuk(peran)
		end)
	end
	tutup.Activated:Connect(function()
		gui.Enabled = false
	end)
	pakai.Activated:Connect(function()
		if #self.isi == Data.BEKAL then
			gui.Enabled = false
			simpan(table.clone(self.isi))
		end
	end)
	return self
end

function Bekal.buka(self: any, daftar: { string }, warna: { [string]: Color3 })
	self.isi, self.warna = table.clone(daftar), warna
	self.pesan = nil
	self.gui.Enabled = true
	self:segarkan()
end

function Bekal.ketuk(self: any, peran: string)
	local i = table.find(self.isi, peran)
	self.pesan = nil
	if i then
		table.remove(self.isi, i)
	elseif #self.isi < Data.BEKAL then
		table.insert(self.isi, peran)
	else
		self.pesan = "Sudah enam. Ketuk satu yang terpilih untuk melepasnya."
	end
	self:segarkan()
end

function Bekal.segarkan(self: any)
	local e = self.elemen
	local n = #self.isi
	self.judul.Text = self.pesan or (if n < Data.BEKAL then `Pilih {Data.BEKAL - n} simbol lagi` else "Enam simbol siap dibawa. Bintang selalu ikut.")
	self.pakai.BackgroundTransparency = if n == Data.BEKAL then 0 else 0.6
	for nama, t in self.tab do
		t.BackgroundColor3 = if nama == e then self.warna[nama]:Lerp(GELAP, 0.35) else KARTU
	end
	for _, k in self.kartu do
		local i = table.find(self.isi, k.peran)
		k.nama.Text = Data.SKILL[Data.kunci(e, k.peran)].nama
		k.garis.Transparency = if i then 0 else 1
		k.nomor.Visible, k.nomor.Text = i ~= nil, tostring(i or "")
		k.pena:gambar(Lukis.rapi(k.peran, Vector2.new(UKURAN.X / 2, 22), 15), self.warna[e], 2.5, 0)
	end
end

return Bekal
