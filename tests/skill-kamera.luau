--!nocheck
-- Perekam klip: mencatat isi panggung tiap bingkai jadi data gambar. Dipakai skill-rekam dan lukis-rekam.
-- Server dan gambarnya kode game yang asli (lihat skill-panggung); tokohnya contoh.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local V, CF = roblox.Vector3.new, roblox.CFrame


-- sendi R15 ukuran baku: { bagian, induk, letak sendi di induk, letak sendi di bagian, ukuran }
local SENDI = {
	{ "LowerTorso", "Akar", V(0, -1, 0), V(0, -0.2, 0), V(2, 0.4, 1) },
	{ "UpperTorso", "LowerTorso", V(0, 0.2, 0), V(0, -0.8, 0), V(2, 1.6, 1) },
	{ "Head", "UpperTorso", V(0, 0.8, 0), V(0, -0.62, 0), V(1.2, 1.2, 1.2) },
	{ "RightUpperArm", "UpperTorso", V(0.86, 0.56, 0), V(-0.12, 0.40, 0), V(1, 1.17, 1) },
	{ "RightLowerArm", "RightUpperArm", V(0, -0.45, 0), V(0, 0.45, 0), V(1, 1.05, 1) },
	{ "RightHand", "RightLowerArm", V(0, -0.5, 0), V(0, 0.12, 0), V(1, 0.4, 1) },
	{ "LeftUpperArm", "UpperTorso", V(-0.86, 0.56, 0), V(0.12, 0.40, 0), V(1, 1.17, 1) },
	{ "LeftLowerArm", "LeftUpperArm", V(0, -0.45, 0), V(0, 0.45, 0), V(1, 1.05, 1) },
	{ "LeftHand", "LeftLowerArm", V(0, -0.5, 0), V(0, 0.12, 0), V(1, 0.4, 1) },
	{ "RightUpperLeg", "LowerTorso", V(0.42, -0.15, 0), V(0, 0.45, 0), V(1, 1.2, 1) },
	{ "RightLowerLeg", "RightUpperLeg", V(0, -0.42, 0), V(0, 0.42, 0), V(1, 1.15, 1) },
	{ "RightFoot", "RightLowerLeg", V(0, -0.5, 0), V(0, 0.1, 0), V(1, 0.3, 1) },
	{ "LeftUpperLeg", "LowerTorso", V(-0.42, -0.15, 0), V(0, 0.45, 0), V(1, 1.2, 1) },
	{ "LeftLowerLeg", "LeftUpperLeg", V(0, -0.42, 0), V(0, 0.42, 0), V(1, 1.15, 1) },
	{ "LeftFoot", "LeftLowerLeg", V(0, -0.5, 0), V(0, 0.1, 0), V(1, 0.3, 1) },
}

local function bulat(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function angka(cf)
	local c = { cf:GetComponents() }
	for i, n in c do
		c[i] = bulat(n)
	end
	return c
end
local function titik(p)
	return { bulat(p.X), bulat(p.Y), bulat(p.Z) }
end
local function hex(c)
	return string.format("%02x%02x%02x", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

-- gerak jalan contoh, pengganti animasi bawaan Roblox di klip
local function jalan(q, t)
	local k = math.clamp(q.kecepatan / 16, 0, 1)
	local g = math.sin(q.langkah * 0.62)
	local h = math.cos(q.langkah * 0.62)
	local n = math.sin(t * 2.2) * 2
	return {
		RightUpperLeg = { 38 * g * k, 0, 0 }, LeftUpperLeg = { -38 * g * k, 0, 0 },
		RightLowerLeg = { -math.max(0, -h) * 62 * k - 8 * k, 0, 0 }, LeftLowerLeg = { -math.max(0, h) * 62 * k - 8 * k, 0, 0 },
		RightUpperArm = { -34 * g * k + n, 0, 5 }, LeftUpperArm = { 34 * g * k - n, 0, -5 }, RightLowerArm = { 12 + 34 * k, 0, 0 }, LeftLowerArm = { 12 + 34 * k, 0, 0 },
		UpperTorso = { -8 * k, 8 * g * k, 0 },
	}
end

local MESH, RUPA, noMesh, noRupa = {}, {}, {}, {}
local function nomor(peta, daftar, n)
	if not peta[n] then
		table.insert(daftar, n)
		peta[n] = #daftar - 1
	end
	return peta[n]
end

local function badan(P, q)
	if q.hilang and P.tampil < q.hilang then
		q = setmetatable({ cf = q.cf + V(0, 500, 0) }, { __index = q }) -- badannya sedang tidak terlihat
	end
	local dasar = jalan(q, P.t)
	local s, bobot = P:pose(q)
	local sasaran = P.dunia:cari(q.id)
	if sasaran and sasaran.jatuh then
		-- tumbang: rebah ke belakang
		local u = math.min(1, (P.t - sasaran.jatuh) / 0.45)
		local c = q.cf * CF.new(0, -2.2 * u, 1.4 * u) * CF.Angles(math.rad(86) * u * u, 0, 0)
		q = setmetatable({ cf = c }, { __index = q })
		bobot = 0
	end
	-- lengan kiri kanan luwes; kaki ikut jurus hanya saat berdiri atau terjang
	local cf = { Akar = q.cf }
	local hasil = {}
	for _, j in SENDI do
		local nama, induk, a, b = j[1], j[2], j[3], j[4]
		local d = P.Pose.cframe(dasar[nama] or { 0, 0, 0 })
		if s[nama] and not (P.Pose.KAKI[nama] and q.kecepatan > 1) then
			d = d:Lerp(P.Pose.cframe(s[nama]), bobot)
		end
		cf[nama] = cf[induk] * CF.new(a) * d * CF.new(-b)
	end
	-- turunkan badan supaya kaki tetap di tanah saat lutut menekuk
	if not (sasaran and sasaran.jatuh) and q.cf.Y - P.medan.tinggi(q.cf.X, q.cf.Z) < 3.3 then
		local rendah = math.huge
		for _, n in { "RightFoot", "LeftFoot" } do
			rendah = math.min(rendah, (cf[n] * CF.new(0, -0.2, 0)).Y)
		end
		local turun = V(0, P.medan.tinggi(q.cf.X, q.cf.Z) - rendah, 0)
		for n, c in cf do
			cf[n] = c + turun
		end
	end
	for _, j in SENDI do
		table.insert(hasil, angka(cf[j[1]]))
	end
	return hasil
end

local bingkai, suara = {}, {}

local rupaSemua, partikelSemua, tempat = {}, {}, nil
local function rekam(P, kamera, judul)
	local kit = P.kit
	local f = { g = {}, b = {}, p = {}, s = { _ = 0 }, l = {}, t = {}, d = {}, m = kit.malam, c = kamera, n = judul }
	for _, g in kit.gambar do
		local baris = { nomor(noMesh, MESH, g[1]), nomor(noRupa, RUPA, g[2]) }
		for _, x in angka(g[3]) do
			table.insert(baris, x)
		end
		for _, x in titik(g[4]) do
			table.insert(baris, x)
		end
		table.insert(baris, bulat(g[5]))
		table.insert(f.g, baris)
	end
	local id = {}
	for n in P.pemain do
		table.insert(id, n)
	end
	table.sort(id)
	for _, n in id do
		table.insert(f.b, badan(P, P.pemain[n]))
	end
	for _, s in kit.semprot do
		table.insert(f.p, { s[1], titik(s[2]), s[3], titik(s[4]), s[5] })
	end
	for k, s in kit.pancar do
		f.s[tostring(k)] = { s[1], angka(s[2]), titik(s[3]), s[4], s[5] }
	end
	for _, l in kit.lampu do
		table.insert(f.l, { titik(l[1]), hex(l[2]), l[3], l[4] })
	end
	for _, s in kit.suara do
		table.insert(suara, { #bingkai / 30, s[1], s[3] })
	end
	for _, g in kit.guncang do
		f.k = math.max(f.k or 0, g[1])
	end
	for _, b in P.boneka.daftar do
		if not b.jatuh and b.darah < b.maks then
			table.insert(f.d, { titik(P.boneka:kepala(b) - V(0, 0.4, 0)), b.darah / b.maks })
		end
	end
	for id, b in P.petarung do
		if P.dunia.tim[id] ~= P.dunia.tim[101] and P.pemain[id] and b.darah > 0 then
			table.insert(f.d, { titik(P.pemain[id].cf.Position + V(0, 4.2, 0)), b.darah / 100 })
		end
	end
	local function kepala(id)
		local b = P.boneka.daftar[id]
		return if b then P.boneka:kepala(b) else P.pemain[id].cf.Position + V(0, 3.4, 0)
	end
	for _, l in P.luka or {} do
		local u = (P.t - l[1]) / 0.8
		if u < 1 then
			local besar = l[3] >= 9
			table.insert(f.t, { titik(kepala(l[2]) + V(({ -0.9, 0.9, 0 })[_ % 3 + 1], 0.6, 0)), string.gsub(tostring(l[3]), "%.0$", ""), bulat(u), if besar then "#ffd85a" else "#ffffff" })
		end
	end
	table.insert(bingkai, f)
	return f
end

local function panggung(pemain, pilihan)
	local P = Panggung.baru(if fs.isFile("default.project.json") then "." else "..", pilihan)
	rupaSemua, partikelSemua, tempat = P.Gaya, P.Partikel, { nama = P.medan.nama, asal = titik(P.medan.asal) }
	for _, p in pemain do
		P:tambahPemain(table.unpack(p))
	end
	-- boneka penembak didiamkan supaya klipnya bersih
	for _, s in P.dunia.sasaran do
		if s.jenis == "penembak" then
			s.tembak = math.huge
		end
	end
	return P
end

local function simpan(keluar)
	local nama = {}
	for _, j in SENDI do
		table.insert(nama, { j[1], { j[5].X, j[5].Y, j[5].Z } })
	end
	local gaya = {}
	for nama, g in rupaSemua do
		gaya[nama] = {}
		for i, q in g do
			gaya[nama][i] = { w = hex(q.warna), neon = q.bahan == roblox.Enum.Material.Neon, t = q.tembus, k = q.kilau, g = q.gambar, p = q.pijar }
		end
	end
	fs.writeFile(keluar, serde.encode("json", { arena = tempat, mesh = MESH, rupa = RUPA, badan = nama, bingkai = bingkai, suara = suara, gaya = gaya, partikel = partikelSemua }))
end

-- ---------- tampilan layar HP, dibaca dari GUI tiruan ----------
local function b1(n)
	return math.floor(n * 10 + 0.5) / 10
end
local function b2(n)
	return math.floor(n * 100 + 0.5) / 100
end
local function potret(x, pw, ph)
	local isi = {}
	local tata, geser = x:FindFirstChildOfClass("UIListLayout"), 0
	local anak = x:GetChildren()
	if tata then
		table.sort(anak, function(p, q)
			return (p:IsA("GuiObject") and p.LayoutOrder or 0) < (q:IsA("GuiObject") and q.LayoutOrder or 0)
		end)
	end
	for _, g in anak do
		if g:IsA("GuiObject") and g.Visible then
			local s, p, k = g.Size, g.Position, g.AnchorPoint
			local w, h = s.X.Scale * pw + s.X.Offset, s.Y.Scale * ph + s.Y.Offset
			local batas = g:FindFirstChildOfClass("UISizeConstraint")
			if batas then
				w, h = math.min(w, batas.MaxSize.X), math.min(h, batas.MaxSize.Y)
			end
			local kx, ky = p.X.Scale * pw + p.X.Offset - k.X * w, p.Y.Scale * ph + p.Y.Offset - k.Y * h
			if tata then
				kx, ky = geser, 0
				geser += w + tata.Padding.Offset
			end
			local c, st = g:FindFirstChildOfClass("UICorner"), g:FindFirstChildOfClass("UIStroke")
			local o = { x = b1(kx), y = b1(ky), w = b1(w), h = b1(h), z = g.ZIndex, a = b2(1 - g.BackgroundTransparency), b = hex(g.BackgroundColor3) }
			if c then
				o.r = b1(c.CornerRadius.Scale * math.min(w, h) + c.CornerRadius.Offset)
			end
			if (g.Rotation or 0) ~= 0 then
				o.p = b1(g.Rotation)
			end
			if st then
				o.s = { b1(st.Thickness), hex(st.Color), b2(1 - st.Transparency) }
			end
			if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" then
				o.t = { g.Text, b1(g.TextSize), hex(g.TextColor3), b2(1 - g.TextTransparency), g.TextWrapped, if g.TextXAlignment == roblox.Enum.TextXAlignment.Left then "flex-start" elseif g.TextXAlignment == roblox.Enum.TextXAlignment.Right then "flex-end" else "center" }
			end
			if g:IsA("ImageLabel") then
				o.i = tonumber(string.match(g.Image, "%d+$"))
			end
			local dalam = potret(g, w, h)
			if #dalam > 0 then
				o.k = dalam
			end
			table.insert(isi, o)
		end
	end
	return isi
end

-- layar 873 x 393; atas = tinggi pita di atas layar aman
local function layar(player, atas)
	local isi = {}
	for _, g in player.PlayerGui:GetChildren() do
		if g.ClassName == "ScreenGui" and g.Name ~= "TouchGui" and g.Enabled then
			for _, o in potret(g, 873, 393 - atas) do
				o.z = (o.z or 1) + g.DisplayOrder * 100
				table.insert(isi, o)
			end
		end
	end
	return isi
end

return { rekam = rekam, panggung = panggung, simpan = simpan, layar = layar }
