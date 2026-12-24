--!strict
-- Arena fighting. Satu arena jadi satu Model berisi Pemandangan (gambar), Fisik (lantai, pelindung, batas), dan Tanda (titik mulai).
-- Contoh:
--   server: Arena.fisik("hutan", asal).Parent = workspace
--   HP:     local model = Arena.gambar("hutan", aset, asal); model.Parent = workspace; Arena.aturJam(model, 14)
--           RunService.PreRender:Connect(function() Arena.gerakkan(model, workspace:GetServerTimeNow()) end)
--   mulai:  Arena.titikMulai("hutan", asal, "A", 2) -> { CFrame, CFrame }
--           Arena.kilauBatas(model, {posisi}, waktu, jam) tiap bingkai: dinding batas berkilau tipis di dekat pemain
--   aman:   if not Arena.didalam(...) then pindahkan ke Arena.titikAman("hutan", asal, posisi)   (di server)
--   skill:  Arena.bidang("es", asal, posisi) -> "licin" | "pasir" | nil, Arena.didalam("es", asal, posisi) -> boolean
local Pasang = require(script.Pasang)
local Suasana = require(script.Suasana)
local Gerak = require(script.Gerak)

local Arena = {}
Arena.DAFTAR = { "hutan", "es", "gurun" }

local POLOS = Color3.new(1, 1, 1)
-- bahan berulang: warna titik mesh dikalikan warna part, jadi partnya putih
local DASAR: { [string]: Enum.Material } = {
	batu = Enum.Material.Slate, bata = Enum.Material.Brick, sirap = Enum.Material.RoofShingles, kayu = Enum.Material.WoodPlanks,
	kulit = Enum.Material.Wood, kain = Enum.Material.Fabric, dedaun = Enum.Material.LeafyGrass, lumut = Enum.Material.Grass,
	tanah = Enum.Material.Ground, tudung = Enum.Material.Plastic, es = Enum.Material.Glacier, kristal = Enum.Material.Ice,
	salju = Enum.Material.Snow, pasir = Enum.Material.Sand, karang = Enum.Material.Limestone,
}
local BERBAYANG = { kulit = true, batu = true, bata = true, tudung = true, dedaun = true, sirap = true }

type Bergerak = { part: MeshPart, tempat: CFrame, putaran: CFrame, skala: number, tetap: any, gerak: { any }, terakhir: Vector3 }
local bergerak: { [Model]: { Bergerak } } = setmetatable({}, { __mode = "k" }) :: any

local function data(nama: string, bagian: string): any
	return require((script :: any)[nama][bagian]) :: any
end

local function warna(h: number): Color3
	return Color3.fromRGB(h // 65536, h // 256 % 256, h % 256)
end

local function dandani(part: MeshPart, info: any, tampilan: Instance?)
	part.Color = POLOS
	part.CastShadow = BERBAYANG[info.bahan] == true
	if info.bahan == "nyala" then
		part:SetAttribute("Jenis", info.jenis)
		part:SetAttribute("Siang", warna(info.siang))
		part:SetAttribute("Malam", warna(info.malam))
	elseif info.warna then
		part.Material = Enum.Material.SmoothPlastic
		local sa = tampilan and tampilan:FindFirstChild(info.bahan)
		if sa then
			local salin = sa:Clone();
			(salin :: any).Color = warna(info.warna)
			salin.Parent = part
		end
	elseif DASAR[info.bahan] then
		part.Material = DASAR[info.bahan]
		part.MaterialVariant = "Arena_" .. info.bahan
	elseif info.bahan == "emas" then
		part.Material = Enum.Material.Metal
	elseif info.bahan == "air" then
		part.Material = Enum.Material.Glass
		part.Transparency = 0.15
	else
		part.Material = Enum.Material.SmoothPlastic
	end
end

-- Server saja: ambil mesh arena dari Roblox. Taruh hasilnya di ReplicatedStorage, lalu HP memanggil Arena.gambar dengannya.
function Arena.muat(nama: string): (Folder?, string)
	local nomor = ((require(script:WaitForChild("Nomor")) :: any) :: { [string]: number })[nama] or 0
	if nomor == 0 then
		return nil, "gagal: arena belum diunggah"
	end
	local InsertService = game:GetService("InsertService")
	local pesan = ""
	for coba = 1, 5 do
		local ok, hasil = pcall(InsertService.LoadAsset, InsertService, nomor)
		if ok then
			local wadah = Instance.new("Folder")
			wadah.Name = "ArenaAset_" .. nama
			for _, anak in hasil:GetChildren() do
				anak.Parent = wadah
			end
			hasil:Destroy()
			-- HP menunggu sampai semua bagian ini sampai
			wadah:SetAttribute("Jumlah", #wadah:GetDescendants())
			return wadah, "siap"
		end
		pesan = tostring(hasil)
		task.wait(coba * 2)
	end
	return nil, "gagal: " .. pesan
end

local RUAS = 40 -- dinding tak terlihat
local RUAS_KILAU = 72 -- lembar kilau, lebih sempit supaya terangnya memudar halus ke samping
-- lebar satu ruas pada jarak tertentu dari tengah
local function lebarRuas(jarak: number, ruas: number): number
	return 2 * jarak * math.tan(math.pi / ruas)
end

-- Kilau di dinding batas. Tiap ruas: garis di lantai, lalu lembar yang makin tipis ke atas.
local LEMBAR = { { 0.05, 0.35, 0.25 }, { 0.4, 2, 0.7 }, { 2.4, 2, 0.8 }, { 4.4, 2, 0.88 }, { 6.4, 2, 0.94 } } -- dasar, tinggi, tembus pandang saat pemain menempel
local JARAK_KILAU, JARAK_PENUH = 18, 4
type Ruas = { parts: { Part }, tengah: Vector3, sisi: Vector3, setengah: number, terakhir: number }
local kilau: { [Model]: { Ruas } } = setmetatable({}, { __mode = "k" }) :: any

local function buatKilau(nama: string, asal: CFrame, model: Model)
	local R: number = data(nama, "Tanda").radius
	local wadah = Instance.new("Folder")
	wadah.Name = "Kilau"
	wadah.Parent = model
	local daftar: { Ruas } = {}
	for i = 1, RUAS_KILAU do
		local cf = asal * CFrame.Angles(0, (i - 0.5) / RUAS_KILAU * math.pi * 2, 0) * CFrame.new(0, 0, R)
		local parts = {}
		for _, l in LEMBAR do
			local part = Instance.new("Part")
			part.Name = "Kilau"
			part.Size = Vector3.new(lebarRuas(R, RUAS_KILAU), l[2], 0.05)
			part.CFrame = cf * CFrame.new(0, l[1] + l[2] / 2, 0)
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Transparency = 1
			part.Parent = wadah
			table.insert(parts, part)
		end
		table.insert(daftar, { parts = parts, tengah = cf.Position, sisi = cf.RightVector, setengah = lebarRuas(R, RUAS_KILAU) / 2, terakhir = 0 })
	end
	kilau[model] = daftar
end

-- Semua yang terlihat. Dibuat di HP supaya server tidak mengirim ribuan bagian. lapor(0..1) dipanggil sambil jalan.
function Arena.gambar(nama: string, aset: Instance, asal: CFrame, pilihan: { rumput: boolean?, lapor: ((number) -> ())? }?): (Model?, { string })
	local Isi, Letak = data(nama, "Isi"), data(nama, "Letak")
	local templat, kurang = Pasang.templat(aset, Isi.mesh)
	if not templat then
		return nil, kurang
	end
	local contoh: { [string]: MeshPart } = {}
	for n, t in templat :: any do
		local part = t.part:Clone()
		part:ClearAllChildren()
		part.Name = n
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		dandani(part, t.info, script:FindFirstChild("Tampilan"))
		contoh[n] = part
	end
	local model = Instance.new("Model")
	model.Name = "Arena_" .. nama
	model:SetAttribute("Arena", nama)
	local daftarGerak: { Bergerak } = {}
	bergerak[model] = daftarGerak
	local function taruh(baris: { any }, wadah: Instance)
		local tempat = asal * CFrame.new(baris[2], baris[3], baris[4]) * CFrame.Angles(0, math.rad(baris[5]), 0)
		for _, b in Isi.model[baris[1]] do
			local t = (templat :: any)[b.mesh]
			if t then
				local cf, s = tempat, baris[6]
				local putaran = CFrame.identity
				if b.induk then
					cf *= CFrame.new(Vector3.new(b.induk[1], b.induk[2], b.induk[3]) * s) * CFrame.fromOrientation(math.rad(b.induk[5]), math.rad(b.induk[4]), math.rad(b.induk[6]))
				end
				if b.di then
					local d = b.di
					putaran = CFrame.fromOrientation(math.rad(d[5]), math.rad(d[4]), math.rad(d[6]))
					cf *= CFrame.new(Vector3.new(d[1], d[2], d[3]) * s)
				end
				local part = contoh[b.mesh]:Clone()
				local besar = s * (b.s or 1)
				part.Size = t.ukuran * besar
				part.CFrame = cf * putaran * CFrame.new(t.tengah * besar) * t.putar
				if b.gerak then
					table.insert(daftarGerak, { part = part, tempat = cf, putaran = putaran, skala = s, tetap = { t = t, besar = besar }, gerak = b.gerak, terakhir = Vector3.one })
				end
				part.Parent = wadah
			end
		end
	end
	local semua = { { "arena", 0, 0, 0, 0, 1 } :: { any } }
	table.move(Letak.tetap, 1, #Letak.tetap, 2, semua)
	local denganRumput = not (pilihan and pilihan.rumput == false)
	local total = #semua + (if denganRumput then #Letak.rumput else 0)
	local selesai = 0
	for kelompok, daftar in { Pemandangan = semua, Rumput = if denganRumput then Letak.rumput else {} } do
		local wadah = Instance.new("Folder")
		wadah.Name = kelompok
		wadah.Parent = model
		for _, baris in daftar do
			taruh(baris, wadah)
			selesai += 1
			if selesai % 12 == 0 then
				if pilihan and pilihan.lapor then
					pilihan.lapor(selesai / total)
				end
				task.wait()
			end
		end
	end
	buatKilau(nama, asal, model)
	return model, kurang
end

-- Gerakkan hiasan ke keadaannya pada waktu t (detik). Panggil tiap bingkai di HP, atau tidak sama sekali di HP lemah.
function Arena.gerakkan(model: Model, t: number)
	for _, g in bergerak[model] or {} do
		local p, q, s = Gerak.pose(g.putaran, g.gerak, t)
		local T, besar = g.tetap.t, g.tetap.besar
		g.part.CFrame = g.tempat * CFrame.new(p * g.skala) * q * CFrame.new(T.tengah * besar * s) * T.putar
		-- mengganti ukuran lebih mahal daripada memindahkan, jadi hanya kalau bedanya terlihat
		if (s - g.terakhir).Magnitude > 0.03 then
			local v = (T.putar :: CFrame):Inverse():VectorToWorldSpace(s)
			g.part.Size = T.ukuran * besar * Vector3.new(math.abs(v.X), math.abs(v.Y), math.abs(v.Z))
			g.terakhir = s
		end
	end
end

-- Lantai, panggung, pelindung, dan batas tak terlihat. Dibuat di server; semua diam.
-- Batasnya tertutup rapat: 40 dinding yang saling menindih, lantai, dan atap.
function Arena.fisik(nama: string, asal: CFrame): Model
	local T = data(nama, "Tanda")
	local R: number, tinggi: number = T.radius, T.tinggiBatas
	local model = Instance.new("Model")
	model.Name = "ArenaFisik_" .. nama
	model:SetAttribute("Arena", nama)
	local function bagian(namaPart: string, bentuk: Enum.PartType, ukuran: Vector3, cf: CFrame, kena: boolean): Part
		local part = Instance.new("Part")
		part.Name = namaPart
		part.Shape = bentuk
		part.Size = ukuran
		part.CFrame = asal * cf
		part.Anchored = true
		part.Transparency = 1
		part.CastShadow = false
		part.CanTouch = false
		part.CanQuery = kena
		part.Parent = model
		return part
	end
	local tegak = CFrame.Angles(0, 0, math.rad(90))
	local tebal = 8
	bagian("Lantai", Enum.PartType.Cylinder, Vector3.new(tebal, (R + 12) * 2, (R + 12) * 2), CFrame.new(0, -tebal / 2, 0) * tegak, true)
	for _, h in T.padat do
		local tempat = CFrame.new(h.x, 0, h.z) * CFrame.Angles(0, math.rad(h.putar or 0), 0)
		local namaPart = "Padat_" .. h.jenis
		if h.bentuk == "silinder" then
			bagian(namaPart, Enum.PartType.Cylinder, Vector3.new(h.h, h.r * 2, h.r * 2), tempat * CFrame.new(0, h.h / 2, 0) * tegak, true)
		elseif h.bentuk == "kotak" then
			bagian(namaPart, Enum.PartType.Block, Vector3.new(h.lebar, h.h, h.dalam), tempat * CFrame.new(0, h.h / 2, 0), true)
		else
			-- landaian: papan miring, tinggi di sisi panggung (z negatif setempat), rata lantai di ujung luar
			local miring = math.atan2(h.h, h.panjang)
			local papan = math.sqrt(h.h * h.h + h.panjang * h.panjang)
			bagian(namaPart, Enum.PartType.Block, Vector3.new(h.lebar, 1, papan), tempat * CFrame.new(0, h.h / 2, 0) * CFrame.Angles(miring, 0, 0) * CFrame.new(0, -0.5, 0), true)
		end
	end
	-- CanQuery mati supaya kamera dan sasaran skill tidak tersangkut di dinding tak terlihat
	for i = 1, RUAS_KILAU do
		local cf = CFrame.Angles(0, (i - 0.5) / RUAS_KILAU * math.pi * 2, 0) * CFrame.new(0, (tinggi - 4) / 2, R + tebal / 2)
		bagian("Batas", Enum.PartType.Block, Vector3.new(lebarRuas(R + tebal, RUAS) + 1, tinggi + 8, tebal), cf, false)
	end
	bagian("Atap", Enum.PartType.Cylinder, Vector3.new(tebal, (R + 12) * 2, (R + 12) * 2), CFrame.new(0, tinggi + tebal / 2, 0) * tegak, false)
	for tim, t in T.tim do
		for _, jumlah in { "satu", "dua" } do
			for i, p in t[jumlah] do
				local tanda = bagian(`Mulai_{tim}_{jumlah}_{i}`, Enum.PartType.Block, Vector3.one, CFrame.new(p[1], 0.5, p[2]) * CFrame.Angles(0, math.rad(t.hadap), 0), false)
				tanda.CanCollide = false
			end
		end
	end
	return model
end

-- Terangkan ruas batas yang dekat salah satu posisi. Ruas yang jauh tembus pandang penuh, jadi tidak digambar.
function Arena.kilauBatas(model: Model, posisi: { Vector3 }, t: number, jam: number?)
	local malam = Suasana.nyala("rune", jam or 12)
	local pekat = Suasana.PEKAT_KILAU[model:GetAttribute("Arena") :: string] or 1
	for i, r in kilau[model] or {} do
		local jarak = math.huge
		for _, p in posisi do
			local d = Vector3.new(p.X - r.tengah.X, 0, p.Z - r.tengah.Z)
			local u = math.clamp(d:Dot(r.sisi), -r.setengah, r.setengah)
			jarak = math.min(jarak, (d - r.sisi * u).Magnitude)
		end
		local k = math.clamp((JARAK_KILAU - jarak) / (JARAK_KILAU - JARAK_PENUH), 0, 1)
		if k > 0 or r.terakhir > 0 then
			local denyut = 0.9 + 0.1 * math.sin(t * 3 + i * 1.7)
			for n, part in r.parts do
				-- malam sudah gelap, jadi kilaunya dibuat lebih tipis
				part.Transparency = 1 - k * denyut * math.min(0.8, (1 - LEMBAR[n][3]) * pekat) * (1 - 0.35 * malam)
				part.Color = Suasana.WARNA_KILAU[model:GetAttribute("Arena") :: string]
			end
			r.terakhir = k
		end
	end
end

-- Tempat berdiri satu tim: pemain 1 (1 lawan 1) atau 2 (2 lawan 2). tinggi = jarak tengah badan dari lantai.
function Arena.titikMulai(nama: string, asal: CFrame, tim: string, jumlah: number, tinggi: number?): { CFrame }
	local t = data(nama, "Tanda").tim[tim]
	local hasil = {}
	for _, p in if jumlah > 1 then t.dua else t.satu do
		table.insert(hasil, asal * CFrame.new(p[1], tinggi or 3, p[2]) * CFrame.Angles(0, math.rad(t.hadap), 0))
	end
	return hasil
end

function Arena.didalam(nama: string, asal: CFrame, posisi: Vector3): boolean
	local p, T = asal:PointToObjectSpace(posisi), data(nama, "Tanda")
	return p.X * p.X + p.Z * p.Z <= T.radius * T.radius and p.Y > -4 and p.Y < T.tinggiBatas
end

-- Tempat aman terdekat untuk mengembalikan pemain yang keluar batas atau jatuh ke bawah lantai: di dalam, bebas halangan, menghadap tengah.
function Arena.titikAman(nama: string, asal: CFrame, posisi: Vector3, tinggi: number?): CFrame
	local T = data(nama, "Tanda")
	local p = asal:PointToObjectSpace(posisi)
	local x, z = p.X, p.Z
	local r = math.sqrt(x * x + z * z)
	if r ~= r or r == math.huge then
		x, z, r = 0, 0, 0
	end
	local batas = T.radius - 10
	if r > batas then
		x, z = x / r * batas, z / r * batas
	end
	for _ = 1, 12 do
		local geser = false
		for _, h in T.padat do
			local jari = (h.r or math.sqrt(h.lebar ^ 2 + (h.panjang or h.dalam) ^ 2) / 2) + 3
			local dx, dz = x - h.x, z - h.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < jari then
				-- dorong menjauh dari halangan, condong ke tengah arena supaya tidak kembali ke tepi
				if d < 0.1 then
					dx, dz, d = -h.x, -h.z, math.max(0.1, math.sqrt(h.x * h.x + h.z * h.z))
				end
				x, z = h.x + dx / d * (jari + 0.5), h.z + dz / d * (jari + 0.5)
				geser = true
			end
		end
		if not geser then
			break
		end
	end
	local bebas = math.sqrt(x * x + z * z) <= batas + 0.01
	for _, h in T.padat do
		local jari = (h.r or math.sqrt(h.lebar ^ 2 + (h.panjang or h.dalam) ^ 2) / 2) + 2
		bebas = bebas and math.sqrt((x - h.x) ^ 2 + (z - h.z) ^ 2) >= jari
	end
	if not bebas then
		x, z = 0, 0
	end
	local y = tinggi or 3
	local hadap = if x * x + z * z < 1 then CFrame.identity else CFrame.lookAt(Vector3.zero, Vector3.new(-x, 0, -z))
	return asal * CFrame.new(x, y, z) * hadap
end

-- Bidang khusus di bawah satu titik: "licin" (es) atau "pasir", nil untuk lantai biasa
function Arena.bidang(nama: string, asal: CFrame, posisi: Vector3): string?
	local p = asal:PointToObjectSpace(posisi)
	if p.Y > 4.8 then
		-- sedang di atas panggung atau di udara
		return nil
	end
	local r = math.sqrt(p.X * p.X + p.Z * p.Z)
	for _, b in data(nama, "Tanda").bidang do
		if b.bentuk == "lingkaran" then
			if math.sqrt((p.X - b.x) ^ 2 + (p.Z - b.z) ^ 2) <= b.r then
				return b.jenis
			end
		elseif r > b.r0 and r < b.r1 then
			local beda = math.abs((math.deg(math.atan2(p.X, p.Z)) - b.arah + 180) % 360 - 180)
			if beda < b.setengahSudut then
				-- sabit: makin ke ujung makin sempit
				local u = beda / b.setengahSudut
				if math.abs(r - (b.r0 + b.r1) / 2) <= math.sqrt(1 - u * u) * (b.r1 - b.r0) / 2 then
					return b.jenis
				end
			end
		end
	end
	return nil
end

-- Ganti jam untuk model hasil Arena.gambar: bagian menyala dan cahaya. Cahaya hanya dipasang kalau Lighting diberikan.
function Arena.aturJam(model: Model, jam: number, lighting: Lighting?)
	local nama = model:GetAttribute("Arena") :: string
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part:GetAttribute("Jenis") then
			Suasana.pasang(part, jam)
		end
	end
	if lighting then
		lighting.ClockTime = jam
		for k, v in Suasana.cahaya(nama, jam) do
			(lighting :: any)[k] = v
		end
	end
end

return Arena
