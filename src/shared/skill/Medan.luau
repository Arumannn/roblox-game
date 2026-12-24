--!strict
-- Satu arena di satu tempat, dilihat dari sisi pertarungan: tinggi lantai, halangan, batas, dan bidang khusus.
-- Ukurannya dibaca dari data arena (ReplicatedStorage.Arena), jadi ikut berubah kalau arenanya dibangun ulang.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local folder = ReplicatedStorage:WaitForChild("Arena")
local Arena = require(folder) :: any

local Medan = {}
Medan.DAFTAR = Arena.DAFTAR :: { string }
Medan.NAMA = { hutan = "Hutan", es = "Es", gurun = "Gurun" } :: { [string]: string }

export type Boneka = { id: number, jenis: string, x: number, z: number, darah: number, skala: number, hadap: number, jalan: { number }? }

-- Boneka latihan, stud dari tengah arena. jenis: kecil, besar, jalan (bolak-balik), penembak
-- Nomornya di bawah -100 supaya tidak pernah sama dengan pemain (positif) atau bot (-1000 ke bawah)
Medan.BONEKA = {
	{ id = -101, jenis = "kecil", x = -17, z = 24, darah = 18, skala = 1, hadap = 180 },
	{ id = -102, jenis = "kecil", x = -7, z = 19, darah = 18, skala = 1, hadap = 180 },
	{ id = -103, jenis = "kecil", x = 3, z = 23, darah = 18, skala = 1, hadap = 180 },
	{ id = -104, jenis = "kecil", x = 13, z = 18, darah = 18, skala = 1, hadap = 180 },
	{ id = -105, jenis = "jalan", x = 0, z = -4, darah = 18, skala = 1, hadap = 180, jalan = { -14, -4, 14, -4 } },
	{ id = -106, jenis = "besar", x = -26, z = 6, darah = 200, skala = 1.7, hadap = 180 },
	{ id = -107, jenis = "penembak", x = 40, z = 2, darah = 60, skala = 1.25, hadap = 180 },
} :: { Boneka }
Medan.UNGGUN = { x = -22, z = 44, r = 2.6 }
Medan.R_BONEKA = 1.15 -- jari-jari kaki boneka ukuran 1
Medan.T_BONEKA = 5.6

local tanda: { [string]: any } = {}
local function data(nama: string): any
	if not tanda[nama] then
		tanda[nama] = require((folder :: any):WaitForChild(nama):WaitForChild("Tanda"))
	end
	return tanda[nama]
end

-- nama = "hutan", "es", "gurun"; asal = titik tengah lantai di dunia (tanpa putaran)
function Medan.baru(nama: string, asal: Vector3): any
	local T = data(nama)
	local cf = CFrame.new(asal)
	local R: number = T.radius
	local injak, padat = {}, {}
	for _, h in T.padat do
		if h.jenis == "lindung" then
			table.insert(padat, { asal.X + h.x, asal.Z + h.z, h.r, asal.Y + h.h })
		else
			local a = math.rad(h.putar or 0)
			table.insert(injak, { x = asal.X + h.x, z = asal.Z + h.z, c = math.cos(a), s = math.sin(a), h = h.h, r = h.r, lebar = h.lebar, dalam = h.panjang or h.dalam, landai = h.bentuk == "landai" })
		end
	end
	local M = { nama = nama, asal = asal, cf = cf, radius = R, atap = asal.Y + T.tinggiBatas }

	-- Tinggi yang bisa diinjak: lantai, panggung, landaian, undakan
	function M.tinggi(x: number, z: number): number
		local y = 0
		for _, h in injak do
			local dx, dz = x - h.x, z - h.z
			if h.r then
				if h.h > y and dx * dx + dz * dz <= h.r * h.r then
					y = h.h
				end
			else
				-- ke koordinat kotaknya sendiri
				local u, v = dx * h.c - dz * h.s, dx * h.s + dz * h.c
				if math.abs(u) <= h.lebar / 2 and math.abs(v) <= h.dalam / 2 then
					y = math.max(y, if h.landai then h.h * (0.5 - v / h.dalam) else h.h)
				end
			end
		end
		return asal.Y + y
	end

	function M.dunia(x: number, z: number): Vector3
		return Vector3.new(asal.X + x, M.tinggi(asal.X + x, asal.Z + z), asal.Z + z)
	end

	-- Batu dan tiang yang menghentikan peluru dan badan: { x, z, jari, puncak }
	function M.penghalang(): { { number } }
		return padat
	end

	-- Dijepit ke dalam lingkaran batas; sisa = jarak tambahan dari dindingnya. Kedua: apakah tadinya di luar.
	function M.batasi(p: Vector3, sisa: number?): (Vector3, boolean)
		local x, z = p.X - asal.X, p.Z - asal.Z
		local r, b = math.sqrt(x * x + z * z), R - (sisa or 0)
		if r <= b then
			return p, false
		end
		return Vector3.new(asal.X + x / r * b, p.Y, asal.Z + z / r * b), true
	end

	function M.didalam(p: Vector3): boolean
		return Arena.didalam(nama, cf, p)
	end
	function M.aman(p: Vector3): CFrame
		return Arena.titikAman(nama, cf, p)
	end
	function M.bidang(p: Vector3): string?
		return Arena.bidang(nama, cf, p)
	end
	function M.mulai(tim: string, jumlah: number): { CFrame }
		return Arena.titikMulai(nama, cf, tim, jumlah)
	end
	return M
end

return Medan
