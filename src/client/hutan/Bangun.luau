--!strict
-- Menggambar hutan di HP ini dari templat, per kelompok, supaya tiap kelompok bisa dimatikan untuk tes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local folder = ReplicatedStorage:WaitForChild("Hutan")
local Hutan = require(folder) :: any
local Letak = require(folder:WaitForChild("Letak")) :: any
local Pasang = require(folder:WaitForChild("Pasang")) :: any
local Tampilan = folder:WaitForChild("Tampilan")

local Bangun = {}

local POLOS = Color3.new(1, 1, 1)
-- mesh yang dipasangi bahan berulang; warna titiknya dikalikan warna part, jadi partnya putih
local BAHAN = { kulit = "kulit", lumut = "lumut", dalam = "lumut", batu = "batu", tudung = "tudung", batang = "batang" }
local DASAR = {
	kulit = Enum.Material.Wood,
	lumut = Enum.Material.Grass,
	batu = Enum.Material.Slate,
	tudung = Enum.Material.Plastic,
	batang = Enum.Material.Sandstone,
}
local GAMBAR = { daun = "daun", insang = "insang", pahat = "rune" }
-- hanya bagian besar yang membuat bayangan
local BERBAYANG = { kulit = true, dalam = true, tudung = true, batu = true, batang = true }

local function dandani(part: MeshPart, info: any)
	local b = info.bahan
	part.Color = POLOS
	local bahan, gambar = BAHAN[b], GAMBAR[b]
	if bahan then
		part.Material = DASAR[bahan]
		part.MaterialVariant = "Hutan_" .. bahan
	elseif gambar then
		part.Material = Enum.Material.SmoothPlastic
		local sa = Tampilan:FindFirstChild(gambar)
		if sa then
			local salin = sa:Clone()
			if info.warna then
				-- kelompok daun gelap dan terang memakai gambar yang sama, beda warna
				local w = info.warna
				pcall(function()
					salin.Color = Color3.fromRGB(w // 65536, w // 256 % 256, w % 256)
				end)
			end
			salin.Parent = part
		end
	elseif b == "emas" then
		part.Material = Enum.Material.Metal
		part.Color = Color3.fromRGB(185, 163, 94)
	elseif b == "kaca" then
		part.Material = Enum.Material.Glass
		part.Color = Color3.fromRGB(223, 248, 242)
		part.Transparency = 0.35
	else
		part.Material = Enum.Material.SmoothPlastic
	end
end

export type Hasil = {
	kelompok: { [string]: Folder },
	urut: { [string]: { { MeshPart } } },
	jumlah: number,
}

-- lapor(0..1) dipanggil sambil jalan; pekerjaan dipecah supaya layar tidak macet
function Bangun.mulai(aset: Instance, lapor: (number) -> ()): (Hasil?, { string })
	local templat, kurang = Pasang.templat(aset)
	if not templat then
		return nil, kurang
	end

	local contoh: { [string]: { any } } = {}
	for model, daftar in templat :: any do
		contoh[model] = {}
		for _, t in daftar do
			local part = t.part:Clone()
			part:ClearAllChildren()
			part.Name = t.info.nama
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CastShadow = BERBAYANG[t.info.bahan] == true
			dandani(part, t.info)
			table.insert(contoh[model], { part = part, t = t })
		end
	end

	local induk = Instance.new("Folder")
	induk.Name = "Hutan"
	induk.Parent = Workspace

	local hasil: Hasil = { kelompok = {}, urut = {}, jumlah = 0 }
	local total, selesai = 0, 0
	local KELOMPOK = { "tetap", "pohon", "tambahan", "sebar", "rumput" }
	for _, nama in KELOMPOK do
		total += #Letak[nama]
	end
	for _, nama in KELOMPOK do
		local wadah = Instance.new("Folder")
		wadah.Name = nama
		-- pohon tambahan disiapkan di luar dunia, baru dimasukkan saat tombolnya dipilih
		wadah.Parent = if nama == "tambahan" then nil else induk
		hasil.kelompok[nama] = wadah
		hasil.urut[nama] = {}
		for _, baris in Letak[nama] do
			local cf, skala = Pasang.tempat(Hutan.ASAL, baris)
			local parts = {}
			for _, c in contoh[baris[1]] or {} do
				local part = c.part:Clone()
				part.Size = c.t.ukuran * skala
				part.CFrame = cf * CFrame.new(c.t.tengah * skala) * c.t.putar
				part.Parent = wadah
				table.insert(parts, part)
			end
			hasil.jumlah += #parts
			table.insert(hasil.urut[nama], parts)
			selesai += 1
			if selesai % 60 == 0 then
				lapor(selesai / total)
				task.wait()
			end
		end
	end
	hasil.kelompok.induk = induk
	return hasil, kurang
end

return Bangun
