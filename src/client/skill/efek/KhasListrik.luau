--!strict
-- Gambar jurus listrik: enam skill, combo arena yang melibatkan listrik, dan racikannya. Kunci "R." memakai elemen menurut abjad.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam

local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function ya(): boolean
	return true
end

-- ---------- Tombak Petir ----------
-- kilatnya sendiri datang dari kabar "sambar"; di sini tangan yang melepasnya
Gambar["petir:serang"] = function(kit, e, umur, m, t)
	local f = CFrame.lookAt(e.asal, e.asal + e.arah)
	local pudar = 1 - lunak(umur / 0.3)
	if pudar < 0.05 then
		return
	end
	for k = 1, 3 do
		local r = (1.0 + 0.7 * k) * (0.6 + 3 * umur)
		kit:utuh("rok", if k == 2 then "petir_pusar2" else "petir_pusar", f * CF(0, 0, -1.2 * k) * PUTAR(rad(-90), 0, 0) * PUTAR(0, t * 16 + k, 0), V(r, 1.6, r), pudar)
	end
	for i = 1, 3 do
		local w = i * 2.1 + math.floor(t * 18)
		sambung(kit, e.asal, (f * CF(cos(w) * 2.6, sin(w) * 2.6, -3.5)).Position, 0.3, t, i, pudar)
	end
	kit:sembur(e.id .. "sengat", "sengat", f, V(2, 2, 2), 26 * pudar, 0.7)
end
Habis["petir:serang"] = ya

-- ---------- Pagar Petir ----------
Gambar["petir:tahan"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(pijak(kit, e.letak), e.arah)
	local hidup = sisa(umur, a.lama, 0.35)
	local n = 5
	local pucuk = {}
	for i = 1, n do
		local x = (i - (n + 1) / 2) / (n - 1) * a.lebar
		local naik = kenyal((umur - 0.05 * math.abs(i - 3)) / 0.22) * hidup
		local q = pijak(kit, (f * CF(x, 0, 0)).Position)
		local h = a.tinggi * 1.25 * naik
		kit:utuh("menara", "besi", CF(q) * PUTAR(0, i, 0), V(1.15, h / 6.4, 1.15))
		kit:utuh("bola", "arus", CF(q + V(0, h * 0.97, 0)) * PUTAR(t * 3 + i, t * 5, 0), V(1.05, 1.05, 1.05) * naik * (1 + 0.12 * sin(t * 21 + i * 2)))
		if e:sekali("tancap" .. i) then
			kit:partikel("debu", q + V(0, 0.4, 0), 2, ATAS, 0.5)
			kit:partikel("percik_petir", q + V(0, 1, 0), 5, ATAS, 0.7)
		end
		pucuk[i] = q + V(0, h * 0.90, 0)
	end
	if umur > 0.18 then
		-- lembar arus yang bergeser di antara tiangnya, dan busur yang terus berganti tempat
		for i = 1, n - 1 do
			local a1, b1 = pucuk[i], pucuk[i + 1]
			local tengah = (a1 + b1) / 2
			local dasar = V(tengah.X, kit.tinggi(tengah.X, tengah.Z) + 0.3, tengah.Z)
			kit:utuh("lembar", "arus", CF(dasar) * f.Rotation * PUTAR(rad(3 * sin(t * 7 + i)), if math.floor(t * 9 + i) % 2 == 0 then pi else 0, 0), V(a.lebar / (n - 1) / 2, a.tinggi * 1.1 * hidup, 1), 0.95)
			sambung(kit, a1, b1, 1.05, t, i)
			local v = 0.18 + 0.5 * acak(i + math.floor(t * 8))
			sambung(kit, a1 - V(0, a.tinggi * v, 0), b1 - V(0, a.tinggi * (0.76 - v), 0), 0.75, t, i + 9)
		end
	end
	for i = 1, 3 do
		alas(kit, "sambar", (f * CF((i - 2) * a.lebar * 0.34, 0, 0)).Position, a.lebar * 0.24, i * 2 + e.id, 0.9 * hidup)
	end
	alas(kit, "cahaya_petir", f.Position, a.lebar * 0.62, 0, 0.7 * hidup, 0.3)
	kit:sembur(e.id .. "sengat", "sengat", f * CF(0, a.tinggi * 0.5, 0), V(a.lebar, a.tinggi, 0.6), 22 * hidup, 0.8)
	kit:sembur(e.id .. "percik", "percik_petir", f * CF(0, a.tinggi * 0.85, 0), V(a.lebar, 0.3, 0.6), 18 * hidup, 0.6)
end
Habis["petir:tahan"] = function(kit, e, p, kini)
	kit:partikel("percik_petir", p + V(0, 3, 0), 16, ATAS, 0.9)
	kit:partikel("sengat", p + V(0, 3, 0), 5, ATAS, 1.2)
	return true
end

-- ---------- Sambaran ----------
local function tandaLangit(kit, p: Vector3, r: number, u: number, t: number)
	alas(kit, "lingkar_petir", p, r * (1.35 - 0.35 * u), t * (1 + 4 * u), 0.95, 0.3)
	alas(kit, "lingkar_petir", p, r * (1.05 - u) + 0.3, -t * 5, 1, 0.5)
	alas(kit, "cahaya_petir", p, r * (0.5 + 0.9 * u), 0, 0.3 + 0.7 * u, 0.2)
	-- awan kecil berkumpul di atas titiknya, busur tipis mencari-cari tanah
	kit:sembur("langit" .. math.floor(p.X * 7 + p.Z), "awan_badai", CF(p + V(0, 25, 0)), V(r * 1.8, 1.5, r * 1.8), 16, 1.3)
	for i = 1, 2 do
		if acak(math.floor(t * 13) + i * 7) < 0.25 + 0.6 * u then
			local w = math.floor(t * 13) * 2.1 + i * 3
			local q = p + V(cos(w), 0, sin(w)) * r * 0.7 * (1 - u)
			sambung(kit, p + V(cos(w) * 3, 24, sin(w) * 3), q + V(0, 10 * (1 - u), 0), 0.25 + 0.2 * u, t, i, 0.7)
		end
	end
end
Gambar["petir:area"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	if umur < a.tunda and not e.darat then
		tandaLangit(kit, p, a.r, umur / a.tunda, t)
		return
	end
	if e:sekali("jatuh") then
		Alat.petirLangit(kit, e, p, 62, 2.3)
		e.sisa:tambah("kilat", kit.kini + 0.09, { h = { p + V(-6, 58, 5), p }, tebal = 1.5, umur = 0.3 })
		hantam(kit, e, p + V(0, 1.2, 0), "petir", a.r * 1.5, 1.6)
		e.sisa:tambah("petir", kit.kini, { p = p + V(0, 0.6, 0), r = a.r })
		kit:partikel("debu", p + V(0, 0.6, 0), 6, ATAS, 0.9)
	end
	local u = (umur - a.tunda) / 0.6
	if u < 1 then
		local r = a.r * (0.55 + 0.6 * rampas(u))
		kit:utuh("rok", "petir_pusar", CF(p) * PUTAR(0, t * 13, 0), V(r, 7 * (1 - u), r), 1 - u)
		kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 1.5, 0)), V(a.r * 1.6, 2, a.r * 1.6), 34 * (1 - u), 1)
	end
end
Habis["petir:area"] = ya

-- ---------- Kedip Kilat ----------
local function badanKilat(kit, e, umur, t, warna)
	local p = e.letak
	-- badannya jadi bola kilat yang memanjang, jalurnya tertinggal sebagai kilat patah-patah
	kit:utuh("bola", "kilat_inti", CF(p), V(0.9, 1.7, 0.9))
	kit:utuh("bola", "arus", CF(p) * PUTAR(t * 9, t * 11, 0), V(1.7, 2.7, 1.7))
	for i = 1, 3 do
		local w = i * 2.1 + math.floor(t * 22)
		sambung(kit, p + V(0, 1.5 * cos(w), 0), p + V(cos(w), sin(w * 1.7), sin(w)) * 3.6, 0.35, t, i)
	end
	local dari = e.asal
	if (p - dari).Magnitude > 2 then
		sambung(kit, dari, p, 1.1, t, e.id)
		sambung(kit, dari - V(0, 1.4, 0), p + V(0, 0.8, 0), 0.7, t, e.id + 5, 1, warna or "kilat_ungu")
	end
	alas(kit, "cahaya_petir", p, 8, 0, 1, 0.3)
end
Gambar["petir:gerak"] = function(kit, e, umur, m, t)
	if e:sekali("hilang") then
		kit:partikel("kilat_petir", e.asal, 1, ATAS, 1.1)
		kit:partikel("percik_petir", e.asal, 14, ATAS, 0.9)
		kit:partikel("gelombang_petir", pijak(kit, e.asal) + V(0, 0.5, 0), 1, ATAS, 0.55)
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, e.asal), r = 4, rupa = "sambar", umur = 1.6 })
		kit:getar(0.15, e.asal)
	end
	badanKilat(kit, e, umur, t)
end
Habis["petir:gerak"] = function(kit, e, p, kini)
	local dasar = pijak(kit, p)
	e.sisa:tambah("kilat", kini, { h = { e.asal, (e.asal + p) / 2 + V(0, 1.5, 0), p }, tebal = 1, umur = 0.4 })
	e.sisa:tambah("petir", kini, { p = p - V(0, 1.5, 0), r = 4.5 })
	hantam(kit, e, p, "petir", 4.5, 0.7)
	alas(kit, "lingkar_petir", dasar, 4, 0, 1, 0.3)
	return true
end

-- ---------- Menara Petir ----------
Gambar["petir:puncak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur - a.tunda
	local hidup = sisa(umur, a.lama, 0.4)
	if u < 0 then
		local s = umur / a.tunda
		alas(kit, "lingkar_petir", p, a.r * (1.3 - 0.3 * s), t * 4, 1, 0.3)
		kit:utuh("retak", "retak_petir", Hiasan.datar(kit, p, 0.2) * PUTAR(0, e.id, 0), V(3.4 * s, 2 * s, 3.4 * s))
		kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 2, 0)), V(a.r * 2, 5, a.r * 2), 50, 1.1)
		return
	end
	if e:sekali("naik") then
		hantam(kit, e, p + V(0, 1, 0), "petir", a.r, 1)
		kit:partikel("debu", p + V(0, 0.6, 0), 8, ATAS, 1)
		e.sisa:tambah("batu", kit.kini, { p = p, r = 2.6 })
	end
	local naik = kenyal(u / 0.28) * hidup
	local h = a.tinggi * naik
	local bola = p + V(0, h * 0.875, 0)
	kit:utuh("menara", "besi", CF(p) * PUTAR(0, e.id, 0), V(2.5, h / 6.4, 2.5))
	-- bola di pucuknya berdenyut, busur memanjat gelangnya satu per satu
	local denyut = 1 + 0.12 * sin(t * 9)
	local nyala = e.nyala and math.max(0, 1 - (kit.kini - e.nyala) / 0.4) or 0
	kit:utuh("bola", "arus", CF(bola) * PUTAR(t * 5, t * 7, 0), V(1, 1, 1) * (2.3 + 1.6 * nyala) * denyut * naik)
	kit:sembur(e.id .. "pijar", "pijar_petir", CF(bola), V(0.1, 0.1, 0.1), 22, 1.5 + nyala)
	local v = (t * 0.9) % 1
	for i = 0, 2 do
		local w = i * 2.09 + t * 3
		local y = h * (0.38 + 0.44 * ((v + i / 3) % 1))
		sambung(kit, p + V(cos(w) * 1.8, y, sin(w) * 1.8), p + V(cos(w + 1.9) * 1.7, y + h * 0.05, sin(w + 1.9) * 1.7), 0.4, t, i)
	end
	for i = 1, 2 do
		if acak(math.floor(t * 6) + i * 5) > 0.45 then
			local w = math.floor(t * 6) * 1.9 + i * 3
			local q = p + V(cos(w), 0, sin(w)) * a.r * (0.5 + 0.5 * acak(i + math.floor(t * 6)))
			sambung(kit, bola, pijak(kit, q), 0.5, t, i + 6)
		end
	end
	alas(kit, "sambar", p, a.r * 0.9, e.id, 0.9 * hidup)
	alas(kit, "lingkar_petir", p, a.r * 1.05, t * 0.7, 0.7 * hidup, 0.3)
	alas(kit, "cahaya_petir", p, a.r * 1.5, 0, 0.6 * hidup, 0.22)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, h * 0.5, 0)), V(2.6, h, 2.6), 14 * hidup, 0.8)
end
Habis["petir:puncak"] = function(kit, e, p)
	local atas = p + V(0, e.angka.tinggi * 0.8, 0)
	kit:partikel("percik_petir", atas, 20, ATAS, 1.2)
	kit:partikel("kilat_petir", atas, 1, ATAS, 1.3)
	kit:partikel("asap", p + V(0, 4, 0), 4, ATAS, 0.7)
	return true
end

-- ---------- Cakar Kilat ----------
Gambar["petir:silang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local L = a.jarak
	-- tiga goresan yang keluar beruntun, masing-masing menyala sebentar lalu tinggal garis kilatnya
	for k = 1, 3 do
		-- dari kamera pemain harus terbaca sekali lihat, jadi cakarnya tebal dan setinggi badan
		local mulai = (k - 1) * 0.045
		local w = rampas((umur - mulai) / 0.13)
		local pudar = 1 - lunak((umur - mulai - 0.17) / 0.2)
		if w > 0 and pudar > 0.03 then
			local miring = f * CF(0, 1.4, 0) * PUTAR(0, 0, rad(-52)) * CF(0, (k - 2) * 4.3, 0)
			local s = L * 0.62
			kit:utuh("tebas", "petir_tebas", miring * PUTAR(0, rad(58 - 116 * w), 0) * CF(0, 0, -L * 0.36) * PUTAR(rad(10), 0, 0), V(s, 13, s * 1.25), pudar)
			kit:utuh("tebas", "petir_tebas", miring * PUTAR(0, rad(58 - 116 * w), 0) * CF(0, 0.1, -L * 0.40) * PUTAR(rad(10), 0, 0), V(s * 0.9, 9, s * 0.8), pudar)
			-- kuku cahaya di ujung ayunannya
			local kuku = miring * PUTAR(0, rad(62 - 124 * w), 0) * CF(0, 0, -L * 0.74)
			kit:utuh("sabit", "retak_petir", kuku * PUTAR(0, rad(90), 0), V(2.6, 4, 3.4), pudar)
			-- goresannya sendiri: busur kilat sepanjang ayunan
			local titik = {}
			for i = 0, 5 do
				local g = rad(62 - 124 * w * i / 5)
				titik[i + 1] = (miring * CF(-sin(g) * L * 0.72, 0, -cos(g) * L * 0.72)).Position
			end
			for i = 2, 6 do
				sambung(kit, titik[i - 1], titik[i], 1.35, t, k * 10 + i, pudar)
			end
			if e:sekali("gores" .. k) then
				kit:partikel("percik_petir", titik[4], 12, e.arah, 1.1)
				kit:partikel("kilat_petir", titik[4], 1, ATAS, 0.9)
				kit:bunyi("petir", titik[4], 0.45 + 0.1 * k)
				kit:getar(0.14, titik[4])
			end
		end
	end
	if umur < 0.3 then
		kit:sembur(e.id .. "sengat", "sengat", f * CF(0, 1, -L * 0.6), V(L * 0.9, 5, L * 0.4), 60, 1.2)
	end
	if umur > 0.12 and e:sekali("bekas") then
		for i = -1, 1 do
			local q = pijak(kit, (f * PUTAR(0, rad(-34 * i), 0) * CF(0, 0, -L * 0.66)).Position)
			e.sisa:tambah("bekas", kit.kini, { p = q, r = 5.4, rupa = "sambar", umur = 1.8 })
		end
		-- tiga garis kilatnya tertinggal sekejap di udara
		for k = 1, 3 do
			local miring = f * CF(0, 1.4, 0) * PUTAR(0, 0, rad(-52)) * CF(0, (k - 2) * 4.3, 0)
			local h = {}
			for i = 0, 4 do
				local g = rad(58 - 116 * i / 4)
				h[i + 1] = (miring * CF(-sin(g) * L * 0.72, 0, -cos(g) * L * 0.72)).Position
			end
			e.sisa:tambah("kilat", kit.kini + 0.05 * k, { h = h, tebal = 0.95, umur = 0.5 })
		end
		kit:cahaya(e.asal + e.arah * L * 0.6, Hiasan.CORAK.petir.cahaya, 5, 40, 0.16)
	end
end
Habis["petir:silang"] = ya

-- ---------- Api Biru ----------
Gambar["A.ledakan|api+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.r
	local u = umur - a.tunda
	if u < 0 then
		local s = umur / a.tunda
		alas(kit, "lingkar_api", p, r * (1.2 - 0.5 * s), t * 6, 1, 0.3)
		alas(kit, "cahaya_biru", p, r * 1.4 * s, 0, 1, 0.35)
		kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 3, 0)), V(r * 2, r, r * 2), 70, 1.4)
		return
	end
	local hidup = sisa(umur, a.lama, 0.7)
	if e:sekali("letus") then
		hantam(kit, e, p + V(0, 2, 0), "petir", r, 2)
		kit:partikel("bara_biru", p + V(0, 2, 0), 40, ATAS, 1.7)
		for i = 1, 6 do
			local w = i * 1.047
			kit:partikel("gelombang_es", p + V(cos(w) * r * 0.5, 0.6 + 0.1 * i, sin(w) * r * 0.5), 1, ATAS, 0.55)
		end
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 1.5, 0), r = r * 1.4, arah = ATAS, rupa = "api_biru_pusar" })
		e.sisa:tambah("petir", kit.kini, { p = p + V(0, 2, 0), r = r * 0.9 })
	end
	-- tiang api biru: inti hampir putih, dua selubung, dan kelopak lidah yang mekar ke luar
	local naik = rampas(u / 0.18) * hidup * (1 + 0.06 * sin(t * 13))
	local h = 23 * naik
	kit:utuh("tiang", "api_biru_inti", CF(p) * PUTAR(0, -t * 10, 0), V(r * 0.20, h / 6.5 * 0.92, r * 0.20))
	kit:utuh("tiang", "api_biru", CF(p) * PUTAR(0, -t * 6, 0), V(r * 0.34, h / 6.5, r * 0.34), 0.95)
	kit:utuh("tiang", "api_biru", CF(p) * PUTAR(0, -t * 3.7 + 2, 0), V(r * 0.52, h / 6.5 * 0.62, r * 0.52), 0.7)
	for i = 1, 14 do
		local w = i * 0.4488 + 0.25 * sin(t * 2 + i)
		local jauh = r * (if i % 2 == 0 then 0.82 else 0.52)
		local q = pijak(kit, p + V(cos(w), 0, sin(w)) * jauh)
		local s = (4.2 + 2.4 * acak(i)) * hidup * kenyal((u - 0.02 * (i % 4)) / 0.2) * (1 + 0.14 * sin(t * 15 + i * 2)) / 2.4
		kit:utuh("lidah", if i % 3 == 0 then "api_biru_inti" else "api_biru", CF(q) * PUTAR(0, -w, rad(15)) * PUTAR(0, t * 4 + i, 0), V(s, s * 1.15, s))
	end
	-- lidah kilat yang menjulur keluar dari apinya
	for i = 1, 4 do
		local g = math.floor(t * 8) + i * 3.7
		if acak(g) > 0.35 then
			local w = acak(g + 1) * 6.283
			local q = pijak(kit, p + V(cos(w), 0, sin(w)) * r * (0.9 + 0.7 * acak(g + 2)))
			sambung(kit, p + V(cos(w) * 2, 5 + 7 * acak(g + 3), sin(w) * 2), q, 0.7, t, i, hidup, "kilat_ungu")
		end
	end
	alas(kit, "sambar", p, r * 1.1, e.id, hidup)
	alas(kit, "cahaya_biru", p, r * 1.9, 0, hidup, 0.3)
	alas(kit, "api_biru_pusar", p, r, t * 3, 0.6 * hidup, 0.45)
	kit:sembur(e.id .. "bara", "bara_biru", CF(p + V(0, 2, 0)), V(r * 1.5, 2, r * 1.5), 44 * hidup, 1.4)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 5, 0)), V(r * 1.4, 8, r * 1.4), 18 * hidup, 1.2)
end
Habis["A.ledakan|api+petir"] = function(kit, e, p)
	kit:partikel("bara_biru", p + V(0, 5, 0), 18, ATAS, 1.5)
	kit:partikel("asap", p + V(0, 4, 0), 5, ATAS, 1)
	return true
end

-- ---------- Slash dan Terjang Api Biru: api yang terlalu panas untuk berwarna jingga ----------
Gambar["A.sapuan|api+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local s = a.lebar / 1.99 * kenyal(umur / 0.14) * 1.2
	for k = 1, 4 do
		kit:utuh("tebas", if k == 2 then "petir_tebas" else "api_biru_tebas", f * CF(0, 3.7 - 0.3 * k, s * 0.62 + 1.3 * (k - 1)) * PUTAR(rad(36 - 5 * k), 0, rad(30 - 6 * k)), V(s, s * 1.9, s) * (1.06 - 0.08 * k), 1.15 - 0.2 * k)
	end
	kit:utuh("tebas", "api_biru_tebas", f * CF(0, 4, s * 0.62 + 0.8) * PUTAR(rad(58), 0, rad(-34)), V(s, s * 1.8, s) * 0.88, 0.9)
	-- barisan lidah biru di sepanjang jalurnya, kilat berlari di mata pisaunya
	local lama: Vector3? = nil
	for i = 1, 11 do
		local w = rad(-66 + 132 * (i - 0.5) / 11)
		local q = f * CF(sin(w) * s, 0, -cos(w) * s + s * 0.62)
		local h = a.tinggi * (0.4 + 0.65 * cos(w)) * 0.95 / 2.4 * (1 + 0.14 * sin(t * 17 + i * 2))
		kit:utuh("lidah", if i % 3 == 0 then "api_biru_inti" else "api_biru", CF(pijak(kit, q.Position)) * f.Rotation * PUTAR(rad(30), 0, 0) * PUTAR(0, t * 5 + i, 0), V(h, h * 1.1, h))
		if i % 2 == 1 then
			local x = q.Position + V(0, 3.4 + sin(w), 0)
			if lama then
				sambung(kit, lama, x, 0.5, t, i, 1, "kilat_ungu")
			end
			lama = x
		end
	end
	local ekor = f * CF(0, 2.8, 1.4) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "bara", "bara_biru", ekor, V(a.lebar * 0.8, 1.5, 2), 90, 1.8)
	kit:sembur(e.id .. "gores", "percik_es", ekor, V(a.lebar * 0.8, 1, 2), 40, 1.2)
	kit:sembur(e.id .. "percik", "percik_petir", ekor, V(a.lebar * 0.7, 1, 2), 20, 1)
	alas(kit, "cahaya_biru", p, a.lebar * 0.7, 0, 1, 0.3)
	if e:tiap("jejak", kit.kini, 0.08) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.lebar * 0.3, rupa = "sambar", umur = 1.4, lanjut = true })
	end
end
Habis["A.sapuan|api+petir"] = function(kit, e, p)
	kit:partikel("bara_biru", p + V(0, 3, 0), 26, e.arah, 1.6)
	kit:partikel("kilat_es", p + V(0, 3, 0), 1, ATAS, 1.4)
	return true
end
Gambar["A.terjang|api+petir"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = hadap(p, e.arah)
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:utuh("tebas", "api_biru_tebas", f * CF(0, 0.3, -2.6) * PUTAR(rad(-14), 0, 0), V(4.8, 9, 4.8))
	kit:utuh("tebas", "api_biru_tebas", f * CF(0, 0.3, -2.3) * PUTAR(rad(-14), 0, rad(90)), V(4.2, 9, 4.2), 0.8)
	for k = 1, 6 do
		local w = k * 1.047 + t * 10
		local l = 4.4 + 1.8 * acak(k)
		kit:utuh("lidah", if k % 2 == 0 then "api_biru_inti" else "api_biru", ekor * CF(cos(w) * 1.1, 0, sin(w) * 1.1) * PUTAR(0, t * 9 + k, 0) * PUTAR(rad(6), 0, 0), V(2.3, l, 2.3))
	end
	local jauh = math.min(18, (p - e.asal).Magnitude)
	if jauh > 3 then
		sambung(kit, p - f.LookVector * jauh, p, 0.9, t, 2, 1, "kilat_ungu")
	end
	kit:sembur(e.id .. "bara", "bara_biru", ekor, V(2.6, 0.4, 3), 80, 1.6)
	kit:sembur(e.id .. "gores", "percik_es", ekor, V(3, 0.4, 3), 40, 1.1)
	if e:tiap("jejak", kit.kini, 0.06) then
		local dasar = pijak(kit, p)
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 3.6, rupa = "sambar", umur = 1.8, lanjut = true })
		kit:partikel("bara_biru", dasar + V(0, 0.8, 0), 3, ATAS, 1.4)
	end
	alas(kit, "cahaya_biru", p, 11, 0, 1, 0.3)
end

-- ---------- Badai Petir: tornado yang menggelap ----------
Gambar["A.pusaran|angin+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.5)
	local gelap = if e.ubah then lunak(m * 1.4) else kenyal(umur / 0.5)
	local R, h = a.r * (0.5 + 0.5 * hidup), a.tinggi * (0.4 + 0.6 * hidup)
	local kulit = { { "badai_pusar", 1.04, 4 }, { "petir_pusar2", 0.86, 7 }, { "badai_pusar", 0.70, 9 }, { "petir_pusar", 0.46, 13 } }
	for k, q in kulit do
		kit:utuh("corong", q[1], CF(p + V(0.4 * k * sin(t * 2.1 + k), 0, 0.4 * k * cos(t * 1.7 + k))) * PUTAR(0.05 * sin(t * 1.9 + k), t * q[3] + k * 2, 0.05 * cos(t * 1.6 + k)), V(R * q[2], h / 3 * (1.03 - 0.03 * k), R * q[2]), hidup * (if k == 1 then 1 else gelap))
	end
	-- topi awan guntur yang melebar di pucuknya
	local atas = p + V(0, h * 0.97, 0)
	for i = 1, 8 do
		local w = i * 0.785 + t * 0.9
		local s = R * (0.42 + 0.14 * acak(i)) * gelap * hidup
		kit:utuh("batu", "awan_badai", CF(atas + V(cos(w) * R * 0.85, 0.8 * sin(t * 2 + i), sin(w) * R * 0.85)) * PUTAR(0, t + i, 0), V(s, s * 0.6, s))
	end
	kit:utuh("piring", "badai_pusar", CF(atas) * PUTAR(0, t * 3, 0), V(R * 1.6, 8, R * 1.6) * gelap, hidup)
	-- kilat melilit badannya dari kaki ke pucuk, dan sesekali menghantam tanah di sekitarnya
	for i = 1, 2 do
		local w0 = t * 5 + i * pi
		local s = p + V(cos(w0) * R * 0.3, 0.5, -sin(w0) * R * 0.3)
		for k = 1, 5 do
			local v = k / 5
			local w = w0 + v * 4.2
			local r = R * (0.24 + 0.10 * v + 0.66 * v ^ 2.3) * 1.06
			local q = p + V(cos(w) * r, h * v * 0.95, -sin(w) * r)
			sambung(kit, s, q, 0.6, t, i * 10 + k, gelap * hidup, if i == 2 then "kilat_ungu" else nil)
			s = q
		end
	end
	for i = 1, 3 do
		local g = math.floor(t * 7) + i * 5
		if acak(g) > 0.45 then
			local w = acak(g + 1) * 6.28
			local q = pijak(kit, p + V(cos(w), 0, sin(w)) * R * (0.9 + 0.8 * acak(g + 2)))
			sambung(kit, atas + V(cos(w), 0, sin(w)) * R * 0.8, q, 0.8, t, i + 30, gelap * hidup)
			alas(kit, "cahaya_petir", q, 6, 0, 1, 0.4)
		end
	end
	for k = 1, 2 do
		local r = R * (0.72 + 0.4 * k)
		kit:utuh("rok", if k == 1 then "petir_pusar" else "badai_pusar", CF(p) * PUTAR(0, t * (10 - 3 * k), 0), V(r, 4, r), 0.8 * hidup)
	end
	alas(kit, "sambar", p, R * 1.3, t * 0.5, hidup)
	alas(kit, "cahaya_petir", p, R * 1.8, 0, 0.8 * hidup, 0.28)
	kit:sembur(e.id .. "awan", "awan_badai", CF(atas), V(R * 2, 3, R * 2), 22 * hidup, 1.8)
	kit:sembur(e.id .. "debu", "debu", CF(p + V(0, 1.6, 0)), V(R * 1.5, 0.6, R * 1.5), 16 * hidup, 1.4)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, h * 0.4, 0)), V(R * 1.6, h * 0.7, R * 1.6), 20 * hidup, 1.3)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, h * 0.25, 0)), V(R, h * 0.3, R), 16 * hidup, 1.6)
	kit:dengung(e.id, p + V(0, 5, 0))
end
Habis["A.pusaran|angin+petir"] = function(kit, e, p, kini)
	Alat.petirLangit(kit, e, pijak(kit, p), 60, 1.8)
	hantam(kit, e, p + V(0, 3, 0), "petir", 14, 1.6)
	kit:partikel("awan_badai", p + V(0, 18, 0), 8, ATAS, 1.8)
	return true
end

-- ---------- Prisma Kilat ----------
Gambar["A.sapuan|es+petir"] = function(kit, e, umur, m, t)
	local p = e.asal
	local f = hadap(p, e.arah)
	local u = umur / e.angka.lama
	local pudar = 1 - lunak((u - 0.45) / 0.55)
	if e:sekali("pecah") then
		hantam(kit, e, p, "petir", 6, 1.7)
		kit:partikel("keping", p, 26, e.arah, 1.5)
		kit:partikel("percik_es", p, 22, e.arah, 1.5)
		kit:bunyi("pecah", p, 1)
		e.sisa:tambah("cincin", kit.kini, { p = p, r = 9, arah = e.arah, rupa = "es_pusar" })
		for i = -2, 2 do
			local d = (f * PUTAR(0, rad(-20 * i), 0)).LookVector
			e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, p + d * 26), r = 7, rupa = if i % 2 == 0 then "beku" else "sambar", umur = 2 })
		end
	end
	-- kristal besar yang menangkap kilatnya, tiap sisi memancarkan satu sinar
	local besar = kenyal(umur / 0.12) * pudar
	kit:utuh("permata", "es_terang", f * PUTAR(0, t * 5, 0), V(3.6, 5.2, 3.6) * besar)
	kit:utuh("permata", "kilat_halo", f * PUTAR(0, t * 5, 0), V(4.6, 6.4, 4.6) * besar, 0.8)
	for i = -2, 2 do
		local g = f * PUTAR(0, rad(-20 * i), 0)
		-- berkas pelangi tipis di sekitar kilatnya
		local jauh = 74 * rampas(umur / 0.10)
		kit:utuh("tiang", if i % 2 == 0 then "arus_es" else "arus", g * PUTAR(rad(-90), 0, 0) * PUTAR(0, t * 6 + i, 0), V(1.5 * pudar, jauh / 6.5, 1.5 * pudar), 0.75 * pudar)
		local w = i * 1.257 + t * 4
		kit:utuh("serpih", "es", f * CF(cos(w) * 4.4, sin(w) * 4.4, -0.5) * PUTAR(w, w, 0), V(1.8, 2.8, 1.8) * besar)
	end
	kit:sembur(e.id .. "kerlip", "kerlip", f * CF(0, 0, -8), V(12, 6, 14), 40 * pudar, 1.3)
end
Habis["A.sapuan|es+petir"] = ya

-- ---------- Kembang Ledak ----------
Gambar["A.ledakan|petir+api"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.rentet
	alas(kit, "cahaya_petir", p, a.r * 1.5, 0, 1 - umur / a.lama, 0.25)
	for i = 1, r[1] do
		local saat = a.tunda + i * r[2]
		local q = pijak(kit, e.asal + Lintas.sebar(e.id, i, a.r))
		local tinggi = 5 + 6 * acak(i + e.id)
		local u = umur - saat
		if u < 0 and u > -0.45 then
			-- roket percik yang naik dari tengah ke titiknya
			local v = 1 + u / 0.45
			local s = p + V(0, 2, 0)
			local x = s:Lerp(q + V(0, tinggi, 0), v) + V(0, 6 * sin(pi * v), 0)
			kit:utuh("bola", "kilat_inti", CF(x), V(0.35, 0.35, 0.35))
			kit:sembur(e.id .. "roket" .. i, "bara", CF(x), V(0.3, 0.3, 0.3), 30, 0.8)
			alas(kit, "lingkar_petir", q, r[4] * 0.7, t * 3 + i, v, 0.3)
		elseif u >= 0 and u < 0.9 then
			local pusat = q + V(0, tinggi, 0)
			if e:sekali("kembang" .. i) then
				kit:partikel("ledakan", pusat, 2, ATAS, 0.85)
				kit:partikel("kilat_petir", pusat, 1, ATAS, 1.2)
				kit:partikel(if i % 2 == 0 then "percik" else "percik_petir", pusat, 18, ATAS, 1.3)
				kit:partikel("gelombang_petir", q + V(0, 0.5, 0), 1, ATAS, r[4] / 10)
				kit:cahaya(pusat, (if i % 2 == 0 then Hiasan.CORAK.api else Hiasan.CORAK.petir).cahaya, 5, 42, 0.18)
				kit:bunyi("ledak", pusat, 0.5)
				kit:getar(0.22, pusat)
			end
			-- kembang apinya: jari-jari menyala yang mekar lalu melengkung jatuh
			local mekar = rampas(u / 0.35)
			local pudar = 1 - lunak((u - 0.35) / 0.55)
			for k = 1, 12 do
				local w = k * 0.5236 + i
				local naik = if k % 3 == 0 then 0.8 elseif k % 3 == 1 then 0.1 else -0.35
				local d = V(cos(w), naik, sin(w)).Unit
				local ujung = pusat + d * r[4] * mekar + V(0, -9 * u * u, 0)
				local pangkal = pusat + d * r[4] * mekar * 0.45 + V(0, -4 * u * u, 0)
				local j = (ujung - pangkal).Magnitude
				kit:utuh("lidah", if (k + i) % 2 == 0 then "api_inti" else "api", CFrame.lookAt(pangkal, ujung) * PUTAR(rad(-90), 0, 0), V(0.75, j / 2.4, 0.75) * V(1, 1, 1), pudar)
			end
		end
	end
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 3, 0)), V(a.r, 4, a.r), 20, 1)
end
Habis["A.ledakan|petir+api"] = ya

-- ---------- Petir Membeku ----------
Gambar["A.ledakan|petir+es"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur - a.tunda
	local r = a.r
	if u < 0 then
		tandaLangit(kit, p, r * 0.8, umur / a.tunda, t)
		return
	end
	local pecah = lunak((umur - a.lama + 0.22) / 0.22)
	if e:sekali("beku") then
		Alat.petirLangit(kit, e, p, 50, 1.8)
		hantam(kit, e, p + V(0, 2, 0), "es", r * 1.1, 1.8)
		kit:partikel("kilat_petir", p + V(0, 6, 0), 1, ATAS, 2)
		kit:bunyi("petir", p, 0.9)
	end
	-- kilat yang berhenti di udara: batang utama dan ranting-ranting kristal yang bercabang ke segala arah
	local tumbuh = kenyal(u / 0.16)
	for i = 1, 11 do
		local w = i * 2.39996 + e.id
		local dasar = p + V(cos(w), 0, sin(w)) * r * 0.10
		local miring = 0.30 + 0.75 * ((i * 0.618) % 1)
		local d = V(cos(w) * miring, 1.05 - 0.5 * miring, sin(w) * miring).Unit
		local l = (11 + 7 * acak(i)) * tumbuh * (1 - pecah * 0.4)
		local siku = dasar + d * l * 0.55
		local kristal = if i % 2 == 0 then "es_terang" else "es"
		local lebar = 1.3 + 0.45 * acak(i + 3)
		kit:utuh("kristal", kristal, CFrame.lookAt(dasar, siku) * PUTAR(-pi / 2, 0, 0), V(lebar, l * 0.62 / 2.95, lebar))
		-- tiap batang bercabang dua di sikunya, seperti kilat
		for s = -1, 1, 2 do
			local x = (d + V(-sin(w) * s * 0.55, 0.28 * s, cos(w) * s * 0.55)).Unit
			local ujung = l * (if s == 1 then 0.62 else 0.42)
			kit:utuh("kristal", if s == 1 then "es_terang" else "es", CFrame.lookAt(siku - d * 0.3, siku + x * 5) * PUTAR(-pi / 2, 0, 0), V(lebar * 0.62, ujung / 2.95, lebar * 0.62))
		end
		-- arusnya masih terperangkap di dalam
		if (math.floor(t * 7) + i) % 4 == 0 then
			sambung(kit, dasar, siku + d * l * 0.3, 0.3, t, i, 0.9)
		end
	end
	alas(kit, "beku", p, r * 1.1 * lunak(u * 6), e.id, 1 - pecah)
	alas(kit, "cahaya_es", p, r * 1.6, 0, 1 - pecah, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 1.5, 0)), V(r * 1.4, 0.6, r * 1.4), 12, 1)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 5, 0)), V(r, 8, r), 12, 1)
end
Habis["A.ledakan|petir+es"] = function(kit, e, p, kini)
	e.sisa:tambah("es", kini, { p = p + V(0, 5, 0), r = 8, n = 20 })
	kit:partikel("keping", p + V(0, 5, 0), 24, ATAS, 1.5)
	kit:partikel("percik_petir", p + V(0, 5, 0), 14, ATAS, 1.2)
	kit:bunyi("pecah", p, 1)
	kit:getar(0.3, p)
	return true
end

-- ---------- Jaring Kilat ----------
Gambar["A.sapuan|petir+angin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal(umur / 0.3)
	local W, H = a.lebar * buka, a.tinggi * buka
	local f = hadap(p, e.arah) * PUTAR(0, 0, 0.06 * sin(t * 5))
	local kembung = 3.2 + 0.8 * sin(t * 8)
	-- jaring yang menggembung ke depan: simpul 5 x 3 disambung kilat
	local function simpul(i, k)
		local x, y = (i - 3) / 2, (k - 1) / 2
		local d = 1 - x * x * 0.8 - (y - 0.5) ^ 2 * 1.4
		return (f * CF(x * W * 0.5, 0.8 + y * H, -kembung * d - 1)).Position
	end
	for i = 1, 5 do
		for k = 1, 3 do
			local s = simpul(i, k)
			if i < 5 then
				sambung(kit, s, simpul(i + 1, k), 0.42, t, i * 5 + k)
			end
			if k < 3 then
				sambung(kit, s, simpul(i, k + 1), 0.42, t, i * 7 + k + 30)
			end
			kit:utuh("bola", "kilat_inti", CF(s), V(0.34, 0.34, 0.34))
		end
	end
	for i = -1, 1 do
		kit:utuh("lembar", "arus", f * CF(i * W * 0.32, 0.8, -kembung * (1 - math.abs(i) * 0.6)) * PUTAR(0, rad(-24 * i), 0), V(W * 0.18, H, 2.2), 0.6)
	end
	-- angin yang mendorongnya dari belakang
	for k = 1, 2 do
		kit:utuh("tebas", if k == 1 then "angin_tebas" else "petir_tebas", f * CF(0, H * 0.5, 2 + 2 * k) * PUTAR(rad(70), 0, 0), V(W * 0.56, 8, W * 0.4), 0.8 - 0.2 * k)
	end
	local ekor = f * CF(0, H * 0.5, 3) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "gores", "gores", ekor, V(W, 1, H), 44, 2)
	kit:sembur(e.id .. "sengat", "sengat", f * CF(0, H * 0.5, -2), V(W, H, 2), 30, 1)
	alas(kit, "cahaya_petir", p, W * 0.7, 0, 1, 0.3)
	if e:tiap("jejak", kit.kini, 0.11) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = W * 0.34, rupa = "sambar", umur = 1.2, lanjut = true })
	end
end

-- ---------- Arus Tanah ----------
Gambar["A.ledakan|petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	if e:sekali("masuk") then
		hantam(kit, e, p + V(0, 1, 0), "tanah", 8, 1.2)
		kit:partikel("percik_petir", p + V(0, 1.5, 0), 20, ATAS, 1.2)
		e.sisa:tambah("petir", kit.kini, { p = p + V(0, 0.6, 0), r = 7 })
	end
	alas(kit, "sambar", p, 9, e.id, 1 - umur / a.lama)
	local titik, saat = e.titik, e.saat
	if not titik then
		return
	end
	local s = math.clamp(1 - (saat - kit.kini) / a.susul[3], 0, 1)
	for i, q in titik do
		-- garis emas yang menjalar di tanah ke arah korbannya
		if kit.kini < saat then
			local lalu = p
			local n = math.clamp(math.floor((q - p).Magnitude / 6), 2, 9)
			for k = 1, n do
				local v = k / n
				if v > s * 1.25 then
					break
				end
				local samping = V(-(q - p).Z, 0, (q - p).X)
				samping = if samping.Magnitude > 0.1 then samping.Unit else V(1, 0, 0)
				local x = pijak(kit, p:Lerp(q, v) + samping * ((acak(k + i * 9 + e.id) - 0.5) * 4 * sin(pi * v)))
				local d = x - lalu
				kit:utuh("bola", "retak_tanah", CFrame.lookAt((x + lalu) / 2 + V(0, 0.15, 0), x + V(0, 0.15, 0)), V(0.26, 0.12, d.Magnitude / 2 + 0.1))
				if (math.floor(t * 12) + k) % 3 == 0 then
					sambung(kit, lalu + V(0, 0.4, 0), x + V(0, 0.4, 0), 0.4, t, k + i * 11)
				end
				lalu = x
			end
			alas(kit, "lingkar_petir", q, a.susul[4] * (1.5 - 0.5 * s), t * 5, s, 0.35)
			alas(kit, "cahaya_tanah", q, a.susul[4] * 1.4 * s, 0, 1, 0.25)
			kit:utuh("retak", "retak_petir", Hiasan.datar(kit, q, 0.2) * PUTAR(0, i, 0), V(4.4 * s, 2.5 * s, 4.4 * s))
		else
			local u = kit.kini - saat
			if e:sekali("muncul" .. i) then
				hantam(kit, e, q + V(0, 1.5, 0), "petir", a.susul[4] * 1.2, 1.5)
				e.sisa:tambah("tanah", kit.kini, { p = q + V(0, 1, 0), r = 5 })
				e.sisa:tambah("petir", kit.kini, { p = q + V(0, 1, 0), r = 6 })
				kit:partikel("debu_tanah", q + V(0, 1, 0), 6, ATAS, 1)
			end
			-- taring batu berarus yang menusuk ke atas
			for k = 1, 6 do
				local w = k * 1.047 + i
				local besar = (if k == 6 then 3.4 else 1.9 + 0.7 * acak(k)) * kenyal(u / 0.13) * (1 - lunak((u - 0.6) / 0.3))
				if besar > 0.1 then
					local d = if k == 6 then V(0, 0, 0) else V(cos(w), 0, sin(w))
					local x = pijak(kit, q + d * 3.2)
					kit:utuh("taring", "batu", CFrame.lookAt(x - V(0, 0.4, 0), x + (if k == 6 then V(1, 0, 0) else d)) * PUTAR(-0.2, 0, 0), V(besar, besar * 1.15, besar))
					sambung(kit, x, x + V(0, besar * 3.4, 0) + d, 0.4, t, k, 1 - lunak((u - 0.4) / 0.4))
				end
			end
		end
	end
end
Habis["A.ledakan|petir+tanah"] = ya

-- ---------- Tembok Magnet ----------
Gambar["A.ledakan|tanah+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(pijak(kit, e.letak), e.arah)
	local hidup = sisa(umur, a.lama, 0.4)
	if e:sekali("angkat") then
		hantam(kit, e, e.letak + V(0, 3, 0), "petir", 9, 1.5)
		e.sisa:tambah("tanah", kit.kini, { p = e.letak + V(0, 1, 0), r = 7 })
	end
	-- lempeng temboknya melayang dan berputar pelan mengelilingi poros mendatar, disatukan arus
	local n = 5
	local letak = {}
	for i = 1, n do
		local x = (i - 3) / 2.45 * a.lebar * 0.5
		local naik = kenyal((umur - 0.04 * math.abs(i - 3)) / 0.35) * hidup
		local cf = f * CF(x, 2.2 + a.tinggi * 0.34 * naik + 0.5 * sin(t * 2 + i), 0) * PUTAR(0.12 * sin(t * 1.6 + i), 0.22 * sin(t * 1.1 + i * 2), 0.05 * sin(t + i))
		letak[i] = cf.Position
		kit:utuh("lempeng", if i % 2 == 0 then "batu_tua" else "batu", cf * CF(0, 0, 0), V(a.lebar / n / 2 * 0.98, a.tinggi * 0.30 * naik, 1.5))
		kit:utuh("retak", "retak_petir", cf * CF(0, 0, -1.9) * PUTAR(rad(-90), 0, i), V(2.2, 1.6, 3.4) * naik)
		kit:utuh("retak", "retak_petir", cf * CF(0, 0, 1.9) * PUTAR(rad(90), 0, i), V(2.2, 1.6, 3.4) * naik)
	end
	for i = 1, n - 1 do
		sambung(kit, letak[i] + V(0, 2.5 * sin(t * 5 + i), 0), letak[i + 1] - V(0, 2.5 * sin(t * 5 + i), 0), 0.7, t, i)
	end
	for s = -1, 1, 2 do
		kit:utuh("lembar", "arus", f * CF(0, 0.8, 2.4 * s) * PUTAR(rad(3 * sin(t * 6)), 0, 0), V(a.lebar * 0.52, a.tinggi, 1), 0.55 * hidup)
	end
	-- medan magnet: cincin besar yang mengisap ke arah temboknya
	for k = 0, 2 do
		local v = (t * 0.8 + k / 3) % 1
		local r = a.magnet * (1.05 - 0.75 * v)
		kit:utuh("rok", if k == 1 then "petir_pusar2" else "petir_pusar", f * CF(0, a.tinggi * 0.5, -4 * (1 - v)) * PUTAR(rad(-90), 0, 0) * PUTAR(0, -t * 7, 0), V(r, 3, r * 0.62), sin(pi * v) * 0.8 * hidup)
	end
	for i = 1, 8 do
		local w = i * 0.785 + t * 1.8
		local r = a.lebar * 0.56
		local b = 0.55 + 0.4 * acak(i)
		kit:utuh("batu", "batu_tua", f * CF(cos(w) * r, a.tinggi * 0.5 + sin(w) * a.tinggi * 0.5, 0.6 * sin(w * 2)) * PUTAR(w, w * 2, 0), V(b, b, b) * hidup)
	end
	kit:sembur(e.id .. "serap", "serap", f * CF(0, a.tinggi * 0.5, -3), V(a.lebar * 1.3, a.tinggi * 1.2, 14), 46 * hidup, 1.5)
	kit:sembur(e.id .. "sengat", "sengat", f * CF(0, a.tinggi * 0.5, 0), V(a.lebar, a.tinggi, 1), 16 * hidup, 0.9)
	alas(kit, "lingkar_petir", f.Position, a.lebar * 0.55, t, 0.8 * hidup, 0.3)
	alas(kit, "rengkah", f.Position, a.lebar * 0.5, e.id, hidup)
end
Habis["A.ledakan|tanah+petir"] = function(kit, e, p, kini)
	e.sisa:tambah("runtuh", kini, { p = p, arah = V(e.arah.X, 0, e.arah.Z).Unit, lebar = e.angka.lebar, tinggi = 11 })
	hantam(kit, e, p + V(0, 3, 0), "petir", 8, 1.2)
	return true
end

-- ================== racikan ==================
-- ---------- Kilat Surya: matahari kecil yang berpijar putih ----------
Gambar["R.serang|api+petir"] = function(kit, e, umur, m, t)
	local p, r = e.letak, e.angka.r * kenyal(umur / 0.15)
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("bola", "kilat_inti", CF(p), V(r, r, r) * 0.9)
	kit:utuh("bola", "api_bola", CF(p) * PUTAR(t * 6, t * 8, 0), V(r, r, r) * 1.12, 0.55)
	kit:utuh("bola", "arus", CF(p) * PUTAR(t * 11, t * 7, 0), V(r, r, r) * 1.45)
	-- mahkota sinar yang berputar
	for i = 1, 10 do
		local g = f * PUTAR(0, 0, t * 3 + i * 0.628)
		local l = r * (if i % 2 == 0 then 1.15 else 0.75) * (1 + 0.2 * sin(t * 19 + i * 2))
		kit:utuh("lidah", if i % 2 == 0 then "api_inti" else "api", g * CF(0, r * 0.7, 0), V(l * 0.62, l, l * 0.62))
	end
	for k = 1, 2 do
		kit:utuh("piring", if k == 1 then "api_pusar_inti" else "petir_pusar", f * CF(0, 0, k * 0.8) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 12 * (if k == 1 then 1 else -1), 0), V(r * 2.3, 1, r * 2.3), 0.9)
	end
	local lalu = math.min(16, (p - e.asal).Magnitude)
	if lalu > 3 then
		sambung(kit, p - e.arah * lalu, p, 1.1, t, 1)
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "api", "semburan", ekor, V(r, 0.4, r), 40, 1.3)
	kit:sembur(e.id .. "percik", "percik_petir", ekor, V(r, 0.4, r), 30, 1)
	kit:sembur(e.id .. "pijar", "pijar_petir", CF(p), V(0.1, 0.1, 0.1), 24, 2.4)
	alas(kit, "cahaya_petir", p, 13, 0, 1, 0.3)
end
Habis["R.serang|api+petir"] = function(kit, e, p, kini)
	local r = e.angka.ledak
	kit:partikel("kilat_petir", p, 3, ATAS, 3.4)
	kit:partikel("kilat", p, 2, ATAS, 3)
	hantam(kit, e, p + V(0, 1, 0), "petir", r, 2.2)
	for i = 1, 6 do
		local w = i * 1.047
		kit:partikel("ledakan", p + V(cos(w), 0.4, sin(w)) * r * 0.45, 1, ATAS, 1.3)
	end
	for k = 0, 2 do
		e.sisa:tambah("cincin", kini + 0.05 * k, { p = p, r = r * (1.3 - 0.2 * k), arah = if k == 0 then ATAS else V(cos(k * 2), 0.7, sin(k * 2)), rupa = if k == 1 then "petir_pusar" else "api_pusar_inti" })
	end
	e.sisa:tambah("api", kini, { p = p, r = r })
	kit:bunyi("ledak", p, 1)
	return true
end

-- ---------- Obor Badai: obor raksasa yang menyambar ----------
Gambar["R.tahan|api+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur - a.tunda
	local hidup = sisa(umur, a.lama, 0.4)
	if u < 0 then
		alas(kit, "lingkar_petir", p, a.r * (1.3 - umur), t * 4, 1, 0.3)
		alas(kit, "lingkar_api", p, a.r * 0.8, -t * 4, 1, 0.42)
		return
	end
	if e:sekali("naik") then
		hantam(kit, e, p + V(0, 1, 0), "api", 9, 1.3)
		e.sisa:tambah("batu", kit.kini, { p = p, r = 3 })
	end
	local naik = kenyal(u / 0.3) * hidup
	local h = a.tinggi * naik
	kit:utuh("menara", "besi", CF(p), V(1.9, h * 0.86 / 6.4, 1.9))
	local cawan = p + V(0, h * 0.80, 0)
	kit:utuh("rok", "logam", CF(cawan - V(0, 0.8, 0)) * PUTAR(0, 0, 0), V(2.5, 3.6, 2.5) * naik)
	-- nyala besar bertudung kilat
	for i = 1, 7 do
		local w = i * 0.8976
		local s = (if i == 7 then 7.5 else 4.6 + 1.2 * acak(i)) * naik
		Hiasan.api(kit, CF(cawan + (if i == 7 then V(0, 0.3, 0) else V(cos(w) * 1.3, 0.3, sin(w) * 1.3))) * PUTAR(0, -w, rad(12)), s, t, i)
	end
	kit:sembur(e.id .. "api", "kobar", CF(cawan + V(0, 2.4, 0)), V(2.2, 0.5, 2.2), 22 * hidup, 0.9)
	kit:sembur(e.id .. "bara", "bara", CF(cawan + V(0, 2, 0)), V(3, 2, 3), 20 * hidup, 1.2)
	for k = 1, 3 do
		local w = t * 4 + k * 2.09
		sambung(kit, cawan + V(cos(w), 0.2, sin(w)) * 2.6, cawan + V(cos(w + 2) * 1.2, 5.5, sin(w + 2) * 1.2), 0.45, t, k)
	end
	kit:utuh("rok", "petir_pusar", CF(cawan + V(0, 2.6, 0)) * PUTAR(0, t * 9, 0), V(3.6, 4, 3.6) * naik, 0.7)
	alas(kit, "lingkar_petir", p, a.sambar[3] * 0.5, t * 0.6, 0.5 * hidup, 0.3)
	alas(kit, "cahaya_api", p, 15, 0, 0.9 * hidup, 0.22)
	alas(kit, "sambar", p, 7, e.id, hidup)
end

-- ---------- Medan Percikan ----------
Gambar["R.area|api+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal(umur / 0.35)
	local hidup = sisa(umur, a.lama, 0.35)
	alas(kit, "sambar", p, a.r * 1.02 * buka, e.id, hidup)
	alas(kit, "lingkar_api", p, a.r * buka, t * 0.6, 0.55 * hidup, 0.3)
	alas(kit, "lingkar_petir", p, a.r * 0.72 * buka, -t * 0.9, 0.45 * hidup, 0.4)
	alas(kit, "cahaya_petir", p, a.r * 1.2, 0, 0.6 * hidup, 0.22)
	-- ladang ranjau percik: benih menyala berbaris melingkar, melompat-lompat, disambung busur
	local titik = {}
	for i = 1, 14 do
		local r = a.r * 0.88 * math.sqrt((i - 0.4) / 14)
		local w = i * 2.39996 + e.id
		local lompat = math.abs(sin(t * 3.2 + i * 1.7))
		local q = pijak(kit, p + V(cos(w) * r, 0, sin(w) * r)) + V(0, 0.6 + 1.5 * lompat, 0)
		titik[i] = q
		local s = (0.42 + 0.14 * lompat) * kenyal((umur - 0.02 * i) / 0.25) * hidup
		kit:utuh("bola", "api_bola", CF(q) * PUTAR(t * 4, i, 0), V(s, s, s) * 1.5)
		if i % 2 == 0 then
			Hiasan.api(kit, CF(q), 2.2 * hidup, t, i)
		else
			kit:utuh("bola", "arus", CF(q) * PUTAR(t * 8, t * 5 + i, 0), V(s, s, s) * 2.4)
		end
	end
	for i = 1, 6 do
		local g = math.floor(t * 7) + i * 5
		local x, y = titik[1 + math.floor(acak(g) * 13.99)], titik[1 + math.floor(acak(g + 2) * 13.99)]
		if x ~= y then
			sambung(kit, x, y, 0.4, t, i, hidup)
		end
	end
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.8, 0)), V(a.r * 1.4, 0.5, a.r * 1.4), 26 * hidup, 1.2)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 1.5, 0)), V(a.r * 1.5, 1.5, a.r * 1.5), 24 * hidup, 0.9)
end

-- ---------- Ekor Komet ----------
Gambar["R.gerak|api+petir"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = hadap(p, e.arah)
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:utuh("tebas", "api_tebas", f * CF(0, 0.4, -2.4) * PUTAR(rad(-14), 0, 0), V(4.4, 8, 4.4))
	kit:utuh("tebas", "petir_tebas", f * CF(0, 0.4, -2.2) * PUTAR(rad(-14), 0, rad(90)), V(4.0, 8, 4.0))
	kit:utuh("bola", "arus", f * PUTAR(t * 9, 0, t * 5), V(3, 3, 3))
	for k = 1, 5 do
		local w = k * 1.257 + t * 9
		local l = 4.2 + 1.4 * acak(k)
		kit:utuh("lidah", if k % 2 == 0 then "api_inti" else "api", ekor * CF(cos(w) * 1.1, 0, sin(w) * 1.1) * PUTAR(0, t * 9 + k, 0) * PUTAR(rad(6), 0, 0), V(2.2, l, 2.2))
	end
	local lalu = math.min(22, (p - e.asal).Magnitude)
	if lalu > 3 then
		local a = p - f.LookVector * lalu
		sambung(kit, a, p, 1.2, t, 3)
		sambung(kit, a + V(0, 1.5, 0), p, 0.8, t, 9, 1, "kilat_ungu")
	end
	kit:sembur(e.id .. "api", "semburan", ekor, V(2.4, 0.4, 2.4), 60, 1.8)
	kit:sembur(e.id .. "percik", "percik_petir", ekor, V(3, 0.4, 3), 40, 1.1)
	if e:tiap("jejak", kit.kini, 0.05) then
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, p), r = 4, rupa = if e.id % 2 == 0 then "sambar" else "gosong", umur = 2, lanjut = true })
	end
	alas(kit, "cahaya_api", p, 11, 0, 1, 0.3)
end

-- ---------- Jarum Kilat ----------
Gambar["R.serang|es+petir"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("tombak", "es_terang", f * PUTAR(0, 0, t * 20), V(0.75, 0.75, 3.2))
	kit:utuh("tombak", "kilat_halo", f * PUTAR(0, 0, t * 20), V(1.15, 1.15, 3.7), 0.8)
	local lalu = math.min(34, (p - e.asal).Magnitude)
	if lalu > 2 then
		local a = p - e.arah * lalu
		sambung(kit, a, p, 0.32, t, 1)
		kit:utuh("tiang", "es_pusar", CFrame.lookAt(p, a) * PUTAR(rad(-90), 0, 0) * PUTAR(0, -t * 7, 0), V(0.3, lalu / 6.5, 0.3))
		kit:utuh("tiang", "arus_es", CFrame.lookAt(p, a) * PUTAR(rad(-90), 0, 0) * PUTAR(0, t * 9, 0), V(0.55, lalu / 6.5, 0.55), 0.9)
	end
	for k = 1, 3 do
		local v = (t * 5 + k / 3) % 1
		local r = 0.5 + 2.0 * v
		kit:utuh("rok", if k == 2 then "petir_pusar" else "es_pusar", f * CF(0, 0, 9 * v) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 11, 0), V(r, 1.2, r), 1 - v)
	end
	kit:sembur(e.id .. "keping", "keping", f * PUTAR(rad(90), 0, 0), V(0.4, 0.4, 0.4), 40, 0.8)
	kit:sembur(e.id .. "sengat", "sengat", CF(p), V(1, 1, 1), 24, 0.6)
	alas(kit, "cahaya_es", p, 7, 0, 1, 0.3)
end
Habis["R.serang|es+petir"] = function(kit, e, p, kini)
	hantam(kit, e, p, "es", 5, 1)
	kit:partikel("percik_petir", p, 16, -e.arah, 1.1)
	e.sisa:tambah("es", kini, { p = p, r = 5 })
	return true
end

-- ---------- Tembok Prisma ----------
Gambar["R.tahan|es+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(pijak(kit, e.letak), e.arah)
	local hidup = sisa(umur, a.lama, 0.4)
	-- deretan prisma segitiga yang tegak, disisipi arus, memancarkan pelangi tipis ke depan
	local n = 5
	for i = 1, n do
		local x = (i - 3) / n * a.lebar
		local naik = kenyal((umur - 0.05 * math.abs(i - 3)) / 0.3) * hidup
		local q = pijak(kit, (f * CF(x, 0, 0)).Position)
		local cf = CF(q) * f.Rotation * PUTAR(0, rad(30 + 60 * (i % 2)) + 0.1 * sin(t + i), 0)
		kit:utuh("permata", if i % 2 == 0 then "es" else "es_terang", cf * CF(0, a.tinggi * 0.5 * naik, 0), V(a.lebar / n * 1.02, a.tinggi * 0.86 * naik, 2.6))
		kit:utuh("gugus", "es", cf * CF(0, -0.2, 0), V(1.5, 1.3 * naik, 1.5))
		if i < n then
			local b = pijak(kit, (f * CF(x + a.lebar / n, 0, 0)).Position)
			for k = 1, 2 do
				sambung(kit, q + V(0, a.tinggi * (0.2 + 0.35 * k), 0), b + V(0, a.tinggi * (0.85 - 0.3 * k), 0), 0.36, t, i * 3 + k, hidup)
			end
		end
	end
	for k = -1, 1 do
		kit:utuh("lembar", if k == 0 then "arus_es" else "arus", f * CF(k * a.lebar * 0.33, 0.6, -1.2 - 0.6 * sin(t * 2 + k)) * PUTAR(rad(5), 0, 0), V(a.lebar * 0.17, a.tinggi * 0.92, 1), 0.5 * hidup)
	end
	kit:sembur(e.id .. "kerlip", "kerlip", f * CF(0, a.tinggi * 0.5, -1), V(a.lebar, a.tinggi, 1), 20 * hidup, 1.1)
	kit:sembur(e.id .. "sengat", "sengat", f * CF(0, a.tinggi * 0.5, 0), V(a.lebar, a.tinggi, 1), 12 * hidup, 0.8)
	alas(kit, "beku", f.Position, a.lebar * 0.5, e.id, hidup)
	alas(kit, "cahaya_es", f.Position, a.lebar * 0.65, 0, 0.8 * hidup, 0.28)
end

-- ---------- Danau Kaca ----------
Gambar["R.area|es+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = rampas(umur / 0.4)
	local hidup = sisa(umur, a.lama, 0.3)
	-- permukaan kaca rata yang mengilap, arus berenang di bawahnya
	alas(kit, "beku", p, a.r * 1.06 * buka, e.id, hidup, 0.14)
	alas(kit, "es_terang", p, a.r * 0.96 * buka, e.id * 2, 0.24 * hidup, 0.3)
	alas(kit, "sambar", p, a.r * 0.8 * buka, t * 0.25, 0.8 * hidup, 0.42)
	alas(kit, "lingkar_es", p, a.r * 1.1 * buka, t * 0.5, hidup, 0.5)
	alas(kit, "cahaya_es", p, a.r * 1.35, 0, 0.3 * hidup, 0.2)
	for i = 1, 16 do
		local w = i * 0.3927
		local s = (1.1 + 0.9 * acak(i + 2)) * kenyal((umur - 0.015 * i) / 0.25) * hidup
		local q = pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * (0.98 + 0.05 * sin(i * 3)))
		kit:utuh("gugus", if i % 2 == 0 then "es_terang" else "es", CF(q - V(0, 0.2, 0)) * PUTAR(0, i * 2, 0), V(s, s * 0.95, s))
	end
	for i = 1, 5 do
		local g = math.floor(t * 5) + i * 4
		local w, w2 = acak(g) * 6.28, acak(g + 1) * 6.28
		sambung(kit, pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * 0.75) + V(0, 0.6, 0), pijak(kit, p + V(cos(w2), 0, sin(w2)) * a.r * 0.4) + V(0, 0.6, 0), 0.5, t, i, hidup)
	end
	kit:sembur(e.id .. "kerlip", "kerlip", CF(p + V(0, 1, 0)), V(a.r * 1.5, 1, a.r * 1.5), 16 * hidup, 1)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.8, 0)), V(a.r * 1.5, 0.4, a.r * 1.5), 8 * hidup, 1)
end

-- ---------- Kedip Cermin ----------
Gambar["R.gerak|es+petir"] = function(kit, e, umur, m, t)
	badanKilat(kit, e, umur, t)
	kit:utuh("permata", "es_terang", CF(e.letak) * PUTAR(0, t * 12, 0), V(3, 4.4, 3), 0.8)
	kit:sembur(e.id .. "keping", "keping", CF(e.letak), V(2, 3, 2), 60, 1.1)
end
Habis["R.gerak|es+petir"] = Habis["petir:gerak"]
Gambar["G.cermin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	if e.darat or u >= 1 then
		if e:sekali("pecah") then
			hantam(kit, e, p + V(0, 3, 0), "es", a.r, 1.9)
			hantam(kit, e, p + V(0, 3, 0), "petir", a.r * 0.8, 1.4)
			e.sisa:tambah("es", kit.kini, { p = p + V(0, 3, 0), r = a.r * 0.8, n = 20 })
			e.sisa:tambah("petir", kit.kini, { p = p + V(0, 3, 0), r = a.r })
			kit:bunyi("pecah", p, 1)
		end
		return
	end
	-- cermin tegak berbingkai kristal, retaknya merambat sampai meledak
	local s = kenyal(umur / 0.18) * (1 + 0.05 * sin(t * 40) * u)
	local f = hadap(p + V(0, 3.6, 0), e.arah)
	kit:utuh("piring", "es_terang", f * PUTAR(rad(90), 0, 0), V(2.5, 3, 3.5) * s)
	kit:utuh("retak", "retak_petir", f * CF(0, 0, -0.4) * PUTAR(rad(-90), 0, 0), V(2.4 * u, 2, 3.3 * u))
	for i = 1, 10 do
		local w = i * 0.628
		kit:utuh("kristal", if i % 2 == 0 then "es" else "es_terang", f * CF(cos(w) * 2.5 * s, sin(w) * 3.5 * s, 0) * PUTAR(0, 0, w - pi / 2), V(0.62, 0.55, 0.62) * s)
	end
	for i = 1, 2 do
		local w = math.floor(t * 15) + i * 3
		sambung(kit, f.Position, (f * CF(cos(w) * 4, sin(w) * 4.5, 0)).Position, 0.4 * u + 0.15, t, i)
	end
	alas(kit, "lingkar_petir", p, a.r * (1.2 - 0.2 * u), t * (2 + 6 * u), 0.5 + 0.5 * u, 0.3)
end
Habis["G.cermin"] = ya

-- ---------- Slash Kilat ----------
Gambar["R.serang|angin+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local s = a.lebar / 1.99 * kenyal(umur / 0.12) * 1.4
	for k = 1, 3 do
		kit:utuh("tebas", if k == 2 then "angin_tebas" else "petir_tebas", f * CF(0, 3.4 + 0.4 * k, s * 0.62 + 1.4 * (k - 1)) * PUTAR(rad(30), 0, rad(32 - 32 * (k - 1))), V(s, s * 1.8, s) * (1.05 - 0.1 * k), 1.1 - 0.2 * k)
	end
	-- kilat berlari di sepanjang mata pisaunya
	local titik = {}
	for i = 0, 6 do
		local w = rad(-62 + 124 * i / 6)
		titik[i] = (f * CF(sin(w) * s, 3.6 + 1.6 * sin(w), -cos(w) * s + s * 0.62)).Position
	end
	for i = 1, 6 do
		sambung(kit, titik[i - 1], titik[i], 0.55, t, i)
	end
	for i = 1, 2 do
		local x = titik[math.floor(acak(math.floor(t * 12) + i) * 6.99)]
		sambung(kit, x, pijak(kit, x), 0.5, t, i + 20)
	end
	local ekor = f * CF(0, 3, 1.5) * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "gores", "gores", ekor, V(a.lebar, 0.5, 3), 40, 1.9)
	kit:sembur(e.id .. "percik", "percik_petir", ekor, V(a.lebar, 0.5, 3), 40, 1)
	alas(kit, "cahaya_petir", p, a.lebar * 0.7, 0, 1, 0.3)
end
Habis["R.serang|angin+petir"] = function(kit, e, p)
	kit:partikel("gores", p + V(0, 3, 0), 14, e.arah, 1.4)
	kit:partikel("percik_petir", p + V(0, 3, 0), 16, e.arah, 1.1)
	return true
end

-- ---------- Sangkar Badai ----------
Gambar["R.tahan|angin+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.35)
	local tutup = kenyal(umur / 0.35) * (0.8 + 0.2 * hidup)
	local r = a.r * tutup
	-- dinding awan gelap yang berputar, kisi kilat, dan kubah arus di atasnya
	for k = 1, 3 do
		kit:utuh("rok", if k == 2 then "petir_pusar" else "badai_pusar", CF(p + V(0, 2.6 * (k - 1), 0)) * PUTAR(0, t * (3 + k) * (if k == 2 then -1 else 1), 0), V(r * 1.04, 11, r * 1.04), 0.95 * hidup)
	end
	kit:utuh("kubah", "arus", CF(p) * PUTAR(0, t * 0.8, 0), V(r, a.tinggi * 1.05 * tutup, r), 0.75 * hidup)
	local pucuk = p + V(0, a.tinggi * 1.12 * tutup, 0)
	for i = 1, 8 do
		local w = i * 0.785 + t * 0.35
		local q = pijak(kit, p + V(cos(w), 0, sin(w)) * r)
		sambung(kit, q, q + V(-cos(w) * r * 0.12, a.tinggi * 0.62, -sin(w) * r * 0.12), 0.5, t, i, hidup)
		if i % 2 == 0 then
			sambung(kit, q + V(-cos(w) * r * 0.12, a.tinggi * 0.62, -sin(w) * r * 0.12), pucuk, 0.5, t, i + 10, hidup)
		end
	end
	kit:sembur(e.id .. "awan", "awan_badai", CF(pucuk), V(r * 1.2, 1.5, r * 1.2), 16 * hidup, 1.5)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, a.tinggi * 0.5, 0)), V(r * 2, a.tinggi, r * 2), 22 * hidup, 1.1)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 2, 0)), V(r * 1.8, 3, r * 1.8), 14 * hidup, 1.6)
	alas(kit, "lingkar_petir", p, r * 1.05, -t, hidup, 0.3)
	alas(kit, "sambar", p, r * 0.9, e.id, 0.9 * hidup)
end

-- ---------- Awan Guntur ----------
Gambar["R.area|angin+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal(umur / 0.5) * sisa(umur, a.lama, 0.5)
	local atas = p + V(0, a.tinggi * 0.92, 0)
	-- gumpalan awan padat dari kepulan yang berputar pelan, perutnya menyala saat berkilat
	for i = 1, 7 do
		local w = i * 0.8976 + t * 0.25
		local jauh = if i == 7 then 0 else a.r * 0.52
		local s = (if i == 7 then 5.2 else 3.4 + 0.9 * acak(i)) * buka
		kit:utuh("batu", "awan_badai", CF(atas + V(cos(w) * jauh, 0.8 * sin(t + i), sin(w) * jauh)) * PUTAR(0, t * 0.6 + i, 0), V(s, s * 0.62, s))
	end
	kit:utuh("piring", "badai_pusar", CF(atas - V(0, 1.6, 0)) * PUTAR(0, t * 3, 0), V(a.r * 1.25, 6, a.r * 1.25) * buka)
	kit:utuh("piring", "petir_pusar", CF(atas - V(0, 2.0, 0)) * PUTAR(0, -t * 4, 0), V(a.r * 0.8, 4, a.r * 0.8) * buka, 0.55 + 0.45 * acak(math.floor(t * 10)))
	kit:sembur(e.id .. "awan", "awan_badai", CF(atas), V(a.r * 1.7, 2, a.r * 1.7), 24 * buka, 1.5)
	for i = 1, 3 do
		local g = math.floor(t * 9) + i * 3
		if acak(g) > 0.4 then
			local w = acak(g + 1) * 6.28
			local q = p + V(cos(w), 0, sin(w)) * a.r * 0.8 * acak(g + 2)
			sambung(kit, atas - V(0, 2, 0) + V(cos(w), 0, sin(w)) * 3, pijak(kit, q), 0.6, t, i, buka)
		end
	end
	-- hujan tipis di bawahnya
	kit:sembur(e.id .. "hujan", "tetes", CF(atas - V(0, 2, 0)) * PUTAR(pi, 0, 0), V(a.r * 1.6, 0.5, a.r * 1.6), 50 * buka, 1.4)
	alas(kit, "awan_badai", p, a.r * 0.1, 0, 0.1)
	alas(kit, "lingkar_petir", p, a.sambar[3], t * 0.8, 0.6 * buka, 0.3)
	alas(kit, "cahaya_petir", p, a.r * 1.3, 0, 0.5 * buka, 0.22)
end

-- ---------- Langkah Badai ----------
Gambar["R.gerak|angin+petir"] = function(kit, e, umur, m, t)
	local p = e.letak
	local dasar = pijak(kit, p)
	local f = hadap(p, e.arah)
	-- badannya pecah jadi badai kecil yang miring ke depan
	for k = 1, 3 do
		kit:utuh("corong", if k == 2 then "petir_pusar" else "badai_pusar", CF(dasar) * f.Rotation * PUTAR(rad(-20), 0, 0) * PUTAR(0, t * (12 + 4 * k), 0), V(3.5 - 0.6 * k, 2.7 - 0.2 * k, 3.5 - 0.6 * k), 1 - 0.12 * k)
	end
	for i = 1, 4 do
		local w = i * 1.571 + math.floor(t * 16)
		sambung(kit, p, p + V(cos(w), 0.8 * sin(w * 2), sin(w)) * 4.6, 0.45, t, i, 1, if i % 2 == 0 then "kilat_ungu" else nil)
	end
	local lalu = math.min(16, (p - e.asal).Magnitude)
	if lalu > 3 then
		sambung(kit, p - f.LookVector * lalu, p, 0.9, t, 11)
	end
	kit:sembur(e.id .. "gores", "gores", f * PUTAR(rad(90), 0, 0), V(5, 0.5, 6), 60, 2)
	kit:sembur(e.id .. "awan", "awan_badai", CF(p), V(3, 4, 3), 26, 0.8)
	kit:sembur(e.id .. "daun", "daun", CF(p), V(4, 3, 4), 14, 1.2)
	alas(kit, "cahaya_petir", p, 9, 0, 1, 0.3)
	if e:tiap("jejak", kit.kini, 0.07) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 4, rupa = "sambar", umur = 1.3, lanjut = true })
	end
end

return { Gambar = Gambar, Habis = Habis, badanKilat = badanKilat, tandaLangit = tandaLangit }
