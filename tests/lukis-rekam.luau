--!nocheck
-- Merekam layar HP saat mantra digambar: lune run lukis-rekam <keluar.json> [bingkai terakhir]
-- Layarnya kode HP yang asli di atas Roblox tiruan, disentuh jempol buatan. Pesan yang dikirimnya dimainkan di panggung 3D pada saat yang sama.
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local U = require("./skill-utuh")
local J = require("./goresan-jempol")
local Rekam = require("./skill-kamera")
local V, V2, CF = roblox.Vector3.new, roblox.Vector2.new, roblox.CFrame
local ATAS = 58

-- ---------- naskah: { detik, apa, ... } ----------
local function jempol(bentuk, benih)
	local p = J.gambar[bentuk](J.acak(benih), J.TINGKAT.goyang)
	for i, q in p do
		p[i] = q - V2(120, 120)
	end
	return p
end
local function spiral()
	local p = {}
	for i = 0, 40 do
		local u = i / 40
		p[i + 1] = V2(62 * u * math.cos(u * 15), 58 * u * math.sin(u * 15))
	end
	return p
end
local NASKAH = {
	{ 0, "kata", "Pilih Api, lalu gambar garis" }, { 0.9, "pilih", "api" }, { 1.5, "lukis", jempol("garis", 71) }, { 0.6, "jalan", -6, 45 },
	{ 4.6, "kata", "Bentuk yang sama di Es, jurusnya lain" }, { 5.2, "pilih", "es" }, { 5.8, "lukis", jempol("garis", 78) }, { 4.8, "jalan", 5, 43 },
	{ 9.0, "kata", "Lingkaran di Api" }, { 9.3, "pilih", "api" }, { 9.9, "lukis", jempol("lingkaran", 75) }, { 9.6, "jalan", -2, 46 },
	{ 14.0, "kata", "Lingkaran di Angin" }, { 14.3, "pilih", "angin" }, { 14.9, "lukis", jempol("lingkaran", 77) }, { 14.6, "jalan", 1, 45 },
	{ 20.6, "kata", "Gambarnya tidak jelas: tidak keluar, dan bentuk terdekatnya diperlihatkan" }, { 21.2, "lukis", spiral() },
	{ 24.6, "kata", "Combo: segitiga di Api, ganti Angin, lalu garis" }, { 25.0, "pilih", "api" }, { 25.5, "lukis", jempol("segitiga", 73) }, { 26.7, "pilih", "angin" }, { 27.2, "lukis", jempol("garis", 71) }, { 25.6, "jalan", -4, 46 },
	{ 34.6, "kata", "Tiga elemen beruntun" }, { 35.0, "pilih", "api" }, { 35.4, "lukis", jempol("garis", 78) }, { 36.3, "pilih", "angin" }, { 36.7, "lukis", jempol("lingkaran", 76) }, { 37.8, "pilih", "es" }, { 38.2, "lukis", jempol("zigzag", 80) },
	{ 47.0, "tamat" },
}
table.sort(NASKAH, function(a, b)
	return a[1] < b[1]
end)

-- ---------- memotret susunan layar ----------
local function hex(c)
	return string.format("%02x%02x%02x", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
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
				o.t = { g.Text, b1(g.TextSize), hex(g.TextColor3), b2(1 - g.TextTransparency), g.TextWrapped }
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

-- ---------- jalan bersama ----------
local P = Rekam.panggung({ { 101, 0, 45, 0 } })
local a = U.pemain(101, "Arman", P.pemain[101].cf.Position, false)
U.mulaiServer()
U.mulaiHP(a)
U.maju(0.5)
a.PlayerGui.SkillCara:GetChildren()[1].Activated:api()
local lapor = {}
U.RS.SkillSaluran.Minta.OnServerEvent:Connect(function(_, perintah, e, p, tuju)
	table.insert(lapor, { perintah, e, p, tuju })
end)
local Data = P.Data
local uis = U.hp[a].layanan.UserInputService
local alas = a.PlayerGui.SkillLukis.Alas

local jari, input, kata, garis = nil, nil, "", nil
local function taruh(q)
	jari = q
	input.Position = V(q.X, q.Y + ATAS, 0)
end
local n, i, akhir = 0, 1, tonumber(process.args[2] or "99999")
while true do
	local t = n / 30
	while NASKAH[i] and NASKAH[i][1] <= t do
		local k = NASKAH[i]
		i += 1
		if k[2] == "kata" then
			kata = k[3]
		elseif k[2] == "pilih" then
			local tombol = a.PlayerGui.SkillLukis[k[3]]
			jari = V2(tombol.Position.X.Offset, tombol.Position.Y.Offset)
			U.pilih(a, k[3])
			garis = { lepas = t + 0.12 }
		elseif k[2] == "jalan" then
			P:ke(101, k[3], k[4], 13)
		elseif k[2] == "lukis" then
			input = U.T.baru("InputObject")
			input.UserInputType, input.UserInputState = roblox.Enum.UserInputType.Touch, roblox.Enum.UserInputState.Begin
			local c = V2(alas.Position.X.Offset, alas.Position.Y.Offset)
			garis = { p = k[3], i = 1, c = c }
			taruh(c + k[3][1])
			alas.InputBegan:api(input)
		elseif k[2] == "tamat" then
			akhir = math.min(akhir, n)
		end
	end
	if n >= akhir then
		break
	end
	-- kamera ikut di belakang pemain, seperti di Roblox
	local q = P.pemain[101].cf.Position
	P.pandang = if P.pandang then P.pandang:Lerp(q, 0.18) else q
	local mata, lihat = P.pandang + V(0, 6.4, 13.5), P.pandang + V(0, 2.2, -8)
	U.hp[a].ws.CurrentCamera.CFrame = CF.lookAt(mata, lihat)
	a.Character:FindFirstChild("HumanoidRootPart").CFrame = P.pemain[101].cf
	for _ = 1, 2 do
		if garis and garis.p then
			-- jempol sungguhan butuh 0,5 sampai 0,9 detik per bentuk; di klip dibaca satu titik tiap bingkai kedua
			garis.i += 1
			local m = garis.p[garis.i]
			if m then
				taruh(garis.c + m)
				uis.InputChanged:api(input, false)
			else
				uis.InputEnded:api(input, false)
				garis = { lepas = t + 0.05 }
			end
		end
		U.maju(1 / 60)
	end
	if garis and garis.lepas and t >= garis.lepas then
		jari, garis = nil, nil
	end
	for _, l in lapor do
		if l[1] == "gambar" then
			P:tahan(101)
		elseif l[1] == "tekan" then
			P:tekan(101, Data.ELEMEN[l[2]], Data.PERAN[l[3]], l[4])
		end
	end
	table.clear(lapor)
	P:maju(1 / 30)
	local f = Rekam.rekam(P, { { mata.X, mata.Y, mata.Z }, { lihat.X, lihat.Y, lihat.Z }, 52 }, { "", "" })
	local layar = {}
	for _, g in a.PlayerGui:GetChildren() do
		if g.ClassName == "ScreenGui" and g.Name ~= "TouchGui" and g.Name ~= "TesHutan" and g.Enabled then
			for _, o in potret(g, 873, 393 - ATAS) do
				o.z = (o.z or 1) + g.DisplayOrder * 100
				table.insert(layar, o)
			end
		end
	end
	local j = P.pemain[101]
	f.ui = { isi = layar, kata = kata, jari = jari and { b1(jari.X), b1(jari.Y + ATAS) }, jalan = if j.kecepatan > 0 then { b2(j.jalan and (j.jalan[1].X - q.X) or 0), b2(j.jalan and (j.jalan[1].Z - q.Z) or 0) } else nil }
	n += 1
end
Rekam.simpan(process.args[1])
print(n, "bingkai", U.T.galat[1] or "tanpa galat")
