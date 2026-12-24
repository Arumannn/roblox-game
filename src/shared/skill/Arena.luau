--!strict
-- Isi arena latihan di lapangan depan spawn, dalam koordinat hutan (x, z dari titik nol hutan).
local Tanah = require(script.Parent.Parent:WaitForChild("Hutan"):WaitForChild("Tanah")) :: any
local Hutan = require(script.Parent.Parent:WaitForChild("Hutan")) :: any
local Letak = require(script.Parent.Parent:WaitForChild("Hutan"):WaitForChild("Letak")) :: any

local Arena = {}

export type Boneka = { id: number, jenis: string, x: number, z: number, darah: number, skala: number, hadap: number, jalan: { number }? }

-- jenis: kecil, besar, jalan (bolak-balik), penembak
Arena.BONEKA = {
	{ id = 1, jenis = "kecil", x = -19, z = 36, darah = 18, skala = 1, hadap = 20 },
	{ id = 2, jenis = "kecil", x = -11, z = 31, darah = 18, skala = 1, hadap = 10 },
	{ id = 3, jenis = "kecil", x = -3, z = 34, darah = 18, skala = 1, hadap = 0 },
	{ id = 4, jenis = "kecil", x = 5, z = 30, darah = 18, skala = 1, hadap = -10 },
	{ id = 5, jenis = "jalan", x = 23, z = 38, darah = 18, skala = 1, hadap = 0, jalan = { 12, 38, 34, 38 } },
	{ id = 6, jenis = "besar", x = -30, z = 18, darah = 200, skala = 1.7, hadap = 30 },
	{ id = 7, jenis = "penembak", x = 4, z = 8, darah = 60, skala = 1.25, hadap = 0 },
} :: { Boneka }

Arena.UNGGUN = { x = -34, z = 44, r = 2.6 }
Arena.R_BONEKA = 1.15 -- jari-jari kaki boneka ukuran 1
Arena.T_BONEKA = 5.6
-- lapangan lonjong tanpa rumput, supaya kaki boneka dan tanda di tanah kelihatan: { x, z, jari x, jari z }
Arena.LAPANG = { -1, 33, 44, 31 }

local KOTAK, N = 4, #Tanah
local tinggi: { { number } } = {}
for iz, baris in Tanah do
	local angka = {}
	for _, teks in string.split(baris, ",") do
		table.insert(angka, (tonumber(teks) :: number) / 10)
	end
	tinggi[iz] = angka
end

-- Tinggi tanah di koordinat dunia. Titik kisi ada di tengah kotak 4 stud, seperti saat Terrain ditulis.
function Arena.tinggi(x: number, z: number): number
	local u = (x - Hutan.ASAL.X) / KOTAK + N / 2 + 0.5
	local v = (z - Hutan.ASAL.Z) / KOTAK + N / 2 + 0.5
	local i, j = math.clamp(math.floor(u), 1, N - 1), math.clamp(math.floor(v), 1, N - 1)
	local a, b = math.clamp(u - i, 0, 1), math.clamp(v - j, 0, 1)
	local p, q = tinggi[j], tinggi[j + 1]
	return Hutan.ASAL.Y + (p[i] * (1 - a) + p[i + 1] * a) * (1 - b) + (q[i] * (1 - a) + q[i + 1] * a) * b
end

function Arena.diLapang(x: number, z: number): boolean
	local l = Arena.LAPANG
	return ((x - Hutan.ASAL.X - l[1]) / l[3]) ^ 2 + ((z - Hutan.ASAL.Z - l[2]) / l[4]) ^ 2 < 1
end

function Arena.dunia(x: number, z: number): Vector3
	local wx, wz = Hutan.ASAL.X + x, Hutan.ASAL.Z + z
	return Vector3.new(wx, Arena.tinggi(wx, wz), wz)
end

-- Batang pohon, batu, dan jamur yang menghentikan peluru: { x, z, jari, puncak } dalam koordinat dunia
function Arena.penghalang(): { { number } }
	local daftar = {}
	for _, b in Letak.pembatas do
		if b[1] == "silinder" then
			table.insert(daftar, { Hutan.ASAL.X + b[2], Hutan.ASAL.Z + b[4], b[5], Hutan.ASAL.Y + b[3] + b[6] })
		end
	end
	return daftar
end

return Arena
