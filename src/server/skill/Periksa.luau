--!strict
-- Memeriksa semua yang datang dari HP: jenis, isi, jangkauan, dan seringnya.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Data")) :: any

local Periksa = {}

local JAUH = 400 -- titik bidik lebih jauh dari ini pasti salah

local function terhingga(n: number): boolean
	return n == n and n < math.huge and n > -math.huge
end

local function bulat(nilai: any, maks: number): number?
	if type(nilai) ~= "number" or not terhingga(nilai) or nilai ~= math.floor(nilai) or nilai < 1 or nilai > maks then
		return nil
	end
	return nilai
end

-- Titik bidik dibatasi di sekitar pemain, jadi HP tidak bisa menembak dari atau ke mana saja.
function Periksa.titik(nilai: any, dari: Vector3): Vector3?
	if typeof(nilai) ~= "Vector3" or not (terhingga(nilai.X) and terhingga(nilai.Y) and terhingga(nilai.Z)) then
		return nil
	end
	if (nilai - dari).Magnitude > JAUH then
		return nil
	end
	return nilai
end

function Periksa.tekan(elemen: any, peran: any): (string?, string?)
	local e, p = bulat(elemen, #Data.ELEMEN), bulat(peran, #Data.PERAN)
	if not e or not p then
		return nil, nil
	end
	return Data.ELEMEN[e], Data.PERAN[p]
end

-- Enam simbol berbeda yang mau dibawa, dari nomor-nomor kiriman HP
function Periksa.bekal(nilai: any): ({ number }?, { string })
	if type(nilai) ~= "table" then
		return nil, {}
	end
	local daftar, peran, ada = {}, {}, {}
	for i = 1, Data.BEKAL do
		local n = bulat(nilai[i], #Data.PERAN)
		if not n or ada[n] or Data.PERAN[n] == Data.BINTANG then
			return nil, {}
		end
		ada[n] = true
		daftar[i], peran[i] = n, Data.PERAN[n]
	end
	return daftar, peran
end

-- Ember token: boleh beruntun sebentar, lalu dibatasi per detik.
function Periksa.pembatas(isi: number, perDetik: number)
	local ember: { [any]: { token: number, terakhir: number } } = {}
	local P = {}
	function P.boleh(siapa: any, kini: number): boolean
		local b = ember[siapa]
		if not b then
			b = { token = isi, terakhir = kini }
			ember[siapa] = b
		end
		b.token = math.min(isi, b.token + math.max(0, kini - b.terakhir) * perDetik)
		b.terakhir = kini
		if b.token < 1 then
			return false
		end
		b.token -= 1
		return true
	end
	function P.lupa(siapa: any)
		ember[siapa] = nil
	end
	return P
end

return Periksa
