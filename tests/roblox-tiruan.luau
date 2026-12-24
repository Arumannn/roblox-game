--!nocheck
-- Roblox kecil di Lune: Instance, sinyal, task, dan RemoteEvent tiruan, supaya skrip server dan skrip HP yang asli bisa jalan bersama.
-- Nama dan jenis semua sifat diperiksa dengan daftar kelas Roblox. Fisika, tampilan, dan jaringan sungguhan TIDAK ditiru.
local roblox = require("@lune/roblox")
local db = roblox.getReflectionDatabase()
local V3, CF = roblox.Vector3, roblox.CFrame

local T = {}
T.__index = T

-- ---------- jam dan task ----------
local jam = { t = 1000, antre = {} }
T.jam = jam
-- tiap thread milik satu HP (atau server, nil); dipakai menentukan siapa yang mengirim dan menerima
local milik = setmetatable({}, { __mode = "k" })
T.siapa = nil
local function lanjut(co, ...)
	local tadi = T.siapa
	T.siapa = milik[co]
	local ok, e = coroutine.resume(co, ...)
	T.siapa = tadi
	if not ok then
		table.insert(T.galat, tostring(e))
		error("skrip gagal: " .. tostring(e) .. "\n" .. debug.traceback(co), 0)
	end
end
T.galat = {}
local task = {}
function task.spawn(f, ...)
	local co = if type(f) == "thread" then f else coroutine.create(f)
	milik[co] = milik[co] or T.siapa
	lanjut(co, ...)
	return co
end
function task.delay(d, f, ...)
	local co = coroutine.create(f)
	milik[co] = T.siapa
	table.insert(jam.antre, { jam.t + (d or 0), co, { ... } })
	return co
end
function task.defer(f, ...)
	return task.delay(0, f, ...)
end
function task.wait(d)
	local mulai = jam.t
	table.insert(jam.antre, { jam.t + math.max(d or 0, 1 / 60), coroutine.running(), {} })
	coroutine.yield()
	return jam.t - mulai
end
function task.cancel() end
function T.sebagai(player, f, ...)
	local co = coroutine.create(f)
	milik[co] = player
	lanjut(co, ...)
end
T.task = task
function T.maju(dt)
	jam.t += dt
	local siap = {}
	for i = #jam.antre, 1, -1 do
		if jam.antre[i][1] <= jam.t then
			table.insert(siap, 1, table.remove(jam.antre, i))
		end
	end
	for _, q in siap do
		lanjut(q[2], table.unpack(q[3]))
	end
end

-- ---------- sinyal ----------
local function sinyal()
	local s = { daftar = {}, tunggu = {} }
	function s:Connect(f)
		local c = { f = f, Connected = true, siapa = T.siapa }
		function c:Disconnect()
			c.Connected = false
		end
		table.insert(s.daftar, c)
		return c
	end
	s.Once = s.Connect
	function s:Wait()
		table.insert(s.tunggu, coroutine.running())
		return coroutine.yield()
	end
	function s:api(...)
		for _, c in table.clone(s.daftar) do
			if c.Connected then
				T.sebagai(c.siapa, c.f, ...)
			end
		end
		local t = s.tunggu
		s.tunggu = {}
		for _, co in t do
			lanjut(co, ...)
		end
	end
	return s
end
T.sinyal = sinyal

-- ---------- Instance ----------
local SIFAT = {}
local function sifat(kelas, nama)
	local kunci = kelas .. "." .. nama
	if SIFAT[kunci] == nil then
		local k = db:GetClass(kelas)
		local bawaan = k and k.DefaultProperties[nama]
		while k do
			if k.Properties[nama] then
				SIFAT[kunci] = { p = k.Properties[nama], bawaan = bawaan }
				break
			end
			k = k.Superclass and db:GetClass(k.Superclass)
		end
		SIFAT[kunci] = SIFAT[kunci] or false
	end
	return SIFAT[kunci]
end
local function turunan(kelas, dari)
	local k = db:GetClass(kelas)
	while k do
		if k.Name == dari then
			return true
		end
		k = k.Superclass and db:GetClass(k.Superclass)
	end
	return false
end

local ACARA = { "Activated", "InputBegan", "InputEnded", "InputChanged", "ChildAdded", "ChildRemoved", "Destroying", "OnServerEvent", "OnClientEvent", "CharacterAdded", "CharacterRemoving", "CharacterAppearanceLoaded", "Heartbeat", "PreSimulation", "PostSimulation", "PreRender", "RenderStepped", "PreAnimation", "PlayerAdded", "PlayerRemoving", "Died", "HealthChanged", "MouseButton1Click", "AncestryChanged", "StateChanged" }
local ADA = {}
for _, n in ACARA do
	ADA[n] = true
end

local metode = {}
local META = {}
local ANGKA = { Float32 = "number", Float64 = "number", Int32 = "number", Int64 = "number", String = "string", Bool = "boolean", Content = "string", ContentId = "string" }

local function cocok(jenis, v)
	local j = tostring(jenis)
	local tv = roblox.typeof and roblox.typeof(v) or typeof(v)
	if ANGKA[j] then
		return type(v) == ANGKA[j]
	elseif j == "Ref" then
		return v == nil or getmetatable(v) == META
	elseif string.sub(j, 1, 5) == "Enum." then
		return tv == "EnumItem" and tostring(v.EnumType) == string.sub(j, 6) or tv == "EnumItem" and string.find(tostring(v), string.sub(j, 6), 1, true) ~= nil
	end
	return tv == j
end

function META.__index(d, k)
	local r = rawget(d, "__r")
	if k == "Name" or k == "Parent" or k == "ClassName" then
		return r[k]
	end
	if metode[k] then
		return metode[k]
	end
	if k == "OnClientEvent" then
		r.penerima = r.penerima or {}
		r.penerima[T.siapa] = r.penerima[T.siapa] or sinyal()
		return r.penerima[T.siapa]
	end
	if ADA[k] then
		r.acara[k] = r.acara[k] or sinyal()
		return r.acara[k]
	end
	if k == "TextBounds" then
		-- kira-kira saja: lebar huruf tebal sekitar 0,6 tingginya
		return roblox.Vector2.new(#d.Text * d.TextSize * 0.6, d.TextSize)
	end
	if k == "WorldPosition" or k == "WorldCFrame" then
		local cf = r.Parent.CFrame * (r.nilai.CFrame or CF.identity)
		return if k == "WorldCFrame" then cf else cf.Position
	elseif k == "Position" and r.bagian then
		return (r.nilai.CFrame or CF.identity).Position
	elseif k == "Rotation" and r.bagian then
		return nil
	end
	if r.nilai[k] ~= nil then
		return r.nilai[k]
	end
	local s = sifat(r.ClassName, k)
	if s then
		if s.bawaan ~= nil then
			return s.bawaan
		end
		local j = tostring(s.p.Datatype)
		if j == "CFrame" then
			return CF.identity
		elseif j == "Vector3" then
			return V3.zero
		elseif j == "Vector2" then
			return roblox.Vector2.zero
		elseif j == "Float32" or j == "Float64" or j == "Int32" then
			return 0
		elseif j == "Bool" then
			return false
		end
		return nil
	end
	for _, a in r.anak do
		if a.Name == k then
			return a
		end
	end
	error(`{k} bukan milik {r.ClassName} "{r.Name}"`, 2)
end

local function lepaskan(d)
	local r = rawget(d, "__r")
	local p = r.Parent
	if p then
		local a = rawget(p, "__r").anak
		table.remove(a, table.find(a, d))
		r.Parent = nil
		p.ChildRemoved:api(d)
	end
end

function META.__newindex(d, k, v)
	local r = rawget(d, "__r")
	if k == "Name" then
		r.Name = v
		return
	elseif k == "Parent" then
		assert(v == nil or getmetatable(v) == META, "Parent harus Instance")
		if r.Parent == v then
			return
		end
		assert(not r.hancur, "Parent terkunci: " .. r.Name)
		lepaskan(d)
		if v then
			r.Parent = v
			table.insert(rawget(v, "__r").anak, d)
			v.ChildAdded:api(d)
		end
		return
	elseif k == "WorldPosition" then
		r.nilai.CFrame = r.Parent.CFrame:Inverse() * CF.new(v)
		return
	elseif k == "WorldCFrame" then
		r.nilai.CFrame = r.Parent.CFrame:Inverse() * v
		return
	elseif k == "Position" and r.bagian then
		r.nilai.CFrame = CF.new(v)
		return
	end
	local s = sifat(r.ClassName, k)
	if not s then
		error(`{k} bukan sifat {r.ClassName}`, 2)
	end
	local boleh = tostring(s.p.Scriptability)
	if boleh ~= "ReadWrite" and boleh ~= "Write" and boleh ~= "Custom" then
		error(`{r.ClassName}.{k} tidak bisa diisi skrip ({boleh})`, 2)
	end
	if not cocok(s.p.Datatype, v) then
		error(`{r.ClassName}.{k} butuh {tostring(s.p.Datatype)}, diisi {typeof(v)} {tostring(v)}`, 2)
	end
	local berubah = r.nilai[k] ~= v
	r.nilai[k] = v
	if berubah and r.ubah[k] then
		r.ubah[k]:api()
	end
end

local function baru(kelas)
	assert(db:GetClass(kelas), "kelas tidak ada: " .. tostring(kelas))
	return setmetatable({ __r = { ClassName = kelas, Name = kelas, Parent = nil, anak = {}, nilai = {}, acara = {}, ubah = {}, atribut = {}, ubahAtribut = {}, bagian = turunan(kelas, "BasePart") } }, META)
end
T.baru = baru

function metode.IsA(d, k)
	return turunan(d.ClassName, k)
end
function metode.GetChildren(d)
	return table.clone(rawget(d, "__r").anak)
end
function metode.GetDescendants(d)
	local h = {}
	local function jalan(x)
		for _, a in rawget(x, "__r").anak do
			table.insert(h, a)
			jalan(a)
		end
	end
	jalan(d)
	return h
end
function metode.FindFirstChild(d, n, dalam)
	for _, a in if dalam then d:GetDescendants() else rawget(d, "__r").anak do
		if a.Name == n then
			return a
		end
	end
	return nil
end
function metode.FindFirstChildOfClass(d, k)
	for _, a in rawget(d, "__r").anak do
		if a.ClassName == k then
			return a
		end
	end
	return nil
end
function metode.WaitForChild(d, n, batas)
	local mulai = jam.t
	while true do
		local a = d:FindFirstChild(n)
		if a then
			return a
		end
		if jam.t - mulai > (batas or 30) then
			if batas then
				return nil
			end
			error(`menunggu {n} di {d.Name} terlalu lama`)
		end
		task.wait()
	end
end
function metode.Destroy(d)
	for _, a in d:GetChildren() do
		a:Destroy()
	end
	lepaskan(d)
	rawget(d, "__r").hancur = true
end
function metode.ClearAllChildren(d)
	for _, a in d:GetChildren() do
		a:Destroy()
	end
end
function metode.Clone(d)
	local r = rawget(d, "__r")
	local b = baru(r.ClassName)
	b.Name = r.Name
	rawget(b, "__r").nilai = table.clone(r.nilai)
	for _, a in r.anak do
		a:Clone().Parent = b
	end
	return b
end
function metode.SetAttribute(d, n, v)
	local r = rawget(d, "__r")
	r.atribut[n] = v
	if r.ubahAtribut[n] then
		r.ubahAtribut[n]:api()
	end
end
function metode.GetAttribute(d, n)
	return rawget(d, "__r").atribut[n]
end
function metode.GetAttributeChangedSignal(d, n)
	local r = rawget(d, "__r")
	r.ubahAtribut[n] = r.ubahAtribut[n] or sinyal()
	return r.ubahAtribut[n]
end
function metode.GetPropertyChangedSignal(d, n)
	assert(sifat(d.ClassName, n), n)
	local r = rawget(d, "__r")
	r.ubah[n] = r.ubah[n] or sinyal()
	return r.ubah[n]
end
T.jumlahSemprot = 0
function metode.Emit(d, n)
	assert(d.ClassName == "ParticleEmitter" and n == math.floor(n), "Emit butuh bilangan bulat")
	T.jumlahSemprot += n
end
function metode.Play(d)
	assert(d.ClassName == "Sound")
	T.bunyi = (T.bunyi or 0) + 1
end
function metode.PivotTo(d, cf)
	assert(d.ClassName == "Model")
	-- hanya badan pemain yang dipindah di sini, dan yang dibaca kodenya hanya akarnya
	d:FindFirstChild("HumanoidRootPart").CFrame = cf
	T.dikembalikan = (T.dikembalikan or 0) + 1
end
function metode.SetStateEnabled(d, keadaan, ya)
	assert(d.ClassName == "Humanoid" and tostring(keadaan.EnumType) ~= nil and type(ya) == "boolean")
end
function metode.ChangeState(d, keadaan)
	assert(d.ClassName == "Humanoid" and tostring(keadaan.EnumType) ~= nil)
	T.lompat = (T.lompat or 0) + 1
end
function metode.WorldToScreenPoint(d, p)
	-- kamera sederhana: layar 873 x 393, sudut pandang tegak d.FieldOfView
	local q = d.CFrame:PointToObjectSpace(p)
	local f = 393 / 2 / math.tan(math.rad(70) / 2)
	return V3.new(873 / 2 + q.X / math.max(0.01, math.abs(q.Z)) * f, 393 / 2 - q.Y / math.max(0.01, math.abs(q.Z)) * f, -q.Z), true
end
-- tokoh buatan server
function metode.Move(d, arah, kamera)
	assert(d.ClassName == "Humanoid" and kamera == false)
	rawget(d, "__r").nilai.MoveDirection = arah
end
function metode.SetNetworkOwner(d, player)
	assert(rawget(d, "__r").bagian and player == nil and d.Parent and d.Parent.Parent, "SetNetworkOwner: badannya harus sudah di Workspace")
end
function metode.GetAppliedDescription(d)
	assert(d.ClassName == "Humanoid")
	return baru("HumanoidDescription")
end
T.animasi = {}
function metode.LoadAnimation(d, a)
	assert(d.ClassName == "Animator" and a.ClassName == "Animation" and string.match(a.AnimationId, "^rbxassetid://%d+$"))
	local id = a.AnimationId
	local t = { Priority = nil, Looped = nil }
	function t:Play()
		T.animasi[id] = (T.animasi[id] or 0) + 1
	end
	function t:Stop() end
	function t:AdjustSpeed(n)
		assert(n == n and n >= 0)
	end
	return t
end
function metode.TakeDamage(d, n)
	d.Health = math.max(0, d.Health - n)
end
function metode.BulkMoveTo(d, parts, cfs, mode)
	assert(#parts == #cfs, "BulkMoveTo: jumlah harus sama")
	for i, p in parts do
		rawget(p, "__r").nilai.CFrame = cfs[i]
	end
	T.dipindah = #parts
end
function metode.GetServerTimeNow()
	return jam.t
end

-- salinan nilai seperti lewat jaringan: tabel disalin, kunci campuran ditolak, Instance dan nilai sederhana diteruskan
local function kirim(v)
	if type(v) == "table" and getmetatable(v) == nil then
		local u, angka, teks = {}, 0, 0
		for k, x in v do
			if type(k) == "number" then
				angka += 1
			else
				assert(type(k) == "string", "kunci tabel jaringan harus teks atau angka")
				teks += 1
			end
			u[k] = kirim(x)
		end
		assert(angka == 0 or teks == 0, "tabel campuran rusak lewat jaringan")
		assert(angka == #v, "daftar berlubang rusak lewat jaringan")
		return u
	end
	assert(type(v) ~= "function", "fungsi tidak bisa dikirim")
	return v
end
T.kirim = kirim
T.lalu = { naik = 0, turun = 0 }
T.jenis = {} -- banyaknya tiap jenis kabar yang dikirim server
-- tiap pemain memasang penerimanya sendiri; T.siapa menunjuk HP yang sedang jalan
function metode.FireServer(d, ...)
	T.lalu.naik += 1
	local a = { n = select("#", ...), ... }
	for i = 1, a.n do
		a[i] = kirim(a[i])
	end
	local siapa = T.siapa
	task.defer(function()
		T.siapa = nil
		d.OnServerEvent:api(siapa, table.unpack(a, 1, a.n))
	end)
end
local function terima(d, player, a)
	local r = rawget(d, "__r")
	local s = r.penerima and r.penerima[player]
	T.lalu.turun += 1
	for _, k in type(a[1]) == "table" and a[1] or {} do
		if type(k) == "table" and k.j then
			T.jenis[k.j] = (T.jenis[k.j] or 0) + 1
		end
	end
	if s then
		for i = 1, a.n do
			a[i] = kirim(a[i])
		end
		task.defer(function()
			s:api(table.unpack(a, 1, a.n))
		end)
	end
end
function metode.FireClient(d, player, ...)
	terima(d, player, { n = select("#", ...), ... })
end
function metode.FireAllClients(d, ...)
	for _, p in T.players do
		terima(d, p, { n = select("#", ...), ... })
	end
end
T.META = META
T.players = {}
return T
