--!strict
-- Mencocokkan mesh hasil unggahan dengan daftar Isi, dan meluruskan skala serta arahnya.
-- Skala dan arah impor GLB dibaca dari tiga kotak patokan: patok_0 (titik nol), patok_x (40, 0, 0), patok_z (0, 0, 80).
local Pasang = {}

export type Templat = { part: MeshPart, ukuran: Vector3, putar: CFrame, tengah: Vector3, info: any }

local function kumpulkan(wadah: Instance): { [string]: MeshPart }
	-- nama bisa pindah ke Model pembungkus atau diberi akhiran oleh importir
	local hasil: { [string]: MeshPart } = {}
	for _, part in wadah:GetDescendants() do
		if part:IsA("MeshPart") then
			local kini: Instance? = part
			for _ = 1, 3 do
				if kini == nil or kini == wadah then
					break
				end
				local n = kini.Name
				for _, nama in { n, string.gsub(n, "^N_", ""), string.gsub(n, "_Node$", ""), string.gsub(n, "_Mesh$", "") } do
					if type(nama) == "string" and hasil[nama] == nil then
						hasil[nama] = part
					end
				end
				kini = kini.Parent
			end
		end
	end
	return hasil
end

-- Semua mesh yang tidak ketemu atau ukurannya tidak masuk akal masuk daftar kurang.
function Pasang.templat(wadah: Instance, mesh: { [string]: any }): ({ [string]: Templat }?, { string })
	local ada = kumpulkan(wadah)
	local nol, x, z = ada.patok_0, ada.patok_x, ada.patok_z
	if not (nol and x and z) then
		return nil, { "patokan" }
	end
	local keX, keZ = x.CFrame.Position - nol.CFrame.Position, z.CFrame.Position - nol.CFrame.Position
	local skala = keX.Magnitude / 40
	if skala < 1e-6 or math.abs(keZ.Magnitude / 80 / skala - 1) > 0.02 then
		return nil, { "patokan" }
	end
	local kanan, belakang = keX.Unit, keZ.Unit
	local luruskan = CFrame.fromMatrix(Vector3.zero, kanan, belakang:Cross(kanan), belakang):Inverse()
	local hasil: { [string]: Templat }, kurang: { string } = {}, {}
	for nama, info in mesh do
		local part = ada[nama]
		if not part then
			table.insert(kurang, nama)
			continue
		end
		local putar, ukuran = luruskan * part.CFrame.Rotation, part.Size / skala
		local kotak, cocok = putar:VectorToWorldSpace(ukuran), true
		for i, sisi in { kotak.X, kotak.Y, kotak.Z } do
			if math.abs(math.abs(sisi) - info.ukuran[i]) > math.max(0.15, info.ukuran[i] * 0.03) then
				cocok = false
			end
		end
		if cocok then
			hasil[nama] = { part = part, ukuran = ukuran, putar = putar, tengah = Vector3.new(info.tengah[1], info.tengah[2], info.tengah[3]), info = info }
		else
			table.insert(kurang, `{nama} (ukuran)`)
		end
	end
	return hasil, kurang
end

return Pasang
