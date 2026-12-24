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
	local R, H = T.radius, T.tinggiBatas
	local bagian = {}
	for _, p in fisik:GetChildren() do
		if p.CanCollide then
			table.insert(bagian, { nama = p.Name, cf = (asal:Inverse() * p.CFrame):Inverse(), s = p.Size / 2, bulat = p.Shape == roblox.Enum.PartType.Cylinder })
		end
	end
	local function kena(v, saring)
		for _, b in bagian do
			if saring == nil or string.find(b.nama, saring) then
				local q = b.cf * v
				if math.abs(q.X) <= b.s.X + 1e-4 and (if b.bulat then q.Y * q.Y + q.Z * q.Z <= b.s.Y ^ 2 + 1e-4 else math.abs(q.Y) <= b.s.Y + 1e-4 and math.abs(q.Z) <= b.s.Z + 1e-4) then
					return b.nama
				end
			end
		end
		return nil
	end
	-- batas tertutup: tiap titik di kulit tabung, atap, dan lantai harus ada di dalam benda padat, juga di sambungan antar dinding
	local titik = 0
	for a = 0, 719 do
		local x, z = math.sin(math.rad(a / 2)), math.cos(math.rad(a / 2))
		for _, y in { -1, 0, 0.5, 7, 30, H - 0.5, H, H + 1 } do
			for _, dalam in { 0.6, 3, 5 } do
				titik += 1
				assert(kena(Vector3.new(x * (R + dalam), y, z * (R + dalam))), `{nama}: celah di sudut {a / 2}, tinggi {y}, jarak {dalam}`)
			end
		end
	end
	for x = -R - 4, R + 4, 4 do
		for z = -R - 4, R + 4, 4 do
			if x * x + z * z <= (R + 4) ^ 2 then
				titik += 2
				assert(kena(Vector3.new(x, -1, z)) and kena(Vector3.new(x, H + 1, z)), `{nama}: celah di atap atau lantai`)
			end
		end
	end
	cek(`{nama}: batas tertutup rapat termasuk atap, {titik} titik diperiksa`, true)
	cek(nama .. ": permukaan lantai di y 0", kena(Vector3.new(0, -0.01, 0)) and not kena(Vector3.new(0, 0.05, 0)))
	-- dinding tidak menjorok ke dalam lantai tarung
	for a = 0, 359 do
		assert(not kena(Vector3.new(math.sin(math.rad(a)) * (R - 0.1), 3, math.cos(math.rad(a)) * (R - 0.1))), "dinding menjorok")
	end
	-- halangan: rendah, jauh dari dinding, dan setangkup untuk kedua tim
	local tertinggi = 0
	for _, h in T.padat do
		local jari = h.r or math.sqrt(h.lebar ^ 2 + (h.panjang or h.dalam) ^ 2) / 2
		tertinggi = math.max(tertinggi, h.h)
		assert(math.sqrt(h.x ^ 2 + h.z ^ 2) + jari < R - 6, `{nama}: {h.jenis} terlalu dekat batas`)
		assert(h.h <= 6, "terlalu tinggi")
		if h.jenis ~= "lindung" then
			local kembar = false
			for _, k in T.padat do
				kembar = kembar or (k.bentuk == h.bentuk and k.h == h.h and math.abs(k.x + h.x) < 0.05 and math.abs(k.z + h.z) < 0.05)
			end
			assert(kembar, "tidak setangkup")
		end
	end
	-- dari halangan tertinggi, lompatan dan lemparan tetap di bawah atap yang tertutup
	cek(`{nama}: halangan tertinggi {tertinggi} stud, atap di {H}, dinding tidak bisa dilewati`, tertinggi + 7.2 < H)
	-- landaian menyambung: rata lantai di luar, rata panggung di dalam, bisa didaki (di bawah 45 derajat)
	for _, h in T.padat do
		if h.bentuk == "landai" then
			local tempat = CFrame.new(h.x, 0, h.z) * CFrame.Angles(0, math.rad(h.putar), 0)
			for k = 0, 10 do
				local z = -h.panjang / 2 + h.panjang * (0.02 + k / 10 * 0.96)
				local y = h.h * (0.5 - z / h.panjang)
				assert(kena((tempat * CFrame.new(0, y - 0.1, z)).Position, "panggung") and not kena((tempat * CFrame.new(0, y + 0.15, z + 0.2)).Position, "panggung"), `{nama}: landaian salah arah di {k}`)
			end
			assert(math.atan2(h.h, h.panjang) < math.rad(40))
		end
	end
	cek(nama .. ": landaian menyambung lantai ke panggung", true)
	for _, tim in { "A", "B" } do
		for n = 1, 2 do
			local titikMulai = Arena.titikMulai(nama, asal, tim, n)
			assert(#titikMulai == n)
			for _, cf in titikMulai do
				local r = asal:Inverse() * cf
				assert(Arena.didalam(nama, asal, cf.Position))
				assert(r.LookVector.Z * r.Z < 0, "salah hadap")
				assert(math.sqrt(r.X ^ 2 + r.Z ^ 2) < R - 12, "mulai terlalu tepi")
				for _, h in T.padat do
					assert(math.sqrt((h.x - r.X) ^ 2 + (h.z - r.Z) ^ 2) > (h.r or 3) + 6, "mulai terlalu dekat halangan")
				end
			end
		end
	end
	-- titik aman: dari mana pun, termasuk jauh di luar, di bawah lantai, tepat di halangan, dan angka rusak
	local acak, contoh = 7, 0
	local function r01()
		acak = (acak * 16807) % 2147483647
		return acak / 2147483647
	end
	local asalan = { Vector3.new(0, -500, 0), Vector3.new(1e5, 0, 0), Vector3.new(0 / 0, 0, 0), Vector3.new(math.huge, 0, 0) }
	for _, h in T.padat do
		table.insert(asalan, Vector3.new(h.x, 1, h.z))
	end
	for _ = 1, 400 do
		table.insert(asalan, Vector3.new((r01() - 0.5) * 3 * R, (r01() - 0.5) * 200, (r01() - 0.5) * 3 * R))
	end
	for _, v in asalan do
		local cf = Arena.titikAman(nama, asal, asal * v)
		local q = (asal:Inverse() * cf)
		contoh += 1
		assert(Arena.didalam(nama, asal, cf.Position) and math.sqrt(q.X ^ 2 + q.Z ^ 2) <= R - 9.9, `{nama}: titik aman di luar untuk {v}`)
		for _, d in { { 0, 0 }, { 1.5, 0 }, { -1.5, 0 }, { 0, 1.5 }, { 0, -1.5 } } do
			assert(not kena(Vector3.new(q.X + d[1], 1, q.Z + d[2])), `{nama}: titik aman menabrak halangan untuk {v}`)
		end
	end
	cek(`{nama}: titik aman benar untuk {contoh} keadaan`, true)
	do
		local model = Arena.gambar(nama, tiruImpor(Isi, 1, CFrame.new()), asal, { rumput = false })
		local function terlihat()
			local n = 0
			for _, p in model:FindFirstChild("Kilau"):GetChildren() do
				n += if p.Transparency < 0.99 then 1 else 0
			end
			return n
		end
		Arena.kilauBatas(model, { (asal * CFrame.new(0, 3, 0)).Position }, 1, 12)
		local tengah = terlihat()
		Arena.kilauBatas(model, { (asal * CFrame.new(R - 3, 3, 0)).Position }, 1, 12)
		local tepi = terlihat()
		Arena.kilauBatas(model, { (asal * CFrame.new(0, 3, 0)).Position }, 2, 21)
		cek(`{nama}: kilau batas hanya di dekat pemain ({tepi} lembar)`, tengah == 0 and tepi > 0 and tepi <= 40 and terlihat() == 0, tepi)
	end
	cek(nama .. ": titik mulai di dalam, menghadap lawan, bebas halangan", true)
	cek(nama .. ": luar batas dikenali", not Arena.didalam(nama, asal, (asal * CFrame.new(0, 3, T.radius + 1)).Position))
	local function di(x, z)
		return Arena.bidang(nama, asal, (asal * CFrame.new(x, 3, z)).Position)
	end
	local harap = { hutan = { nil, nil }, es = { "licin", nil }, gurun = { nil, "pasir" } }
	cek(nama .. ": bidang khusus", di(3, 2) == harap[nama][1] and di(0.42 * R, 0) == harap[nama][2] and di(-0.42 * R, 0) == harap[nama][2] and di(0, 0.7 * R) == nil and di(0, 0.92 * R) == nil)
	for _, jam in { 0, 6, 9, 12, 17, 19, 23.9 } do
		assert(Suasana.cahaya(nama, jam).Brightness > 0.5)
	end
end
cek("nyala mengikuti jam", Suasana.nyala("rune", 12) == 0 and Suasana.nyala("rune", 21) == 1 and Suasana.nyala("rune", 2) == 1 and Suasana.nyala("rune", 8) == 0)
if process.args[1] then
	fs.writeFile(process.args[1], serde.encode("json", keluar))
end
print(lulus, "tes lulus")
