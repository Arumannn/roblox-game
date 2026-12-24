--!strict
-- Panah di tepi layar yang menunjuk lawan di luar pandangan, dengan jaraknya. Arena luas, jadi lawan mudah hilang.
local Workspace = game:GetService("Workspace")
local buat = (require(script.Parent.Papan) :: any).buat

local Penanda = {}
Penanda.__index = Penanda
local TEPI = 46 -- jarak dari tepi layar

-- p = titik di layar (piksel), z = kedalaman (negatif = di belakang kamera), layar = ukuran layar.
-- Hasil: tempat panah dan arahnya (radian), atau nil kalau titiknya sudah terlihat.
function Penanda.hitung(p: Vector2, z: number, layar: Vector2): (Vector2?, number)
	local tengah = layar / 2
	if z > 0 and p.X > 0 and p.X < layar.X and p.Y > 0 and p.Y < layar.Y then
		return nil, 0
	end
	local d = p - tengah
	if z <= 0 then
		-- yang di belakang kamera terproyeksi terbalik; dibalik lagi dan diletakkan di bawah
		d = Vector2.new(-d.X, math.abs(d.Y) + layar.Y)
	end
	if d.Magnitude < 0.01 then
		d = Vector2.new(0, 1)
	end
	local batas = tengah - Vector2.new(TEPI, TEPI)
	local u = math.min(if math.abs(d.X) > 0.01 then batas.X / math.abs(d.X) else math.huge, if math.abs(d.Y) > 0.01 then batas.Y / math.abs(d.Y) else math.huge)
	return tengah + d * u, math.atan2(d.Y, d.X)
end

function Penanda.baru(gui: Instance): any
	return setmetatable({ gui = gui, isi = {} :: { any } }, Penanda)
end

local function tambah(self: any): any
	local bulat = buat("Frame", { Name = "Penanda", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(12, 20, 28), BackgroundTransparency = 0.25, Visible = false, ZIndex = 5 }, self.gui)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, bulat)
	buat("UIStroke", { Color = Color3.fromRGB(255, 106, 74), Thickness = 2 }, bulat)
	-- panahnya persegi miring yang menonjol di pinggir lingkaran
	local panah = buat("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 106, 74), BorderSizePixel = 0, ZIndex = 4 }, bulat)
	local teks = buat("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), Text = "", ZIndex = 6 }, bulat)
	local d = { bulat = bulat, panah = panah, teks = teks }
	table.insert(self.isi, d)
	return d
end

-- lawan = letak tiap lawan yang masih berdiri; dari = letak sendiri
function Penanda.gambar(self: any, lawan: { Vector3 }, dari: Vector3?)
	local kamera = Workspace.CurrentCamera
	local layar = self.gui.AbsoluteSize
	for i = 1, math.max(#lawan, #self.isi) do
		local d = self.isi[i] or tambah(self)
		local tempat: Vector2?, sudut = nil, 0
		if lawan[i] and dari then
			local q = kamera:WorldToScreenPoint(lawan[i])
			tempat, sudut = Penanda.hitung(Vector2.new(q.X, q.Y) - self.gui.AbsolutePosition, q.Z, layar)
		end
		d.bulat.Visible = tempat ~= nil
		if tempat and dari then
			d.bulat.Position = UDim2.fromOffset(tempat.X, tempat.Y)
			d.panah.Position = UDim2.new(0.5, math.cos(sudut) * 25, 0.5, math.sin(sudut) * 25)
			d.teks.Text = tostring(math.floor((lawan[i] - dari).Magnitude + 0.5))
		end
	end
end

return Penanda
