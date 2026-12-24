--!strict
-- Mencocokkan mesh hasil unggahan dengan daftar Isi, dan meluruskan skala serta arahnya.
-- Roblox tidak menjanjikan skala dan arah impor GLB, jadi keduanya dibaca dari tiga kotak patokan
-- di dalam berkas: patok_0 di titik nol, patok_x di (40, 0, 0), patok_z di (0, 0, 80).
local Isi = require(script.Parent.Isi)

local Pasang = {}

export type Patokan = { skala: number, luruskan: CFrame }
export type Templat = { part: MeshPart, ukuran: Vector3, putar: CFrame, tengah: Vector3, info: Isi.Mesh }

-- nama bisa pindah ke Model pembungkus atau diberi akhiran oleh importir
local function namaCocok(instance: Instance, nama: string): boolean
	local n = instance.Name
	return n == nama or n == "N_" .. nama or n == nama .. "_Node" or n == nama .. "_Mesh"
end

function Pasang.cari(wadah: Instance, nama: string): MeshPart?
	for _, part in wadah:GetDescendants() do
		if part:IsA("MeshPart") then
			local kini: Instance? = part
			for _ = 1, 3 do
				if kini == nil or kini == wadah then
					break
				end
				if namaCocok(kini, nama) then
					return part
				end
				kini = kini.Parent
			end
		end
	end
	return nil
end

function Pasang.patokan(wadah: Instance): Patokan?
	local nol, x, z = Pasang.cari(wadah, "patok_0"), Pasang.cari(wadah, "patok_x"), Pasang.cari(wadah, "patok_z")
	if not (nol and x and z) then
		return nil
	end
	local kananPanjang, depanPanjang = x.CFrame.Position - nol.CFrame.Position, z.CFrame.Position - nol.CFrame.Position
	local skala = kananPanjang.Magnitude / 40
	if skala < 1e-6 or math.abs(depanPanjang.Magnitude / 80 / skala - 1) > 0.02 then
		return nil
	end
	local kanan, belakang = kananPanjang.Unit, depanPanjang.Unit
	local arah = CFrame.fromMatrix(Vector3.zero, kanan, belakang:Cross(kanan), belakang)
	return { skala = skala, luruskan = arah:Inverse() }
end

-- Templat untuk semua mesh di Isi; yang tidak ketemu atau ukurannya tidak masuk akal masuk daftar kurang.
function Pasang.templat(wadah: Instance): ({ [string]: { Templat } }?, { string })
	local patokan = Pasang.patokan(wadah)
	if not patokan then
		return nil, { "patokan" }
	end
	local hasil: { [string]: { Templat } }, kurang: { string } = {}, {}
	for model, daftar in Isi do
		local kumpulan: { Templat } = {}
		for _, info in daftar do
			local part = Pasang.cari(wadah, info.nama)
			if part then
				local putar = patokan.luruskan * part.CFrame.Rotation
				local ukuran = part.Size / patokan.skala
				-- cek silang dengan ukuran yang tercatat waktu ekspor
				local kotak = putar:VectorToWorldSpace(ukuran)
				local cocok = true
				for i, sisi in { kotak.X, kotak.Y, kotak.Z } do
					if math.abs(math.abs(sisi) - info.ukuran[i]) > math.max(0.15, info.ukuran[i] * 0.03) then
						cocok = false
					end
				end
				if cocok then
					table.insert(kumpulan, {
						part = part,
						ukuran = ukuran,
						putar = putar,
						tengah = Vector3.new(info.tengah[1], info.tengah[2], info.tengah[3]),
						info = info,
					})
				else
					table.insert(kurang, `{info.nama} (ukuran)`)
				end
			else
				table.insert(kurang, info.nama)
			end
		end
		hasil[model] = kumpulan
	end
	return hasil, kurang
end

-- Baris Letak: { model, x, y, z, putar, skala, miringX?, miringZ? } -> tempat di dunia dan skalanya
function Pasang.tempat(asal: Vector3, baris: { any }): (CFrame, number)
	local cf = CFrame.new(asal + Vector3.new(baris[2], baris[3], baris[4]))
	local mx, mz = baris[7], baris[8]
	if mx and mz then
		local atas = Vector3.new(-mx, 1, -mz).Unit
		local kanan = Vector3.xAxis - atas * atas.X
		kanan = kanan.Unit
		cf *= CFrame.fromMatrix(Vector3.zero, kanan, atas, kanan:Cross(atas))
	end
	return cf * CFrame.Angles(0, math.rad(baris[5]), 0), baris[6]
end

return Pasang
