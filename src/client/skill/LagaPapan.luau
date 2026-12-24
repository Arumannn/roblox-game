--!strict
-- Tampilan pertandingan: skor dan waktu di atas, hitung mundur di tengah, dan layar hasil.
local buat = (require(script.Parent.Papan) :: any).buat

local LagaPapan = {}
LagaPapan.__index = LagaPapan

local GELAP, PUTIH, EMAS = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1), Color3.fromRGB(255, 216, 90)
local KAMI, LAWAN = Color3.fromRGB(110, 214, 255), Color3.fromRGB(255, 138, 106)

local function tulisan(sifat: { [string]: any }, induk: any): any
	local dasar: { [string]: any } = { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = PUTIH, TextSize = 15, Text = "" }
	for k, v in sifat do
		dasar[k] = v
	end
	return buat("TextLabel", dasar, induk)
end

-- minta("lagi") atau minta("latihan") saat tombol hasil ditekan
function LagaPapan.baru(induk: Instance, saya: number, minta: (string) -> ()): any
	local gui = buat("ScreenGui", { Name = "SkillLaga", ResetOnSpawn = false, DisplayOrder = 8, Enabled = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets }, induk)
	local atas = buat("Frame", { Name = "Skor", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, -72, 0, 0), Size = UDim2.fromOffset(256, 30), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, atas)
	local self = setmetatable({ gui = gui, saya = saya, k = nil, tim = "A" }, LagaPapan)
	self.namaA = tulisan({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 62, 1, 0), TextSize = 13, TextColor3 = KAMI, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, atas)
	self.namaB = tulisan({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 62, 1, 0), TextSize = 13, TextColor3 = LAWAN, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, atas)
	self.skorA = tulisan({ Position = UDim2.fromOffset(72, 0), Size = UDim2.new(0, 24, 1, 0), TextSize = 20 }, atas)
	self.skorB = tulisan({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -72, 0, 0), Size = UDim2.new(0, 24, 1, 0), TextSize = 20 }, atas)
	self.waktu = tulisan({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 64, 1, 0), Font = Enum.Font.GothamBlack, TextSize = 16 }, atas)

	-- papan skornya bergeser ke kiri sedikit supaya tidak menutupi petunjuk bentuk di kanan atas
	-- hitung mundur dan pemenang ronde: alas gelap tipis supaya terbaca di atas cahaya jurus
	self.tengah = buat("Frame", { Name = "Tengah", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(260, 92), BackgroundColor3 = GELAP, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 18) }, self.tengah)
	self.judul = tulisan({ Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 20), TextSize = 16 }, self.tengah)
	self.besar = tulisan({ Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 54), Font = Enum.Font.GothamBlack, TextSize = 46, TextColor3 = EMAS }, self.tengah)

	self.hasil = buat("Frame", { Name = "Hasil", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 190), BackgroundColor3 = GELAP, BackgroundTransparency = 0.12, BorderSizePixel = 0, Active = true }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 18) }, self.hasil)
	self.hasilJudul = tulisan({ Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 44), Font = Enum.Font.GothamBlack, TextSize = 38 }, self.hasil)
	self.hasilSkor = tulisan({ Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 0, 24), TextSize = 17 }, self.hasil)
	local function tombol(nama: string, teks: string, x: number, warna: Color3, huruf: Color3, perintah: string): any
		local t = buat("TextButton", { Name = nama, Position = UDim2.fromOffset(x, 118), Size = UDim2.fromOffset(156, 50), BackgroundColor3 = warna, TextColor3 = huruf, Font = Enum.Font.GothamBold, TextSize = 16, Text = teks }, self.hasil)
		buat("UICorner", { CornerRadius = UDim.new(0, 12) }, t)
		t.Activated:Connect(function()
			minta(perintah)
		end)
		return t
	end
	self.lagi = tombol("Lagi", "Main lagi", 18, EMAS, GELAP, "lagi")
	tombol("Latihan", "Kembali latihan", 186, Color3.fromRGB(52, 66, 80), PUTIH, "latihan")
	return self
end

function LagaPapan.kosong(self: any)
	self.k, self.gui.Enabled = nil, false
end

local function sebutan(daftar: { any }, saya: number): string
	for _, q in daftar do
		if q.s == saya then
			return if #daftar > 1 then "Tim kamu" else "Kamu"
		end
	end
	return if #daftar == 1 then daftar[1].n elseif #daftar == 0 then "Lawan" else "Tim lawan"
end

function LagaPapan.kabar(self: any, k: any)
	self.k, self.gui.Enabled = k, true
	self.tim = "B"
	for _, q in k.tim.A do
		if q.s == self.saya then
			self.tim = "A"
		end
	end
	local lawan = if self.tim == "A" then "B" else "A"
	local skor = { A = k.a, B = k.b }
	self.namaA.Text, self.namaB.Text = sebutan(k.tim[self.tim], self.saya), sebutan(k.tim[lawan], self.saya)
	self.skorA.Text, self.skorB.Text = tostring(skor[self.tim]), tostring(skor[lawan])
	self.hasil.Visible = k.f == "selesai"
	self.lagi.Text = "Main lagi"
	if k.f == "selesai" then
		local menang = k.m == self.tim
		self.hasilJudul.Text = if k.m == "seri" then "Seri" elseif menang then "Menang!" else "Kalah"
		self.hasilJudul.TextColor3 = if menang then EMAS elseif k.m == "seri" then PUTIH else LAWAN
		self.hasilSkor.Text = `{self.namaA.Text} {skor[self.tim]}, {self.namaB.Text} {skor[lawan]}`
	end
end

-- lawan belum setuju main lagi
function LagaPapan.menunggu(self: any)
	self.lagi.Text = "Menunggu lawan"
end

-- Boleh bergerak selain saat hitung mundur
function LagaPapan.boleh(self: any): boolean
	return self.k == nil or self.k.f ~= "siap"
end

function LagaPapan.gambar(self: any, kini: number)
	local k = self.k
	if not k then
		return
	end
	local sisa = math.max(0, k.u - kini)
	local detik = math.ceil(sisa)
	self.waktu.Text = if k.f == "main" then string.format("%d:%02d", detik // 60, detik % 60) else `Ronde {k.r}`
	self.waktu.TextColor3 = if k.f == "main" and detik <= 10 then LAWAN else PUTIH
	-- "Mulai!" tertinggal sebentar di awal ronde
	local baru = k.f == "main" and kini < k.u - (k.l or 90) + 0.8
	self.tengah.Visible = k.f == "siap" or k.f == "jeda" or baru
	if k.f == "siap" then
		self.judul.Text, self.besar.Text, self.besar.TextSize = `Ronde {k.r}`, tostring(math.clamp(detik, 1, 3)), 46
	elseif baru then
		self.judul.Text, self.besar.Text, self.besar.TextSize = `Ronde {k.r}`, "Mulai!", 46
	elseif k.f == "jeda" then
		self.judul.Text = `Ronde {k.r} selesai`
		self.besar.Text = if k.m == "seri" then "Seri" elseif k.m == self.tim then "Kamu menang" else `{self.namaB.Text} menang`
		self.besar.TextSize = 30
	end
end

return LagaPapan
