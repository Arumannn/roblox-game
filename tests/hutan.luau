--!nocheck
-- Tes hutan di luar Roblox: lune run tests/hutan [berkas-hasil.json]
-- Mesin Roblox ditiru seperlunya. Yang TIDAK teruji di sini: gambar, kecepatan, dan impor GLB yang sebenarnya.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local task = require("@lune/task")

local Instance, CFrame, Vector3, Color3, Enum = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama}{if pesan then " (" .. tostring(pesan) .. ")" else ""}`, 2)
	end
	lulus += 1
	print("ok", nama)
end

-- pemuat modul: script.Parent.X dan script.X dipetakan ke berkas
local cache = {}
local LAYANAN = {}
local function muat(berkas, lingkungan)
	if cache[berkas] then
		return cache[berkas].nilai
	end
	local map = string.match(berkas, "(.*)/[^/]+$")
	local tokoh = setmetatable({}, { __index = function(_, k)
		if k == "Parent" then
			return setmetatable({}, { __index = function(_, n)
				return { __berkas = `{map}/{n}.luau` }
			end })
		end
		return { __berkas = `{map}/{k}.luau` }
	end })
	local env = setmetatable({
		script = tokoh,
		require = function(m)
			return muat(m.__berkas, lingkungan)
		end,
		game = { GetService = function(_, n)
			return LAYANAN[n] or error("layanan " .. n)
		end },
		Instance = Instance, CFrame = CFrame, Vector3 = Vector3, Vector2 = roblox.Vector2, Color3 = Color3, Enum = Enum,
		UDim = roblox.UDim, UDim2 = roblox.UDim2, Region3 = roblox.Region3, task = task, warn = print,
	}, { __index = getfenv and getfenv() or _G })
	local fungsi = luau.load(fs.readFile(berkas), { debugName = berkas, environment = env, injectGlobals = true })
	local nilai = fungsi()
	cache[berkas] = { nilai = nilai }
	return nilai
end

local Isi = muat("src/shared/hutan/Isi.luau")
local Letak = muat("src/shared/hutan/Letak.luau")
local Pasang = muat("src/shared/hutan/Pasang.luau")
local Hutan = muat("src/shared/hutan/init.luau")

-- Meniru importir: skala dan arah berbeda, putaran ada di part (inti = false) atau di data mesh (inti = true)
local function tiruImpor(skala, arah, inti, bungkus, buang)
	local wadah = Instance.new("Folder")
	local geser = CFrame.new(3, 50, -7)
	local gx = 0
	local function taruh(nama, tengah, ukuran)
		if nama == buang then
			return
		end
		local part = Instance.new("MeshPart")
		part.Name = nama
		local tempat = geser * CFrame.new((arah * CFrame.new(tengah * skala)).Position)
		if inti then
			local v = arah:VectorToWorldSpace(ukuran * skala)
			part.Size = Vector3.new(math.abs(v.X), math.abs(v.Y), math.abs(v.Z))
			part.CFrame = tempat
		else
			part.Size = ukuran * skala
			part.CFrame = tempat * arah
		end
		if bungkus then
			local m = Instance.new("Model")
			m.Name = nama
			part.Name = nama .. "_0"
			part.Parent = m
			m.Parent = wadah
		else
			part.Parent = wadah
		end
	end
	taruh("patok_0", Vector3.zero, Vector3.one)
	taruh("patok_x", Vector3.new(40, 0, 0), Vector3.one)
	taruh("patok_z", Vector3.new(0, 0, 80), Vector3.one)
	for _, daftar in Isi do
		for _, q in daftar do
			gx += q.ukuran[1] + 6
			taruh(q.nama, Vector3.new(gx, q.tengah[2], -120), Vector3.new(q.ukuran[1], q.ukuran[2], q.ukuran[3]))
		end
	end
	return wadah
end

local MACAM = {
	{ "apa adanya", 1, CFrame.new() },
	{ "terbalik 180 derajat", 1, CFrame.Angles(0, math.pi, 0) },
	{ "skala 3,57 dan 90 derajat", 3.5714, CFrame.Angles(0, math.pi / 2, 0) },
	{ "skala 0,01 dan Z ke atas", 0.01, CFrame.Angles(-math.pi / 2, 0, 0) },
}
for _, m in MACAM do
	for _, inti in { false, true } do
		local templat, kurang = Pasang.templat(tiruImpor(m[2], m[3], inti, inti))
		cek(`impor {m[1]}, putaran di {if inti then "mesh" else "part"}`, templat and #kurang == 0, templat and kurang[1] or "patokan")
		for model, daftar in templat do
			for i, t in daftar do
				-- arah akhir harus membatalkan arah impor: sudut kotak kembali ke ukuran asli
				local v = t.putar:VectorToWorldSpace(t.ukuran)
				for j, sisi in { v.X, v.Y, v.Z } do
					assert(math.abs(math.abs(sisi) - Isi[model][i].ukuran[j]) < 0.02, Isi[model][i].nama)
				end
				-- mesh tidak boleh tercermin atau terbalik: arah file harus sama dengan arah dunia
				if not inti then
					local r = t.putar
					assert((r.RightVector - Vector3.xAxis).Magnitude < 1e-3 and (r.UpVector - Vector3.yAxis).Magnitude < 1e-3)
				end
			end
		end
	end
end
do
	local templat, kurang = Pasang.templat(tiruImpor(1, CFrame.new(), false, false, "altar_emas"))
	cek("bagian yang hilang dilaporkan", templat and #kurang == 1 and kurang[1] == "altar_emas")
	cek("patokan hilang tidak menebak", (Pasang.templat(tiruImpor(1, CFrame.new(), false, false, "patok_x"))) == nil)
end
do
	local miring = 0
	for _, b in Letak.rumput do
		local cf = Pasang.tempat(Vector3.zero, b)
		assert(cf.UpVector.Y > 0.8, "rumput terlalu miring")
		if b[7] then
			-- arah atas = garis tegak lurus lereng
			local n = Vector3.new(-b[7], 1, -b[8]).Unit
			assert((cf.UpVector - n).Magnitude < 1e-3)
			miring += 1
		end
	end
	cek("rumput mengikuti lereng", miring > 100, miring)
end
for _, k in { "tetap", "pohon", "tambahan", "sebar", "rumput" } do
	for _, b in Letak[k] do
		assert(Isi[b[1]], `model {b[1]} tidak ada di Isi`)
	end
end
cek("semua model di Letak ada di Isi", true)

-- server: tanah dan pembatas
do
	local tulis, sel, atas, bawah = 0, 0, -1e9, 1e9
	local rs = Instance.new("Folder")
	local folder = {}
	local statusAkhir
	local anak = { Letak = "src/shared/hutan/Letak.luau", Tanah = "src/shared/hutan/Tanah.luau", Nomor = "susunan/Nomor.luau" }
	folder.__berkas = "src/shared/hutan/init.luau"
	folder.WaitForChild = function(_, n)
		return { __berkas = anak[n] }
	end
	local wadahServer
	LAYANAN.ReplicatedStorage = setmetatable({}, { __index = {
		WaitForChild = function()
			return folder
		end,
		SetAttribute = function(_, _, v)
			statusAkhir = v
		end,
	} })
	local dunia = Instance.new("Folder")
	LAYANAN.Workspace = { Terrain = {
		WriteVoxels = function(_, daerah, kotak, bahan, isi)
			tulis += 1
			local s = daerah.Size / kotak
			assert(#bahan == s.X and #bahan[1] == s.Y and #bahan[1][1] == s.Z, `ukuran daerah {s}`)
			assert((daerah.CFrame.Position - daerah.Size / 2).X % 4 == 0)
			for x = 1, s.X do
				for y = 1, s.Y do
					for z = 1, s.Z do
						assert(isi[x][y][z] >= 0 and isi[x][y][z] <= 1 and bahan[x][y][z])
						sel += 1
					end
				end
			end
		end,
		SetMaterialColor = function() end,
	} }
	LAYANAN.InsertService = { LoadAsset = function()
		error("tidak ada jaringan")
	end }
	local simpanInstance = Instance.new
	local Tiruan = setmetatable({ new = function(k)
		local x = simpanInstance(k)
		return x
	end }, { __index = Instance })
	Instance = Tiruan
	-- Folder pembatas dimasukkan ke Workspace tiruan: ditangkap lewat Parent
	local sumber = string.gsub(fs.readFile("src/server/Hutan.server.luau"), "wadah.Parent = Workspace", "_PEMBATAS(wadah)")
	local pembatas
	local env = setmetatable({
		game = { GetService = function(_, n)
			return LAYANAN[n]
		end },
		require = function(m)
			return muat(m.__berkas)
		end,
		_PEMBATAS = function(f)
			pembatas = f
		end,
		Instance = { new = simpanInstance }, CFrame = CFrame, Vector3 = Vector3, Color3 = Color3, Enum = Enum, Region3 = roblox.Region3, task = task, warn = print,
	}, { __index = _G })
	luau.load(sumber, { debugName = "Hutan.server", environment = env, injectGlobals = true })()
	cek("tanah tertulis lengkap", tulis == 4 and sel == 128 * 128 * 16, sel)
	cek("pembatas terbuat", #pembatas:GetChildren() > 30, #pembatas:GetChildren())
	for _, p in pembatas:GetChildren() do
		assert(p.Anchored and p.Transparency == 1 and p.Size.X > 0.5)
		assert(math.abs(p.CFrame.RightVector.Y) > 0.999, "tabung harus tegak")
	end
	cek("tanpa nomor aset, status jelas", string.find(statusAkhir, "belum diunggah") ~= nil, statusAkhir)
	Instance = Tiruan
end

-- HP: susun hutan dari hasil impor tiruan, lalu coba semua tombol
do
	local tampilan = Instance.new("Folder")
	for _, n in { "daun", "rune", "insang" } do
		local s = Instance.new("SurfaceAppearance")
		s.Name = n
		s.Parent = tampilan
	end
	local folder = { __berkas = "src/shared/hutan/init.luau" }
	folder.WaitForChild = function(_, n)
		return if n == "Tampilan" then tampilan else { __berkas = `src/shared/hutan/{n}.luau` }
	end
	LAYANAN.ReplicatedStorage = { WaitForChild = function()
		return folder
	end }
	local dunia = roblox.Instance.new("Folder")
	LAYANAN.Workspace = dunia
	LAYANAN.Lighting = { GlobalShadows = true }
	LAYANAN.RunService, LAYANAN.Stats = {}, {}
	local Bangun = muat("src/client/hutan/Bangun.luau")
	local Atur = muat("src/client/hutan/Atur.luau")
	local terakhir = 0
	local hasil, kurang = Bangun.mulai(tiruImpor(1, CFrame.Angles(0, math.pi, 0), true, true), function(x)
		assert(x >= terakhir and x <= 1)
		terakhir = x
	end)
	cek("hutan tersusun di HP", hasil and #kurang == 0)
	print("   jumlah part", hasil.jumlah, "terpasang", #dunia:GetDescendants())
	local atur = Atur.baru(hasil)
	local function banyak(k)
		return #hasil.kelompok[k]:GetChildren()
	end
	local penuh = banyak("rumput")
	atur:ganti("rumput")
	cek("rumput setengah", math.abs(banyak("rumput") - penuh / 2) <= 1)
	atur:ganti("rumput")
	cek("rumput mati", banyak("rumput") == 0)
	atur:ganti("rumput")
	cek("rumput kembali penuh", banyak("rumput") == penuh)
	local pohon = banyak("pohon")
	atur:pakai("pohon", "30")
	cek("pohon 30", hasil.kelompok.tambahan.Parent == hasil.kelompok.induk and #hasil.urut.tambahan == 15)
	atur:pakai("pohon", "5")
	cek("pohon 5", hasil.kelompok.tambahan.Parent == nil and banyak("pohon") == pohon / 3)
	atur:pakai("pohon", "15")
	cek("pohon 15", banyak("pohon") == pohon)
	atur:ganti("bayangan")
	cek("bayangan mati", LAYANAN.Lighting.GlobalShadows == false)

	local Ukur = muat("src/client/hutan/Ukur.luau")
	local jeda = table.create(99, 1 / 60)
	table.insert(jeda, 0.1)
	local fps, berat = Ukur.ringkas(jeda)
	cek("hitungan FPS", math.abs(fps - 100 / (99 / 60 + 0.1)) < 1e-6 and math.abs(berat - 10) < 1e-6)

	-- letak akhir semua part, untuk dibandingkan dengan gambar rancangan
	if process.args[1] then
		local daftar = {}
		for _, k in { "tetap", "pohon", "sebar", "rumput" } do
			for _, parts in hasil.urut[k] do
				for _, p in parts do
					local c, s = p.CFrame, p.Size
					local sa = p:FindFirstChildOfClass("SurfaceAppearance")
					table.insert(daftar, { n = p.Name, m = { c:GetComponents() }, s = { s.X, s.Y, s.Z }, v = p.MaterialVariant, t = sa and sa.Name })
				end
			end
		end
		fs.writeFile(process.args[1], serde.encode("json", daftar))
	end
end

print(`{lulus} tes lulus`)
