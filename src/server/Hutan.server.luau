--!strict
-- Hutan tes: tanah dari Terrain, pembatas sederhana, dan aset yang dimuat sekali lalu dibagikan ke semua HP.
-- Yang menggambar hutannya adalah HP pemain (src/client/hutan).
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local folder = ReplicatedStorage:WaitForChild("Hutan")
local Hutan = require(folder) :: any
local Letak = require(folder:WaitForChild("Letak")) :: any
local Tanah = require(folder:WaitForChild("Tanah")) :: any
local Nomor = require(folder:WaitForChild("Nomor")) :: any

local ASAL: Vector3 = Hutan.ASAL
local KOTAK = 4
local DASAR, PUNCAK = -16, 48

ReplicatedStorage:SetAttribute(Hutan.STATUS, "memuat")

local function buatTanah()
	local n = #Tanah
	local lapis = (PUNCAK - DASAR) / KOTAK
	local tinggi = table.create(n)
	for iz, baris in Tanah do
		local angka = table.create(n)
		for _, teks in string.split(baris, ",") do
			table.insert(angka, (tonumber(teks) :: number) / 10)
		end
		tinggi[iz] = angka
	end
	local LEBAR = 32
	for awal = 1, n, LEBAR do
		local bahan, isi = {}, {}
		for ix = 1, LEBAR do
			bahan[ix], isi[ix] = {}, {}
			for iy = 1, lapis do
				local dasar = DASAR + (iy - 1) * KOTAK
				local b, o = table.create(n), table.create(n)
				for iz = 1, n do
					local penuh = math.clamp((tinggi[iz][awal + ix - 1] - dasar) / KOTAK, 0, 1)
					o[iz] = penuh
					b[iz] = if penuh > 0 then Enum.Material.LeafyGrass else Enum.Material.Air
				end
				bahan[ix][iy], isi[ix][iy] = b, o
			end
		end
		local sudut = ASAL + Vector3.new((awal - 1 - n / 2) * KOTAK, DASAR, -n / 2 * KOTAK)
		local ukuran = Vector3.new(LEBAR * KOTAK, PUNCAK - DASAR, n * KOTAK)
		Workspace.Terrain:WriteVoxels(Region3.new(sudut, sudut + ukuran), KOTAK, bahan, isi)
	end
	Workspace.Terrain:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(84, 122, 48))
end

local function buatPembatas()
	local wadah = Instance.new("Folder")
	wadah.Name = "HutanPembatas"
	for _, b in Letak.pembatas do
		-- pohon tambahan cuma muncul saat tombolnya dipilih, jadi tidak diberi pembatas
		if b[1] == "silinder" then
			local part = Instance.new("Part")
			part.Shape = Enum.PartType.Cylinder
			part.Size = Vector3.new(b[6], b[5] * 2, b[5] * 2)
			part.CFrame = CFrame.new(ASAL + Vector3.new(b[2], b[3] + b[6] / 2, b[4])) * CFrame.Angles(0, 0, math.rad(90))
			part.Anchored = true
			part.Transparency = 1
			part.CastShadow = false
			part.CanTouch = false
			part.Parent = wadah
		end
	end
	wadah.Parent = Workspace
end

local function muatAset(): (Instance?, string)
	if Nomor.model == 0 then
		return nil, "gagal: aset hutan belum diunggah"
	end
	local pesan = ""
	for coba = 1, 5 do
		local ok, hasil = pcall(InsertService.LoadAsset, InsertService, Nomor.model)
		if ok then
			return hasil, "siap"
		end
		pesan = tostring(hasil)
		warn("Hutan: gagal memuat aset, percobaan", coba, pesan)
		task.wait(coba * 2)
	end
	return nil, "gagal: " .. pesan
end

buatTanah()
buatPembatas()

local aset, status = muatAset()
if aset then
	-- dibungkus Folder supaya isinya tidak ikut streaming dan skrip apa pun di dalamnya tidak jalan
	local wadah = Instance.new("Folder")
	wadah.Name = Hutan.WADAH
	for _, anak in aset:GetChildren() do
		anak.Parent = wadah
	end
	aset:Destroy()
	-- HP menunggu sampai semua bagian ini sampai
	wadah:SetAttribute("Jumlah", #wadah:GetDescendants())
	wadah.Parent = ReplicatedStorage
end
ReplicatedStorage:SetAttribute(Hutan.STATUS, status)
