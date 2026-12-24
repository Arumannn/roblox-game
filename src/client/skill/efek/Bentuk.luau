--!strict
-- Enam cetakan bentuk jurus: slash, bola, tornado, tembok, lantai, terjang.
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
Bentuk.JUMLAH = { slash = 11, bola = 6, tornado = 12, tembok = 9, lantai = 10, terjang = 6 }

-- ---------- susunan: tempat hiasan ke-i dari n, dan besarnya ----------
local Susun: { [string]: (kit: any, e: any, i: number, n: number, umur: number) -> (CFrame, number, boolean) } = {}
Bentuk.Susun = Susun

function Susun.slash(kit, e, i, n, umur)
	local a = rad(-66 + 132 * (i - 0.5) / n)
	local s = e.angka.lebar / 1.94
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
	return CFrame.new(pijak(kit, q) - V(0, 0.25, 0)) * f.Rotation, math.max(0, naik) * e.angka.tinggi * (0.72 + 0.30 * acak(i + 5)), false
end

function Susun.lantai(kit, e, i, n, umur)
	local r = e.angka.r * 0.9 * math.sqrt((i - 0.35) / n)
	local a = i * 2.39996
	local q = pijak(kit, e.letak + V(cos(a) * r, 0, sin(a) * r))
	local t = umur - (e.angka.tunda or 0) - r * 0.012
	return CFrame.new(q - V(0, 0.2, 0)) * PUTAR(0, a, 0), math.max(0, kenyal(t / 0.28)) * (2.6 + 2.2 * acak(i)) * (if e.elemen[1] == "es" then 1.45 else 1), false
end

function Susun.terjang(kit, e, i, n, umur)
	local f = hadap(e.letak, e.arah)
	local sisi = if i % 2 == 0 then 1 else -1
	local u = i / n
	local p = f * CFrame.new(sisi * (0.7 + 0.5 * u) + 0.3 * sin(umur * 9 + i), -1.4 + 2.4 * acak(i), 1 + 4 * u)
	return p, 1.5 - 0.7 * u, true
end

-- ---------- badan ----------
local Badan: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
Bentuk.Badan = Badan

function Badan.slash(kit, e, umur, m, t)
	local a = e.angka
	local s = a.lebar / 1.94 * (0.55 + 0.45 * lunak(umur * 7)) * (0.35 + 0.65 * m)
	local f = hadap(e.letak, e.arah)
	local y = if a.tinggi > 5 then 3.1 else 2.5
	local combo = #e.elemen > 1
	for k, el in e.elemen do
		local c = Hiasan.CORAK[el]
		local mundur, miring = (k - 1) * 1.5, rad(24 - 7 * (k - 1))
		kit:utuh("sabit", c.utama, f * CFrame.new(0, y - (k - 1) * 0.5, s * 0.62 + mundur) * PUTAR(rad(-13), 0, miring), V(s, s * 1.7, s) * (1 - 0.1 * (k - 1)))
		kit:utuh("sabit", c.dua, f * CFrame.new(0, y - 0.65 - (k - 1) * 0.5, s * 0.62 + mundur + 1.1) * PUTAR(rad(-9), 0, miring * 0.8), V(s * 0.82, s * 0.9, s * 0.82))
	end
	if not combo then
		-- garis angin ketiga yang tertinggal di belakang
		kit:utuh("sabit", "angin", f * CFrame.new(0, y + 0.8, s * 0.62 + 2.4) * PUTAR(rad(-15), 0, rad(30)), V(s * 0.55, s * 0.7, s * 0.55))
	end
end

function Badan.bola(kit, e, umur, m, t)
	local r = e.angka.r * (0.4 + 0.6 * lunak(umur * 8))
	local f = CFrame.lookAt(e.letak, e.letak + e.arah)
	local api, es, angin = berisi(e, "api"), berisi(e, "es"), berisi(e, "angin")
	if api and es then
		-- separuh bara, separuh es, berputar bersama dengan celah putih di tengah
		local g = f * PUTAR(0, 0, t * 6) * PUTAR(0, 0, rad(90))
		kit:utuh("paruh", "api", g * CFrame.new(0, 0.07 * r, 0), V(r, r, r))
		kit:utuh("paruh", "es", g * PUTAR(pi, 0, 0) * CFrame.new(0, 0.07 * r, 0), V(r, r, r))
		kit:utuh("cincin", "putih", g, V(r * 1.12, r * 9, r * 1.12))
	elseif es then
		local s = if #e.elemen > 1 then r * 1.25 else 2.7
		kit:utuh("tombak", "es", f * PUTAR(0, 0, t * 9), V(s, s, s))
		kit:utuh("serpih", "es_inti", f * CFrame.new(0, 0, -s * 0.25) * PUTAR(-pi / 2, 0, 0), V(s * 0.8, s * 1.9, s * 0.8))
	else
		kit:utuh("bola", "api_inti", f * PUTAR(t * 7, t * 3, 0), V(r, r, r) * 0.82)
		for i = 1, 5 do
			local w = i / 5 * 6.283 + t * 5
			kit:utuh("lidah", if i % 2 == 0 then "api_tua" else "api", f * PUTAR(0, 0, w) * CFrame.new(0, r * 0.42, 0) * PUTAR(rad(68), 0, 0), V(0.72, 1.15 + 0.2 * sin(t * 17 + i * 2), 0.72) * r)
		end
	end
	if angin then
		for i = 1, 3 do
			local w = r * (1.35 + 0.28 * i)
			kit:utuh("pita", if i == 2 then "angin_dua" else "angin", f * CFrame.new(0, 0, (i - 2) * r * 0.75) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 13 + i * 2.1, 0), V(w, w * 1.3, w))
		end
	end
end

local RUPA_CORONG = { api = "corong", angin = "corong", es = "corong_es" }

function Badan.tornado(kit, e, umur, m, t)
	local a = e.angka
	local dasar = pijak(kit, e.letak)
	local tumbuh = if e.ubah then 1 else lunak(umur / 0.45)
	local h, R = a.tinggi * tumbuh, a.r * (0.5 + 0.5 * tumbuh)
	if #e.elemen < 3 then
		local rupa = "corong"
		for _, el in e.elemen do
			if RUPA_CORONG[el] ~= "corong" and m > 0.5 then
				rupa = RUPA_CORONG[el]
			end
		end
		kit:utuh("corong", rupa, CFrame.new(dasar) * PUTAR(0, t * 5, 0), V(R * 0.94, h / 3, R * 0.94))
	end
	-- gelang angin; warna elemen baru merambat dari bawah ke atas
	local n = if #e.elemen < 3 then 8 else 14
	for i = 1, n do
		local v = (i - 0.5) / n
		local r = R * rCorong(v) * (1.03 + 0.05 * sin(t * 4 + i))
		local rupa = if i % 3 == 0 then "angin_dua" else "angin"
		if #e.elemen > 1 and (m >= v or not e.ubah) then
			local el = e.elemen[i % #e.elemen + 1]
			if #e.elemen == 2 and i % 4 ~= 0 then
				-- dua elemen: hampir semua gelang ikut elemen barunya, bukan selang-seling
				el = if e.elemen[1] == "angin" then e.elemen[2] else e.elemen[1]
			end
			rupa = if el == "es" then (if i % 3 == 0 then "salju" elseif i % 3 == 1 then "es_tua" else "es") elseif i % 4 < 2 then Hiasan.CORAK[el].utama else Hiasan.CORAK[el].dua
		end
		local tebal = R * (0.55 + 0.6 * v)
		kit:utuh("pita", rupa, CFrame.new(dasar + V(0.35 * sin(t * 2 + v * 4), v * h, 0.35 * cos(t * 2.3 + v * 4))) * PUTAR(0.1 * sin(t * 2 + i), t * (9 - 5 * v) + i * 2.1, 0.08), V(r, tebal, r))
	end
	-- kaki tornado memperlihatkan isinya: lidah api atau kristal mengitari pusatnya
	for k, el in e.elemen do
		if el ~= "angin" then
			local jumlah = if R > 12 then 7 else 5
			for i = 1, jumlah do
				local w = i / jumlah * 6.283 + t * 2.6 + k * 0.6
				local q = dasar + V(cos(w), 0, sin(w)) * R * (0.40 + 0.14 * k)
				Hiasan[el](kit, CFrame.new(pijak(kit, q) - V(0, 0.2, 0)), R * 0.30 * m * tumbuh * (0.8 + 0.4 * acak(i)) + 0.05, t, i + k * 7)
			end
		end
	end
	if #e.elemen == 2 and berisi(e, "es") and berisi(e, "angin") then
		-- duri es tumbuh keluar dari gelangnya, jadi siluetnya ikut berubah
		for i = 1, 14 do
			local v = (i - 0.5) / 14
			local tumbuhDuri = kenyal((m * 1.4 - v) / 0.4) * tumbuh
			if tumbuhDuri > 0.05 then
				local w = i * 2.39996 + t * (7 - 4 * v)
				local r = R * rCorong(v)
				local q = dasar + V(cos(w) * r, v * h, sin(w) * r)
				local l = R * (0.10 + 0.07 * v) * tumbuhDuri
				kit:utuh("kristal", if i % 3 == 0 then "es_inti" else "es_tua", CFrame.lookAt(q, q + V(cos(w), 0.55, sin(w))) * PUTAR(-pi / 2, 0, 0), V(l, l * 1.5, l))
			end
		end
	end
	if #e.elemen == 3 then
		-- pucuk aurora: tirai lebar yang terbuka pelan
		local buka = lunak((umur - 0.5) / 1.2)
		for i = 1, 3 do
			local r = R * (1.0 + 0.16 * i) * buka
			if r > 0.5 then
				kit:utuh("tirai", if i % 2 == 0 then "aurora_b" else "aurora_a", CFrame.new(dasar + V(0, h * (0.84 + 0.05 * i), 0)) * PUTAR(0, t * 0.5 + i * 2.1, 0), V(r, R * 0.75 * buka, r))
			end
		end
	end
	if e:tiap("debu", kit.kini, 0.16) then
		local w = acak(t * 9) * 6.28
		kit:partikel(if berisi(e, "es") then "kabut" elseif berisi(e, "api") then "percik" else "debu", dasar + V(cos(w) * R * 0.3, 0.6, sin(w) * R * 0.3), 1, V(cos(w), 0.8, sin(w)))
		kit:partikel(if berisi(e, "es") then "keping" else "daun", dasar + V(cos(w) * R * 0.5, h * 0.3, sin(w) * R * 0.5), 1, V(-sin(w), 0.8, cos(w)))
	end
end

function Badan.tembok(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.letak, e.arah)
	if berisi(e, "angin") then
		-- perisai pusaran: goresan angin melingkar tegak menghadap lawan
		local n = if a.lebar > 14 then 2 else 1
		local jari = math.min(a.tinggi * 0.56, a.lebar / n * 0.5)
		local buka = kenyal(umur / 0.35)
		for i = 1, n do
			local x = (i - (n + 1) / 2) * a.lebar / n
			local pusat = pijak(kit, (f * CFrame.new(x, 0, 0)).Position) + V(0, a.tinggi * 0.5, 0)
			local muka = CFrame.new(pusat) * f.Rotation * PUTAR(rad(90), 0, 0)
			for k = 1, 7 do
				local r = jari * (0.24 + 0.115 * k) * buka
				kit:utuh("pita", if k % 3 == 0 then "angin_dua" else "angin", muka * CFrame.new(0, 0.5 * sin(t * 3 + k * 1.3), 0) * PUTAR(0.07 * sin(t * 2 + k), t * (9 - k * 0.7) + k * 2.3 + i, 0.07), V(r, 2.2 + 0.5 * k, r))
			end
		end
	end
	if berisi(e, "es") and #e.elemen == 1 then
		for i = 1, 5 do
			local x = (i - 3) * a.lebar / 5
			local naik = kenyal((umur - (i - 1) * 0.07) / 0.28)
			if naik > 0 then
				local dasar = pijak(kit, (f * CFrame.new(x, 0, 0)).Position)
				local tinggi = a.tinggi * (1.06 - 0.09 * math.abs(i - 3)) * naik
				local l = a.lebar / 5 / 0.86
				kit:utuh("kristal", "es", CFrame.new(dasar - V(0, 0.4, 0)) * f.Rotation * PUTAR(0, i * 0.5, 0), V(l, tinggi / 2.95, l * 0.8))
			end
		end
		local kaki = lunak((umur - 0.3) / 0.3)
		for i = 1, 6 do
			local x = (i - 3.5) * a.lebar / 6
			local dasar = pijak(kit, (f * CFrame.new(x, 0, if i % 2 == 0 then 2.0 else -2.0)).Position)
			kit:utuh("gugus", "es_inti", CFrame.new(dasar - V(0, 0.2, 0)) * PUTAR(0, i * 1.9, 0), V(0.85, 1.05 * kaki, 0.85))
		end
	end
	if berisi(e, "api") and e:tiap("asap", kit.kini, 0.3) then
		local x = (acak(t * 7) - 0.5) * a.lebar
		local p = (f * CFrame.new(x, a.tinggi * 0.75, 0)).Position
		kit:partikel("asap", p, 1, V(0, 1, 0))
		kit:partikel("percik", p, 1, V(0, 1, 0))
	end
end

function Badan.lantai(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tunda = a.tunda or 0
	local buka = lunak(umur / 0.3)
	local tutup = 1 - lunak((umur - a.lama + 0.35) / 0.35)
	for k, el in e.elemen do
		local r = a.r * buka * (1 - 0.12 * (k - 1))
		kit:utuh("cincin", Hiasan.CORAK[el].tanda, Hiasan.datar(kit, p, r, 0.3 + 0.1 * k) * PUTAR(0, t * (if k % 2 == 0 then -0.5 else 0.5), 0), V(r, 14 * tutup, r))
	end
	-- lingkaran dalam menutup selama hitungan mundur
	if umur < tunda then
		local r = a.r * (1 - umur / tunda)
		kit:utuh("cincin", Hiasan.CORAK[e.elemen[1]].tanda, Hiasan.datar(kit, p, r, 0.35), V(r, 10, r))
	end
	if berisi(e, "es") and umur < tunda + 0.5 then
		kit:utuh("retak", "tanda_es", Hiasan.datar(kit, p, a.r, 0.28) * PUTAR(0, e.id, 0), V(a.r * 1.2 * buka, 3, a.r * 1.2 * buka))
	end
	if berisi(e, "api") then
		-- bara jatuh dari atas, tiap butir punya tempat sendiri
		local n = if #e.elemen > 1 then 14 else 22
		for i = 1, n do
			local mulai = tunda - 0.4 + (i - 1) * (a.lama - tunda - 0.5) / n
			local u = (umur - mulai) / 0.55
			local w, r = i * 2.39996, a.r * 0.88 * math.sqrt((i - 0.4) / n)
			local jatuh = pijak(kit, p + V(cos(w) * r, 0, sin(w) * r))
			if u > 0 and u < 1 then
				local y = 24 * (1 - u * u)
				kit:utuh("bara", "api", CFrame.new(jatuh + V(-y * 0.22, y, 0)) * PUTAR(0, 0, rad(12)), V(2.3, 2.5, 2.3))
				kit:utuh("bara", "api_inti", CFrame.new(jatuh + V(-y * 0.22, y - 0.35, 0)) * PUTAR(0, 0, rad(12)), V(1.65, 1.3, 1.65))
			elseif u >= 1 and u < 4.5 then
				Hiasan.api(kit, CFrame.new(jatuh - V(0, 0.15, 0)), (3.4 + acak(i)) * (1 - (u - 1) / 3.5), t, i)
				if e:sekali("jatuh" .. i) then
					kit:partikel("percik", jatuh + V(0, 0.4, 0), 4, V(0, 1, 0))
					kit:bunyi("kena", jatuh, 0.35)
				end
			end
		end
	end
	if berisi(e, "angin") then
		for i = 1, 5 do
			local r = a.r * (0.25 + 0.15 * i) * buka
			kit:utuh("pita", if i % 2 == 0 then "angin" else "angin_dua", CFrame.new(p + V(0, 0.5 + 0.35 * i, 0)) * PUTAR(0, t * (7 - i) + i * 1.3, 0), V(r, 2.4 * tutup, r))
		end
	end
end

function Badan.terjang(kit, e, umur, m, t)
	local f = hadap(e.letak, e.arah)
	if e.hasil.kode == "angin:gerak" then
		-- dua lengkung angin seperti sayap, mengepak pelan
		local buka = lunak(umur / 0.25) * (1 - lunak((umur - e.angka.lama + 0.3) / 0.3))
		local kepak = 0.28 * sin(t * 7)
		for _, s in { -1, 1 } do
			for k = 1, 3 do
				local b = (4.6 - 0.9 * k) * buka
				kit:utuh("sabit", if k == 2 then "angin_dua" else "angin", f * CFrame.new(s * (0.9 + 1.2 * buka), 0.9 - 0.5 * k, 0.9 + 0.25 * k) * PUTAR(0, s * rad(-20), s * (0.35 - kepak - 0.22 * k)) * PUTAR(0, s * rad(12), 0) * PUTAR(0, rad(180), 0), V(b * 0.72, b * 0.8, b))
			end
		end
		kit:utuh("pita", "angin", f * CFrame.new(0, -2.9, 0) * PUTAR(0, t * 12, 0), V(1.5, 1.6, 1.5) * buka)
	elseif berisi(e, "angin") then
		for i = 1, 3 do
			local w = 1.6 + 0.5 * i
			kit:utuh("pita", if i == 2 then "angin_dua" else "angin", f * CFrame.new(0, 0, i * 1.3 - 1) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 14 + i * 2, 0), V(w, w * 1.2, w))
		end
	end
	if berisi(e, "es") and e:tiap("pijak", kit.kini, 0.075) then
		local p = pijak(kit, e.letak)
		if e.letak.Y - p.Y < 9 then
			e.sisa:tambah("pijak", kit.kini, { cf = CFrame.new(p + V(0, 0.18, 0)) * PUTAR(0, umur * 9, 0), r = 2.5 })
			kit:partikel("keping", p + V(0, 0.6, 0), 1, V(0, 1, 0))
		end
	end
	if berisi(e, "api") and e:tiap("kobar", kit.kini, 0.05) then
		e.sisa:tambah("kobar", kit.kini, { p = e.letak - V(0, 1.6, 0), r = 3.4, i = math.floor(umur * 60) })
		kit:partikel("percik", e.letak, 1, V(0, 1, 0))
	end
end

-- elemen yang badannya sudah lengkap tidak butuh hiasan tambahan
function Bentuk.perluHiasan(e: any, elemen: string): boolean
	local b = e.bentuk
	if #e.elemen > 1 then
		return not (b == "slash" and elemen == "angin") and not (b == "tembok" and elemen == "angin") and not (b == "terjang" and elemen == "angin") and not (b == "lantai" and elemen ~= "es")
	end
	if elemen == "angin" then
		return b == "tornado"
	elseif elemen == "es" then
		return b == "bola" or b == "lantai"
	end
	return b == "bola" or b == "tembok" or b == "terjang"
end

return Bentuk
