--!nocheck
-- Menjalankan arena skill seutuhnya: skrip server dan dua HP yang asli, disusun menurut default.project.json,
-- di atas Roblox tiruan. Dipakai tes dan pemeriksa tata letak tombol.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local T = require("./roblox-tiruan")
local V, CF = roblox.Vector3.new, roblox.CFrame

local U = { T = T }
local AKAR = if fs.isFile("default.project.json") then "." else ".."
local BERKAS = {}
-- nomor aset pura-pura untuk semua gambar dan bunyi di daftar
local NOMOR
do
	local gambar, suara, n = {}, {}, 0
	local urut = {}
	for berkas in serde.decode("json", fs.readFile(AKAR .. "/assets/skill/daftar.json")).berkas do
		table.insert(urut, berkas)
	end
	table.sort(urut)
	for _, berkas in urut do
		n += 1
		local nama, jenis = string.match(berkas, "^(.+)%.(%a+)$")
		if jenis == "png" then
			table.insert(gambar, `{nama} = {n}`)
		elseif jenis == "ogg" then
			table.insert(suara, `{nama} = {n}`)
		end
	end
	assert(#gambar > 20 and #suara > 5, "daftar aset tidak terbaca")
	NOMOR = `return \{ model = 77, gambar = \{ {table.concat(gambar, ", ")} \}, suara = \{ {table.concat(suara, ", ")} \} \}`
end

-- ---------- susunan game ----------
local function modul(kelas, nama, berkas)
	local x = T.baru(kelas)
	x.Name = nama
	-- dibaca sekarang: fs.readFile menunggu lewat penjadwal Lune, bukan penjadwal tiruan
	BERKAS[x] = berkas and { berkas, fs.readFile(berkas) }
	return x
end
local function dariJalur(jalur, nama)
	if fs.isDir(jalur) then
		local x
		for _, i in { { "init.luau", "ModuleScript" }, { "init.server.luau", "Script" }, { "init.client.luau", "LocalScript" } } do
			if fs.isFile(jalur .. "/" .. i[1]) then
				x = modul(i[2], nama, jalur .. "/" .. i[1])
			end
		end
		x = x or modul("Folder", nama)
		for _, f in fs.readDir(jalur) do
			if not string.match(f, "^init%.") then
				local anak = dariJalur(jalur .. "/" .. f, string.match(f, "^([^%.]+)"))
				if anak then
					anak.Parent = x
				end
			end
		end
		return x
	end
	if string.match(jalur, "%.server%.luau$") then
		return modul("Script", nama, jalur)
	elseif string.match(jalur, "%.client%.luau$") then
		return modul("LocalScript", nama, jalur)
	elseif string.match(jalur, "%.luau$") then
		return modul("ModuleScript", nama, jalur)
	end
	return modul("Folder", nama) -- berkas model tidak dipakai di sini
end
local function susun(simpul, nama)
	local x = if simpul["$path"] then dariJalur(AKAR .. "/" .. simpul["$path"], nama) else T.baru("Folder")
	x.Name = nama
	for k, v in simpul do
		if string.sub(k, 1, 1) ~= "$" and type(v) == "table" then
			susun(v, k).Parent = x
		end
	end
	return x
end

local proyek = serde.decode("json", fs.readFile(AKAR .. "/default.project.json")).tree
local TAMPILAN = {}
for n in serde.decode("json", fs.readFile(AKAR .. "/assets/skill/daftar.json")).berkas do
	if string.match(n, "^t_") then
		table.insert(TAMPILAN, (string.gsub(n, "%.png$", "")))
	end
end
local RS = susun(proyek.ReplicatedStorage, "ReplicatedStorage")
local SSS = susun(proyek.ServerScriptService, "ServerScriptService")
local SPS = susun(proyek.StarterPlayer.StarterPlayerScripts, "StarterPlayerScripts")
U.RS = RS
for _, n in TAMPILAN do
	local sa = T.baru("SurfaceAppearance")
	sa.Name = n
	sa.Parent = RS.Skill.Tampilan
end

-- ---------- bentuk hasil unggahan tiruan: skala dan arahnya sengaja diacak ----------
local ISI = luau.load(fs.readFile(AKAR .. "/src/shared/skill/Isi.luau"))()
local function asetTiruan()
	local skala, putar = 0.37, CF.Angles(0, 1.3, 0)
	local m = T.baru("Model")
	m.Name = "Model"
	local function tambah(nama, ukuran, tengah)
		local p = T.baru("MeshPart")
		p.Name = nama
		p.Size = ukuran * skala
		p.CFrame = putar * CF.new(tengah * skala)
		p.Parent = m
	end
	tambah("patok_0", V(1, 1, 1), V(0, 0, 0))
	tambah("patok_x", V(1, 1, 1), V(40, 0, 0))
	tambah("patok_z", V(1, 1, 1), V(0, 0, 80))
	for nama, i in ISI do
		tambah("s_" .. nama, V(table.unpack(i.ukuran)), V(table.unpack(i.tengah)))
	end
	return m
end

-- arena es dianggap sudah diunggah, dua lainnya belum
local NOMOR_ARENA = "return { hutan = 0, es = 78, gurun = 0 }"
local ISI_ES = luau.load(fs.readFile(AKAR .. "/src/shared/arena/es/Isi.luau"))()
local function arenaTiruan()
	local m = T.baru("Model")
	local function tambah(nama, ukuran, tengah)
		local p = T.baru("MeshPart")
		p.Name = nama
		p.Size = ukuran * 0.5
		p.CFrame = CF.new(tengah * 0.5)
		p.Parent = m
	end
	tambah("patok_0", V(1, 1, 1), V(0, 0, 0))
	tambah("patok_x", V(1, 1, 1), V(40, 0, 0))
	tambah("patok_z", V(1, 1, 1), V(0, 0, 80))
	local x = 0
	for nama, q in ISI_ES.mesh do
		tambah(nama, V(q.ukuran[1], q.ukuran[2], q.ukuran[3]), V(x, q.tengah[2], -300))
		x += q.ukuran[1] + 6
	end
	return m
end

-- ---------- pemain ----------
local Players = T.baru("Players")
local semua = {}
T.players = semua
local tubuh = T.baru("Folder")
tubuh.Name = "Tubuh"
local SENDI = { "LowerTorso", "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }

local function tokoh(nama, p, sendiBaru)
	local c = T.baru("Model")
	c.Name = nama
	local akar = T.baru("Part")
	akar.Name = "HumanoidRootPart"
	akar.CFrame = CF.new(p)
	akar.Parent = c
	local h = T.baru("Humanoid")
	rawget(h, "__r").nilai.FloorMaterial = roblox.Enum.Material.Grass
	h.MaxHealth, h.Health = 100, 100
	h.Parent = c
	for _, n in SENDI do
		local b = T.baru("MeshPart")
		b.Name = n
		b.Parent = c
		if sendiBaru then
			local a = T.baru("Attachment")
			a.Parent = b
			local j = T.baru("AnimationConstraint")
			j.Attachment1 = a
			j.Parent = b
		else
			local j = T.baru("Motor6D")
			j.Part1 = b
			j.Parent = b
		end
	end
	return c
end
function U.pemain(id, nama, p, sendiBaru)
	local player = T.baru("Player")
	local r = rawget(player, "__r")
	player.Name = nama
	r.nilai.UserId, r.nilai.DisplayName = id, nama
	local c = tokoh(nama, p, sendiBaru)
	c.Parent = tubuh
	r.nilai.Character = c
	local gui = T.baru("PlayerGui")
	gui.Parent = player
	player.Parent = Players
	table.insert(semua, player)
	return player
end
local function layananPemain(saya)
	return setmetatable({}, { __index = function(_, k)
		if k == "LocalPlayer" then
			return saya
		elseif k == "GetPlayerByUserId" then
			return function(_, id)
				for _, p in semua do
					if p.UserId == id then
						return p
					end
				end
				return nil
			end
		elseif k == "GetPlayers" then
			return function()
				return table.clone(semua)
			end
		elseif k == "CreateHumanoidModelFromDescriptionAsync" then
			return function(_, d, jenis)
				assert(saya == nil and d.ClassName == "HumanoidDescription" and jenis == roblox.Enum.HumanoidRigType.R15)
				T.task.wait(0.4)
				U.gagalBot = (U.gagalBot or 0) - 1
				assert(U.gagalBot < 0, "tokoh gagal dimuat")
				return tokoh("Bot", V(0, 0, 0), true)
			end
		end
		return Players[k]
	end })
end

-- ---------- lingkungan skrip ----------
local function mesin(saya, tambahan)
	local ws = T.baru("Workspace")
	if saya then
		local k = T.baru("Camera")
		k.Name = "Camera"
		k.CFrame = CF.new(0, 30, 3090)
		k.Parent = ws
		ws.CurrentCamera = k
	end
	local gambar = {}
	local rs = T.baru("RunService")
	local layanan = {
		ReplicatedStorage = RS, Workspace = ws, Players = layananPemain(saya), Lighting = T.baru("Lighting"),
		RunService = setmetatable({}, { __index = function(_, k)
			if k == "BindToRenderStep" then
				return function(_, nama, _, f)
					table.insert(gambar, f)
				end
			end
			return rs[k]
		end }),
		UserInputService = T.baru("UserInputService"),
		InsertService = { LoadAsset = function(_, id)
			task = T.task
			T.task.wait(0.5)
			if id == 78 then
				return arenaTiruan()
			end
			assert(id == 77)
			return asetTiruan()
		end },
	}
	local sudah, env = {}, nil
	local function butuh(m)
		assert(m.ClassName == "ModuleScript", "bukan ModuleScript: " .. m.Name)
		if sudah[m] == nil then
			sudah[m] = env(m)()
		end
		return sudah[m]
	end
	function env(s)
		local e = {
			script = s, require = butuh, task = T.task, workspace = ws, warn = function(...)
				table.insert(T.galat, table.concat({ ... }, " "))
			end,
			game = { GetService = function(_, n)
				return layanan[n] or error("layanan tidak ditiru: " .. n)
			end },
			os = setmetatable({ clock = function()
				return T.jam.t
			end }, { __index = os }),
			Instance = { new = function(kelas, induk)
				local x = T.baru(kelas)
				if induk then
					x.Parent = induk
				end
				return x
			end },
			Random = require("./acak"),
			typeof = function(v)
				return if getmetatable(v) == T.META then "Instance" else (roblox.typeof or typeof)(v)
			end,
		}
		for _, k in { "Vector3", "Vector2", "CFrame", "Color3", "Enum", "UDim", "UDim2", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence", "ColorSequenceKeypoint", "NumberRange" } do
			e[k] = roblox[k]
		end
		for k, v in tambahan or {} do
			e[k] = v
		end
		local isi = if s.Name == "Nomor" and s.Parent.Name == "Skill" then NOMOR elseif s.Name == "Nomor" and s.Parent.Name == "Arena" then NOMOR_ARENA else BERKAS[s][2]
		return luau.load(isi, { debugName = BERKAS[s][1], environment = setmetatable(e, { __index = _G }), injectGlobals = true })
	end
	return { ws = ws, rs = rs, layanan = layanan, gambar = gambar, butuh = butuh, jalan = function(s)
		T.sebagai(saya, env(s))
	end }
end

U.klien = SPS.Skill
U.server = mesin(nil)
U.hp = {}
function U.mulaiServer()
	U.server.jalan(SSS.Skill)
end
function U.mulaiHP(player)
	local m = mesin(player)
	rawget(player:FindFirstChildOfClass("PlayerGui"), "__r").Name = "PlayerGui"
	-- lantai dan pelindung dari server sampai di HP ini
	for _, x in U.server.ws:GetChildren() do
		if string.match(x.Name, "^Ruang") then
			x:Clone().Parent = m.ws
		end
	end
	-- layar 873 x 393 dengan tombol lompat bawaan
	local sentuh = T.baru("ScreenGui")
	sentuh.Name = "TouchGui"
	local j = T.baru("ImageButton")
	j.Name = "JumpButton"
	rawget(j, "__r").nilai.AbsoluteSize = roblox.Vector2.new(70, 70)
	rawget(j, "__r").nilai.AbsolutePosition = roblox.Vector2.new(873 - 95, 393 - 90)
	j.Parent = sentuh
	sentuh.Parent = player.PlayerGui
	U.hp[player] = m
	m.jalan(SPS.Skill)
	for _, g in player.PlayerGui:GetChildren() do
		if g.ClassName == "ScreenGui" then
			local r = rawget(g, "__r").nilai
			r.AbsoluteSize, r.AbsolutePosition = roblox.Vector2.new(873, 393 - 58), roblox.Vector2.new(0, 58)
		end
	end
	return m
end

-- yang dibuat atau dibongkar server di tengah jalan terlihat juga di tiap HP
local function samakan()
	for _, m in U.hp do
		local ada = {}
		for _, x in U.server.ws:GetChildren() do
			ada[x.Name] = true
			if string.match(x.Name, "^Ruang") and not m.ws:FindFirstChild(x.Name) then
				x:Clone().Parent = m.ws
			elseif x.Name == "SkillBot" and not m.ws:FindFirstChild("SkillBot") then
				local w = T.baru("Folder")
				w.Name = "SkillBot"
				rawget(w, "__r").anak = rawget(x, "__r").anak
				w.Parent = m.ws
			end
		end
		for _, x in m.ws:GetChildren() do
			if string.match(x.Name, "^Ruang") and not ada[x.Name] then
				x:Destroy()
			end
		end
	end
end
local function gerakBot(dt)
	local w = U.server.ws:FindFirstChild("SkillBot")
	for _, c in w and w:GetChildren() or {} do
		local akar, h = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
		local v = akar:FindFirstChild("LinearVelocity")
		local g = if v and v.Enabled then V(v.PlaneVelocity.X, 0, v.PlaneVelocity.Y) else (h.MoveDirection or V(0, 0, 0)) * h.WalkSpeed
		akar.AssemblyLinearVelocity = g
		akar.CFrame += g * dt
	end
end

-- satu bingkai 1/60 detik: fisika seadanya, server, lalu tiap HP
function U.maju(detik)
	for _ = 1, math.max(1, math.floor(detik * 60 + 0.5)) do
		local dt = 1 / 60
		T.maju(dt)
		for player, m in U.hp do
			local akar = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local v = akar and akar:FindFirstChild("LinearVelocity")
			if v and v.Enabled then
				local g = if tostring(v.VelocityConstraintMode) == tostring(roblox.Enum.VelocityConstraintMode.Plane) then V(v.PlaneVelocity.X, 0, v.PlaneVelocity.Y) else v.VectorVelocity
				akar.CFrame += g * dt
			end
			m.rs.PreSimulation:api(dt)
		end
		gerakBot(dt)
		U.server.rs.Heartbeat:api(dt)
		samakan()
		for player, m in U.hp do
			for _, f in m.gambar do
				T.sebagai(player, f, dt)
			end
		end
	end
end

-- menekan lewat tombol layar yang asli; geser = Vector2 atau nil
function U.sentuh(player, elemen, geser, tahan)
	local t = player.PlayerGui.SkillTombol[elemen]
	local p = t.Position
	local pos = V(p.X.Offset, p.Y.Offset + 58, 0)
	local uis = U.hp[player].layanan.UserInputService
	local input = T.baru("InputObject")
	input.UserInputType, input.Position = roblox.Enum.UserInputType.Touch, pos
	t.InputBegan:api(input)
	U.maju(tahan or 0.06)
	if geser then
		input.Position = pos + V(geser.X, geser.Y, 0)
		uis.InputChanged:api(input, false)
		U.maju(0.05)
	end
	uis.InputEnded:api(input, false)
end
-- tombol kecil di kiri atas, dicari dari awal tulisannya
-- arah geser menuju simbol ke-i dari bekal (2 sampai 6), sama dengan susunan di Kendali
function U.geser(elemen, i)
	local awal = { api = 184, angin = 188, es = 206, petir = 188, tanah = 200 }
	local a = math.rad(awal[elemen] - (i - 2) * 30)
	return roblox.Vector2.new(math.cos(a), -math.sin(a)) * 60
end
-- mengganti enam simbol lewat layar pilih simbol
function U.bawa(player, daftar)
	U.tombolKecil(player, "Pilih simbol")
	local alas = player.PlayerGui.SkillBekal.Alas
	for _, k in alas.Simbol:GetChildren() do
		local n = k:FindFirstChild("Nomor")
		if n and n.Visible then
			k.Activated:api()
		end
	end
	for _, peran in daftar do
		alas.Simbol[peran].Activated:api()
	end
	alas.Pakai.Activated:api()
	U.maju(0.2)
end

function U.tombolKecil(player, awal)
	for _, x in player.PlayerGui.SkillPapan:GetDescendants() do
		if x.ClassName == "TextButton" and string.sub(x.Text, 1, #awal) == awal then
			x.Activated:api()
			return x
		end
	end
	error("tombol tidak ada: " .. awal)
end
-- memilih elemen di mode gambar
function U.pilih(player, elemen)
	local input = T.baru("InputObject")
	input.UserInputType, input.UserInputState = roblox.Enum.UserInputType.Touch, roblox.Enum.UserInputState.Begin
	player.PlayerGui.SkillLukis[elemen].InputBegan:api(input)
end
-- menggambar dengan satu jari: titik = letak dari pusat lingkaran gambar; tiap = titik per bingkai
function U.lukis(player, titik, tiap, saat)
	local alas = player.PlayerGui.SkillLukis.Alas
	local uis = U.hp[player].layanan.UserInputService
	local p = alas.Position
	local input = T.baru("InputObject")
	input.UserInputType, input.UserInputState = roblox.Enum.UserInputType.Touch, roblox.Enum.UserInputState.Begin
	local function taruh(q)
		input.Position = V(p.X.Offset + q.X, p.Y.Offset + 58 + q.Y, 0)
	end
	taruh(titik[1])
	alas.InputBegan:api(input)
	for i = 2, #titik do
		taruh(titik[i])
		uis.InputChanged:api(input, false)
		if i % (tiap or 1) == 0 then
			U.maju(1 / 60)
			if saat then
				saat()
			end
		end
	end
	uis.InputEnded:api(input, false)
end
function U.kunci(player, nama, turun)
	local uis = U.hp[player].layanan.UserInputService
	local input = T.baru("InputObject")
	input.UserInputType, input.KeyCode = roblox.Enum.UserInputType.Keyboard, roblox.Enum.KeyCode[nama]
	uis[if turun then "InputBegan" else "InputEnded"]:api(input, false)
end
return U
