--!strict
-- Mengeluarkan mantra dengan menggambar: pilih elemen, lalu gambar bentuknya di lingkaran kanan. Jempol kiri tetap menggerakkan tokoh.
-- HP hanya mengenali bentuk dan mengirim pilihannya; boleh atau tidaknya keluar tetap ditentukan server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local Goresan = require(bersama:WaitForChild("Goresan")) :: any
local buat = (require(script.Parent.Papan) :: any).buat

local GELAP, PUTIH, EMAS, ABU = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1), Color3.fromRGB(255, 224, 122), Color3.fromRGB(150, 158, 166)
local WARNA = { api = Color3.fromRGB(255, 122, 40), angin = Color3.fromRGB(168, 236, 214), es = Color3.fromRGB(104, 204, 255), petir = Color3.fromRGB(255, 216, 70), tanah = Color3.fromRGB(226, 168, 104) }
local TOMBOL = { api = Color3.fromRGB(226, 88, 24), angin = Color3.fromRGB(116, 158, 146), es = Color3.fromRGB(52, 142, 190), petir = Color3.fromRGB(206, 158, 20), tanah = Color3.fromRGB(150, 102, 58) }
local TITIK = 28 -- titik waktu di pinggir lingkaran gambar
local U_TOMBOL = 54
local KEPING = Vector2.new(58, 54) -- ukuran satu petunjuk bentuk
local CELAH = 3

local Lukis = {}
Lukis.__index = Lukis

-- ---------- pena: garis patah dari potongan yang ujungnya bulat ----------
local Pena = {}
Pena.__index = Pena
local function pena(induk: Instance, z: number): any
	return setmetatable({ induk = induk, z = z, isi = {} :: { any }, pakai = 0 }, Pena)
end
-- semua = daftar goresan; goresan satu titik jadi bulatan
function Pena.gambar(self: any, semua: { { Vector2 } }, warna: Color3, tebal: number, tembus: number)
	local n = 0
	local function ruas(a: Vector2, b: Vector2)
		n += 1
		local i = n
		local f = self.isi[i]
		if not f then
			f = buat("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = self.z }, self.induk)
			buat("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
			self.isi[i] = f
		end
		local d, c = b - a, (a + b) / 2
		f.Position = UDim2.fromOffset(c.X, c.Y)
		f.Size = UDim2.fromOffset(d.Magnitude + tebal, tebal)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
		f.BackgroundColor3 = warna
		f.BackgroundTransparency = tembus
		f.Visible = true
	end
	for _, p in if tembus < 1 then semua else {} do
		if #p == 1 then
			ruas(p[1], p[1] + Vector2.new(tebal * 0.6, 0))
		end
		for i = 1, #p - 1 do
			ruas(p[i], p[i + 1])
		end
	end
	for i = n + 1, self.pakai do
		self.isi[i].Visible = false
	end
	self.pakai = n
end

-- simbol rapi di sekitar titik c, goresan demi goresan
local function rapi(peran: string, c: Vector2, r: number): { { Vector2 } }
	local h = {}
	for k, p in Goresan.RAPI[peran] do
		h[k] = {}
		for i, q in p do
			h[k][i] = c + q * r
		end
	end
	return h
end
Lukis.rapi, Lukis.pena, Lukis.WARNA = rapi, pena, WARNA

local function bulatkan(x: Instance, jari: UDim?)
	buat("UICorner", { CornerRadius = jari or UDim.new(1, 0) }, x)
end

-- Hanya jari yang benar-benar baru menyentuh di sini, bukan yang tergeser masuk dari tempat lain
local function ditekan(input: InputObject): boolean
	return input.UserInputState == Enum.UserInputState.Begin and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
end

-- ---------- susunan ----------
-- minta("tekan", elemen, peran), minta("gambar") saat ganti elemen, atau minta("tumpuk") saat menambah goresan; kendali memegang isi ulang dan racikan yang sedang jalan
function Lukis.baru(kendali: any, minta: (string, string?, string?) -> (), waktu: () -> number): any
	local layar = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = buat("ScreenGui", { Name = "SkillLukis", ResetOnSpawn = false, DisplayOrder = 7, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, layar)
	local self = setmetatable({
		gui = gui, kendali = kendali, minta = minta, waktu = waktu, elemen = Data.ELEMEN[1], tombol = {}, keping = {}, titik = {},
		tengah = Vector2.zero, jari = 86, gores = nil, sisa = nil, contoh = nil, susun = nil, bekal = {} :: { string }, ketSampai = 0, berhasil = 0, layar = Vector2.zero, aktif = true,
	}, Lukis)

	-- tombol, supaya sentuhan di sini tidak ikut memutar kamera
	local alas = buat("TextButton", { Name = "Alas", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = GELAP, BackgroundTransparency = 0.5, AutoButtonColor = false, Text = "", ZIndex = 1 }, gui)
	bulatkan(alas)
	self.garis = buat("UIStroke", { Color = WARNA.api, Thickness = 2, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, alas)
	self.alas = alas
	for i = 1, TITIK do
		local t = buat("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = PUTIH, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, gui)
		bulatkan(t)
		self.titik[i] = t
	end
	self.panduan, self.pijar, self.inti = pena(gui, 4), pena(gui, 5), pena(gui, 6)
	self.ket = buat("TextLabel", { Name = "Ket", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(146, 36), BackgroundColor3 = GELAP, BackgroundTransparency = 0.25, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true, TextColor3 = PUTIH, Text = "", Visible = false, ZIndex = 8 }, gui)
	bulatkan(self.ket, UDim.new(0, 8))

	for i, e in Data.ELEMEN do
		local t = buat("TextButton", { Name = e, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(U_TOMBOL, U_TOMBOL), BackgroundColor3 = TOMBOL[e], BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "", ZIndex = 2 }, gui)
		bulatkan(t)
		local garis = buat("UIStroke", { Color = PUTIH, Thickness = 2, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, t)
		local id = Nomor.gambar["ikon_" .. e]
		if id then
			buat("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Image = "rbxassetid://" .. id, ZIndex = 3 }, t)
		end
		buat("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PUTIH, TextStrokeTransparency = 0.6, Text = Data.NAMA_ELEMEN[e], ZIndex = 3 }, t)
		local tutup = buat("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GELAP, BackgroundTransparency = 0.35, Visible = false, ZIndex = 4 }, t)
		bulatkan(tutup)
		local hitung = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = PUTIH, Text = "", ZIndex = 5 }, tutup)
		self.tombol[i] = { e = e, t = t, garis = garis, tutup = tutup, hitung = hitung }
		t.InputBegan:Connect(function(input: InputObject)
			if ditekan(input) then
				self:pilih(i)
			end
		end)
	end
	-- keping ketujuh selalu Bintang, dibayar dengan Gema
	for i = 1, Data.BEKAL + 1 do
		local t = buat("TextButton", { Name = "simbol" .. i, Size = UDim2.fromOffset(KEPING.X, KEPING.Y), BackgroundColor3 = GELAP, BackgroundTransparency = 0.35, AutoButtonColor = false, Text = "", ZIndex = 2 }, gui)
		bulatkan(t, UDim.new(0, 10))
		local garis = buat("UIStroke", { Color = PUTIH, Thickness = 1, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, t)
		local nama = buat("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -2, 0, 26), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextWrapped = true, TextColor3 = PUTIH, Text = "", ZIndex = 3 }, t)
		local gambar = pena(t, 3)
		local k = { peran = if i > Data.BEKAL then Data.BINTANG else Data.PERAN[i], t = t, garis = garis, nama = nama, gambar = gambar, menyala = -9 }
		self.keping[i] = k
		-- mengetuk petunjuk menampilkan bentuknya samar di lingkaran, untuk ditiru
		t.Activated:Connect(function()
			self.contoh = { peran = k.peran, sampai = os.clock() + 5, lama = 5, tiru = true }
		end)
	end

	self:bawa(table.move(Data.PERAN, 1, Data.BEKAL, 1, {}))

	alas.InputBegan:Connect(function(input: InputObject)
		if ditekan(input) then
			self:mulai(input)
		end
	end)
	local function sama(input: InputObject): boolean
		local g = self.gores
		return g ~= nil and (input == g.input or (g.input.UserInputType == Enum.UserInputType.MouseButton1 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1)))
	end
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if sama(input) then
			self:gerak(input.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if sama(input) and input.UserInputType ~= Enum.UserInputType.MouseMovement then
			self:selesai()
		end
	end)
	return self
end

-- simbol yang dibawa: hanya ini yang dicari pengenalnya, jadi makin jarang tertukar
function Lukis.bawa(self: any, daftar: { string })
	self.bekal, self.tandaKeping, self.susun = table.clone(daftar), nil, nil
	table.insert(self.bekal, Data.BINTANG)
	for i, k in self.keping do
		k.peran = self.bekal[i]
	end
end

function Lukis.pakai(self: any, ya: boolean)
	self.aktif = ya
	self.gui.Enabled = ya
	self.gores = nil
end

function Lukis.tulis(self: any, teks: string, lama: number)
	self.ket.Text, self.ketSampai = teks, os.clock() + lama
end

local function racikan(self: any): any
	local r = self.kendali.racik
	return if r and self.waktu() < r.u then r else nil
end

-- Simbol yang sedang ditumpuk: masih disusun di server, atau baru induknya saja yang jadi dan belum bisa keluar sendiri
local function susunan(self: any): string?
	local s = self.susun
	if not s or s.e ~= self.elemen then
		return nil
	end
	local kini = os.clock()
	if s.sampai then
		return if kini < s.sampai then s.peran else nil
	end
	local r = racikan(self)
	if r and r.k[#r.k] == Data.kunci(s.e, s.peran) or kini - s.sejak < 0.35 then
		return s.peran
	end
	return nil
end

function Lukis.pilih(self: any, i: number)
	if not self.aktif then
		return
	end
	local e = self.tombol[i].e
	local r = racikan(self)
	local lagi = self.kendali:ulangan(e)
	if lagi and not r then
		self.minta("ulang", e, lagi) -- babak kedua skill yang masih menunggu
		return
	end
	if r and table.find(r.elemen, e) then
		if r.elemen[#r.elemen] == e then
			self.minta("cepat", e) -- mengetuk elemen terakhir lagi: keluar sekarang
		end
		self.elemen = e
		return
	end
	self.elemen = e
	if r and #r.elemen < Data.ATURAN.MAKS_ELEMEN then
		self.minta("gambar") -- minta racikannya ditahan sebentar selama menggambar
	end
end

-- letak jari dalam koordinat layar gambar ini
local function letak(self: any, p: Vector3): Vector2
	return Vector2.new(p.X, p.Y) - self.gui.AbsolutePosition
end

function Lukis.mulai(self: any, input: InputObject)
	local p = letak(self, input.Position)
	if not self.aktif or self.gores or (p - self.tengah).Magnitude > self.jari * 1.15 then
		return
	end
	self.gores = { input = input, p = { p } }
	local dari = susunan(self)
	if dari and racikan(self) and next(Goresan.boleh(self.bekal, dari)) then
		self.minta("tumpuk") -- racikannya ditahan sebentar selama goresan tambahannya digambar
	end
	self.sisa = nil
	self.ketSampai = 0
end

function Lukis.gerak(self: any, posisi: Vector3)
	local g = self.gores
	local p = letak(self, posisi)
	if (p - g.p[#g.p]).Magnitude >= 3 and #g.p < 240 then
		table.insert(g.p, p)
	end
end

local function sebut(jenis: string?): string
	return if jenis then Goresan.NAMA_JENIS[jenis] or "ketukan" else "bentuk lain"
end
local ALASAN = { kecil = function()
	return "Kekecilan, gambar lebih besar"
end, antara = function(h: any)
	return `Antara {sebut(h.mirip)} dan {sebut(h.kedua)}`
end, asing = function(h: any)
	return `Belum jelas.\nMaksudnya {sebut(h.mirip)}?`
end } :: { [string]: (any) -> string }

function Lukis.selesai(self: any)
	local g = self.gores
	self.gores = nil
	local kini = os.clock()
	local e = self.elemen
	local dari = susunan(self)
	local boleh = Goresan.boleh(self.bekal, dari)
	if dari and not next(boleh) then
		dari, boleh = nil, Goresan.boleh(self.bekal, nil) -- simbol ini tidak bisa ditumpuk lagi
	end
	local h = Goresan.kenali(g.p, self.jari, boleh)
	local peran = if h.nama then Goresan.sambung(dari, h.nama) else nil
	local gagal: string? = nil
	if not peran then
		gagal = ALASAN[h.alasan or "asing"](h)
		local mirip = if h.mirip then Goresan.sambung(dari, h.mirip) else nil
		if mirip then
			-- perlihatkan bentuk terdekatnya untuk dibandingkan
			self.contoh = { peran = mirip, sampai = kini + 2, lama = 2 }
		end
	elseif not dari then
		local r = racikan(self)
		if r and table.find(r.elemen, e) then
			gagal = "Pilih elemen lain untuk combo"
		elseif self.kendali:ulangan(e) ~= peran and (self.kendali.siap[e] or 0) > self.waktu() + Data.ATURAN.TOLERANSI then
			gagal = `{Data.NAMA_ELEMEN[e]} masih mengisi ulang`
		end
	end
	self.sisa = { p = g.p, sejak = kini, warna = if gagal then ABU else WARNA[e], peran = if gagal then nil else peran }
	if gagal then
		self:tulis(gagal, 2.2)
		return
	end
	self.contoh = nil
	if not table.find(self.bekal, peran :: string) then
		-- baru induknya: tunggu goresan berikutnya, belum mengirim apa pun
		self.susun = { e = e, peran = peran, sejak = kini, sampai = kini + 1.5 }
		self:tulis("Tambah satu goresan lagi", 1.5)
		return
	end
	self.susun = { e = e, peran = peran, sejak = kini }
	for _, k in self.keping do
		if k.peran == peran then
			k.menyala = kini
			self:tulis(k.nama.Text, 1)
		end
	end
	self.berhasil += 1
	self.minta("tekan", e, peran)
end

-- ---------- tata letak dan gambar ----------
local function tata(self: any)
	local ukuran = self.gui.AbsoluteSize
	local pusat, jari = self.kendali:lompat()
	if ukuran == self.layar and pusat == self.lompat then
		return
	end
	self.layar, self.lompat = ukuran, pusat
	-- di atas tombol lompat, di bawah petunjuk bentuk
	local atas, bawah = KEPING.Y + 14, pusat.Y - jari - 8
	local r = math.clamp((bawah - atas) / 2, 70, 120)
	self.jari = r
	self.tengah = Vector2.new(ukuran.X - r - 18, bawah - r)
	local c = self.tengah
	self.alas.Position, self.alas.Size = UDim2.fromOffset(c.X, c.Y), UDim2.fromOffset(r * 2, r * 2)
	self.ket.Position = UDim2.fromOffset(c.X, c.Y + r - 14)
	for i, t in self.titik do
		local a = (i - 1) / TITIK * 2 * math.pi - math.pi / 2
		t.Position = UDim2.fromOffset(c.X + math.cos(a) * r, c.Y + math.sin(a) * r)
	end
	-- elemen melengkung mengikuti sisi kiri lingkaran
	local luar = r + U_TOMBOL / 2 + 13
	local langkah = math.max(math.rad(26), 2 * math.asin((U_TOMBOL + 5) / 2 / luar))
	for i, b in self.tombol do
		-- yang paling atas tepat di bawah barisan petunjuk, sisanya turun menuju tombol lompat
		local a = math.pi + (2.35 - i) * langkah
		local p = c + Vector2.new(math.cos(a), math.sin(a)) * luar
		b.t.Position = UDim2.fromOffset(p.X, p.Y)
	end
	local lebar = #self.keping * (KEPING.X + CELAH) - CELAH
	local kiri = math.min(c.X - lebar / 2, ukuran.X - lebar - 8)
	for i, k in self.keping do
		k.t.Position = UDim2.fromOffset(kiri + (i - 1) * (KEPING.X + CELAH), c.Y - r - KEPING.Y - 9)
	end
end

local function gambarTombol(self: any, r: any, kini: number, jam: number)
	for _, b in self.tombol do
		local sisa = (self.kendali.siap[b.e] or 0) - kini
		local dalam = r and table.find(r.elemen, b.e)
		local pilih = b.e == self.elemen
		b.tutup.Visible = sisa > 0 and not dalam
		local lagi = self.kendali:ulangan(b.e) ~= nil and not r
		b.tutup.Visible = b.tutup.Visible or lagi
		b.hitung.TextColor3 = if lagi then EMAS else PUTIH
		if lagi then
			b.hitung.Text = "Lagi"
		elseif sisa > 0 then
			b.hitung.Text = tostring(math.ceil(sisa))
		end
		-- saat meracik, elemen yang masih bisa ditambahkan berdenyut
		local ajak = r and not dalam and sisa <= 0 and #r.elemen < Data.ATURAN.MAKS_ELEMEN
		local u = U_TOMBOL * (if pilih then 1.12 elseif ajak or lagi then 1.04 + 0.05 * math.sin(jam * 11) else 1)
		b.t.Size = UDim2.fromOffset(u, u)
		b.garis.Color = if dalam or lagi then EMAS else PUTIH
		b.garis.Thickness = if pilih or dalam then 4 else 2
		b.garis.Transparency = if pilih or dalam then 0 elseif ajak then 0.2 else 0.6
	end
end

local function gambarKeping(self: any, r: any, jam: number)
	local e = self.elemen
	local sambung = r and not table.find(r.elemen, e)
	-- isinya hanya berubah kalau elemen atau racikannya berganti
	local dari = susunan(self)
	local lanjut = if dari then Goresan.boleh(self.bekal, dari) else {}
	local tanda = e .. (if sambung then table.concat(r.k, "+") else "") .. (dari or "")
	for _, k in self.keping do
		if self.tandaKeping ~= tanda then
			local nama = Data.SKILL[Data.kunci(e, k.peran)].nama
			local gabung = false
			if sambung then
				-- kuning kalau langsung tercampur; putih berarti keluar sendiri sesudah yang sedang diracik
				local coba = table.clone(r.k)
				table.insert(coba, Data.kunci(e, k.peran))
				local h = Racik.campur(coba)
				if h then
					nama, gabung = h.nama, true
				end
			end
			k.nama.Text = nama
			k.nama.TextColor3 = if gabung then EMAS else PUTIH
			k.lanjut = dari ~= nil and Goresan.INDUK[k.peran] == dari and next(lanjut) ~= nil
			k.gambar:gambar(rapi(k.peran, Vector2.new(KEPING.X / 2, 14), 11), WARNA[e], 2, 0) -- garis tipis persis seperti yang digambar
		end
		local u = math.clamp((jam - k.menyala) / 0.6, 0, 1)
		k.t.BackgroundColor3 = WARNA[e]:Lerp(GELAP, u)
		-- yang bisa diteruskan dari simbol tadi berbingkai kuning
		k.garis.Color, k.garis.Thickness = if k.lanjut then EMAS else PUTIH, if k.lanjut then 2 else 1
		k.garis.Transparency = if k.lanjut then 0 else 0.8 * u
		if k.peran == Data.BINTANG then
			-- redup sampai Gemanya cukup, lalu berbingkai emas
			local cukup = (self.kendali.gema or 0) >= Data.ATURAN.GEMA.perlu.bintang
			k.t.BackgroundTransparency = if cukup then 0.2 else 0.7
			k.nama.TextTransparency = if cukup then 0 else 0.5
			k.garis.Color, k.garis.Thickness = if cukup then EMAS else PUTIH, if cukup then 2 else 1
			k.garis.Transparency = if cukup then 0.1 + 0.3 * (1 + math.sin(jam * 5)) / 2 else 0.85
		end
	end
	self.tandaKeping = tanda
end

local function gambarGoresan(self: any, jam: number)
	local g, s, c = self.gores, self.sisa, self.contoh
	-- panduan samar: diminta lewat petunjuk, atau bentuk terdekat setelah gagal
	if c and jam < c.sampai then
		local u = math.min(1, (c.sampai - jam) / 0.4)
		self.panduan:gambar(rapi(c.peran, self.tengah, self.jari * 0.62), WARNA[self.elemen], 3, 1 - 0.6 * u)
	else
		self.contoh = nil
		self.panduan:gambar({}, PUTIH, 1, 1)
	end
	if g then
		self.pijar:gambar({ g.p }, WARNA[self.elemen], 13, 0.62)
		self.inti:gambar({ g.p }, PUTIH, 4.5, 0)
	elseif s then
		local v = jam - s.sejak
		if s.peran then
			-- goresannya berganti jadi bentuk rapi yang menyala, mengembang, lalu hilang
			local u = math.clamp(v / 0.55, 0, 1)
			local besar = self.jari * (0.5 + 0.16 * math.min(1, v / 0.12) + 0.25 * u * u)
			local p = rapi(s.peran, self.tengah, besar)
			self.pijar:gambar(p, s.warna, 16, 0.45 + 0.55 * u)
			self.inti:gambar(p, PUTIH, 5.5, u * u)
			if u >= 1 then
				self.sisa = nil
			end
		else
			-- tidak dikenali: bergoyang, meredup, hilang
			local u = math.clamp(v / 0.7, 0, 1)
			local dx = Vector2.new(6 * math.sin(v * 42) * (1 - math.min(1, v / 0.3)), 0)
			local p = {}
			for i, q in s.p do
				p[i] = q + dx
			end
			self.pijar:gambar({}, s.warna, 1, 1)
			self.inti:gambar({ p }, s.warna, 4.5, 0.2 + 0.8 * u)
			if u >= 1 then
				self.sisa = nil
			end
		end
	else
		self.pijar:gambar({}, PUTIH, 1, 1)
		self.inti:gambar({}, PUTIH, 1, 1)
	end
end

function Lukis.gambar(self: any)
	if not self.aktif then
		return
	end
	tata(self)
	local kini, jam = self.waktu(), os.clock()
	local r = racikan(self)
	gambarTombol(self, r, kini, jam)
	gambarKeping(self, r, jam)
	gambarGoresan(self, jam)
	-- titik di pinggir padam satu per satu sampai jurusnya keluar
	if r and r.u ~= self.akhir then
		self.akhir, self.awal = r.u, kini
	end
	local menyala = if r then math.ceil((r.u - kini) / math.max(0.1, r.u - self.awal) * TITIK) else 0
	for i, t in self.titik do
		t.Visible = r ~= nil
		t.BackgroundTransparency = if i <= menyala then 0 else 0.8
	end
	self.garis.Color = WARNA[self.elemen]
	self.garis.Thickness = if self.gores then 4 else 2
	self.garis.Transparency = if self.gores then 0.05 else 0.35
	self.alas.BackgroundTransparency = if self.gores then 0.35 else 0.5
	local teks = jam < self.ketSampai
	if not teks and self.berhasil == 0 and not self.gores and not self.contoh then
		self.ket.Text, teks = "Gambar di sini", true
	end
	self.ket.Visible = teks
end

return Lukis
