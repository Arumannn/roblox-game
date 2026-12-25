--!strict
-- Cetakan bentuk jurus: slash, bola, tornado, tembok, lantai, terjang. Bentuk lain punya gambarnya sendiri di Khas.
-- "susun" memberi tempat tiap hiasan, "badan" menggambar bagian utamanya. Saat dua jurus bergabung,
-- hiasan berpindah dari susunan lama ke susunan baru, jadi perubahannya kelihatan.
local Hiasan = require(script.Parent.Hiasan) :: any
local acak, lunak, kenyal = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal

local Bentuk = {}
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local V = Vector3.new
local PUTAR = CFrame.Angles

local function berisi(e: any, elemen: string): boolean
	return table.find(e.elemen, elemen) ~= nil
end

local function hadap(p: Vector3, arah: Vector3): CFrame
	local d = V(arah.X, 0, arah.Z)
	return if d.Magnitude > 1e-3 then CFrame.lookAt(p, p + d) else CFrame.new(p)
end

local function pijak(kit: any, p: Vector3): Vector3
	return V(p.X, kit.tinggi(p.X, p.Z), p.Z)
end

-- jari-jari corong tornado di ketinggian v (0..1)
local function rCorong(v: number): number
	return 0.24 + 0.10 * v + 0.66 * v ^ 2.3
end

-- ---------- berapa hiasan per elemen ----------
Bentuk.JUMLAH = { slash = 9, bola = 6, tornado = 12, tembok = 9, lantai = 11, terjang = 6, tugu = 9, gelombang = 9, kipas = 8, rantai = 6, jatuh = 9, kubah = 10, badan = 6, awan = 9 }

-- ---------- susunan: tempat hiasan ke-i dari n, dan besarnya ----------
local Susun: { [string]: (kit: any, e: any, i: number, n: number, umur: number) -> (CFrame, number, boolean) } = {}
Bentuk.Susun = Susun

function Susun.slash(kit, e, i, n, umur)
	local a = rad(-66 + 132 * (i - 0.5) / n)
	local s = e.angka.lebar / 1.99 * 1.18
	local f = hadap(e.letak, e.arah)
	local q = (f * CFrame.new(sin(a) * s, 0, -cos(a) * s + s * 0.62)).Position
	local besar = e.angka.tinggi * (0.35 + 0.65 * cos(a) ^ 1.2) * 0.8
	return CFrame.new(pijak(kit, q)) * f.Rotation * PUTAR(rad(28), 0, 0), besar, false
end

function Susun.bola(kit, e, i, n, umur)
	local f = CFrame.lookAt(e.letak, e.letak + e.arah)
	local u = i / n
	local a = umur * 11 + i * 2.4
	local r = e.angka.r * (0.95 - 0.5 * u)
	return f * CFrame.new(cos(a) * r, sin(a) * r, e.angka.r * (0.3 + 2.6 * u)), e.angka.r * (1.15 - 0.6 * u), true
end

function Susun.tornado(kit, e, i, n, umur)
	local h, R = e.angka.tinggi, e.angka.r
	local v = ((i - 0.5) / n + umur * 0.10) % 1
	local a = i * 2.39996 + umur * (6.5 - 3 * v)
	local r = R * rCorong(v) * 1.12
	local p = pijak(kit, e.letak) + V(cos(a) * r, v * h, -sin(a) * r)
	-- mengecil saat lahir di bawah dan saat hilang di pucuk
	local s = (0.9 + 1.5 * v) * (R / 9) * math.min(1, v * 8, (1 - v) * 6)
	return CFrame.lookAt(p, p + V(-sin(a), 0.25, -cos(a))), s, true
end

function Susun.tembok(kit, e, i, n, umur)
	local k = (i - 0.5) / n
	local f = hadap(e.letak, e.arah)
	local x = (k - 0.5) * e.angka.lebar
	-- naik berurutan dari kiri ke kanan, sedikit maju mundur supaya tidak seperti pagar
	local naik = kenyal((umur - k * 0.35) / 0.35)
	local q = (f * CFrame.new(x, 0, (acak(i + 13) - 0.5) * 1.1)).Position
	return CFrame.new(pijak(kit, q) - V(0, 0.25, 0)) * f.Rotation, math.max(0, naik) * e.angka.tinggi * (0.55 + 0.30 * acak(i + 5)), false
end

function Susun.lantai(kit, e, i, n, umur)
	local r = e.angka.r * 0.9 * math.sqrt((i - 0.35) / n)
	local a = i * 2.39996
	local q = pijak(kit, e.letak + V(cos(a) * r, 0, sin(a) * r))
	local t = umur - (e.angka.tunda or 0) - r * 0.012
	return CFrame.new(q - V(0, 0.2, 0)) * PUTAR(0, a, 0), math.max(0, kenyal(t / 0.28)) * (if e.elemen[1] == "es" then 3.4 + 2.2 * acak(i) + 3.0 * (1 - r / e.angka.r) else 2.6 + 2.2 * acak(i)), false
end

function Susun.terjang(kit, e, i, n, umur)
	local f = hadap(e.letak, e.arah)
	local sisi = if i % 2 == 0 then 1 else -1
	local u = i / n
	local p = f * CFrame.new(sisi * (0.7 + 0.5 * u) + 0.3 * sin(umur * 9 + i), -1.4 + 2.4 * acak(i), 1 + 4 * u)
	return p, 1.5 - 0.7 * u, true
end

-- tiga bentuk ini punya badan sendiri di Khas; susunannya hanya tempat berangkat hiasan saat jurusnya bergabung
function Susun.tugu(kit, e, i, n, umur)
	local a, v = i * 2.39996 - umur * 5, (i - 0.5) / n
	local r = e.angka.r * 0.8
	return CFrame.new(pijak(kit, e.letak) + V(cos(a) * r, v * e.angka.tinggi * 0.7, sin(a) * r)), 3.4, false
end
function Susun.gelombang(kit, e, i, n, umur)
	local f = hadap(e.letak, e.arah)
	return CFrame.new(pijak(kit, (f * CFrame.new(((i - 0.5) / n - 0.5) * e.angka.lebar, 0, 0)).Position)) * f.Rotation, e.angka.tinggi * 0.8, false
end
function Susun.kipas(kit, e, i, n, umur)
	local f = hadap(e.asal, e.arah) * PUTAR(0, rad(e.angka.sudut) * (1 - 2 * (i - 0.5) / n), 0)
	return f * CFrame.new(0, 0, -math.min(e.angka.jarak, e.angka.laju * umur)), 1.8, true
end

function Susun.rantai(kit, e, i, n, umur)
	return CFrame.lookAt(e.asal, e.asal + e.arah) * CFrame.new(0, 0, -e.angka.jarak * (i - 0.5) / n * 0.5), 1.6, true
end
function Susun.jatuh(kit, e, i, n, umur)
	local a, r = i * 2.39996, e.angka.r * 0.8 * math.sqrt((i - 0.4) / n)
	return CFrame.new(pijak(kit, e.letak + V(cos(a) * r, 0, sin(a) * r))), 3, false
end
function Susun.kubah(kit, e, i, n, umur)
	local a = i / n * 6.283
	return CFrame.new(pijak(kit, e.letak + V(cos(a), 0, sin(a)) * e.angka.r)), 3.2, false
end
function Susun.badan(kit, e, i, n, umur)
	local a = i / n * 6.283 + umur * 2.6
	return CFrame.new(e.letak + V(cos(a) * 4, 0.5, sin(a) * 4)), 1.6, true
end
function Susun.awan(kit, e, i, n, umur)
	local a, r = i * 2.39996, e.angka.r * 0.8 * math.sqrt((i - 0.4) / n)
	return CFrame.new(e.letak + V(cos(a) * r, e.angka.tinggi * 0.9, sin(a) * r)), 2.6, true
end

-- ---------- badan ----------
-- m = 0..1 sejak dua jurus bergabung; kunci sembur harus tetap selama jurusnya hidup
local Badan: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
Bentuk.Badan = Badan
local C = Hiasan.CORAK
local alas = Hiasan.alas
local ATAS = CFrame.identity
-- kotak pemancar yang menyembur ke belakang arah gerak
local function belakang(f: CFrame): CFrame
	return f * PUTAR(rad(90), 0, 0)
end

function Badan.slash(kit, e, umur, m, t)
	local a = e.angka
	local combo = #e.elemen > 1
	local buka = lunak(umur * 8)
	local s = a.lebar / 1.99 * (0.45 + 0.55 * buka) * (0.4 + 0.6 * m) * (if combo then 1.18 else 1)
	local f = hadap(e.letak, e.arah)
	local y = if combo then 3.4 else 2.6
	local utama = if combo then (if e.elemen[1] == "angin" then e.elemen[2] else e.elemen[1]) else e.elemen[1]
	-- tiga lembar: yang depan terang, dua di belakangnya bayangan geraknya
	for k = 1, 3 do
		local el = if combo and k == 2 then "angin" else utama
		local mundur, miring = (k - 1) * (1.0 + 1.5 * buka), rad(26 - 5 * k)
		kit:utuh("tebas", C[el].tebas, f * CFrame.new(0, y - 0.35 * (k - 1), s * 0.62 + mundur) * PUTAR(rad(34 - 5 * k), 0, miring), V(s, s * 1.8, s) * (1 - 0.09 * (k - 1)), ({ 1, 0.6, 0.35 })[k])
	end
	if combo then
		-- lembar tegak kedua yang bersilang, supaya jurus gabungan jelas lebih besar
		kit:utuh("tebas", C[utama].tebas, f * CFrame.new(0, y + 0.3, s * 0.62 + 0.8) * PUTAR(rad(58), 0, rad(-34)), V(s, s * 1.8, s) * 0.86, 0.9 * m)
	end
	local ekor = belakang(f * CFrame.new(0, y - 0.6, 1.2))
	kit:sembur(e.id .. "gores", "gores", ekor, V(a.lebar * 0.7, 0.5, 2), 34, 1.6)
	kit:sembur(e.id .. "debu", "debu", ATAS + pijak(kit, e.letak) + V(0, 0.4, 0), V(a.lebar * 0.5, 0.4, 1), 9, 0.7)
	if utama == "api" then
		kit:sembur(e.id .. "api", "semburan", ekor, V(a.lebar * 0.72, 1, 1.6), 42, 1.35)
		kit:sembur(e.id .. "bara", "bara", ekor, V(a.lebar * 0.7, 1, 2), 22, 1.2)
	elseif utama == "es" then
		kit:sembur(e.id .. "kabut", "kabut", ekor, V(a.lebar * 0.6, 1, 1.4), 14, 0.7)
		kit:sembur(e.id .. "keping", "keping", ekor, V(a.lebar * 0.7, 1, 2), 26, 1)
	elseif utama == "angin" then
		-- badan arus di belakang mata pisaunya, supaya terbaca di lantai terang
		kit:utuh("tebas", "angin_dua", f * CFrame.new(0, y - 0.1, s * 0.62 + 0.9) * PUTAR(rad(30), 0, rad(16)), V(s, s * 2.2, s) * 0.95)
		kit:sembur(e.id .. "daun", "daun", ekor, V(a.lebar * 0.6, 1, 1.5), 16, 1.1)
	end
	if berisi(e, "petir") then
		-- kilat berlari di mata pisaunya dan menyambar tanah di bawahnya
		local lama: Vector3? = nil
		for i = 0, 5 do
			local w = rad(-60 + 24 * i)
			local q = (f * CFrame.new(sin(w) * s, y + 0.5 + 1.4 * sin(w), -cos(w) * s + s * 0.62)).Position
			if lama then
				Hiasan.sambung(kit, lama, q, 0.5, t, i)
			end
			if (math.floor(t * 12) + i) % 5 == 0 then
				Hiasan.sambung(kit, q, pijak(kit, q), 0.45, t, i + 9)
			end
			lama = q
		end
		kit:sembur(e.id .. "sengat", "percik_petir", ekor, V(a.lebar * 0.7, 1, 2), 34, 1)
	end
	if berisi(e, "tanah") then
		-- tanah terungkit di sepanjang sabitnya
		for i = 1, 7 do
			local x = (i - 4) / 7 * a.lebar * 0.95
			local q = pijak(kit, (f * CFrame.new(x, 0, 1.2 + 0.05 * x * x)).Position)
			local h = (3.4 - 0.45 * math.abs(i - 4)) * (0.8 + 0.3 * sin(t * 18 + i * 2))
			kit:utuh("lempeng", if i % 2 == 0 then "batu" else "batu_tua", CFrame.new(q) * f.Rotation * PUTAR(rad(-34), 0, rad(6) * (i - 4)) * CFrame.new(0, h * 0.2, 0), V(a.lebar / 14, h / 3, 0.9))
		end
		kit:sembur(e.id .. "debuTanah", "debu_tanah", ATAS + pijak(kit, e.letak) + V(0, 0.8, 0), V(a.lebar * 0.8, 0.6, 2), 30, 1)
		kit:sembur(e.id .. "kerikil", "kerikil", ekor, V(a.lebar * 0.8, 1, 2), 24, 1)
	end
	alas(kit, C[utama].cahayaTanah, e.letak, a.lebar * 0.55, 0, 0.7)
end

function Badan.bola(kit, e, umur, m, t)
	local muncul = kenyal(umur * 7)
	local r = e.angka.r * (0.3 + 0.7 * muncul)
	local f = CFrame.lookAt(e.letak, e.letak + e.arah)
	local api, es, angin = berisi(e, "api"), berisi(e, "es"), berisi(e, "angin")
	local ekor = belakang(f)
	local pusat = ATAS + e.letak
	if api and es then
		-- inti api dikurung kristal: dua suhu yang saling mendesak
		kit:utuh("bola", "api_bola", f * PUTAR(t * 5, t * 3, 0), V(r, r, r) * 0.86)
		for i = 1, 7 do
			local w, q = i * 2.39996 + t * 3.2, 1 - 2 * (i - 0.5) / 7
			local d = V(cos(w) * math.sqrt(1 - q * q), q, sin(w) * math.sqrt(1 - q * q))
			local l = r * 0.42 * m
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", CFrame.lookAt(e.letak + d * r * 0.55, e.letak + d * r * 2) * PUTAR(-pi / 2, 0, 0), V(l, l * 1.05, l))
		end
		kit:utuh("piring", "es_pusar", f * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 12, 0), V(r * 2.0, r, r * 2.0), 0.8)
		kit:sembur(e.id .. "api", "semburan", ekor, V(r, 0.4, r), 34, r / 2.1)
		kit:sembur(e.id .. "kabut", "kabut", ekor, V(r, 0.4, r), 14, 0.7)
		kit:sembur(e.id .. "keping", "keping", ekor, V(r, 0.4, r), 18, 1)
		kit:sembur(e.id .. "pijar", "pijar_api", pusat, V(0.2, 0.2, 0.2), 22, r / 1.2)
	elseif es then
		local s = if #e.elemen > 1 then r * 1.3 else 2.9 * muncul
		kit:utuh("tombak", "es_terang", f * PUTAR(0, 0, t * 10), V(s, s, s))
		-- cincin embun beku yang tertinggal di sepanjang lintasan
		for k = 1, 2 do
			local u = (t * 3.4 + k * 0.5) % 1
			kit:utuh("rok", "es_pusar", f * CFrame.new(0, 0, 0.4 + 4.6 * u) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 9, 0), V(0.5 + 1.5 * u, 1.2, 0.5 + 1.5 * u), (1 - u) * 0.9)
		end
		kit:sembur(e.id .. "kabut", "kabut", ekor, V(0.4, 0.4, 0.4), 20, 0.5)
		kit:sembur(e.id .. "keping", "keping", ekor, V(0.5, 0.5, 0.5), 24, 0.8)
		kit:sembur(e.id .. "gores", "gores", ekor, V(0.8, 0.4, 0.8), 14, 0.8)
		kit:sembur(e.id .. "pijar", "pijar_es", pusat, V(0.2, 0.2, 0.2), 22, 0.8)
	else
		kit:utuh("bola", "api_bola", f * PUTAR(t * 7, t * 3, 0), V(r, r, r) * 0.8)
		-- selubung nyala yang tertarik ke belakang
		kit:utuh("lidah", "api", ekor * CFrame.new(0, -r * 0.75, 0) * PUTAR(0, t * 9, 0), V(r * 2.3, r * 1.75, r * 2.3))
		kit:sembur(e.id .. "api", "semburan", ekor, V(r * 0.7, 0.3, r * 0.7), 44, r / 1.9)
		kit:sembur(e.id .. "bara", "bara", ekor, V(r, 0.4, r), 18, 1)
		kit:sembur(e.id .. "asap", "asap", ekor * CFrame.new(0, 2, 0), V(0.4, 0.4, 0.4), 7, 0.4)
		kit:sembur(e.id .. "pijar", "pijar_api", pusat, V(0.2, 0.2, 0.2), 22, r / 1.3)
	end
	if angin then
		for i = 1, 2 do
			local w = r * (1.5 + 0.5 * i)
			kit:utuh("piring", "angin_piring", f * CFrame.new(0, 0, (i - 1.5) * r) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * (15 - 4 * i), 0), V(w, w, w), 0.85)
		end
		kit:sembur(e.id .. "gores", "gores", ekor, V(r * 2, 0.4, r * 2), 22, 1)
	end
	alas(kit, C[e.elemen[1]].cahayaTanah, e.letak, r * 2.6, 0, 0.75)
end

function Badan.tornado(kit, e, umur, m, t)
	local a = e.angka
	local dasar = pijak(kit, e.letak)
	local tumbuh = if e.ubah then 1 else kenyal(umur / 0.55)
	local h, R = a.tinggi * tumbuh, a.r * (0.35 + 0.65 * tumbuh)
	local tiga = #e.elemen >= 3
	local isi = {} -- elemen selain angin
	for _, el in e.elemen do
		if el ~= "angin" then
			table.insert(isi, el)
		end
	end
	-- kulit berlapis: makin dalam makin kencang. Lapis dalam memakai warna elemen barunya, merambat dari bawah saat bergabung
	local kulit = if tiga then { { C[isi[2]].pusar, 1.02, 4 }, { C[isi[2]].pusar2, 0.88, 6 }, { C[isi[1]].pusar, 0.70, 8.5 }, { C[isi[1]].pusar2, 0.50, 12 } }
		elseif #isi >= 1 then { { C[isi[1]].pusar, 1.02, 4.5 }, { C[isi[1]].pusar2, 0.84, 7 }, { "angin_pusar", 0.64, 10 } }
		else { { "angin_pusar", 1.0, 4.5 }, { "angin_dua", 0.82, 7 }, { "angin_pusar", 0.62, 10.5 } }
	for k, q in kulit do
		local goyang = 0.35 * k
		local pudar = if e.ubah then (if q[1] == "angin_pusar" then 1 else lunak(m * 2 - 0.3 * k)) else 1
		kit:utuh("corong", q[1], CFrame.new(dasar + V(goyang * sin(t * 2.1 + k), 0, goyang * cos(t * 1.7 + k))) * PUTAR(0.045 * sin(t * 1.9 + k * 1.4), t * q[3] + k * 2, 0.045 * cos(t * 1.6 + k * 1.4)), V(R * q[2], h / 3 * (1.02 - 0.03 * k), R * q[2]), pudar * (1 - 0.12 * k))
	end
	if e.ubah and m < 1 and #isi > 0 then
		-- warna baru naik sebagai gelang menyala
		local r = R * rCorong(m) * 1.15
		kit:utuh("rok", C[isi[1]].pusar, CFrame.new(dasar + V(0, h * m, 0)) * PUTAR(0, t * 14, 0), V(r, R * 0.5, r))
	end
	-- kaki: debu yang tersapu, pusaran di tanah
	for k = 1, 2 do
		local r = R * (0.72 + 0.36 * k)
		kit:utuh("rok", if #isi > 0 and k == 1 then C[isi[1]].pusar else "angin_dua", CFrame.new(dasar + V(0, 0.1, 0)) * PUTAR(0, t * (10 - 3 * k), 0), V(r, R * 0.24, r), 0.75)
	end
	alas(kit, "angin_piring", dasar, R * 1.5, t * 5, 0.7, 0.25)
	kit:sembur(e.id .. "debu", if #isi == 1 and isi[1] == "es" then "kabut" else "debu", ATAS + dasar + V(0, 1.8, 0), V(R * 1.5, 0.6, R * 1.5), if #isi > 0 then 14 else 26, R / 5.5)
	kit:sembur(e.id .. "daun", "daun", ATAS + dasar + V(0, h * 0.18, 0), V(R * 1.2, h * 0.35, R * 1.2), 16, 1.4)
	kit:sembur(e.id .. "gores", "gores", ATAS + dasar + V(0, h * 0.2, 0), V(R * 0.8, h * 0.2, R * 0.8), 14, R / 8)
	for k, el in isi do
		local c = C[el]
		alas(kit, c.bekas, dasar, R * 1.35 * m, k, 0.85)
		alas(kit, c.cahayaTanah, dasar, R * 1.9 * m, 0, 0.8, 0.3)
		if el == "api" then
			kit:sembur(e.id .. "api", "kobar", ATAS + dasar + V(0, 3.4, 0), V(R * 1.1, 0.8, R * 1.1), if tiga then 14 else 26, R / 8.5)
			kit:sembur(e.id .. "bara", "bara", ATAS + dasar + V(0, h * 0.25, 0), V(R, h * 0.4, R), 26, 1.4)
		elseif el == "es" then
			kit:sembur(e.id .. "keping", "keping", ATAS + dasar + V(0, h * 0.3, 0), V(R, h * 0.5, R), 26, 1.3)
			-- duri tumbuh keluar dari dindingnya, jadi siluetnya ikut berubah
			local n = if tiga then 8 else 14
			for i = 1, n do
				local v = (i - 0.5) / n
				local muncul = kenyal((m * 1.4 - v) / 0.4) * tumbuh
				if muncul > 0.05 then
					local w = i * 2.39996 + t * (6 - 3 * v)
					local r = R * rCorong(v)
					local q = dasar + V(cos(w) * r, v * h, -sin(w) * r)
					local l = R * (0.11 + 0.08 * v) * muncul
					kit:utuh("kristal", if i % 3 == 0 then "es_terang" else "es", CFrame.lookAt(q, q + V(cos(w), 0.6, -sin(w))) * PUTAR(-pi / 2, 0, 0), V(l, l * 1.5, l))
				end
			end
		end
		if el == "petir" then
			for i = 1, 4 do
				local v = (i - 0.5) / 4
				local w = i * 1.7 + t * 6
				local q = dasar + V(cos(w) * R * rCorong(v), v * h, -sin(w) * R * rCorong(v))
				Hiasan.sambung(kit, q, dasar + V(cos(w + 1.4) * R * rCorong(v + 0.2), (v + 0.2) * h, -sin(w + 1.4) * R * rCorong(v + 0.2)), 0.6, t, i, m)
			end
			kit:sembur(e.id .. "sengat", "sengat", ATAS + dasar + V(0, h * 0.4, 0), V(R, h * 0.6, R), 16, 1.2)
		elseif el == "tanah" then
			for i = 1, 9 do
				local v = ((i - 0.5) / 9 + t * 0.12) % 1
				local w, b = i * 2.4 + t * (6 - 3 * v), (0.6 + 0.7 * acak(i)) * m * math.min(1, v * 7, (1 - v) * 5)
				kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", CFrame.new(dasar + V(cos(w) * R * rCorong(v), v * h, -sin(w) * R * rCorong(v))) * PUTAR(t * 4 + i, i, 0), V(b, b, b))
			end
			kit:sembur(e.id .. "debuTanah", "debu_tanah", ATAS + dasar + V(0, 2.4, 0), V(R * 1.6, 2, R * 1.6), 24, 1.6)
		end
		-- lidah atau kristal mengitari kaki
		local jumlah = if tiga then 6 else 7
		for i = 1, jumlah do
			local w = i / jumlah * 6.283 + (if el == "es" then 0.4 * k else t * 2.2) + k * 0.6
			local q = dasar + V(cos(w), 0, sin(w)) * R * (0.62 + 0.22 * k)
			Hiasan[el](kit, CFrame.new(pijak(kit, q) - V(0, 0.2, 0)), R * 0.42 * m * tumbuh * (0.75 + 0.5 * acak(i)) + 0.05, t, i + k * 7)
		end
	end
	if tiga then
		-- pucuk aurora: tirai cahaya lebar yang terbuka pelan, dengan lingkaran sihir di kaki
		local buka = lunak((umur - 0.4) / 1.3)
		for i = 1, 3 do
			local r = R * (1.02 + 0.22 * i) * buka
			if r > 0.5 then
				kit:utuh("tirai", "aurora", CFrame.new(dasar + V(0, h * (0.70 + 0.07 * i), 0)) * PUTAR(0.05 * sin(t + i), t * (0.35 + 0.1 * i) + i * 2.1, 0), V(r, h * 0.42 * buka, r), 0.95)
			end
		end
		alas(kit, "lingkar_putih", dasar, R * 1.7 * buka, -t * 0.6, 0.5, 0.4)
		kit:sembur(e.id .. "kerlip", "kerlip", ATAS + dasar + V(0, h * 0.75, 0), V(R * 2, h * 0.4, R * 2), 16, 1.6)
	end
end

function Badan.tembok(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.letak, e.arah)
	local dasar = pijak(kit, e.letak)
	local api, es, angin = berisi(e, "api"), berisi(e, "es"), berisi(e, "angin")
	local buka = lunak(umur / 0.4)
	for k, el in e.elemen do
		-- bekas dan cahaya di tanah sepanjang tembok
		for i = -1, 1 do
			local q = (f * CFrame.new(i * a.lebar * 0.32, 0, 0)).Position
			if C[el].bekas and (k == 1 or i ~= 0) then
				alas(kit, C[el].bekas, q, a.lebar * 0.30 * buka, i * 2 + e.id, 0.9)
			end
			if k == 1 and i ~= 0 then
				alas(kit, C[el].cahayaTanah, q, a.lebar * 0.55 * buka, 0, 0.8, 0.3)
			end
		end
	end
	if api then
		-- api menjalar dari kiri ke kanan
		local l = a.lebar * buka
		local kotak = f * CFrame.new((l - a.lebar) / 2, dasar.Y - e.letak.Y + a.tinggi * 0.36, 0)
		kit:sembur(e.id .. "api", "kobar", kotak, V(l * 0.9, 0.8, 1.6), 46, a.tinggi / 8.2)
		kit:sembur(e.id .. "bara", "bara", kotak, V(l, 1, 1.5), 16, 1.2)
		kit:sembur(e.id .. "asap", "asap", kotak * CFrame.new(0, a.tinggi * 0.5, 0), V(l * 0.8, 1, 1), 4, 0.9)
	end
	if angin then
		-- perisai pusaran menghadap lawan
		local n = if a.lebar > 14 then 2 else 1
		local jari = math.min(a.tinggi * 0.60, a.lebar / n * 0.54) * kenyal(umur / 0.35)
		for i = 1, n do
			local x = (i - (n + 1) / 2) * a.lebar / n
			local muka = CFrame.new(pijak(kit, (f * CFrame.new(x, 0, 0)).Position) + V(0, a.tinggi * 0.52, 0)) * f.Rotation * PUTAR(rad(-90), 0, 0)
			local warna = if api then "api_pusar" elseif es then "es_pusar" else "angin_pusar"
			kit:utuh("piring", "angin_piring", muka * PUTAR(0, t * 5, 0), V(jari, jari * 1.6, jari))
			kit:utuh("piring", "angin_piring", muka * CFrame.new(0, 0.7, 0) * PUTAR(0, t * 9 + 1, 0), V(jari, jari * 1.6, jari) * 0.66, 0.9)
			if not api and not es then
				kit:utuh("rok", "angin_dua", muka * PUTAR(0, t * 7, 0), V(jari * 0.98, 3.4, jari * 0.98))
				kit:utuh("rok", "angin_dua", muka * CFrame.new(0, 0.4, 0) * PUTAR(0, t * 11, 0), V(jari * 0.55, 3, jari * 0.55), 0.8)
			end
			kit:utuh("rok", warna, muka * CFrame.new(0, -0.5, 0) * PUTAR(0, t * 7, 0), V(jari, jari * 0.8, jari) * 1.05, 0.9)
			kit:sembur(e.id .. "gores" .. i, "gores", muka, V(jari, 0.4, jari), 8, 0.7)
		end
		kit:sembur(e.id .. "debu", "debu", ATAS + dasar + V(0, 0.4, 0), V(a.lebar * 0.7, 0.4, 2), 6, 0.6)
		kit:sembur(e.id .. "daun", "daun", f + V(0, 2, 0), V(a.lebar * 0.7, 3, 1), 5, 1)
	end
	if es then
		if #e.elemen == 1 then
			for i = 1, 7 do
				local x = (i - 4) * a.lebar / 7
				local naik = kenyal((umur - math.abs(i - 4) * 0.05) / 0.26)
				if naik > 0 then
					local q = pijak(kit, (f * CFrame.new(x, 0, 0.5 * (i % 2) - 0.25)).Position)
					local tinggi = a.tinggi * (1.12 - 0.11 * math.abs(i - 4) + 0.12 * (i % 2)) * naik
					local l = a.lebar / 7 / 0.72
					kit:utuh("kristal", if i % 2 == 0 then "es" else "es_terang", CFrame.new(q - V(0, 0.4, 0)) * f.Rotation * PUTAR(0.05 * (i % 3 - 1), i * 0.7, rad(-3.2) * (i - 4)), V(l, tinggi / 2.95, l * 0.9))
				end
			end
		end
		local kaki = kenyal((umur - 0.22) / 0.3)
		for i = 1, 6 do
			local x = (i - 3.5) * a.lebar / 6
			local q = pijak(kit, (f * CFrame.new(x, 0, if i % 2 == 0 then 1.9 else -1.9)).Position)
			kit:utuh("gugus", if i % 2 == 0 then "es_terang" else "es", CFrame.new(q - V(0, 0.25, 0)) * PUTAR(0, i * 1.9, 0), V(0.95, 1.1 * kaki, 0.95))
		end
		kit:sembur(e.id .. "kabut", "kabut", ATAS + dasar + V(0, 1.6, 0), V(a.lebar * 0.9, 0.4, 3), 7, 0.8)
		kit:sembur(e.id .. "keping", "keping", f + V(0, 3, 0), V(a.lebar, a.tinggi * 0.7, 1.5), 7, 0.9)
	end
end

function Badan.lantai(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tunda = a.tunda or 0
	local buka = kenyal(umur / 0.32)
	local tutup = 1 - lunak((umur - a.lama + 0.35) / 0.35)
	local api, es, angin = berisi(e, "api"), berisi(e, "es"), berisi(e, "angin")
	-- lingkaran sihir menandai daerahnya sejak awal, supaya lawan sempat menghindar
	for k, el in e.elemen do
		local r = a.r * buka * (1 - 0.14 * (k - 1))
		alas(kit, C[el].lingkar, p, r, t * (if k % 2 == 0 then -0.8 else 0.8), tutup * (if umur > tunda then 0.5 else 1), 0.3 + 0.1 * k)
		if C[el].bekas and umur > tunda * 0.7 then
			alas(kit, C[el].bekas, p, a.r * 1.02 * lunak((umur - tunda * 0.7) / 0.5), e.id + k, 0.9 * tutup)
		end
	end
	alas(kit, C[e.elemen[1]].cahayaTanah, p, a.r * 1.25 * buka, 0, 0.55 * tutup, 0.22)
	if umur < tunda then
		alas(kit, C[e.elemen[1]].lingkar, p, a.r * (1 - umur / tunda) + 0.3, -t * 3, 1, 0.55)
	end
	local dalam = V(a.r * 1.35, 0.6, a.r * 1.35)
	if es then
		if umur > tunda and e:sekali("tumbuh") then
			kit:partikel("gelombang_es", p + V(0, 0.5, 0), 1, V(0, 1, 0), a.r / 11)
			kit:partikel("kilat_es", p + V(0, 2.5, 0), 1, V(0, 1, 0), 1)
			kit:partikel("percik_es", p + V(0, 1, 0), 16, V(0, 1, 0), 1.3)
			kit:partikel("kabut", p + V(0, 1, 0), 9, V(0, 1, 0), 1.3)
			kit:partikel("keping", p + V(0, 1.5, 0), 14, V(0, 1, 0), 1.2)
			kit:cahaya(p + V(0, 3, 0), C.es.cahaya, 3, a.r * 3, 0.25)
			kit:getar(0.4, p)
		end
		kit:sembur(e.id .. "kabut", "kabut", ATAS + p + V(0, 1.6, 0), dalam, 6 * tutup, 0.8)
		kit:sembur(e.id .. "keping", "keping", ATAS + p + V(0, 2, 0), dalam, 6 * tutup, 0.8)
	end
	if api then
		if umur > tunda * 0.8 then
			kit:sembur(e.id .. "api", "kobar", ATAS + p + V(0, 2.6, 0), dalam, 20 * tutup, 0.8)
			kit:sembur(e.id .. "bara", "bara", ATAS + p + V(0, 0.8, 0), dalam, 18 * tutup, 1.2)
			kit:sembur(e.id .. "asap", "asap", ATAS + p + V(0, 3, 0), dalam, 3 * tutup, 0.8)
		end
		-- bola api jatuh dari langit, tiap butir punya tempat sendiri
		local n = if #e.elemen > 1 then 11 else 15
		for i = 1, n do
			local mulai = tunda - 0.42 + (i - 1) * (a.lama - tunda - 0.35) / n
			local u = (umur - mulai) / 0.5
			local w, r = i * 2.39996, a.r * 0.86 * math.sqrt((i - 0.4) / n)
			local jatuh = pijak(kit, p + V(cos(w) * r, 0, sin(w) * r))
			if u > 0 and u < 1 then
				local y = 30 * (1 - u ^ 1.5)
				local q = jatuh + V(-y * 0.34, y, y * 0.10)
				local ekor = CFrame.lookAt(q, jatuh + V(0, -1, 0)) * PUTAR(rad(90), 0, 0)
				local b = 0.95 + 0.4 * acak(i)
				kit:utuh("bola", "api_bola", CFrame.new(q) * PUTAR(t * 8, i, 0), V(b, b, b))
				kit:utuh("lidah", "api", ekor * CFrame.new(0, -b * 0.7, 0) * PUTAR(0, t * 8, 0), V(b * 2.3, b * 2.6, b * 2.3))
				kit:sembur(e.id .. "b" .. i % 4, "semburan", ekor, V(0.5, 0.3, 0.5), 30, 0.9)
			elseif u >= 1 and e:sekali("jatuh" .. i) then
				local q = jatuh + V(0, 1.2, 0)
				kit:partikel("ledakan", q, 1, V(0, 1, 0), 0.72)
				kit:partikel("kilat", q, 1, V(0, 1, 0), 0.6)
				kit:partikel("gelombang", jatuh + V(0, 0.4, 0), 1, V(0, 1, 0), 0.42)
				kit:partikel("percik", q, 6, V(0, 1, 0), 0.8)
				kit:partikel("bara", q, 4, V(0, 1, 0), 1)
				kit:cahaya(q, C.api.cahaya, 2.2, 18, 0.15)
				kit:bunyi("kena", jatuh, 0.4)
				kit:getar(0.12, jatuh)
			end
		end
	end
	if angin then
		for i = 1, 3 do
			local r = a.r * (0.36 + 0.24 * i) * buka
			kit:utuh("rok", if api then "api_pusar" elseif i == 2 then "angin_dua" else "angin_pusar", CFrame.new(p + V(0, 0.2, 0)) * PUTAR(0, t * (8 - 1.5 * i) + i, 0), V(r, a.r * 0.26, r), 0.9 * tutup)
		end
		alas(kit, "angin_piring", p, a.r * buka, t * 4, 0.9 * tutup, 0.5)
		kit:sembur(e.id .. "daun", "daun", ATAS + p + V(0, 1, 0), dalam, 8 * tutup, 1)
		kit:sembur(e.id .. "gores", "gores", ATAS + p + V(0, 1, 0), dalam, 10 * tutup, 1)
	end
end

function Badan.terjang(kit, e, umur, m, t)
	local f = hadap(e.letak, e.arah)
	local ekor = belakang(f * CFrame.new(0, 0, 0.6))
	local api, es, angin = berisi(e, "api"), berisi(e, "es"), berisi(e, "angin")
	local p = pijak(kit, e.letak)
	local rendah = e.letak.Y - p.Y < 9
	if e.hasil.kode == "angin:gerak" then
		-- sepasang sayap angin yang mengepak pelan, dengan pusaran di bawah kaki
		local buka = kenyal(umur / 0.35) * (1 - lunak((umur - e.angka.lama + 0.3) / 0.3))
		local kepak = 0.30 * sin(t * 7)
		for _, s in { -1, 1 } do
			for k = 1, 3 do
				local b = (4.9 - 0.95 * k) * buka
				kit:utuh("tebas", "angin_tebas", f * CFrame.new(s * (0.8 + 1.3 * buka), 1.0 - 0.45 * k, 1.0 + 0.3 * k) * PUTAR(0, s * rad(-8), s * (0.38 - kepak - 0.24 * k)) * PUTAR(0, rad(180), 0), V(b * 0.72, b * 1.4, b), 1 - 0.2 * k)
			end
		end
		kit:utuh("rok", "angin_pusar", f * CFrame.new(0, -2.6, 0) * PUTAR(rad(180), t * 12, 0), V(1.7, 3.4, 1.7) * buka, 0.9)
		kit:utuh("piring", "angin_piring", f * CFrame.new(0, -3.0, 0) * PUTAR(0, t * 10, 0), V(2.3, 1, 2.3) * buka, 0.8)
		kit:sembur(e.id .. "gores", "gores", ekor, V(4.6, 0.5, 1.6), 20, 0.9)
		kit:sembur(e.id .. "daun", "daun", ekor, V(3, 0.5, 1.5), 4, 0.9)
	elseif angin then
		for i = 1, 3 do
			local w = 1.7 + 0.6 * i
			kit:utuh("rok", if api then "api_pusar" elseif es then "es_pusar" else "angin_pusar", f * CFrame.new(0, 0, i * 1.5 - 1) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 14 + i * 2, 0), V(w, w * 1.6, w), 1 - 0.2 * i)
		end
		kit:sembur(e.id .. "gores", "gores", ekor, V(3.4, 0.5, 3.4), 30, 1)
	end
	if es then
		kit:utuh("tebas", "es_tebas", f * CFrame.new(0, -1.8, 0.8) * PUTAR(rad(-8), 0, 0), V(2.6, 3, 2.6), 0.9)
		kit:sembur(e.id .. "kabut", "kabut", ekor * CFrame.new(0, 0, 2), V(2, 0.5, 0.6), 18, 0.55)
		kit:sembur(e.id .. "keping", "keping", ekor * CFrame.new(0, 0, 1.6), V(2, 0.5, 1.4), 30, 0.9)
		if rendah and e:tiap("pijak", kit.kini, 0.075) then
			e.sisa:tambah("pijak", kit.kini, { p = p, r = 2.7, putar = umur * 9 })
		end
	end
	if berisi(e, "petir") then
		kit:utuh("tebas", "petir_tebas", f * CFrame.new(0, 0.2, -2.2) * PUTAR(rad(-12), 0, 0), V(3.6, 7, 3.8), 0.95)
		local lalu = math.min(14, (e.letak - e.asal).Magnitude)
		if lalu > 2 then
			Hiasan.sambung(kit, e.letak - f.LookVector * lalu, e.letak, 0.8, t, 1)
		end
		for i = 1, 2 do
			local w = i * 3 + math.floor(t * 16)
			Hiasan.sambung(kit, e.letak, e.letak + V(cos(w), sin(w * 1.7), sin(w)) * 3.6, 0.4, t, i + 3)
		end
		kit:sembur(e.id .. "percik", "percik_petir", ekor, V(2.4, 0.4, 3), 44, 1)
	end
	if berisi(e, "tanah") then
		-- haluan batu yang membajak tanah
		for i = 1, 6 do
			local sisi, k = if i % 2 == 0 then 1 else -1, math.floor((i - 1) / 2)
			local h = (3.4 - 0.6 * k) * (1 + 0.12 * sin(t * 16 + i))
			kit:utuh("lempeng", if i % 3 == 0 then "batu_tua" else "batu", CFrame.new(p) * f.Rotation * CFrame.new(sisi * (1.0 + 1.1 * k), 0, -2.4 + 1.5 * k) * PUTAR(rad(-30), sisi * rad(-32), 0) * CFrame.new(0, h * 0.25, 0), V(1.0, h / 3, 0.9))
		end
		kit:sembur(e.id .. "debuTanah", "debu_tanah", ekor * CFrame.new(0, 0, 2), V(3, 0.4, 1), 40, 1.2)
		kit:sembur(e.id .. "kerikil", "kerikil", ekor, V(3, 0.4, 3), 34, 1.1)
	end
	if e.angka.bebas and es then
		-- Luncur Angin: jalur salju melayang di bawah kaki
		for k = 1, 3 do
			kit:utuh("tebas", if k == 2 then "angin_tebas" else "es_tebas", f * CFrame.new(0, -2.4 - 0.3 * k, 1.6 * k) * PUTAR(rad(-10), 0, rad(8 * sin(t * 6 + k))), V(4.6 - 0.7 * k, 5, 5.2 - 0.6 * k), 1 - 0.22 * k)
		end
	end
	if api then
		kit:utuh("lidah", "api", ekor * CFrame.new(0, -1.6, 0) * PUTAR(0, t * 10, 0), V(4.4, 2.6, 4.4), 0.95)
		kit:sembur(e.id .. "api", "semburan", ekor, V(1.6, 0.4, 3), 60, 1.25)
		kit:sembur(e.id .. "bara", "bara", ekor, V(1.6, 0.4, 3), 34, 1.1)
		if e:tiap("kobar", kit.kini, 0.06) and rendah then
			kit:partikel("kobar", p + V(0, 2.7, 0), 1, V(0, 1, 0), 0.8)
			e.sisa:tambah("bekas", kit.kini, { p = p, r = 2.6, rupa = "gosong", umur = 2 })
		end
	end
end

-- elemen yang badannya sudah lengkap tidak butuh hiasan tambahan. Selama bergabung semuanya tampil,
-- supaya kelihatan pindah dari jurus lama ke jurus baru.
function Bentuk.perluHiasan(e: any, elemen: string, m: number): boolean
	local b = e.bentuk
	if elemen == "angin" then
		return b == "tornado"
	elseif elemen == "es" then
		return b == "lantai" or b == "tornado" or (#e.elemen > 1 and (b == "slash" or b == "tembok" or m < 1))
	elseif elemen == "petir" or elemen == "tanah" then
		return b == "tornado" or m < 1
	end
	return b == "tembok" or (#e.elemen > 1 and (b == "slash" or m < 1))
end

return Bentuk
