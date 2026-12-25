--!strict
-- Jurus yang punya bentuk dan gerak sendiri, tidak memakai cetakan umum di Bentuk. Tiap jurus berurutan: persiapan di tanah atau di
-- tangan, saat lepas, lalu sisanya di arena. Kuncinya kode jurus dari Racik.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local acak, lunak, kenyal, alas = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas

local Khas = {}
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)
local C = Hiasan.CORAK

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
Khas.Gambar = Gambar
-- yang berbeda saat jurusnya habis; mengembalikan true kalau sudah lengkap
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
Khas.Habis = Habis

local function hadap(p: Vector3, arah: Vector3): CFrame
	local d = V(arah.X, 0, arah.Z)
	return if d.Magnitude > 1e-3 then CFrame.lookAt(p, p + d) else CF(p)
end
local function pijak(kit: any, p: Vector3): Vector3
	return V(p.X, kit.tinggi(p.X, p.Z), p.Z)
end
local function rampas(u: number): number -- cepat di awal, lalu menetap
	u = math.clamp(u, 0, 1)
	return 1 - (1 - u) ^ 3
end

-- ---------- Pilar Api ----------
Gambar["api:puncak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r, tunda = a.r, a.tunda
	local u = umur - tunda
	local bubar = lunak((umur - a.lama + 0.45) / 0.45)
	if u < 0 then
		-- persiapan: tanah retak dari tengah, retakannya makin terang, bara tersedot ke satu titik
		local siap = lunak(umur / tunda)
		kit:utuh("retak", "retak_api", Hiasan.datar(kit, p, 0.18) * PUTAR(0, e.id, 0), V(r * 1.35 * siap, 1.5 + 3 * siap, r * 1.35 * siap))
		alas(kit, "lingkar_api", p, r * (1.5 - 0.35 * siap), t * (2 + 6 * siap), 0.95, 0.3)
		alas(kit, "cahaya_api", p, r * (0.6 + 1.6 * siap), 0, 0.4 + 0.6 * siap, 0.2)
		kit:utuh("rok", "api_pusar", CF(p) * PUTAR(0, t * 16, 0), V(r * (1.25 - 0.75 * siap), r * 0.5 * siap, r * (1.25 - 0.75 * siap)), siap)
		kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 1.6, 0)), V(r * 2, r * 1.4, r * 2), 60, 1.2)
		kit:sembur(e.id .. "bara", "bara", CF(p), V(r * 1.4, 0.3, r * 1.4), 24 * siap, 1)
		return
	end
	if e:sekali("letus") then
		kit:partikel("kilat", p + V(0, 5, 0), 1, ATAS, 2.4)
		kit:partikel("gelombang", p + V(0, 0.5, 0), 1, ATAS, r / 5)
		kit:partikel("percik", p + V(0, 2, 0), 26, ATAS, 1.6)
		for i = 1, 5 do
			local w = i * 1.257
			kit:partikel("ledakan", p + V(cos(w) * r * 0.7, 1.4, sin(w) * r * 0.7), 1, ATAS, 1)
		end
		kit:partikel("debu", p + V(0, 0.8, 0), 9, ATAS, 1.3)
		e.sisa:tambah("batu", kit.kini, { p = p, r = r })
		e.sisa:tambah("bekas", kit.kini, { p = p, r = r * 1.5, rupa = "gosong", retak = "retak_api", umur = a.lama + 1.6 })
		kit:cahaya(p + V(0, 6, 0), C.api.cahaya, 6, 60, 0.3)
		kit:bunyi("ledak", p, 1)
		kit:getar(0.75, p)
		kit:jeda(0.06, p)
	end
	-- menyembur melewati tinggi penuhnya, turun sedikit, lalu menggelora; di akhir kakinya terangkat dan tiangnya lepas ke langit
	local naik = if u < 0.16 then 1.22 * rampas(u / 0.16) else 1 + 0.22 * math.exp(-(u - 0.16) * 7) * cos((u - 0.16) * 16)
	local h = a.tinggi * naik * (1 - 0.35 * bubar)
	local kaki = V(0, a.tinggi * 0.75 * bubar * bubar, 0)
	local l = r * (0.72 + 0.5 * math.exp(-u * 6)) * (1 - 0.75 * bubar)
	local goyang = 0.05 * sin(t * 2.3)
	kit:utuh("tiang", "api_inti", CF(p + kaki) * PUTAR(goyang, -t * 9, 0), V(l * 0.62, h / 6 * 0.92, l * 0.62), 1)
	kit:utuh("tiang", "api", CF(p + kaki) * PUTAR(goyang, -t * 5.5 + 1, goyang), V(l, h / 6, l), 0.95)
	kit:utuh("tiang", "api", CF(p + kaki) * PUTAR(-goyang, -t * 3.4 + 3.4, goyang), V(l * 1.32, h / 6 * 0.78, l * 1.32), 0.6)
	-- gelang api yang memanjat tiangnya
	for i = 1, 3 do
		local v = (u * 0.95 + i / 3) % 1
		local q = l * (1.35 - 0.5 * v) + 1.2 * v
		kit:utuh("rok", if i == 2 then "api_pusar_inti" else "api_pusar", CF(p + kaki + V(0, h * v * 0.9, 0)) * PUTAR(0.1 * sin(t * 3 + i), -t * 13 + i, 0), V(q, 5.5 * (1 - 0.4 * v), q), (1 - v) * 1.3 * (1 - bubar))
	end
	-- mahkota lidah di kaki
	for i = 1, 8 do
		local w = i * 0.785 + 0.3 * sin(t * 1.5 + i)
		Hiasan.api(kit, CF(pijak(kit, p + V(cos(w), 0, sin(w)) * r * 0.86)) * PUTAR(0, -w, rad(16)), (3.4 + 1.6 * acak(i)) * (1 - bubar) * math.min(1, u * 8), t, i)
	end
	alas(kit, "cahaya_api", p, r * 2.6, 0, 1 - bubar, 0.3)
	kit:sembur(e.id .. "api", "kobar", CF(p + V(0, 3, 0)), V(r * 0.9, 0.6, r * 0.9), 20 * (1 - bubar), 1.1)
	kit:sembur(e.id .. "atas", "semburan", CF(p + V(0, h * 0.35, 0)), V(l, h * 0.5, l), 20 * (1 - bubar), 1.7)
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, h * 0.4, 0)), V(r * 1.3, h * 0.8, r * 1.3), 30, 1.5)
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, h * 0.95, 0)), V(l, 1, l), 5, 1.5)
end
Habis["api:puncak"] = function(kit, e, p, kini)
	kit:partikel("bara", p + V(0, 14, 0), 16, ATAS, 1.4)
	kit:partikel("asap", p + V(0, 6, 0), 5, ATAS, 1.3)
	return true
end

-- ---------- Cambuk Bara ----------
local RUAS = 17
-- titik cambuk ke-s (0 pangkal, 1 ujung): ayunannya berawal di pangkal dan sampai di ujung belakangan, jadi ujungnya melecut
local function cambuk(f: CFrame, L: number, s: number, umur: number): Vector3
	local w = rampas((umur - s * 0.105) / 0.135)
	local sudut = rad(96 - 104 * w - 14 * sin(pi * s) * (1 - w))
	local jauh = L * s * (0.55 + 0.45 * lunak((umur - 0.02) / 0.16))
	local naik = 1.0 + 7 * sin(pi * math.min(1, s * 1.15)) * (1 - w) - 1.6 * s * w + 0.5 * sin(s * 9 - umur * 30) * (1 - s) * (1 - w)
	return (f * CF(sin(sudut) * jauh, naik, -cos(sudut) * jauh)).Position
end
Gambar["api:silang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local L = a.jarak
	local lepas = lunak((umur - 0.27) / 0.2) -- cambuknya terurai jadi bara dari pangkal
	local ujung = cambuk(f, L, 1, umur)
	local lalu = e.asal + V(0, 1, 0)
	for i = 1, RUAS do
		local s = i / RUAS
		local q = cambuk(f, L, s, umur)
		local d = q - lalu
		local besar = (1.05 - 0.6 * s) * math.clamp(1 - (lepas * 1.6 - s * 0.6), 0, 1)
		if besar > 0.06 and d.Magnitude > 0.05 then
			kit:utuh("ruas", "api_bola", CFrame.lookAt(lalu + d * 0.5, q) * PUTAR(0, 0, i * 1.1), V(besar, besar, d.Magnitude * 0.98))
			if i % 3 == 0 then
				kit:utuh("lidah", "api", CFrame.lookAt(q, q + d) * PUTAR(rad(70), 0, 0) * PUTAR(0, t * 9 + i, 0), V(1.5, 1.35, 1.5) * besar * 1.5, 0.9)
			end
		end
		lalu = q
	end
	-- sapuan: lembar api tipis yang tertinggal di belakang ujungnya
	local sapu = rampas((umur - 0.05) / 0.2)
	if umur < 0.36 then
		local g = L * 0.52
		kit:utuh("tebas", "api_tebas", f * PUTAR(0, rad(-62 + 70 * sapu), 0) * CF(0, 0.6, -L * 0.40) * PUTAR(rad(6), 0, rad(-10)), V(g, 8, g * 1.05), (1 - lunak((umur - 0.2) / 0.16)) * 0.95)
	end
	kit:sembur(e.id .. "ujung", "semburan", CF(ujung), V(1.4, 1.4, 1.4), if umur < 0.3 then 70 else 0, 1)
	kit:sembur(e.id .. "bara", "bara", CFrame.lookAt((e.asal + ujung) / 2, ujung), V(1.5, 1.5, L * 0.8), 60, 1.1)
	if umur > 0.215 and e:sekali("lecut") then
		-- letupan di ujung: titik yang paling sakit
		kit:partikel("kilat", ujung, 1, ATAS, 1.7)
		kit:partikel("ledakan", ujung, 2, ATAS, 1.0)
		kit:partikel("percik", ujung, 24, e.arah, 1.3)
		kit:partikel("gelombang", pijak(kit, ujung) + V(0, 0.6, 0), 1, ATAS, 0.75)
		e.sisa:tambah("cincin", kit.kini, { p = ujung, r = 6.5, arah = ujung - e.asal, rupa = "api_pusar_inti" })
		e.sisa:tambah("api", kit.kini, { p = ujung, r = 5 })
		e.sisa:tambah("lecut", kit.kini, { p = pijak(kit, e.asal + V(e.arah.X, 0, e.arah.Z).Unit * 6), b = pijak(kit, ujung) })
		kit:cahaya(ujung, C.api.cahaya, 4, 34, 0.18)
		kit:bunyi("ledak", ujung, 0.8)
		kit:getar(0.35, ujung)
		kit:jeda(0.045, ujung)
	end
end
Habis["api:silang"] = function()
	return true
end

-- ---------- Angin Naik ----------
Gambar["angin:puncak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r, h = a.r, a.tinggi
	local u = umur - a.tunda
	local bubar = lunak((umur - a.lama + 0.5) / 0.5)
	local buka = kenyal(umur / 0.35) * (1 - bubar)
	alas(kit, "lingkar_angin", p, r * 1.15 * buka, -t * 1.2, 0.9, 0.25)
	alas(kit, "angin_piring", p, r * 1.05 * buka, t * 5, 0.95, 0.4)
	alas(kit, "cahaya_angin", p, r * 1.7 * buka, 0, 0.8, 0.2)
	if u < 0 then
		-- persiapan: udara berputar rapat ke tengah dan daun ikut terkumpul
		local s = umur / a.tunda
		for k = 1, 2 do
			local q = r * (1.5 - 0.9 * s) * (0.7 + 0.3 * k)
			kit:utuh("rok", "angin_pusar", CF(p) * PUTAR(0, t * (14 + 5 * k), 0), V(q, 1.6 + 2.4 * s, q), s)
		end
		kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 2, 0)), V(r * 2.2, r, r * 2.2), 60, 1.2)
		return
	end
	if e:sekali("naik") then
		kit:partikel("gelombang_angin", p + V(0, 0.6, 0), 1, ATAS, r / 5.5)
		kit:partikel("kilat_es", p + V(0, 3, 0), 1, ATAS, 1.1)
		kit:partikel("daun", p + V(0, 1, 0), 22, ATAS, 1.4)
		kit:partikel("debu", p + V(0, 0.8, 0), 10, ATAS, 1.2)
		kit:partikel("gores", p + V(0, 2, 0), 18, ATAS, 1.6)
		kit:bunyi("angin", p, 1)
		kit:getar(0.3, p)
	end
	local naik = rampas(u / 0.35)
	local H = h * naik
	-- dua pasang pita yang melilit naik, berlawanan arah: siluetnya sangkar pita, bukan corong
	kit:utuh("heliks", "angin_tebas", CF(p + V(0, 0.4, 0)) * PUTAR(0, -t * 5.5, 0), V(r * 0.92 * (1 - bubar), H / 5.34, r * 0.92 * (1 - bubar)), 1)
	kit:utuh("heliks", "angin_tebas", CF(p + V(0, 0.4, 0)) * PUTAR(0, -t * 3.6 + 1.6, 0), V(r * 0.62 * (1 - bubar), H / 5.34 * 1.12, r * 0.62 * (1 - bubar)), 0.8)
	-- gelang udara yang terus naik, melebar, lalu hilang di atas
	for i = 1, 5 do
		local v = (u * 0.85 + i / 5) % 1
		local q = r * (0.72 + 0.55 * v * v) * (1 - bubar)
		kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", CF(p + V(0, H * v, 0)) * PUTAR(0.05 * sin(t * 2 + i), -t * (10 - 4 * v) + i * 2, 0.05 * cos(t * 2 + i)), V(q, 3.6 + 2.5 * v, q), math.min(1, v * 6, (1 - v) * 2.2))
	end
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 1, 0)), V(r * 1.3, 0.5, r * 1.3), 40 * (1 - bubar), 2.2)
	kit:sembur(e.id .. "daun", "daun", CF(p + V(0, 1, 0)), V(r * 1.4, 1, r * 1.4), 14 * (1 - bubar), 1.4)
	kit:sembur(e.id .. "awan", "debu", CF(p + V(0, H * 0.96, 0)), V(r * 1.2, 1, r * 1.2), 6 * (1 - bubar), 1.4)
	kit:sembur(e.id .. "debu", "debu", CF(p + V(0, 0.5, 0)), V(r * 1.8, 0.4, r * 1.8), 10 * (1 - bubar), 0.8)
end
Habis["angin:puncak"] = function(kit, e, p)
	kit:partikel("gelombang_angin", p + V(0, 1, 0), 1, ATAS, 0.8)
	kit:partikel("daun", p + V(0, 14, 0), 12, ATAS, 1)
	return true
end

-- ---------- Tebas Ganda ----------
Gambar["angin:silang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local balik = umur >= a.jarak / a.laju
	local arah = if balik then -e.arah else e.arah
	local f = hadap(e.letak, arah)
	local R = a.lebar / 2 * kenyal(umur / 0.16) * (if balik then 1.12 else 0.95)
	local pusat = f * CF(0, R * 0.80, 0)
	local putar = (if balik then -1 else 1) * t * 21
	-- kincir empat sabit yang berputar pada arah terbangnya: dari belakang pemain terlihat penuh, bukan setipis pisau
	for k = 0, 3 do
		local g = pusat * PUTAR(0, 0, putar + k * pi / 2) * CF(0, R * 0.34, 0) * PUTAR(rad(78), 0, 0) * PUTAR(0, rad(52), 0)
		local s = R * (if k % 2 == 0 then 0.80 else 0.66)
		kit:utuh("tebas", "angin_tebas", g, V(s, s * 1.8, s), if k % 2 == 0 then 1 else 0.85)
	end
	kit:utuh("piring", "angin_piring", pusat * PUTAR(rad(90), 0, 0) * PUTAR(0, putar * 0.8, 0), V(R, R * 0.8, R) * 1.02, 0.9)
	kit:utuh("rok", "angin_dua", pusat * PUTAR(rad(90), 0, 0) * PUTAR(0, putar * 1.2, 0), V(R * 0.9, 5, R * 0.9))
	kit:utuh("piring", "angin_pusar", pusat * CF(0, 0, -0.5) * PUTAR(rad(90), 0, 0) * PUTAR(0, putar * 1.5, 0), V(R, R, R) * 0.46, 0.9)
	-- dua pita yang terpilin di belakangnya
	local panjang = math.min(18, a.laju * (if balik then umur - a.jarak / a.laju else umur))
	if panjang > 2 then
		kit:utuh("heliks", "angin_tebas", pusat * PUTAR(rad(90), 0, 0) * PUTAR(0, -putar * 0.6, 0), V(R * 0.86, panjang / 5.34, R * 0.86), 0.85)
	end
	local ekor = pusat * CF(0, 0, 1.2) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "gores", "gores", ekor, V(R * 1.6, 0.5, R * 1.6), 36, 1.8)
	kit:sembur(e.id .. "daun", "daun", ekor, V(R * 1.4, 1, R * 1.4), 12, 1.2)
	kit:sembur(e.id .. "debu", "debu", CF(pijak(kit, e.letak) + V(0, 0.4, 0)), V(R, 0.4, 2), 14, 0.9)
	alas(kit, "cahaya_angin", e.letak, R * 1.5, 0, 0.8)
	alas(kit, "angin_piring", e.letak, R * 1.1, putar * 0.3, 0.6, 0.3)
	if balik and e:sekali("balik") then
		-- titik baliknya kelihatan jelas, supaya lawan sempat menoleh
		local p = e.letak + V(0, 2.8, 0)
		kit:partikel("kilat_es", p, 1, ATAS, 1)
		kit:partikel("gelombang_angin", pijak(kit, p) + V(0, 0.6, 0), 1, ATAS, 0.7)
		kit:partikel("gores", p, 14, arah, 1.2)
		e.sisa:tambah("cincin", kit.kini, { p = p, r = 7, arah = e.arah, rupa = "angin_pusar" })
		kit:bunyi("angin", p, 0.9)
	end
end
Habis["angin:silang"] = function(kit, e, p)
	kit:partikel("gores", p + V(0, 2.5, 0), 10, ATAS, 0.9)
	kit:partikel("daun", p + V(0, 2.5, 0), 6, ATAS, 0.8)
	return true
end

-- ---------- Taring Es ----------
-- barisannya digambar sebagai sisa di arena, karena taringnya bertahan lebih lama dari jurusnya
Gambar["es:puncak"] = function(kit, e, umur, m, t)
	local a = e.angka
	if not e.baris then
		e.baris = e.sisa:tambah("taring", e.mulai, { p = e.asal, arah = V(e.arah.X, 0, e.arah.Z).Unit, laju = a.laju, jauh = a.jarak, lebar = a.lebar, sudah = 0 })
		kit:partikel("gelombang_es", pijak(kit, e.asal) + V(0, 0.5, 0), 1, ATAS, 0.55)
		kit:partikel("debu", pijak(kit, e.asal) + V(0, 0.6, 0), 5, ATAS, 0.8)
	end
	-- kepala yang merambat di bawah tanah: retakan terang dan embun yang terdorong ke depan
	local p = pijak(kit, e.letak)
	kit:utuh("retak", "retak_es", Hiasan.datar(kit, p, 0.2) * PUTAR(0, math.floor(umur * 14) * 1.3, 0), V(3.4, 2.5, 3.4), 0.95)
	alas(kit, "cahaya_es", p, 7, 0, 1, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", hadap(p + V(0, 0.8, 0), e.arah), V(a.lebar, 0.5, 2.5), 26, 0.7)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 1, 0)), V(a.lebar, 0.6, 2.5), 30, 1)
end
Habis["es:puncak"] = function(kit, e, p, kini, sebab)
	if e.baris then
		e.baris.jauh = math.min(e.baris.jauh, V(p.X - e.asal.X, 0, p.Z - e.asal.Z).Magnitude)
	end
	-- taring terakhir paling besar
	e.sisa:tambah("mahkota", kini, { p = pijak(kit, p), r = 4.6, arah = e.arah })
	kit:partikel("kilat_es", p + V(0, 3, 0), 1, ATAS, 1.3)
	kit:partikel("gelombang_es", pijak(kit, p) + V(0, 0.5, 0), 1, ATAS, 0.8)
	kit:partikel("percik_es", p + V(0, 2, 0), 18, ATAS, 1.3)
	kit:partikel("kabut", p + V(0, 1.5, 0), 6, ATAS, 1.1)
	kit:bunyi("pecah", p, 0.8)
	kit:getar(0.35, p)
	return true
end

-- ---------- Sabit Beku ----------
Gambar["es:silang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local w = rampas((umur - 0.02) / 0.24)
	local sudut = rad(78 - 156 * w)
	local pudar = 1 - lunak((umur - 0.27) / 0.18)
	local g = f * PUTAR(rad(7), 0, rad(-13)) * PUTAR(0, sudut, 0)
	local s = a.jarak * 0.33 * (0.7 + 0.3 * w) * (0.55 + 0.45 * pudar)
	-- bilah es tebal di ujung ayunan
	if pudar > 0.05 then
		kit:utuh("sabit", "es_terang", g * CF(0, 0.6, -a.jarak * 0.52) * PUTAR(0, rad(24), rad(-8)), V(s, s * 1.5, s))
		kit:utuh("sabit", "es", g * CF(0, 0.5, -a.jarak * 0.46) * PUTAR(0, rad(38), rad(-8)), V(s, s * 1.2, s) * 0.72)
	end
	-- jejak ayunan di belakangnya
	for k = 1, 3 do
		local q = rad(78 - 156 * rampas((umur - 0.02 - k * 0.03) / 0.24))
		local b = a.jarak * (0.56 - 0.03 * k)
		kit:utuh("tebas", "es_tebas", f * PUTAR(rad(7), 0, rad(-13)) * PUTAR(0, q, 0) * CF(0, 0.55 - 0.1 * k, -a.jarak * 0.32), V(b, 6, b), pudar * (1 - 0.25 * k))
	end
	local mata = (g * CF(0, 0.5, -a.jarak * 0.75)).Position
	if umur < 0.28 then
		kit:sembur(e.id .. "keping", "keping", CF(mata), V(3, 1.5, 3), 80, 1.1)
		kit:sembur(e.id .. "kabut", "kabut", CF(mata), V(3, 1, 3), 34, 0.8)
		kit:sembur(e.id .. "gores", "gores", g * CF(0, 0.5, -a.jarak * 0.6) * PUTAR(0, 0, rad(-90)), V(2, 1, a.jarak * 0.4), 40, 1.2)
	end
	-- embun membekukan tanah mengikuti ayunannya
	for i = 1, 6 do
		if w >= i / 6.5 and e:sekali("beku" .. i) then
			local q = f * PUTAR(0, rad(78 - 156 * (i - 0.5) / 6), 0) * CF(0, 0, -a.jarak * (0.62 + 0.18 * acak(i)))
			local p = pijak(kit, q.Position)
			e.sisa:tambah("tunas", kit.kini, { p = p, r = 1.5 + 0.9 * acak(i + 3), arah = p - e.asal })
			if i % 2 == 0 then
				e.sisa:tambah("bekas", kit.kini, { p = p, r = 5, rupa = "beku", umur = 1.9, lanjut = true })
			end
			kit:partikel("percik_es", p + V(0, 1, 0), 3, ATAS, 0.8)
		end
	end
	alas(kit, "cahaya_es", mata, 8, 0, pudar, 0.3)
end
Habis["es:silang"] = function()
	return true
end

-- ---------- Kabut Panas: api yang padam jadi uap ----------
Gambar["A.ledakan|api+es"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.r
	local bubar = lunak((umur - a.lama + 0.8) / 0.8)
	if umur > 0.12 and e:sekali("desis") then
		kit:partikel("uap", p + V(0, 3, 0), 14, ATAS, 1.5)
		kit:partikel("kilat", p + V(0, 3, 0), 1, ATAS, 2)
		kit:partikel("gelombang_es", p + V(0, 0.6, 0), 1, ATAS, r / 7)
		kit:partikel("percik_es", p + V(0, 2, 0), 22, ATAS, 1.5)
		kit:partikel("bara", p + V(0, 2, 0), 20, ATAS, 1.4)
		e.sisa:tambah("tiang", kit.kini, { p = p, r = r * 0.62, uap = true })
		kit:bunyi("pecah", p, 0.8)
		kit:bunyi("api", p, 0.9)
		kit:getar(0.6, p)
		kit:jeda(0.06, p)
	end
	local buka = rampas(umur / 0.6) * (1 - 0.3 * bubar)
	-- bara masih menyala di bawah uapnya dan berdenyut
	local denyut = 0.75 + 0.25 * sin(t * 4)
	alas(kit, "gosong", p, r * 1.05 * buka, e.id, 0.95 * (1 - bubar), 0.12)
	alas(kit, "cahaya_api", p, r * 1.4 * buka, 0, denyut * (1 - bubar), 0.3)
	alas(kit, "busa_tanah", p, r * 1.1 * buka, t * 0.9, 0.7 * (1 - bubar), 0.45)
	-- kubah uap: tirai bergulung di tepinya dan gumpalan tebal di dalam
	for i = 1, 3 do
		local q = r * (0.62 + 0.24 * i) * buka
		kit:utuh("rok", "uap_pusar", CF(p + V(0, 0.4 + 1.6 * (3 - i), 0)) * PUTAR(0, t * (1.6 - 0.9 * i) + i * 2, 0), V(q, r * (0.62 - 0.10 * i), q), 0.85 * (1 - bubar))
	end
	kit:sembur(e.id .. "uap", "uap", CF(p + V(0, 2.6, 0)), V(r * 1.45, 1.2, r * 1.45), 26 * (1 - bubar), 1.25)
	kit:sembur(e.id .. "uap2", "uap", CF(p + V(0, 7.5, 0)), V(r, 2, r), 9 * (1 - bubar), 1.5)
	-- semburan geiser bergantian tempat
	for i = 1, 3 do
		local siklus = umur / 1.15 + i / 3
		local ke, u = math.floor(siklus), siklus % 1
		if umur > 0.5 and bubar < 0.4 then
			local w, d = (ke * 3 + i) * 2.39996 + e.id, r * (0.25 + 0.55 * acak(ke * 5 + i))
			local q = pijak(kit, p + V(cos(w) * d, 0, sin(w) * d))
			local h = 15 * sin(pi * math.min(1, u * 1.25)) ^ 0.6
			if u < 0.8 then
				kit:utuh("tiang", "uap", CF(q) * PUTAR(0, t * 7 + i, 0), V(1.7 + 1.6 * u, h / 6, 1.7 + 1.6 * u), 1 - lunak((u - 0.45) / 0.35))
			end
			if e:sekali("geiser" .. i .. "_" .. ke) then
				kit:partikel("uap", q + V(0, 2, 0), 3, ATAS, 0.9)
				kit:partikel("percik", q + V(0, 1, 0), 6, ATAS, 0.9)
				kit:partikel("gelombang", q + V(0, 0.5, 0), 1, ATAS, 0.35)
				kit:bunyi("kena", q, 0.35)
			end
		end
	end
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 1, 0)), V(r * 1.4, 0.5, r * 1.4), 14 * (1 - bubar), 1.2)
end
Habis["A.ledakan|api+es"] = function(kit, e, p)
	kit:partikel("uap", p + V(0, 5, 0), 8, ATAS, 1.6)
	return true
end

-- ---------- Air Bah: dinding yang meleleh jadi ombak ----------
Gambar["A.sapuan|es+api"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(pijak(kit, e.letak), e.arah)
	local jauh = V(e.letak.X - e.asal.X, 0, e.letak.Z - e.asal.Z).Magnitude
	local sisa = 1 - lunak((umur - a.lama + 0.22) / 0.3)
	local tumbuh = rampas(umur / 0.4)
	local w, h = a.lebar / 2 * (0.72 + 0.28 * tumbuh), a.tinggi * (0.45 + 0.75 * tumbuh) * (0.35 + 0.65 * sisa)
	local ayun = 0.05 * sin(t * 6)
	-- satu badan air yang utuh: pucuknya menjungkit, lalu dua gulungan kecil di kiri dan kanan yang naik turun bergantian
	kit:utuh("ombak", "air", f * PUTAR(ayun, 0, 0), V(w, h * 1.12, h * 1.15))
	for s = -1, 1, 2 do
		local naik = 0.46 + 0.10 * sin(t * 5 + s * 1.7)
		kit:utuh("ombak", "air", f * CF(s * w * 0.70, 0, h * (-0.22 + 0.08 * sin(t * 4 + s))) * PUTAR(0, rad(-13 * s), 0), V(w * 0.46, h * naik * 1.1, h * 0.95))
	end
	-- buih pecah yang tertinggal rata di lantai
	alas(kit, "busa_tanah", (f * CF(0, 0, h * 2.2)).Position, w * 0.95, t * 0.5, 0.8 * sisa, 0.15)
	-- bongkah dinding yang belum meleleh ikut terdorong di muka ombak
	for i = 1, 7 do
		local x = (i - 4) / 4 * w * 0.86
		local q = f * CF(x, h * (0.30 + 0.20 * sin(t * 7 + i * 2)), -h * (0.62 + 0.18 * acak(i))) * PUTAR(t * (3 + acak(i)) + i, i, t * 2)
		local b = (0.75 + 0.6 * acak(i + 4)) * sisa
		kit:utuh("kristal", if i % 2 == 0 then "es" else "es_terang", q * CF(0, -b, 0), V(b, b * 0.8, b))
	end
	local pucuk = f * CF(0, h * 0.98, -h * 0.34)
	kit:sembur(e.id .. "buih", "busa", pucuk, V(w * 1.4, 0.6, 1.5), 46 * sisa, 1.25)
	kit:sembur(e.id .. "kaki", "busa", f * CF(0, 0.8, h * 1.6), V(w * 1.5, 0.5, 4), 40 * sisa, 1.5)
	kit:sembur(e.id .. "tetes", "tetes", pucuk, V(w * 1.5, 0.8, 2), 64 * sisa, 1.5)
	kit:sembur(e.id .. "kabut", "kabut", f * CF(0, h * 0.5, h), V(w * 1.6, 2, 3), 9 * sisa, 1)
	alas(kit, "cahaya_es", f.Position, w * 1.3, 0, 0.8, 0.25)
	if e:tiap("basah", kit.kini, 0.1) then
		e.sisa:tambah("genang", kit.kini, { p = f.Position, r = w * 0.78, putaran = jauh })
	end
end
Habis["A.sapuan|es+api"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, p), e.arah)
	for i = -2, 2 do
		local q = (f * CF(i * e.angka.lebar * 0.2, 1.5, 0)).Position
		kit:partikel("tetes", q, 16, e.arah + V(0, 1.4, 0), 1.6)
		kit:partikel("busa", q, 6, ATAS, 1.6)
	end
	kit:partikel("gelombang_es", f.Position + V(0, 0.6, 0), 1, ATAS, 1.6)
	e.sisa:tambah("cincin", kini, { p = f.Position + V(0, 0.4, 0), r = 14, arah = ATAS, rupa = "busa_pusar" })
	kit:bunyi("pecah", p, 0.8)
	kit:getar(0.6, p)
	return true
end

-- ---------- Slash Serpihan: dinding es pecah dan terbang ----------
Gambar["A.sapuan|es+angin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local u = umur
	if e:sekali("pecah") then
		for i = -1, 1 do
			local q = (f * CF(i * 6, 1, 0)).Position
			kit:partikel("percik_es", q, 14, e.arah, 1.5)
			kit:partikel("keping", q, 14, e.arah, 1.4)
			kit:partikel("kabut", q, 4, e.arah, 1.2)
		end
		kit:partikel("kilat_es", e.asal + V(0, 1.5, 0), 1, ATAS, 2.6)
		kit:partikel("gelombang_es", pijak(kit, e.asal) + V(0, 0.6, 0), 1, ATAS, 1.3)
		e.sisa:tambah("cincin", kit.kini, { p = e.asal + V(0, 1.5, 0), r = 13, arah = e.arah, rupa = "es_pusar" })
		kit:cahaya(e.asal + e.arah * 6, C.es.cahaya, 6, 60, 0.25)
		kit:jeda(0.05, e.asal)
		kit:bunyi("pecah", e.asal, 1)
		kit:bunyi("angin", e.asal, 0.8)
		kit:getar(0.55, e.asal)
	end
	local pudar = 1 - lunak((umur - a.lama + 0.18) / 0.18)
	-- bongkah kristal dindingnya sendiri yang terlempar, masing-masing dari tempatnya berdiri, diikuti serpihan kecil
	for i = 1, 32 do
		local besarnya = i <= 11
		local sisi, tinggi = if besarnya then (i - 6) / 5 else acak(i) * 2 - 1, acak(i + 40)
		local sudut = rad(a.sudut * 0.95) * (sisi * 0.8 + 0.2 * (acak(i + 9) * 2 - 1))
		local jauh = a.laju * (if besarnya then 0.80 + 0.12 * acak(i) else 0.70 + 0.46 * acak(i + 17)) * u
		if jauh < a.jarak * 1.08 then
			local p = f * CF(sisi * 9 * math.max(0, 1 - u * 1.2) + sin(sudut) * jauh, (tinggi - 0.3) * 8 * (1 - 0.45 * u) - 3.5 * u * u, -cos(sudut) * jauh)
			local arah = (f * PUTAR(0, -sudut, 0)).LookVector + V(0, -0.10, 0)
			local cf = CFrame.lookAt(p.Position, p.Position + arah)
			local rupa = if i % 3 == 0 then "es_terang" else "es"
			if besarnya then
				-- ujungnya di depan, berputar pada panjangnya seperti anak panah
				local b = (2.1 + 0.9 * acak(i + 2)) * pudar
				kit:utuh("kristal", rupa, cf * PUTAR(-pi / 2, 0, 0) * PUTAR(0, u * 13 + i, 0) * CF(0, -1.4 * b, 0), V(b * 0.95, b * 1.05, b * 0.95))
			else
				local b = (1.3 + 1.7 * acak(i + 2) ^ 2) * pudar
				kit:utuh("serpih", rupa, cf * PUTAR(-pi / 2, 0, 0) * PUTAR(0, u * 16 + i, 0), V(b, b * 1.9, b))
			end
		end
	end
	-- tekanan anginnya: tebasan lebar yang mendorong semuanya
	local muka = math.min(a.jarak, a.laju * u)
	for k = -1, 1 do
		local s = muka * 0.30 + 6
		kit:utuh("tebas", if k == 0 then "angin_tebas" else "es_tebas", f * PUTAR(0, rad(-22 * k), 0) * CF(0, 0.2, -muka + s * 0.6) * PUTAR(rad(38), 0, rad(22 * k)), V(s, s * 1.5, s), pudar * (if k == 0 then 1 else 0.85))
	end
	-- punggung es yang menyembul di bawah tebasannya: ombak kristal lengkung yang ikut maju, paling tinggi di tengah
	for i = 1, 13 do
		local v = (i - 7) / 6
		local w = rad(a.sudut * 0.92) * v
		for k = 1, 2 do
			local r = muka - 1.5 - 4.2 * (k - 1)
			if r > 2 then
				local d = (f * PUTAR(0, -w, 0)).LookVector
				local q = pijak(kit, e.asal + d * r)
				local h = (8.6 - 4.2 * v * v) * (if k == 1 then 1 else 0.62) * (0.82 + 0.3 * acak(i + k * 5)) * kenyal(u / 0.16) * pudar
				local l = 1.35 + 0.5 * acak(i + 3)
				kit:utuh("kristal", if (i + k) % 3 == 0 then "es_terang" else "es", CFrame.lookAt(q - V(0, 0.6, 0), q - V(0, 0.6, 0) + d) * PUTAR(rad(-38 - 8 * acak(i)), 0, rad(9) * (acak(i + 8) - 0.5)), V(l, h / 2.95, l))
			end
		end
	end
	local depan = f * CF(0, 0, -muka * 0.8) * PUTAR(rad(-90), 0, 0)
	kit:sembur(e.id .. "keping", "keping", depan, V(muka * 0.9 + 3, 2, 4), 60 * pudar, 1.3)
	kit:sembur(e.id .. "gores", "gores", depan, V(muka * 0.9 + 3, 1, 4), 40 * pudar, 2)
	kit:sembur(e.id .. "kabut", "kabut", CF(pijak(kit, (f * CF(0, 0, -muka * 0.6)).Position) + V(0, 1, 0)), V(muka * 0.7 + 3, 0.6, muka * 0.5 + 2), 18 * pudar, 1)
	if e:tiap("embun", kit.kini, 0.12) then
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, (f * CF(0, 0, -muka)).Position), r = 5 + muka * 0.24, rupa = "beku", umur = 2.4, lanjut = true })
	end
end
Habis["A.sapuan|es+angin"] = function(kit, e, p, kini)
	-- sebagian menancap di tanah
	e.sisa:tambah("tancap", kini, { p = e.asal, arah = e.arah, sudut = e.angka.sudut, r = e.angka.jarak })
	return true
end

-- ---------- Roda Api ----------
local function rodaApi(kit, e, umur, m, t)
	local a = e.angka
	-- digambar lebih besar daripada jari-jari kenanya, dan jalannya berkelok supaya jari-jari rodanya kelihatan dari belakang
	local r = a.r * 1.4 * kenyal(umur / 0.3)
	local f = hadap(V(e.letak.X, e.letak.Y - a.r + r, e.letak.Z), e.arah) * PUTAR(0, 0.62 * sin(umur * 7), 0.30 * sin(umur * 7 + 0.9))
	local guling = -umur * a.laju / a.r
	-- condong saat membelok
	local d = V(e.arah.X, 0, e.arah.Z).Unit
	local lalu = e.arahLalu or d
	e.arahLalu = lalu:Lerp(d, 0.12)
	local belok = lalu.X * d.Z - lalu.Z * d.X
	local g = f * PUTAR(0, 0, math.clamp(-belok * 3, -0.5, 0.5))
	kit:utuh("roda", "api_bola", g * PUTAR(guling, 0, 0), V(r * 1.7, r, r))
	kit:utuh("piring", "api_pusar_inti", g * PUTAR(guling * 1.3, 0, 0) * PUTAR(0, 0, rad(90)), V(r * 0.92, 1.4, r * 0.92), 0.95)
	-- lidah api di pelek, terlempar ke belakang oleh putarannya
	for i = 1, 9 do
		local w = guling + i * 0.698
		local q = g * CF(0, sin(-w) * r * 0.93, cos(-w) * r * 0.93)
		local luar = g:VectorToWorldSpace(V(0, sin(-w), cos(-w)))
		local ekor = (luar + (-e.arah) * 0.9 + V(0, 0.15, 0)).Unit
		local b = r * (0.42 + 0.14 * acak(i))
		q *= CF((if i % 2 == 0 then 0.2 else -0.2) * r, 0, 0)
		ekor = (ekor + g.RightVector * (if i % 2 == 0 then 0.55 else -0.55)).Unit -- bergantian ke kiri dan kanan: ekornya terbelah
		kit:utuh("lidah", "api", CFrame.lookAt(q.Position, q.Position + ekor) * PUTAR(rad(-90), 0, 0) * PUTAR(0, t * 8 + i, 0), V(b * 1.2, b * 1.15, b * 1.2), 0.95)
	end
	for s = -1, 1, 2 do
		kit:utuh("rok", "api_pusar", g * CF(s * 0.5, 0, 0) * PUTAR(0, 0, rad(-90 * s)) * PUTAR(0, t * 12, 0), V(r * 1.18, 2.2, r * 1.18), 0.7)
	end
	local tanah = pijak(kit, e.letak)
	local belakang = hadap(tanah + V(0, 0.8, 0), -e.arah) * CF(0, 0, -r * 0.7) * PUTAR(rad(-58), 0, 0)
	kit:sembur(e.id .. "percik", "percik", belakang, V(1.4, 0.4, 1), 40, 0.9)
	kit:sembur(e.id .. "api", "semburan", f * CF(0, 0, r * 0.8) * PUTAR(rad(90), 0, 0), V(1.2, 0.5, r * 1.4), 36, 1.4)
	kit:sembur(e.id .. "bara", "bara", CF(e.letak), V(2, r * 1.6, r * 1.6), 22, 1.2)
	kit:sembur(e.id .. "kobar", "kobar", hadap(tanah + V(0, 1.8, 0), e.arah) * CF(0, 0, 7), V(1.6, 0.4, 12), 14, 0.6)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, 0, r) * PUTAR(rad(90), 0, 0), V(r * 1.6, 0.4, r * 1.6), 16, 1.2)
	if e:tiap("jejak", kit.kini, 0.07) then
		e.sisa:tambah("bekas", kit.kini, { p = tanah, r = 3, rupa = "gosong", umur = 2.2, lanjut = true })
	end
	alas(kit, "cahaya_api", tanah, r * 2.6, 0, 1, 0.3)
end

-- ---------- Kipas Salju ----------
local function kipasSalju(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local pudar = 1 - lunak((umur - a.lama + 0.2) / 0.2)
	if e:sekali("hembus") then
		kit:partikel("gelombang_es", e.asal + e.arah * 2, 1, e.arah, 0.7)
		kit:partikel("kabut", e.asal + e.arah * 3, 8, e.arah, 1)
		kit:partikel("keping", e.asal + e.arah * 2, 22, e.arah, 1.3)
		kit:bunyi("angin", e.asal, 1)
		kit:getar(0.3, e.asal)
	end
	-- dua lapis bilah salju yang membuka: lapis kedua menyusul di sela-selanya
	for lapis = 1, 2 do
		local n = if lapis == 1 then 9 else 8
		local u = umur - (lapis - 1) * 0.09
		if u > 0 then
			for i = 1, n do
				local k = (i - (n + 1) / 2) / ((n - 1) / 2)
				local w = -rad(a.sudut * 0.9) * k * rampas(u / 0.16)
				local jauh = math.min(a.jarak * (1 - 0.06 * k * k), a.laju * u * (1 - 0.05 * lapis))
				local b = (2.3 + 0.8 * acak(i + lapis * 10)) * kenyal(u / 0.2) * pudar
				local q = f * PUTAR(0, w, 0) * CF(0, 0.3 + 0.9 * sin(i * 2 + lapis) + 0.6 * (lapis - 1), -jauh)
				kit:utuh("sabit", if (i + lapis) % 2 == 0 then "es_terang" else "es", q * PUTAR(rad(20 * sin(i)), u * 26 + i, rad(24 * k)), V(b, b * 1.6, b))
			end
		end
	end
	local muka = math.min(a.jarak, a.laju * umur)
	-- pita salju di antara bilahnya
	for i = -2, 2 do
		local s = 3.4 + muka * 0.19
		kit:utuh("tebas", if i % 2 == 0 then "es_tebas" else "angin_tebas", f * PUTAR(0, rad(-i * a.sudut * 0.42), 0) * CF(0, 0.2 + 0.2 * math.abs(i), -muka + s * 0.6) * PUTAR(rad(44), 0, rad(16 * i)), V(s, s * 1.5, s), pudar * 0.95)
	end
	local tengah = f * CF(0, 0, -muka * 0.75) * PUTAR(rad(-90), 0, 0)
	kit:sembur(e.id .. "kabut", "kabut", tengah, V(muka * 1.1 + 2, 1, 3), 34 * pudar, 1.1)
	kit:sembur(e.id .. "keping", "keping", tengah, V(muka * 1.1 + 2, 1, 4), 60 * pudar, 1.1)
	kit:sembur(e.id .. "gores", "gores", tengah, V(muka * 1.1 + 2, 1, 4), 34 * pudar, 1.7)
	if e:tiap("embun", kit.kini, 0.13) then
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, (f * CF(0, 0, -muka)).Position), r = 5 + muka * 0.26, rupa = "beku", umur = 2.2, lanjut = true })
	end
end

-- ---------- Gapura Kobar: dua tiang api dan lengkungnya, dengan pusaran angin di tengah ----------
local function gapura(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.letak, e.arah)
	local bubar = lunak((umur - a.lama + 0.4) / 0.4)
	local tumbuh = kenyal(umur / 0.45) * (1 - bubar)
	local w = a.lebar / 2
	local tiangnya = a.tinggi * 0.9
	if e:sekali("bangun") then
		for s = -1, 1, 2 do
			local q = pijak(kit, (f * CF(s * w * 0.86, 0, 0)).Position)
			kit:partikel("ledakan", q + V(0, 2, 0), 1, ATAS, 0.9)
			kit:partikel("percik", q + V(0, 2, 0), 12, ATAS, 1.2)
			kit:partikel("gelombang", q + V(0, 0.5, 0), 1, ATAS, 0.6)
		end
		kit:bunyi("ledak", e.letak, 0.7)
		kit:getar(0.35, e.letak)
	end
	for s = -1, 1, 2 do
		local q = pijak(kit, (f * CF(s * w * 0.86, 0, 0)).Position)
		kit:utuh("tiang", "api_inti", CF(q) * PUTAR(0, -s * t * 7, 0), V(1.5, tiangnya / 6 * 0.9 * tumbuh, 1.5))
		kit:utuh("tiang", "api", CF(q) * PUTAR(0, -s * t * 4.5 + 1, 0), V(2.5, tiangnya / 6 * 1.05 * tumbuh, 2.5), 0.95)
		alas(kit, "cahaya_api", q, 7 * tumbuh, 0, 1, 0.3)
	end
	-- lengkungnya menjalar dari dua sisi dan bertemu di puncak
	local n = 13
	for i = 1, n do
		local u = (i - 0.5) / n
		local sampai = kenyal((umur - 0.18 - 0.35 * (0.5 - math.abs(u - 0.5))) / 0.3) * (1 - bubar)
		if sampai > 0.05 then
			local w0 = pi * u
			local q = f * CF(-cos(w0) * w * 0.86, tiangnya * 0.72 + sin(w0) * a.tinggi * 0.62, 0)
			local miring = PUTAR(0, 0, (w0 - pi / 2) * -0.75 + 0.15 * sin(t * 4 + i))
			local s = (3.6 + 1.5 * acak(i)) * sampai
			Hiasan.api(kit, q * miring * CF(0, -s * 0.25, 0), s, t, i)
		end
	end
	-- pusaran di tengah gapura: siapa yang lewat jadi gesit
	local r = w * 0.74 * tumbuh
	local tengah = f * CF(0, r * 0.98, 0) * PUTAR(rad(90), 0, 0)
	kit:utuh("piring", "angin_piring", tengah * PUTAR(0, t * 3.2, 0), V(r, r * 0.4, r), 0.75)
	kit:utuh("piring", "api_pusar", tengah * PUTAR(0, -t * 5, 0), V(r, r * 0.4, r) * 0.72, 0.55)
	-- garis api rendah di antara tiangnya
	for i = 1, 7 do
		local q = pijak(kit, (f * CF((i - 4) / 4 * w * 0.8, 0, 0)).Position)
		Hiasan.api(kit, CF(q), (2.0 + 1.1 * acak(i + 30)) * tumbuh, t, i + 30)
	end
	kit:sembur(e.id .. "kobar", "kobar", f * CF(0, 2, 0), V(a.lebar * 0.85, 0.5, 1), 18 * (1 - bubar), 0.9)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, a.tinggi * 0.6, 0), V(a.lebar, a.tinggi, 1.5), 26, 1.2)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, r, 0) * PUTAR(rad(-90), 0, 0), V(r, 1, r), 12, 0.9)
	alas(kit, "gosong", e.letak, w * 0.9, e.id, 0.9)
end

-- ---------- Cermin Suhu: lempeng es bening yang bingkainya terbakar ----------
local function cermin(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.letak, e.arah)
	local bubar = lunak((umur - a.lama + 0.4) / 0.4)
	local n = 5
	for i = 1, n do
		local x = (i - (n + 1) / 2) / n * a.lebar
		local naik = kenyal((umur - 0.06 * math.abs(i - 3)) / 0.32) * (1 - bubar)
		local q = pijak(kit, (f * CF(x, 0, 0.5 * math.abs(i - 3))).Position)
		local h = a.tinggi * (1.12 - 0.13 * math.abs(i - 3)) / 2.95
		if naik > 0.05 then
			-- lempeng lebar dan tipis, sedikit melengkung mengelilingi pemiliknya
			local cf = CF(q - V(0, 0.4, 0)) * f.Rotation * PUTAR(0, rad(-7 * (i - 3)), 0)
			kit:utuh("kristal", if i % 2 == 1 then "es_terang" else "es", cf, V(a.lebar / n * 0.62, h * naik, 0.62))
			kit:utuh("gugus", "es", cf * CF(0, -0.2, 0.9) * PUTAR(0, i, 0), V(1.5, 1.9 * naik, 1.5))
			-- api merambat di kedua tepinya dan di pucuknya
			for s = -1, 1, 2 do
				Hiasan.api(kit, cf * CF(s * a.lebar / n * 0.46, 0.4, -0.4) * PUTAR(0, 0, rad(-6 * s)), (4.4 + 1.6 * acak(i * 2 + s)) * naik, t, i * 2 + s)
			end
			Hiasan.api(kit, cf * CF(0, h * 2.55 * naik, 0), 2.6 * naik, t, i + 20)
		end
	end
	-- pantulan yang menyapu dari ujung ke ujung
	local u = (umur * 0.55) % 1
	local kilap = (f * CF((u - 0.5) * a.lebar, a.tinggi * 0.5, -0.9)).Position
	kit:sembur(e.id .. "kilap", "kerlip", CF(kilap), V(1, a.tinggi * 0.7, 0.4), 16 * (1 - bubar), 1)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, 3, 0), V(a.lebar, 5, 1), 22, 1.1)
	kit:sembur(e.id .. "kabut", "kabut", f * CF(0, 0.8, 1), V(a.lebar, 0.6, 2), 12 * (1 - bubar), 0.8)
	alas(kit, "beku", e.letak, a.lebar * 0.5, e.id, 0.9, 0.12)
	alas(kit, "cahaya_api", e.letak, a.lebar * 0.62, 0, 0.6, 0.25)
end

-- ---------- Tirai Salju: tirai angin bersalju yang berkibar ----------
local function tiraiSalju(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.letak, e.arah)
	local bubar = lunak((umur - a.lama + 0.4) / 0.4)
	local buka = kenyal(umur / 0.4) * (1 - bubar)
	-- tiga lapis kain yang bergeser berlawanan, terbuka dari tengah
	for k = 1, 3 do
		local geser = (if k == 2 then -1 else 1) * 1.6 * sin(t * (0.9 + 0.2 * k) + k)
		local q = pijak(kit, f.Position)
		kit:utuh("tirai", if k == 2 then "angin_tirai" else "tirai_salju", CF(q) * f.Rotation * CF(geser, 0, (k - 2) * 1.2) * PUTAR(rad(5 * sin(t * 1.7 + k)), if k == 2 then pi else 0, 0), V(a.lebar / 2.35 * 1.12 * buka, a.tinggi * (1.2 - 0.12 * k), 1.5), 1 - 0.14 * k)
	end
	-- dua pusaran kecil yang menggulung ujung-ujungnya
	for s = -1, 1, 2 do
		local q = pijak(kit, (f * CF(s * a.lebar * 0.5 * buka, 0, 0)).Position)
		kit:utuh("heliks", "es_tebas", CF(q) * PUTAR(0, s * t * 6, 0), V(1.9, a.tinggi / 5.3 * 1.05 * buka, 1.9), 0.95)
		kit:utuh("rok", "angin_pusar", CF(q) * PUTAR(0, s * t * 10, 0), V(3.2, 3, 3.2) * buka, 0.8)
	end
	for i = 1, 9 do
		local q = pijak(kit, (f * CF((i - 5) / 4.5 * a.lebar * 0.48, 0, 0.6 * (acak(i) - 0.5))).Position)
		local s = (1.0 + 0.9 * acak(i + 3)) * kenyal((umur - 0.05 * i) / 0.3) * (1 - bubar)
		if s > 0.1 then
			kit:utuh("gugus", if i % 2 == 0 then "es" else "es_terang", CF(q - V(0, 0.2, 0)) * PUTAR(0, i * 2, 0), V(s, s * 1.3, s))
		end
	end
	local atas = f * CF(0, a.tinggi * 0.98, 0) * PUTAR(pi, 0, 0)
	kit:sembur(e.id .. "salju", "keping", atas, V(a.lebar, 0.6, 2.5), 60 * (1 - bubar), 1.1)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, a.tinggi * 0.5, 0) * PUTAR(0, 0, rad(90)), V(a.tinggi * 0.8, 1, 2), 22, 1.6)
	kit:sembur(e.id .. "kabut", "kabut", f * CF(0, 0.8, 0), V(a.lebar, 0.6, 3), 18 * (1 - bubar), 1)
	alas(kit, "beku", e.letak, a.lebar * 0.55, e.id, 0.95)
	alas(kit, "cahaya_es", e.letak, a.lebar * 0.66, 0, 0.8, 0.25)
end

-- ---------- Sayap Bara: sepasang sayap api yang mengepak ----------
local function sayapBara(kit, e, umur, m, t)
	local f = hadap(e.letak, e.arah)
	local buka = kenyal(umur / 0.4) * (1 - lunak((umur - e.angka.lama + 0.3) / 0.3))
	local kepak = sin(t * 7.5)
	for s = -1, 1, 2 do
		-- pangkal sayap di punggung; seluruh sayap ikut naik turun, ujungnya menyusul
		local bahu = f * CF(s * 0.5, 1.0, 0.7) * PUTAR(0, s * rad(14), 0) * PUTAR(0, 0, s * (0.35 + 0.42 * kepak))
		for k = 1, 6 do
			local u = (k - 1) / 5
			local susul = 0.30 * sin(t * 7.5 - 0.9 * u - 0.5)
			-- bulu dari yang terpanjang di atas sampai yang pendek di bawah
			local sudut = 1.18 - 1.75 * u + susul
			local l = (6.6 - 3.4 * u) * buka
			local cf = bahu * CF(s * (0.5 + 0.5 * u), 0, 0.12 * k) * PUTAR(0, 0, -s * (pi / 2 - sudut * 0.62)) * PUTAR(0, t * 3 + k, 0)
			kit:utuh("lidah", if k % 2 == 0 then "api_inti" else "api", cf, V(l * 0.42, l / 2.4, l * 0.42), 1)
		end
		kit:utuh("tebas", "api_tebas", bahu * CF(s * 3.0 * buka, 0.9, 0.4) * PUTAR(rad(-90), 0, 0) * PUTAR(0, -s * 0.5, 0), V(3.6, 5, 3.4) * buka, 0.9)
		kit:sembur(e.id .. "bulu" .. s, "bara", bahu * CF(s * 3, 0.5, 0.5), V(4, 1.5, 1), 16, 1)
	end
	local ekor = f * CF(0, -1.2, 1.2) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "api", "semburan", ekor, V(1.2, 0.4, 1.2), 26, 0.9)
	kit:sembur(e.id .. "gores", "gores", ekor, V(5, 0.4, 2), 14, 1)
	kit:utuh("rok", "api_pusar", f * CF(0, -2.8, 0) * PUTAR(pi, t * 12, 0), V(1.8, 3, 1.8) * buka, 0.8)
	alas(kit, "cahaya_api", e.letak, 7, 0, 0.8, 0.3)
end

-- ---------- Langkah Kontras: kaki kiri membakar, kaki kanan membekukan ----------
local function kontras(kit, e, umur, m, t)
	local f = hadap(e.letak, e.arah)
	local ekor = f * CF(0, 0, 0.8) * PUTAR(rad(90), 0, 0)
	kit:utuh("tebas", "api_tebas", f * CF(-1.0, 0.2, -0.6) * PUTAR(0, rad(38), rad(70)), V(3.2, 5, 3.6), 0.95)
	kit:utuh("tebas", "es_tebas", f * CF(1.0, 0.2, -0.6) * PUTAR(0, rad(-38), rad(-70)), V(3.2, 5, 3.6), 0.95)
	for i = 1, 3 do
		kit:utuh("lidah", "api", f * CF(-1.1 - 0.2 * i, -1.6 + 0.9 * i, 0.5 + 0.7 * i) * PUTAR(rad(76), 0, 0) * PUTAR(0, t * 9 + i, 0), V(1.5, 1.7, 1.5) * (1.15 - 0.15 * i))
		kit:utuh("taring", if i == 2 then "es_terang" else "es", f * CF(1.1 + 0.2 * i, -1.6 + 0.9 * i, 0.4 + 0.7 * i) * PUTAR(rad(82), 0, 0), V(0.75, 1.0, 0.75) * (1.15 - 0.15 * i))
	end
	kit:sembur(e.id .. "api", "semburan", ekor * CF(-1.3, 0, 0), V(0.8, 0.4, 2.6), 34, 1)
	kit:sembur(e.id .. "bara", "bara", ekor * CF(-1.3, 0, 0), V(0.8, 0.4, 2.6), 18, 1)
	kit:sembur(e.id .. "keping", "keping", ekor * CF(1.3, 0, 0), V(0.8, 0.4, 2.6), 30, 1)
	kit:sembur(e.id .. "kabut", "kabut", ekor * CF(1.3, 0, 0), V(0.8, 0.4, 2), 16, 0.7)
	if e:tiap("jejak", kit.kini, 0.055) then
		local kiri, kanan = pijak(kit, (f * CF(-2.2, 0, 0)).Position), pijak(kit, (f * CF(2.2, 0, 0)).Position)
		e.sisa:tambah("bekas", kit.kini, { p = kiri, r = 2.4, rupa = "gosong", umur = 2.2, lanjut = true })
		e.sisa:tambah("bekas", kit.kini, { p = kanan, r = 2.6, rupa = "beku", umur = 2.2, lanjut = true })
		e.sisa:tambah("tunas", kit.kini, { p = kanan, r = 1.5 + 0.8 * acak(umur * 90), arah = e.arah })
		kit:partikel("kobar", kiri + V(0, 1.8, 0), 1, ATAS, 0.75)
	end
end

-- ---------- Luncur Angin: papan es di atas gulungan angin ----------
local function luncur(kit, e, umur, m, t)
	local f = hadap(e.letak, e.arah)
	local buka = kenyal(umur / 0.3) * (1 - lunak((umur - e.angka.lama + 0.25) / 0.25))
	local oleng = f * CF(0, -2.9, 0) * PUTAR(rad(6 * sin(t * 4)), 0, rad(9 * sin(t * 2.7)))
	-- papannya bilah es panjang, ujungnya terangkat
	kit:utuh("tombak", "es_terang", oleng * CF(0, 0, -0.4), V(3.4, 0.9, 2.5) * buka)
	kit:utuh("sabit", "es", oleng * CF(0, 0.1, 1.6), V(2.5, 3.4, 2.7) * buka)
	-- ombak angin yang terbelah di kiri dan kanan
	for s = -1, 1, 2 do
		for k = 1, 2 do
			local b = (3.6 + 1.3 * k) * buka
			kit:utuh("tebas", if k == 1 then "es_tebas" else "angin_tebas", oleng * CF(s * (1.3 + 0.7 * k), 0.4 * k, 1.2 + 1.5 * k) * PUTAR(0, s * rad(-46), s * rad(52 + 9 * sin(t * 6 + k))), V(b * 0.7, b * 1.3, b), 1 - 0.2 * k)
		end
	end
	local panjang = math.min(13, 4 + umur * 14) * buka
	kit:utuh("heliks", "angin_tebas", oleng * CF(0, 0.6, 1.5) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 9, 0), V(2.4, panjang / 5.34, 2.4), 0.9)
	local ekor = oleng * CF(0, 0, 2) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "keping", "keping", ekor, V(5, 0.4, 1.5), 44, 1.1)
	kit:sembur(e.id .. "kabut", "kabut", ekor, V(4, 0.4, 1), 20, 0.9)
	kit:sembur(e.id .. "gores", "gores", ekor, V(5, 0.4, 3), 24, 1.5)
	if e:tiap("jejak", kit.kini, 0.08) and e.letak.Y - pijak(kit, e.letak).Y < 9 then
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, e.letak), r = 3.2, rupa = "beku", umur = 1.8, lanjut = true })
	end
	alas(kit, "cahaya_es", e.letak, 7, 0, 0.8, 0.3)
end

-- ---------- ledakan di tempat bendanya berdiri ----------
local function letus(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.r
	if umur < a.tunda then
		for k, el in e.elemen do
			alas(kit, C[el].lingkar, p, r * (1.2 - 0.9 * umur / a.tunda), t * (if k == 1 then 9 else -9), 1, 0.3 + 0.2 * k)
		end
		return
	end
	if e:sekali("letus") then
		e.sisa:pecah(kit, kit.kini, p + V(0, 2, 0), e.elemen, r)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = r * 0.62, arah = nil, elemen = e.elemen, n = 9 })
		if table.find(e.elemen, "petir") then
			for i = 1, 3 do
				local w = i * 2.09 + e.id
				e.sisa:tambah("kilat", kit.kini + 0.06 * (i - 1), { h = { p + V(cos(w) * r * 0.9, 52, sin(w) * r * 0.9), pijak(kit, p + V(cos(w), 0, sin(w)) * r * 0.55) }, tebal = 1.5, umur = 0.34, langit = i == 1 })
			end
		end
		if table.find(e.elemen, "tanah") then
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = r * 0.9, n = 16 })
		end
	end
	if table.find(e.elemen, "tanah") then
		-- gelang lempeng yang terungkit keluar dari pusatnya
		local v = umur - a.tunda
		local naik = kenyal(v / 0.12) * (1 - lunak((v - (a.lama - a.tunda) + 0.35) / 0.35))
		for i = 1, 11 do
			local w = i * 0.571 + e.id
			local d = V(cos(w), 0, sin(w))
			local q, h = pijak(kit, p + d * r * 0.66), (3.6 + 2 * acak(i)) * naik
			kit:utuh("lempeng", if i % 2 == 0 then "batu" else "batu_tua", CFrame.lookAt(q, q + d) * PUTAR(rad(-36), 0, 0) * CF(0, h * 0.25, 0), V(r * 0.17, h / 3, 1.2))
		end
	end
	for k, el in e.elemen do
		alas(kit, C[el].cahayaTanah, p, r * 1.4, 0, 1 - umur / a.lama, 0.2 + 0.15 * k)
	end
end

-- ---------- Tornado Api: inti tiang api yang menyala dari bawah ----------
function Khas.intiTornado(kit: any, e: any, umur: number, m: number, t: number)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local naik = if e.ubah then rampas((kit.kini - e.tampil) / 0.8) else 1
	kit:utuh("tiang", "api_inti", CF(p) * PUTAR(0, -t * 9, 0), V(a.r * 0.16, a.tinggi * 0.62 / 6 * naik, a.r * 0.16))
	kit:utuh("tiang", "api", CF(p) * PUTAR(0, -t * 6, 0), V(a.r * 0.30, a.tinggi * 0.74 / 6 * naik, a.r * 0.30), 0.85)
end

for _, berkas in { script.Parent.KhasListrik, script.Parent.KhasTanah, script.Parent.KhasBab2, script.Parent.KhasTongkat, script.Parent.KhasBab3, script.Parent.KhasBab3b, script.Parent.KhasBab4, script.Parent.KhasBab4b, script.Parent.KhasBab5, script.Parent.KhasBab5b, script.Parent.KhasBesar } do
	local isi = require(berkas) :: any
	for kunci, f in isi.Gambar do
		Gambar[kunci] = f
	end
	for kunci, f in isi.Habis do
		Habis[kunci] = f
	end
end

-- Nama gambarnya: kodenya sendiri, atau untuk racikan elemennya diurutkan karena urutan melukis tidak mengubah wujudnya
local kunciGambar: { [string]: string } = {}
local function kunci(hasil: any): string
	local kode = hasil.kode
	local k = kunciGambar[kode]
	if not k then
		local jenis = string.sub(kode, 1, 2)
		if jenis == "R." then
			local urut = table.clone(hasil.elemen)
			table.sort(urut)
			k = (if #urut > 2 then "TIGA|" else string.match(kode, "^R%.%a+|") :: string) .. table.concat(urut, "+")
		elseif jenis == "G." then
			k = string.match(kode, "^G%.%a+") :: string
		else
			k = kode
		end
		kunciGambar[kode] = k
	end
	return k
end

-- Fungsi gambar untuk satu jurus, atau nil kalau memakai cetakan umum
function Khas.cari(hasil: any): any
	local g = Gambar[kunci(hasil)]
	if g then
		return g
	end
	local cara = string.match(hasil.kode, "^R%.(%a+)|")
	if cara == "serang" and #hasil.elemen == 2 then
		return if hasil.bentuk == "kipas" then kipasSalju elseif hasil.angka.guling then rodaApi else nil
	end
	local a = hasil.angka
	if a.kawan then
		return gapura
	elseif a.cermin then
		return cermin
	elseif a.tirai then
		return tiraiSalju
	elseif a.jatuhkan then
		return sayapBara
	elseif cara == "gerak" and #hasil.elemen == 2 then
		return if a.bebas then luncur else kontras
	end
	return if string.sub(hasil.kode, 1, 9) == "A.ledakan" then letus else nil
end
function Khas.sudahHabis(kit: any, e: any, p: Vector3, kini: number, sebab: string): boolean
	local f = Habis[kunci(e.hasil)]
	if f then
		return f(kit, e, p, kini, sebab)
	end
	return e.bentuk == "kipas" or Khas.cari(e.hasil) == letus
end

-- jari-jari area yang melebar
Khas.jari = Lintas.jari

return Khas
