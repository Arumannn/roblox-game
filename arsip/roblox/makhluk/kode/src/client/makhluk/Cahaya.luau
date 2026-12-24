--!strict
-- Siang dan malam untuk semua bagian yang menyala, mengikuti PANDUAN-GAYA: siang warna biasa tanpa nyala,
-- menyala pelan saat senja, penuh saat malam. Jamnya dari Lighting.ClockTime, satu jam untuk semua makhluk.
local Lighting = game:GetService("Lighting")

local Cahaya = {}

local PLAIN = Color3.fromRGB(96, 104, 120)

export type Level = { mark: number, lamp: number }

local function smooth(value: number): number
	local clamped = math.clamp(value, 0, 1)
	return clamped * clamped * (3 - 2 * clamped)
end

local function between(clock: number, from: number, to: number): number
	if clock >= 12 then
		return smooth((clock - from) / (to - from))
	end
	-- pagi memakai jadwal yang sama dibalik
	return 1 - smooth((clock - (24 - to)) / (to - from))
end

-- 0 = siang, 1 = malam. Lentera menyala lebih dulu daripada tanda dan mata.
function Cahaya.level(): Level
	local clock = Lighting.ClockTime
	return { mark = between(clock, 18, 19), lamp = between(clock, 17.3, 18.1) }
end

-- warna siang kalau tidak ditentukan sendiri: warna nyalanya dibuat lebih kalem
function Cahaya.plain(color: Color3): Color3
	return color:Lerp(PLAIN, 0.38)
end

-- `rig.glow` dan `rig.lights` diisi Rig waktu tubuh dibuat.
function Cahaya.apply(rig: any, level: Level)
	-- siang dan malam penuh tidak memakan kerja sama sekali
	if rig.night == level.mark and rig.lamp == level.lamp then
		return
	end
	rig.night, rig.lamp = level.mark, level.lamp
	for _, entry in rig.glow do
		local bright = if entry.lamp then level.lamp else level.mark
		local day = entry.day or Cahaya.plain(entry.color)
		if bright > 0 then
			-- mulai dari warna gelap, supaya pergantian ke Neon tidak meloncat
			entry.part.Material = Enum.Material.Neon
			entry.part.Color = day:Lerp(Color3.new(0, 0, 0), 0.6 * (1 - bright)):Lerp(entry.color, bright)
		else
			entry.part.Material = Enum.Material.SmoothPlastic
			entry.part.Color = day
		end
	end
	for _, entry in rig.lights do
		entry.light.Brightness = entry.brightness * level.lamp
	end
end

return Cahaya
