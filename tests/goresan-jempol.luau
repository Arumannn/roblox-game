--!nocheck
-- Jempol buatan: gambar yang goyang, miring, gepeng, membulat di sudut, tidak menutup, berekor, dan kecil. Tidak memakai bentuk acuan pengenalnya.
-- Ini tiruan, bukan rekaman tangan orang sungguhan.
local roblox = require("@lune/roblox")
local V2 = roblox.Vector2.new
local J = {}

local function acak(benih)
	local r = Random and Random.new(benih)
	if r then
		return function(a, b)
			return r:NextNumber(a, b)
		end
	end
	local s = benih * 7919 % 2147483647 + 1
	return function(a, b)
		s = s * 48271 % 2147483647
		return a + (b - a) * (s / 2147483647)
	end
end
J.acak = acak

-- sudut patah -> goresan licin bersudut bulat, lalu diberi gemetar tangan dan dibaca 60 kali per detik
local function gores(titik, R, k, opsi)
	opsi = opsi or {}
	local besar = R(k.besar[1], k.besar[2]) / 2
	local sx, sy, miring, putar = R(k.gepeng, 1), R(k.gepeng, 1), R(-k.miring, k.miring), opsi.putar or R(-k.putar, k.putar)
	local c, s = math.cos(putar), math.sin(putar)
	local pusat = V2(120 + R(-12, 12), 120 + R(-12, 12))
	-- ekor: jari sempat tergeser saat menyentuh atau saat diangkat
	titik = table.clone(titik)
	for _, ujung in { "awal", "akhir" } do
		if R(0, 1) < 0.35 then
			local a, l = R(0, 6.28), R(0, k.ekor)
			local q = if ujung == "awal" then titik[1] else titik[#titik]
			table.insert(titik, if ujung == "awal" then 1 else #titik + 1, { q[1] + l * math.cos(a), q[2] + l * math.sin(a) })
		end
	end
	-- rapatkan
	local rapat = {}
	for i = 2, #titik do
		local a, b = titik[i - 1], titik[i]
		local n = math.max(2, math.floor(math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) / 0.04))
		for j = 0, n - 1 do
			table.insert(rapat, { a[1] + (b[1] - a[1]) * j / n, a[2] + (b[2] - a[2]) * j / n })
		end
	end
	table.insert(rapat, titik[#titik])
	-- sudut membulat: rata-rata bergeser selebar kira-kira 'bulat' dari ukuran gambar
	local w = math.floor(R(0, k.bulat) / 0.04 / 2)
	local halus = {}
	for i = 1, #rapat do
		local x, y, n = 0, 0, 0
		for j = math.max(1, i - w), math.min(#rapat, i + w) do
			x += rapat[j][1]
			y += rapat[j][2]
			n += 1
		end
		halus[i] = { x / n, y / n }
	end
	-- goyang pelan sepanjang goresan ditambah gemetar tiap bacaan
	local f1, f2, t1, t2 = R(1, 3), R(3, 6), R(0, 6.3), R(0, 6.3)
	local g1, g2 = R(0, k.goyang), R(0, k.goyang * 0.5)
	local laju, hasil, i = R(k.laju[1], k.laju[2]) / 0.04 / 60, {}, 1
	while i <= #halus do
		local u = i / #halus
		local q = halus[math.floor(i)]
		local x = q[1] + g1 * math.sin(f1 * 6.28 * u + t1) + g2 * math.sin(f2 * 6.28 * u + t2)
		local y = q[2] + g1 * math.cos(f1 * 6.28 * u + t2) + g2 * math.sin(f2 * 6.28 * u + t1 * 2)
		x, y = x * sx + y * miring, y * sy
		x, y = x * c - y * s, x * s + y * c
		table.insert(hasil, V2(math.floor(pusat.X + x * besar + R(-k.gemetar, k.gemetar) + 0.5), math.floor(pusat.Y + y * besar + R(-k.gemetar, k.gemetar) + 0.5)))
		-- jempol melambat di awal dan akhir
		i += math.max(1, laju * (0.45 + 1.1 * math.sin(math.pi * math.clamp(u, 0.02, 0.98))))
	end
	return hasil
end

-- k: seberapa berantakan. besar = piksel; lingkaran gambarnya berjari-jari 92
J.TINGKAT = {
	rapi = { ekor = 0.08, besar = { 110, 160 }, gepeng = 0.85, miring = 0.08, putar = 0.2, bulat = 0.12, goyang = 0.02, gemetar = 0.6, laju = { 3, 6 }, geser = 0.08, celah = 0.06 },
	goyang = { ekor = 0.28, besar = { 70, 165 }, gepeng = 0.65, miring = 0.22, putar = 0.45, bulat = 0.3, goyang = 0.06, gemetar = 1.4, laju = { 4, 11 }, geser = 0.18, celah = 0.14 },
	kecil = { ekor = 0.28, besar = { 42, 66 }, gepeng = 0.65, miring = 0.2, putar = 0.45, bulat = 0.28, goyang = 0.055, gemetar = 1.2, laju = { 5, 12 }, geser = 0.16, celah = 0.14 },
	asal = { ekor = 0.45, besar = { 55, 170 }, gepeng = 0.5, miring = 0.35, putar = 0.7, bulat = 0.42, goyang = 0.09, gemetar = 2, laju = { 6, 16 }, geser = 0.26, celah = 0.22 },
}

local function geserSudut(p, R, k)
	local h = {}
	for i, q in p do
		h[i] = { q[1] + R(-k.geser, k.geser), q[2] + R(-k.geser, k.geser) }
	end
	return h
end
local function sudutan(n, lompat)
	local p = {}
	for i = 0, n - 1 do
		local a = -math.pi / 2 + i * lompat * 2 * math.pi / n
		p[i + 1] = { math.cos(a), math.sin(a) }
	end
	return p
end
-- mulai dari sudut mana saja, searah atau berlawanan jarum jam, ujungnya kurang atau lewat sedikit
local function tutup(p, R, k)
	local n, mulai, arah = #p, math.floor(R(0, #p - 0.01)), if R(0, 1) < 0.5 then 1 else -1
	local h = {}
	for i = 0, n - 1 do
		h[i + 1] = p[(mulai + arah * i) % n + 1]
	end
	local a, z = h[n], h[1]
	local u = 1 + R(-k.celah, k.celah * 0.7)
	h[n + 1] = { a[1] + (z[1] - a[1]) * u + R(-k.geser, k.geser) * 0.6, a[2] + (z[2] - a[2]) * u + R(-k.geser, k.geser) * 0.6 }
	return h
end

J.gambar = {}
function J.gambar.garis(R, k)
	local lengkung = R(-1, 1) * k.geser * 1.1
	return gores({ { -1, 0 }, { -0.5, lengkung * 0.75 }, { 0, lengkung }, { 0.5, lengkung * 0.75 }, { 1, 0 } }, R, k, { putar = R(0, 6.28) })
end
function J.gambar.segitiga(R, k)
	return gores(tutup(geserSudut(sudutan(3, 1), R, k), R, k), R, k, { putar = if R(0, 1) < 0.25 then math.pi + R(-k.putar, k.putar) else nil })
end
function J.gambar.lingkaran(R, k)
	local mulai, arah = R(0, 6.28), if R(0, 1) < 0.5 then 1 else -1
	local penuh = 6.283 * (1 + R(-k.celah, k.celah))
	local spiral, p = R(-1, 1) * k.celah * 0.7, {}
	for i = 0, 40 do
		local u = i / 40
		local r = 1 + spiral * (u - 0.5)
		p[i + 1] = { r * math.cos(mulai + arah * penuh * u), r * math.sin(mulai + arah * penuh * u) }
	end
	return gores(p, R, k)
end
function J.gambar.zigzag(R, k)
	local jenis, p = math.floor(R(0, 3.99)), nil
	if jenis == 0 then
		p = { { -0.7, -0.8 }, { 0.7, -0.8 }, { -0.7, 0.8 }, { 0.7, 0.8 } } -- huruf Z
	elseif jenis == 1 then
		p = { { 0.45, -1 }, { -0.5, 0.05 }, { 0.5, -0.05 }, { -0.45, 1 } } -- petir
	elseif jenis == 2 then
		p = { { -1, -0.6 }, { -0.5, 0.6 }, { 0, -0.6 }, { 0.5, 0.6 }, { 1, -0.6 } } -- W atau M
	else
		p = { { -1, 0.5 }, { -0.4, -0.5 }, { 0.2, 0.5 }, { 0.9, -0.5 } } -- N
	end
	p = geserSudut(p, R, k)
	if R(0, 1) < 0.5 then
		local b = {}
		for i = #p, 1, -1 do
			table.insert(b, p[i])
		end
		p = b
	end
	if R(0, 1) < 0.3 then
		for _, q in p do
			q[1] = -q[1]
		end
	end
	return gores(p, R, k)
end
-- satu sudut, dari kiri atau dari kanan; naik = 1 ujungnya di atas
local function sudut(naik)
	return function(R, k)
		local p = geserSudut({ { -0.85, 0.6 * naik }, { R(-k.geser, k.geser), -0.65 * naik }, { 0.85, 0.6 * naik } }, R, k)
		if R(0, 1) < 0.35 then
			p[1], p[3] = p[3], p[1]
		end
		return gores(p, R, k)
	end
end
J.gambar.puncak, J.gambar.lembah = sudut(1), sudut(-1)
function J.gambar.kotak(R, k)
	local p = {}
	for i, q in { { -0.72, -0.72 }, { 0.72, -0.72 }, { 0.72, 0.72 }, { -0.72, 0.72 } } do
		p[i] = q
	end
	return gores(tutup(geserSudut(p, R, { geser = k.geser * 0.8 }), R, k), R, k)
end
function J.gambar.sabit(R, k)
	local besar, p = math.rad(R(150, 215)), {}
	local pusat = math.pi + (if R(0, 1) < 0.3 then math.pi else 0) + R(-0.35, 0.35)
	for i = 0, 24 do
		local a = pusat + besar * (i / 24 - 0.5)
		p[i + 1] = { math.cos(a), math.sin(a) }
	end
	return gores(p, R, k)
end
function J.gambar.spiral(R, k)
	local p, putar, arah, mulai = {}, R(10, 17), if R(0, 1) < 0.5 then 1 else -1, R(0, 6.28)
	for i = 0, 60 do
		local u = i / 60
		p[i + 1] = { (0.06 + 0.94 * u) * math.cos(mulai + arah * u * putar), (0.06 + 0.94 * u) * math.sin(mulai + arah * u * putar) }
	end
	return gores(p, R, { besar = k.besar, gepeng = k.gepeng, miring = k.miring, putar = k.putar, bulat = k.bulat * 0.4, goyang = k.goyang, gemetar = k.gemetar, laju = k.laju, geser = k.geser, ekor = k.ekor * 0.5, celah = k.celah })
end
function J.gambar.delapan(R, k)
	local p, tegak, mulai = {}, R(0, 1) < 0.4, R(0, 6.28)
	for i = 0, 44 do
		local a = mulai + i / 44 * 6.283 * (1 + R(-0.02, 0.02))
		local x, y = math.cos(a), 0.55 * math.sin(2 * a)
		p[i + 1] = if tegak then { y, x } else { x, y }
	end
	return gores(p, R, k)
end
function J.gambar.bintang(R, k)
	return gores(tutup(geserSudut(sudutan(5, 2), R, { geser = k.geser * 0.6 }), R, k), R, k)
end

-- yang seharusnya tidak jadi mantra
J.lain = {}
function J.lain.coretan(R, k)
	local p = {}
	for i = 1, 7 do
		p[i] = { R(-1, 1), R(-1, 1) }
	end
	return gores(p, R, k)
end
function J.lain.siku(R, k)
	return gores(geserSudut({ { -0.7, -0.9 }, { -0.7, 0.8 }, { 0.8, 0.8 } }, R, k), R, k)
end
return J
