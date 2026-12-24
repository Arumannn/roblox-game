--!strict
-- Warna dan bahan tiap bagian skill, untuk siang dan malam. Siang padat seperti benda asli, malam baru menyala; api selalu menyala.
export type Rupa = { warna: Color3, bahan: Enum.Material, tembus: number, kilau: number }

local N, S = Enum.Material.Neon, Enum.Material.SmoothPlastic
local function w(hex: string): Color3
	local n = tonumber(hex, 16) :: number
	return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256)
end
local function r(warna: string, bahan: Enum.Material, tembus: number?, kilau: number?): Rupa
	return { warna = w(warna), bahan = bahan, tembus = tembus or 0, kilau = kilau or 0 }
end

-- { siang, malam }
local Gaya: { [string]: { Rupa } } = {
	api = { r("ff6418", N), r("ff6a1c", N) },
	api_inti = { r("ffc62e", N), r("ffd860", N) },
	api_tua = { r("d8360e", N), r("e23c10", N) },
	arang = { r("3a2a28", S), r("3a2a28", S) },

	angin = { r("f3fbf6", S), r("d6f4ea", N) },
	angin_dua = { r("bcd8cf", S), r("8fc6b8", N) },
	corong = { r("dcebe4", S, 0.70), r("a8d8ca", S, 0.72) },

	es = { r("8edafb", S, 0.08, 0.16), r("7fd4f7", S, 0.12, 0.12) },
	es_inti = { r("eafaff", S, 0, 0.1), r("9fe9ff", N) },
	es_tua = { r("4aaee4", S, 0, 0.12), r("58c2f2", N) },
	corong_es = { r("9adcf8", S, 0.50), r("8fdcff", S, 0.6) },
	salju = { r("f4fbff", S), r("d4f2ff", S) },

	putih = { r("ffffff", N), r("ffffff", N) },
	tanda_api = { r("ff5a14", N, 0.1), r("ff6a1c", N, 0.1) },
	tanda_es = { r("3fb6ee", N, 0.1), r("8fe4ff", N, 0.1) },
	tanda_angin = { r("ffffff", S, 0.1), r("d6f4ea", N, 0.1) },
	aurora_a = { r("3ff0a8", N, 0.35), r("3ff0a8", N, 0.3) },
	aurora_b = { r("a86bff", N, 0.35), r("a86bff", N, 0.3) },

	kayu = { r("ffffff", S), r("ffffff", S) },
	panah = { r("8a6242", S), r("8a6242", S) },
	incar = { r("fff2b8", N, 0.15), r("fff2b8", N, 0.15) },
}

return Gaya
