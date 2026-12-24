--!strict
-- Cahaya tiap arena sepanjang hari, dan aturan bagian yang menyala: padam siang, menyala mulai senja, penuh saat malam.
local Suasana = {}

Suasana.WARNA_KILAU = { hutan = Color3.fromRGB(120, 255, 224), es = Color3.fromRGB(58, 155, 255), gurun = Color3.fromRGB(130, 255, 236) } :: { [string]: Color3 }
-- salju terang menelan warna tipis, jadi kilau di arena es dibuat dua kali lebih pekat
Suasana.PEKAT_KILAU = { es = 2 } :: { [string]: number }

-- jenis: jam mulai menyala, jam menyala penuh, bahan siang
local JENIS: { [string]: { any } } = {
	jamur = { 17.3, 18.2, Enum.Material.SmoothPlastic },
	lampu = { 17.5, 18.2, Enum.Material.SmoothPlastic },
	jendela = { 17.6, 18.4, Enum.Material.SmoothPlastic },
	bunga = { 17.8, 18.6, Enum.Material.SmoothPlastic },
	bulan = { 18, 19, Enum.Material.Marble },
	kristal = { 18, 19, Enum.Material.Glass },
	rune = { 18.1, 19.1, Enum.Material.SmoothPlastic },
	air = { 18.2, 19.2, Enum.Material.Glass },
	pasir = { 18, 19, Enum.Material.Sand },
	sihir = { 18.2, 19.3, Enum.Material.Neon },
	kunang = { 17.9, 18.8, Enum.Material.Neon },
	api = { 0, 0, Enum.Material.Neon },
}

function Suasana.nyala(jenis: string, jam: number): number
	local j = JENIS[jenis]
	if j == nil or j[2] == 0 then
		return 1
	end
	jam %= 24
	local x = if jam >= 12 then (jam - j[1]) / (j[2] - j[1]) else 1 - (jam - (24 - j[2])) / (j[2] - j[1])
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- { jam, langit-langit (OutdoorAmbient), warna matahari, terang, kabut, jarak kabut }
local HARI: { [string]: { { any } } } = {
	hutan = {
		{ 12, 0x8c9c94, 0xfff0cc, 2.6, 0xbfe0d0, 520 }, { 16.8, 0x8c8070, 0xffb866, 2.4, 0xe8c89c, 470 }, { 18, 0x5c5868, 0xff9058, 1.6, 0x8a6470, 400 }, { 20, 0x38585c, 0xbfe4ff, 1.1, 0x0d4248, 330 },
	},
	es = {
		{ 12, 0x9cacc4, 0xfff2dc, 2.2, 0xcfe4f4, 620 }, { 16.8, 0x98909c, 0xffcf9c, 2.2, 0xe8ccc4, 560 }, { 18, 0x68688c, 0xffa078, 1.5, 0x9c84a8, 520 }, { 20, 0x4c6490, 0xe8f2ff, 1.3, 0x4a78ba, 520 },
	},
	gurun = {
		{ 12, 0xa8947c, 0xfff2d4, 2.7, 0xf0dcb4, 640 }, { 16.8, 0x906860, 0xffdcae, 2.4, 0xe0804c, 560 }, { 18, 0x684858, 0xff8c54, 1.5, 0xa4584c, 520 }, { 20, 0x4c4870, 0xbccaff, 1.2, 0x382f64, 520 },
	},
}

local function warna(h: number): Color3
	return Color3.fromRGB(h // 65536, h // 256 % 256, h % 256)
end

function Suasana.cahaya(nama: string, jam: number): { [string]: any }
	local daftar = HARI[nama]
	-- pagi adalah kebalikan sore
	local j = math.max(12, if jam % 24 < 12 then 24 - jam % 24 else jam % 24)
	local a, b = daftar[1], daftar[#daftar]
	for i = 1, #daftar - 1 do
		if j >= daftar[i][1] and j <= daftar[i + 1][1] then
			a, b = daftar[i], daftar[i + 1]
			break
		end
	end
	if j > daftar[#daftar][1] then
		a = b
	end
	local k = if a == b then 0 else (j - a[1]) / (b[1] - a[1])
	return {
		OutdoorAmbient = warna(a[2]):Lerp(warna(b[2]), k),
		Ambient = warna(a[2]):Lerp(warna(b[2]), k),
		ColorShift_Top = warna(a[3]):Lerp(warna(b[3]), k),
		Brightness = a[4] + (b[4] - a[4]) * k,
		FogColor = warna(a[5]):Lerp(warna(b[5]), k),
		FogStart = 110,
		FogEnd = a[6] + (b[6] - a[6]) * k,
	}
end

-- Pasang tampilan satu bagian menyala untuk jam tertentu
function Suasana.pasang(part: BasePart, jam: number)
	local jenis = part:GetAttribute("Jenis") :: string
	local siang, malam = part:GetAttribute("Siang") :: Color3, part:GetAttribute("Malam") :: Color3
	local k = Suasana.nyala(jenis, jam)
	part.Material = if k > 0.3 then Enum.Material.Neon else JENIS[jenis][3]
	part.Color = siang:Lerp(malam, k)
	-- cahaya tanpa benda (aurora, kunang-kunang) hilang di siang hari
	if jenis == "sihir" then
		part.Transparency = 1 - 0.6 * k
	elseif jenis == "kunang" then
		part.Transparency = 1 - k
	end
end

return Suasana
