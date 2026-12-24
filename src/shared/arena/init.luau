--!strict
-- Arena fighting. Satu arena jadi satu Model berisi Pemandangan (gambar), Fisik (lantai, pelindung, batas), dan Tanda (titik mulai).
-- Contoh:
--   server: Arena.fisik("hutan", asal).Parent = workspace
--   HP:     local model = Arena.gambar("hutan", aset, asal); model.Parent = workspace; Arena.aturJam(model, 14)
--           RunService.PreRender:Connect(function() Arena.gerakkan(model, workspace:GetServerTimeNow()) end)
--   mulai:  Arena.titikMulai("hutan", asal, "A", 2) -> { CFrame, CFrame }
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

-- Lantai, pelindung, dan batas tak terlihat. Dibuat di server; semua diam.
function Arena.fisik(nama: string, asal: CFrame): Model
	local T = data(nama, "Tanda")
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
	bagian("Lantai", Enum.PartType.Cylinder, Vector3.new(4, (T.radius + 6) * 2, (T.radius + 6) * 2), CFrame.new(0, -2, 0) * tegak, true)
	for i, p in T.pelindung do
		local tempat = CFrame.new(p.x, 0, p.z) * CFrame.Angles(0, math.rad(p.putar), 0)
		for _, h in T.halang do
			bagian("Pelindung" .. i, Enum.PartType.Cylinder, Vector3.new(h[4], h[3] * 2, h[3] * 2), tempat * CFrame.new(h[1], h[4] / 2, h[2]) * tegak, true)
		end
	end
	-- batas: 24 dinding lurus. CanQuery mati supaya kamera dan sasaran skill tidak tersangkut di dinding tak terlihat.
	local n, tebal = 24, 4
	local lebar = 2 * (T.radius + tebal) * math.tan(math.pi / n)
	for i = 1, n do
		local cf = CFrame.Angles(0, (i - 0.5) / n * math.pi * 2, 0) * CFrame.new(0, T.tinggiBatas / 2, T.radius + tebal / 2)
		bagian("Batas", Enum.PartType.Block, Vector3.new(lebar, T.tinggiBatas, tebal), cf, false)
	end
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

-- Bidang khusus di bawah satu titik: "licin" (es) atau "pasir", nil untuk lantai biasa
function Arena.bidang(nama: string, asal: CFrame, posisi: Vector3): string?
	local p = asal:PointToObjectSpace(posisi)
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
