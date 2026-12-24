--!nocheck
-- Tes arena di luar Roblox: lune run tests/arena [hasil.json]
-- Yang TIDAK teruji di sini: gambar, kecepatan, dan impor GLB yang sebenarnya.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local task = require("@lune/task")

local CFrame, Vector3, Instance = roblox.CFrame, roblox.Vector3, roblox.Instance
local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama}{if pesan then " (" .. tostring(pesan) .. ")" else ""}`, 2)
	end
	lulus += 1
	print("ok", nama)
end

local AKAR = "src/shared/arena"
local cache = {}
local muat
local function simpul(jalur)
	return setmetatable({}, { __index = function(_, k)
		if k == "FindFirstChild" or k == "WaitForChild" then
			return function()
				return nil
			end
		end
		return simpul(`{jalur}/{k}`)
	end, __tostring = function()
		return jalur
	end })
end
function muat(jalur)
	if cache[jalur] == nil then
		local berkas = if fs.isFile(jalur .. ".luau") then jalur .. ".luau" else jalur .. "/init.luau"
		cache[jalur] = luau.load(fs.readFile(berkas), { debugName = berkas, injectGlobals = true, environment = {
			script = simpul(jalur),
			require = function(m)
				return muat(tostring(m))
			end,
			Instance = Instance, CFrame = CFrame, Vector3 = Vector3, Color3 = roblox.Color3, Enum = roblox.Enum, task = { wait = function() end },
		} })()
	end
	return cache[jalur]
end
local Arena = muat(AKAR)
local Suasana = muat(AKAR .. "/Suasana")

local function tiruImpor(Isi, skala, arah)
	local wadah, gx = Instance.new("Folder"), 0
	local function taruh(nama, tengah, ukuran)
		local part = Instance.new("MeshPart")
		part.Name = "N_" .. nama
		part.Size = ukuran * skala
		part.CFrame = CFrame.new(3, 50, -7) * CFrame.new((arah * CFrame.new(tengah * skala)).Position) * arah
		part.Parent = wadah
	end
	taruh("patok_0", Vector3.zero, Vector3.one)
	taruh("patok_x", Vector3.new(40, 0, 0), Vector3.one)
	taruh("patok_z", Vector3.new(0, 0, 80), Vector3.one)
	for nama, q in Isi.mesh do
		taruh(nama, Vector3.new(gx, q.tengah[2], -300), Vector3.new(q.ukuran[1], q.ukuran[2], q.ukuran[3]))
		gx += q.ukuran[1] + 6
	end
	return wadah
end

local keluar = {}
for _, nama in Arena.DAFTAR do
	local Isi, Letak, T = muat(`{AKAR}/{nama}/Isi`), muat(`{AKAR}/{nama}/Letak`), muat(`{AKAR}/{nama}/Tanda`)
	for _, daftar in { Letak.tetap, Letak.rumput } do
		for _, b in daftar do
			assert(Isi.model[b[1]], `{nama}: model {b[1]} tidak ada di Isi`)
			-- tidak ada pemandangan yang masuk ke lantai tarung
			assert(math.sqrt(b[2] ^ 2 + b[4] ^ 2) > T.radius + 2, `{nama}: {b[1]} terlalu dekat`)
		end
	end
	for m, daftar in Isi.model do
		for _, b in daftar do
			assert(Isi.mesh[b.mesh], `{nama}: mesh {b.mesh} di {m} tidak ada`)
		end
	end
	cek(nama .. ": susunan lengkap dan lantai bersih", true)

	local asal = CFrame.new(100, 20, -50) * CFrame.Angles(0, 0.7, 0)
	local jumlah
	for _, m in { { 1, CFrame.new() }, { 3.5714, CFrame.Angles(0, math.pi / 2, 0) }, { 0.01, CFrame.Angles(-math.pi / 2, 0, 0) } } do
		local model, kurang = Arena.gambar(nama, tiruImpor(Isi, m[1], m[2]), asal)
		assert(model and #kurang == 0, kurang[1])
		local n, daftar = 0, {}
		for _, p in model:GetDescendants() do
			if p.ClassName == "MeshPart" then
				n += 1
				local r = asal:Inverse() * p.CFrame
				table.insert(daftar, { p.Name, r.X, r.Y, r.Z, p.Size.X, p.Size.Y, p.Size.Z, { r:GetComponents() } })
			end
		end
		assert(jumlah == nil or jumlah == n)
		jumlah = n
		if m[1] == 1 then
			keluar[nama] = daftar
			local pose, n0 = {}, 0
			for _, waktu in { 0, 1.7, 12.3 } do
				Arena.gerakkan(model, waktu)
				local l = {}
				for _, p in model:GetDescendants() do
					if p.ClassName == "MeshPart" then
						local r = asal:Inverse() * p.CFrame
						table.insert(l, { p.Name, r.X, r.Y, r.Z, p.Size.X, p.Size.Y, p.Size.Z, { r:GetComponents() } })
						if waktu == 12.3 and (r.Position - Vector3.new(daftar[#l][2], daftar[#l][3], daftar[#l][4])).Magnitude > 0.05 then
							n0 += 1
						end
					end
				end
				pose[tostring(waktu)] = l
			end
			keluar[nama .. "-gerak"] = pose
			cek(nama .. ": hiasan bergerak", n0 > 20, n0)
			Arena.aturJam(model, 12)
			local neon = 0
			local function hitung()
				neon = 0
				for _, p in model:GetDescendants() do
					if p.ClassName == "MeshPart" and p.Material == roblox.Enum.Material.Neon and p:GetAttribute("Jenis") ~= "api" and p:GetAttribute("Jenis") ~= "sihir" and p:GetAttribute("Jenis") ~= "kunang" then
						neon += 1
					end
				end
				return neon
			end
			cek(nama .. ": siang tidak ada yang menyala", hitung() == 0, neon)
			Arena.aturJam(model, 21)
			cek(nama .. ": malam menyala", hitung() > 5, neon)
		end
	end
	cek(`{nama}: tiga cara impor memberi {jumlah} bagian yang sama`, true)

	local fisik = Arena.fisik(nama, asal)
	local lantai, batas = fisik:FindFirstChild("Lantai"), 0
	cek(nama .. ": permukaan lantai di y 0", math.abs((asal:Inverse() * lantai.CFrame).Y + lantai.Size.X / 2) < 1e-3)
	for _, p in fisik:GetChildren() do
		if p.Name == "Batas" then
			batas += 1
			local r = asal:Inverse() * p.CFrame
			assert(math.abs(math.sqrt(r.X ^ 2 + r.Z ^ 2) - T.radius - p.Size.Z / 2) < 1e-2)
		end
	end
	cek(nama .. ": 24 dinding batas mengelilingi lantai", batas == 24)
	for _, tim in { "A", "B" } do
		for n = 1, 2 do
			local titik = Arena.titikMulai(nama, asal, tim, n)
			assert(#titik == n)
			for _, cf in titik do
				local r = asal:Inverse() * cf
				assert(Arena.didalam(nama, asal, cf.Position))
				-- menghadap ke tengah
				assert(r.LookVector.Z * r.Z < 0, "salah hadap")
				for _, p in T.pelindung do
					assert(math.sqrt((p.x - r.X) ^ 2 + (p.z - r.Z) ^ 2) > 9, "mulai terlalu dekat pelindung")
				end
			end
		end
	end
	cek(nama .. ": titik mulai di dalam, menghadap lawan, bebas halangan", true)
	cek(nama .. ": luar batas dikenali", not Arena.didalam(nama, asal, (asal * CFrame.new(0, 3, T.radius + 1)).Position))
	local function di(x, z)
		return Arena.bidang(nama, asal, (asal * CFrame.new(x, 3, z)).Position)
	end
	local harap = { hutan = { nil, nil }, es = { "licin", nil }, gurun = { nil, "pasir" } }
	cek(nama .. ": bidang khusus", di(3, 2) == harap[nama][1] and di(28, 0) == harap[nama][2] and di(-28, 0) == harap[nama][2] and di(0, 28) == nil and di(0, 42) == nil)
	for _, jam in { 0, 6, 9, 12, 17, 19, 23.9 } do
		assert(Suasana.cahaya(nama, jam).Brightness > 0.5)
	end
end
cek("nyala mengikuti jam", Suasana.nyala("rune", 12) == 0 and Suasana.nyala("rune", 21) == 1 and Suasana.nyala("rune", 2) == 1 and Suasana.nyala("rune", 8) == 0)
if process.args[1] then
	fs.writeFile(process.args[1], serde.encode("json", keluar))
end
print(lulus, "tes lulus")
