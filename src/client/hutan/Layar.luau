--!strict
-- Tampilan di layar HP: baris angka, empat tombol besar di atas, dan tabel hasil tes.
local Players = game:GetService("Players")

local Layar = {}

local GELAP, TERANG, HIJAU = Color3.fromRGB(12, 20, 28), Color3.new(1, 1, 1), Color3.fromRGB(70, 150, 90)

local function buat(kelas: string, sifat: { [string]: any }, induk: Instance): any
	local x = Instance.new(kelas) :: any
	for k, v in sifat do
		x[k] = v
	end
	x.Parent = induk
	return x
end

local function sudut(x: Instance)
	buat("UICorner", { CornerRadius = UDim.new(0, 8) }, x)
end

function Layar.baru()
	local gui = Instance.new("ScreenGui")
	gui.Name = "TesHutan"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

	local angka = buat("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 30),
		Size = UDim2.new(1, -16, 0, 26),
		BackgroundTransparency = 0.35,
		BackgroundColor3 = GELAP,
		TextColor3 = TERANG,
		Font = Enum.Font.GothamMedium,
		TextSize = 15,
		Text = "Memuat hutan...",
	}, gui)
	buat("UISizeConstraint", { MaxSize = Vector2.new(620, 26) }, angka)
	sudut(angka)

	local baris = buat("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 62),
		Size = UDim2.new(1, -16, 0, 44),
		BackgroundTransparency = 1,
		Visible = false,
	}, gui)
	buat("UISizeConstraint", { MaxSize = Vector2.new(620, 44) }, baris)
	buat("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}, baris)

	local layar = { gui = gui, angka = angka, baris = baris, tombol = {} :: { [string]: TextButton } }

	function layar.tambahTombol(nama: string, urutan: number, warna: Color3?, tekan: () -> ())
		local t = buat("TextButton", {
			LayoutOrder = urutan,
			Size = UDim2.new(0.25, -6, 1, 0),
			BackgroundColor3 = warna or GELAP,
			BackgroundTransparency = 0.15,
			TextColor3 = TERANG,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextWrapped = true,
			Text = nama,
		}, baris)
		sudut(t)
		t.Activated:Connect(tekan)
		layar.tombol[nama] = t
		return t
	end

	-- isi: daftar baris, tiap baris daftar teks; baris pertama judul kolom
	function layar.tabel(isi: { { string } }, catatan: string)
		local lama = gui:FindFirstChild("Tabel")
		if lama then
			lama:Destroy()
		end
		local bingkai = buat("Frame", {
			Name = "Tabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -24, 1, -16),
			BackgroundColor3 = GELAP,
			BackgroundTransparency = 0.05,
			ZIndex = 10,
		}, gui)
		buat("UISizeConstraint", { MaxSize = Vector2.new(720, 380) }, bingkai)
		sudut(bingkai)
		local n = #isi
		for i, kolom in isi do
			for j, teks in kolom do
				local lebar = if j == 1 then 0.3 else 0.7 / (#kolom - 1)
				local kiri = if j == 1 then 0 else 0.3 + (j - 2) * lebar
				buat("TextLabel", {
					Position = UDim2.new(kiri, 12, (i - 1) / (n + 2), 6),
					Size = UDim2.new(lebar, -12, 1 / (n + 2), 0),
					BackgroundTransparency = 1,
					TextColor3 = TERANG,
					Font = if i == 1 then Enum.Font.GothamBold else Enum.Font.GothamMedium,
					TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = teks,
					ZIndex = 11,
				}, bingkai)
			end
		end
		buat("TextLabel", {
			Position = UDim2.new(0, 12, n / (n + 2), 4),
			Size = UDim2.new(1, -150, 2 / (n + 2), -8),
			BackgroundTransparency = 1,
			TextColor3 = TERANG,
			Font = Enum.Font.Gotham,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = catatan,
			ZIndex = 11,
		}, bingkai)
		local tutup = buat("TextButton", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -12, 1, -8),
			Size = UDim2.fromOffset(110, 44),
			BackgroundColor3 = HIJAU,
			TextColor3 = TERANG,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			Text = "Tutup",
			ZIndex = 11,
		}, bingkai)
		sudut(tutup)
		tutup.Activated:Connect(function()
			bingkai:Destroy()
		end)
	end

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return layar
end

Layar.HIJAU = HIJAU
return Layar
