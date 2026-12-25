--!strict
-- Gambar jurus tanah: enam skill, combo arena yang melibatkan tanah, racikannya, Meteor, dan benda yang ditinggalkannya.
-- Kunci "R." memakai elemen menurut abjad.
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
local function lalu(e: any, jauh: number): number
	return math.min(jauh, (e.letak - e.asal).Magnitude)
end

-- Ekor batu yang terbang: debu, kerikil, dan garis pasir
local function ekorBatu(kit, e, f: CFrame, r: number, banyak: number)
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "debu", "debu_tanah", ekor, V(r, 0.4, r), 18 * banyak, 0.35 + r * 0.16)
	kit:sembur(e.id .. "kerikil", "kerikil", ekor, V(r * 1.4, 0.4, r * 1.4), 26 * banyak, 0.9)
	kit:sembur(e.id .. "pasir", "pasir", ekor, V(r * 1.8, 0.4, r * 1.8), 22 * banyak, 1.1)
end
local function robohBatu(kit, e, kini: number, lebar: number, tinggi: number, rupa: string?)
	local d = V(e.arah.X, 0, e.arah.Z)
	e.sisa:tambah("runtuh", kini, { p = pijak(kit, e.asal), arah = if d.Magnitude > 0.1 then d.Unit else V(0, 0, -1), lebar = lebar, tinggi = tinggi, rupa = rupa })
end

-- ---------- Bola Batu ----------
Gambar["tanah:serang"] = function(kit, e, umur, m, t)
	local p = e.letak
	local r = e.angka.r * kenyal(umur / 0.16)
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("batu", "batu", f * PUTAR(-t * 8, 0.4, t * 2), V(r, r, r) * 1.04)
	-- pecahan kecil yang ikut mengorbit
	for i = 1, 4 do
		local w = i * 1.571 + t * 6
		local b = r * (0.16 + 0.08 * acak(i))
		kit:utuh("batu", "batu_tua", f * CF(cos(w) * r * 1.35, sin(w) * r * 1.35, r * (0.4 + 0.3 * i)) * PUTAR(w, t * 5, 0), V(b, b, b))
	end
	kit:utuh("rok", "tanah_pusar", f * CF(0, 0, r * 0.3) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 10, 0), V(r * 1.4, r * 2.6, r * 1.4), 0.65)
	ekorBatu(kit, e, f, r, 1)
	alas(kit, "cahaya_tanah", p, r * 2.4, 0, 0.6, 0.3)
end
Habis["tanah:serang"] = function(kit, e, p, kini)
	hantam(kit, e, p, "tanah", e.angka.ledak, 1.1)
	e.sisa:tambah("tanah", kini, { p = p, r = e.angka.ledak })
	return true
end

-- ---------- Tembok Tanah ----------
-- lempeng besar yang naik bergantian; dipakai juga oleh Tembok Duri
local function tembokBatu(kit, e, umur, t, lebar, tinggi, rupa: string?, rupa2: string?)
	local f = hadap(pijak(kit, e.letak), e.arah)
	local turun = lunak((umur - e.angka.lama + 0.35) / 0.35)
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
	for i = 1, 5 do
		local x = (i - 3) / 5 * lebar
		local mulai = 0.05 * math.abs(i - 3)
		local naik = kenyal((umur - mulai) / 0.26) * (1 - turun)
		local q = pijak(kit, (f * CF(x, 0, 0.35 * (i % 2) - 0.2)).Position)
		local h = tinggi * (1.04 - 0.05 * math.abs(i - 3) + 0.07 * (i % 2))
		if naik > 0.02 then
			local cf = CF(q + V(0, h * (naik - 0.5) - 0.2, 0)) * f.Rotation * PUTAR(0, 0.10 * (i % 3 - 1) + (i % 2) * pi, 0.03 * (i - 3)) * CF(goyah * 0.22 * sin(t * 70 + i), 0, 0)
			kit:utuh("lempeng", if i % 2 == 0 then (rupa2 or "batu_tua") else (rupa or "batu"), cf, V(lebar / 5 / 2 * 1.12, h / 3, 1.6))
			-- urat menyala di mukanya saat baru naik
			local hangat = 1 - lunak((umur - 0.2) / 0.9)
			if hangat > 0.05 then
				kit:utuh("retak", "retak_tanah", CF(q + V(0, h * naik * 0.52, 0)) * f.Rotation * CF(0, 0, -2.2) * PUTAR(rad(-90), 0, i), V(1.6, 1.2, 2.6), hangat)
			end
		end
		if e:sekali("naik" .. i) then
			kit:partikel("debu_tanah", q + V(0, 0.8, 0), 2, ATAS, 0.9)
			kit:partikel("kerikil", q + V(0, 1, 0), 7, ATAS, 1.1)
		end
	end
	return f, turun
end
Gambar["tanah:tahan"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, turun = tembokBatu(kit, e, umur, t, a.lebar, a.tinggi)
	-- undakan di belakang untuk berpijak
	for i = -1, 1 do
		local naik = kenyal((umur - 0.14 - 0.04 * math.abs(i)) / 0.24) * (1 - turun)
		local q = pijak(kit, (f * CF(i * 4.7, 0, 3)).Position)
		kit:utuh("panggung", if i == 0 then "batu_tua" else "batu", CF(q - V(0, 0.3 + 5 * (1 - naik), 0)) * f.Rotation, V(2.35, 5 / 0.8, 1.55))
	end
	for i = 1, 8 do
		local b = (0.6 + 0.6 * acak(i)) * kenyal((umur - 0.2) / 0.2) * (1 - turun)
		local q = pijak(kit, (f * CF((i - 4.5) / 4 * a.lebar * 0.52, 0, if i % 2 == 0 then -2.5 else 4.9)).Position)
		kit:utuh("batu", "batu_tua", CF(q + V(0, b * 0.3, 0)) * PUTAR(i, i * 2, 0), V(b, b, b * 1.2))
	end
	for i = -1, 1 do
		alas(kit, "rengkah", (f * CF(i * a.lebar * 0.3, 0, 0)).Position, a.lebar * 0.30, i + e.id, 1 - turun)
	end
	kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 0.6, 0), V(a.lebar, 0.4, 5), if umur < 0.5 then 40 else 3, 0.8)
	if e:sekali("guncang") then
		kit:bunyi("tanah", e.letak, 1)
		kit:getar(0.4, e.letak)
	end
end
Habis["tanah:tahan"] = function(kit, e, p, kini, sebab)
	if sebab == "habis" or sebab == "remuk" or sebab == "pecah" then
		robohBatu(kit, e, kini, e.angka.lebar, e.angka.tinggi)
		kit:partikel("debu_tanah", p + V(0, 3, 0), 9, ATAS, 1.3)
		kit:partikel("kerikil", p + V(0, 5, 0), 18, ATAS, 1.3)
		kit:bunyi("tanah", p, 0.9)
		kit:getar(0.3, p)
	end
	return true
end

-- ---------- Hentakan Tanah ----------
Gambar["tanah:area"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur - a.tunda
	local hidup = sisa(umur, a.lama, 0.5)
	if u < 0 then
		local s = umur / a.tunda
		kit:utuh("retak", "retak_tanah", Hiasan.datar(kit, p, 0.2) * PUTAR(0, e.id, 0), V(a.r * 1.15 * s, 1.5 + 2 * s, a.r * 1.15 * s))
		alas(kit, "lingkar_tanah", p, a.r * (1.15 - 0.15 * s), t * 2, 1, 0.3)
		alas(kit, "cahaya_tanah", p, a.r * 1.2 * s, 0, 1, 0.22)
		-- kerikil di tanah melompat makin tinggi, isyarat akan meledak
		kit:sembur(e.id .. "getar", "kerikil", CF(p + V(0, 0.2, 0)), V(a.r * 1.6, 0.2, a.r * 1.6), 60 * s, 0.7)
		return
	end
	if e:sekali("hentak") then
		hantam(kit, e, p + V(0, 1.5, 0), "tanah", a.r * 1.1, 2)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.5, 0), r = a.r * 0.8, n = 14 })
		for i = 1, 8 do
			local w = i * 0.785
			kit:partikel("debu_tanah", p + V(cos(w) * a.r * 0.8, 0.8, sin(w) * a.r * 0.8), 1, ATAS, 1.3)
		end
	end
	-- dua gelang lempeng tanah yang terangkat bergelombang dari tengah ke luar
	for k = 1, 3 do
		local n = 5 + 4 * k
		local R = a.r * (0.10 + 0.27 * k)
		local mulai = 0.06 * (k - 1)
		local v = u - mulai
		local naik = kenyal(v / 0.14) * (1 - 0.55 * lunak((v - 0.35) / 0.35)) * hidup
		if v > 0 then
			for i = 1, n do
				local w = i / n * 6.283 + k * 0.7 + e.id
				local q = pijak(kit, p + V(cos(w), 0, sin(w)) * R)
				local h = (4.4 - 0.7 * k + 1.2 * acak(i + k * 9)) * naik
				kit:utuh("lempeng", if (i + k) % 2 == 0 then "batu" else "batu_tua", CFrame.lookAt(q, q + V(cos(w), 0, sin(w))) * PUTAR(rad(-30 - 8 * k), 0, 0) * CF(0, h * 0.28, 0), V(R * 3 / n, h / 3, 1.0))
			end
		end
	end
	alas(kit, "rengkah", p, a.r * 1.12, e.id, hidup)
	kit:utuh("retak", "retak_tanah", Hiasan.datar(kit, p, 0.26) * PUTAR(0, e.id, 0), V(a.r * 1.15, 3, a.r * 1.15), (1 - lunak(u / 0.9)) * hidup)
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.8, 0)), V(a.r * 1.7, 0.5, a.r * 1.7), 10 * hidup, 1)
end
Habis["tanah:area"] = ya

-- ---------- Pilar Naik ----------
local function pilar(kit, e, p: Vector3, tinggi: number, r: number, naik: number, i: number)
	kit:utuh("pilar", if i % 2 == 0 then "batu" else "batu_tua", CF(p - V(0, tinggi * (1 - naik) + 0.3, 0)) * PUTAR(0, i * 1.3, 0), V(r, (tinggi + 0.3) / 4.1, r))
end
Gambar["tanah:gerak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local naik = kenyal(umur / 0.2) * sisa(umur, a.lama, 0.4)
	pilar(kit, e, p, a.tinggi, 3, naik, 2)
	for i = 1, 5 do
		local w = i * 1.257 + 0.4
		pilar(kit, e, p + V(cos(w), 0, sin(w)) * 3.1, a.tinggi * (0.28 + 0.34 * acak(i + 2)), 1.25, kenyal((umur - 0.04 * i) / 0.2) * sisa(umur, a.lama, 0.4), i)
	end
	if e:sekali("naik") then
		hantam(kit, e, p + V(0, 1, 0), "tanah", 8, 1.2)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.5, 0), r = 6 })
	end
	if umur < 0.35 then
		-- angin yang terdesak ke atas
		local r = 4 + 9 * umur
		kit:utuh("rok", "tanah_pusar", CF(p + V(0, a.tinggi * naik * 0.7, 0)) * PUTAR(0, t * 12, 0), V(r, 9, r), 1 - umur / 0.35)
		kit:sembur(e.id .. "pasir", "pasir", CF(p + V(0, 2, 0)), V(7, 1, 7), 80, 1.4)
	end
	alas(kit, "rengkah", p, 8, e.id, sisa(umur, a.lama, 0.4))
	kit:utuh("retak", "retak_tanah", Hiasan.datar(kit, p, 0.2) * PUTAR(0, e.id, 0), V(6.5, 3, 6.5), 1 - lunak((umur - 0.3) / 0.8))
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.6, 0)), V(8, 0.4, 8), if umur < 0.4 then 40 else 2, 0.9)
end
Habis["tanah:gerak"] = function(kit, e, p, kini)
	robohBatu(kit, e, kini, 7, 11)
	kit:partikel("debu_tanah", p + V(0, 2, 0), 7, ATAS, 1.1)
	kit:bunyi("tanah", p, 0.7)
	return true
end

-- ---------- Panggung Batu ----------
Gambar["tanah:puncak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local u = umur - a.tunda
	if u < 0 then
		local s = umur / a.tunda
		alas(kit, "lingkar_tanah", p, a.r * 1.3, t * 3, 1, 0.3)
		kit:utuh("retak", "retak_tanah", Hiasan.datar(kit, p, 0.2) * PUTAR(0, e.id, 0), V(a.r * 1.3 * s, 3, a.r * 1.3 * s))
		kit:sembur(e.id .. "getar", "kerikil", CF(p + V(0, 0.2, 0)), V(15, 0.2, 15), 70, 0.8)
		return
	end
	local naik = kenyal(u / 0.24) * sisa(umur, a.lama, 0.5)
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
	kit:utuh("panggung", "batu", CF(p - V(0, a.tinggi * (1 - naik), 0)) * f.Rotation * CF(goyah * 0.2 * sin(t * 70), 0, 0), V(8, a.tinggi / 0.8, 8))
	-- pilar penyangga di sudut dan bongkah di kakinya
	for i = 1, 4 do
		local w = pi / 4 + i * pi / 2
		local q = (f * CF(cos(w) * 10.6, 0, sin(w) * 10.6)).Position
		pilar(kit, e, pijak(kit, q), a.tinggi * (0.95 + 0.25 * (i % 2)), 1.6, kenyal((u - 0.03 * i) / 0.22) * sisa(umur, a.lama, 0.5), i)
	end
	for i = 1, 10 do
		local w = i * 0.628
		local b = (0.8 + 0.8 * acak(i)) * kenyal((u - 0.05) / 0.2) * sisa(umur, a.lama, 0.4)
		local q = pijak(kit, p + V(cos(w), 0, sin(w)) * (10.4 + 1.6 * acak(i + 4)))
		kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", CF(q + V(0, b * 0.3, 0)) * PUTAR(i, i * 2, 0), V(b, b, b))
	end
	if e:sekali("naik") then
		hantam(kit, e, p + V(0, 2, 0), "tanah", 13, 1.8)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.5, 0), r = 11, n = 14 })
	end
	-- garis rune emas di tepi atasnya
	local atas = p + V(0, a.tinggi * naik + 0.12, 0)
	kit:utuh("alas", "lingkar_tanah", CF(atas) * PUTAR(0, t * 0.5, 0), V(6.2, 1, 6.2), 0.75 * naik)
	alas(kit, "rengkah", p, 13, e.id, sisa(umur, a.lama, 0.4))
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.6, 0)), V(19, 0.4, 19), if u < 0.3 then 60 else 3, 1.1)
end
Habis["tanah:puncak"] = function(kit, e, p, kini)
	robohBatu(kit, e, kini, 15, 7)
	hantam(kit, e, p + V(0, 2, 0), "tanah", 9, 0.9)
	return true
end

-- ---------- Tinju Batu ----------
Gambar["tanah:silang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	-- mundur sekejap, melesat, berhenti mendadak, lalu retak
	local maju = if umur < 0.07 then -2.4 * umur / 0.07 else -2.4 + (a.jarak + 1.2) * rampas((umur - 0.07) / 0.13)
	local pudar = 1 - lunak((umur - 0.36) / 0.14)
	local s = 2.5 * kenyal(umur / 0.09) * (0.3 + 0.7 * pudar)
	local q = f * CF(0, 1.2, -maju)
	kit:utuh("kepalan", "batu", q * PUTAR(0, 0, rad(-8)), V(s, s, s) * 1.35)
	-- lengan batu yang menyusul di belakangnya
	for i = 1, 5 do
		local z = 3.2 + 2.3 * i
		if maju > z - 4 then
			local b = (1.9 - 0.2 * i) * pudar
			kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", q * CF(0.5 * sin(i * 2.3), 0.4 * cos(i * 1.7), z) * PUTAR(i, i * 2, t * 2), V(b, b, b * 1.1))
		end
	end
	if umur > 0.07 and umur < 0.32 then
		for k = 1, 2 do
			local r = (3.2 + 1.5 * k) * (0.7 + umur * 2)
			kit:utuh("rok", if k == 1 then "tanah_pusar" else "angin_pusar", q * CF(0, 0, 1 + 2.5 * k) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 14, 0), V(r, 5, r), 0.8 - 0.2 * k)
		end
		ekorBatu(kit, e, q, 3, 1.6)
	end
	if umur > 0.19 and e:sekali("hantam") then
		local depan = (f * CF(0, 1.2, -a.jarak)).Position
		hantam(kit, e, depan, "tanah", 9, 1.7)
		kit:partikel("kilat", depan, 1, ATAS, 1.4)
		e.sisa:tambah("tanah", kit.kini, { p = depan, r = 8 })
		e.sisa:tambah("cincin", kit.kini, { p = depan, r = 9, arah = e.arah, rupa = "tanah_pusar" })
		for i = 1, 3 do
			e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, (f * CF(0, 0, -a.jarak * i / 3.2)).Position), r = 3 + i, rupa = "rengkah", umur = 2 })
		end
	end
end
Habis["tanah:silang"] = function(kit, e, p, kini)
	robohBatu(kit, e, kini, 5, 5)
	return true
end

-- ================== arena ==================
-- ---------- Bola Lava ----------
local function bolaLava(kit, e, umur, t, r)
	local p = e.letak
	local f = CFrame.lookAt(p, p + (if e.arah.Magnitude > 0.1 then e.arah else V(0, 0, -1)))
	kit:utuh("batu", "lava", f * PUTAR(-t * 6, 0.4, t * 1.5), V(r, r, r) * 1.06)
	kit:utuh("lidah", "api", f * PUTAR(rad(90), 0, 0) * CF(0, -r * 0.5, 0) * PUTAR(0, t * 8, 0), V(r * 2.4, r * 1.9, r * 2.4), 0.8)
	-- tetes lava yang tercecer
	for i = 1, 5 do
		local u = (t * 1.9 + i * 0.2) % 1
		local w = i * 1.257 + math.floor(t * 1.9 + i * 0.2) * 2
		local b = r * 0.24 * (1 - u)
		kit:utuh("bola", "api_bola", CF(p + V(cos(w) * r * (0.8 + u), -6 * u * u + r * 0.3, sin(w) * r * (0.8 + u)) - f.LookVector * r * 3 * u), V(b, b * 1.3, b))
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "api", "semburan", ekor, V(r, 0.4, r), 34, r / 2)
	kit:sembur(e.id .. "asap", "asap", ekor, V(r, 0.4, r), 12, 0.6 + r * 0.1)
	kit:sembur(e.id .. "bara", "bara", ekor, V(r * 1.6, 0.4, r * 1.6), 30, 1.2)
	kit:sembur(e.id .. "pijar", "pijar_api", CF(p), V(0.1, 0.1, 0.1), 20, r / 1.3)
	alas(kit, "cahaya_api", p, r * 3.4, 0, 0.9, 0.3)
end
local function pecahLava(kit, e, p, kini, r)
	hantam(kit, e, p, "api", r, 1.6)
	kit:partikel("ledakan", p, 3, ATAS, 1.3)
	e.sisa:tambah("tanah", kini, { p = p, r = r * 0.75, rupa = "lava" })
	e.sisa:tambah("api", kini, { p = p, r = r })
	kit:partikel("kerikil", p, 14, ATAS, 1.2)
	return true
end
Gambar["A.sapuan|api+tanah"] = function(kit, e, umur, m, t)
	bolaLava(kit, e, umur, t, e.angka.r * kenyal(umur / 0.2))
end
Habis["A.sapuan|api+tanah"] = function(kit, e, p, kini)
	return pecahLava(kit, e, p, kini, e.angka.ledak)
end

-- ---------- Badai Pasir ----------
Gambar["A.pusaran|angin+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.5)
	local buka = (if e.ubah then 0.5 + 0.5 * lunak(m) else kenyal(umur / 0.5)) * (0.4 + 0.6 * hidup)
	local R, h = a.r * buka, a.tinggi * 0.85 * buka
	-- dinding pasir lebar: corong pendek berlapis, bagian luar hampir padat
	for k = 1, 5 do
		local q = 1.12 - 0.15 * k
		kit:utuh("corong", if k % 2 == 1 then "tanah_pusar" else "tanah_pusar2", CF(p + V(0.7 * sin(t * 1.5 + k), -h * 0.10, 0.7 * cos(t * 1.3 + k))) * PUTAR(0.05 * sin(t * 2 + k), t * (3 + 1.6 * k) + k * 2, 0.05 * cos(t * 1.7 + k)), V(R * q, h / 3 * (1.05 - 0.04 * k), R * q), hidup)
	end
	for k = 1, 3 do
		local r = R * (0.75 + 0.28 * k)
		kit:utuh("rok", if k == 2 then "pasir" else "tanah_pusar", CF(p) * PUTAR(0, t * (7 - k), 0), V(r, 5 + 2 * k, r), (0.9 - 0.15 * k) * hidup)
	end
	-- bongkah yang ikut terseret, makin tinggi makin jauh
	for i = 1, 14 do
		local v = ((i - 0.5) / 14 + t * 0.12) % 1
		local w = i * 2.4 + t * (5.5 - 2.5 * v)
		local r = R * (0.42 + 0.62 * v)
		local b = (0.6 + 0.9 * acak(i)) * math.min(1, v * 7, (1 - v) * 5) * hidup
		kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", CF(p + V(cos(w) * r, 0.6 + v * h * 0.85, -sin(w) * r)) * PUTAR(t * 4 + i, i, t * 3), V(b, b * 0.8, b * 1.1))
	end
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 2.5, 0)), V(R * 1.8, 3, R * 1.8), 34 * hidup, 2)
	kit:sembur(e.id .. "atas", "debu_tanah", CF(p + V(0, h * 0.6, 0)), V(R * 1.6, h * 0.5, R * 1.6), 16 * hidup, 2)
	kit:sembur(e.id .. "pasir", "pasir", CF(p + V(0, h * 0.25, 0)), V(R * 2, h * 0.5, R * 2), 50 * hidup, 2)
	alas(kit, "rengkah", p, R * 1.3, t * 0.6, 0.9 * hidup)
	alas(kit, "angin_piring", p, R * 1.6, t * 4, 0.5 * hidup, 0.3)
	kit:dengung(e.id, p + V(0, 5, 0))
end
Habis["A.pusaran|angin+tanah"] = function(kit, e, p, kini)
	kit:partikel("debu_tanah", p + V(0, 5, 0), 14, ATAS, 2)
	e.sisa:tambah("tanah", kini, { p = p + V(0, 10, 0), r = 10, n = 14 })
	return true
end

-- ---------- Bongkah Salju ----------
Gambar["A.sapuan|es+tanah"] = function(kit, e, umur, m, t)
	local r = e.letak.Y - pijak(kit, e.letak).Y -- jari-jarinya sekarang
	r = math.clamp(r, 1.5, e.angka.r)
	local f = hadap(e.letak, e.arah)
	local guling = f * PUTAR(-umur * e.angka.laju / r, 0, 0)
	kit:utuh("batu", "es", guling, V(r, r, r) * 1.02)
	-- bongkah dan kristal yang tertanam di permukaannya
	for i = 1, 14 do
		local y = 1 - 2 * (i - 0.5) / 14
		local w = i * 2.39996
		local d = V(cos(w) * math.sqrt(1 - y * y), y, sin(w) * math.sqrt(1 - y * y))
		local g = guling * CFrame.lookAt(d * r * 0.84, d * r * 2)
		if i % 3 == 0 then
			local b = r * 0.24
			kit:utuh("batu", "batu_es", g * PUTAR(i, 0, i), V(b, b, b))
		else
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", g * PUTAR(-pi / 2, 0, 0), V(r * 0.30, r * 0.16, r * 0.30))
		end
	end
	local dasar = pijak(kit, e.letak)
	kit:sembur(e.id .. "salju", "kabut", CF(dasar + V(0, 0.8, 0) - f.LookVector * r * 0.7) * f.Rotation, V(r * 2, 0.5, r), 36, 0.7 + r * 0.14)
	kit:sembur(e.id .. "keping", "keping", CF(dasar + V(0, r, 0) - f.LookVector * r) * f.Rotation, V(r * 2, r, 1), 40, 1.2)
	kit:sembur(e.id .. "kerikil", "kerikil", CF(dasar + V(0, 0.4, 0)), V(r * 2, 0.4, r), 16, 1)
	for s = -1, 1, 2 do
		-- salju yang terbelah di kiri kanan
		kit:utuh("tebas", "es_tebas", f * CF(s * r * 0.9, -r * 0.55, r * 0.2) * PUTAR(0, s * rad(-50), s * rad(60)), V(r * 0.7, r, r * 0.9), 0.85)
	end
	if e:tiap("jejak", kit.kini, 0.09) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = r * 0.9, rupa = "beku", umur = 2.4, lanjut = true })
	end
	if e:tiap("getar", kit.kini, 0.2) then
		kit:getar(0.12, e.letak)
	end
end
Habis["A.sapuan|es+tanah"] = function(kit, e, p, kini)
	hantam(kit, e, p, "es", e.angka.ledak, 2)
	e.sisa:tambah("es", kini, { p = p, r = 9, n = 20 })
	e.sisa:tambah("tanah", kini, { p = p, r = 9, n = 12, rupa = "batu_es" })
	e.sisa:tambah("mahkota", kini, { p = pijak(kit, p), r = 6, elemen = { "es" }, n = 10 })
	kit:partikel("kabut", p, 12, ATAS, 1.8)
	kit:bunyi("tanah", p, 0.9)
	return true
end

-- ---------- Badai Kerikil ----------
Gambar["A.sapuan|tanah+angin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local jauh = math.min(a.jarak, a.laju * umur)
	local pudar = 1 - lunak((umur - a.jarak / a.laju) / 0.3)
	if e:sekali("tembak") then
		hantam(kit, e, e.asal, "tanah", 7, 1.2)
		kit:partikel("gelombang_angin", pijak(kit, e.asal) + V(0, 0.5, 0), 1, ATAS, 0.8)
	end
	-- berondongan: baris-baris batu tajam yang berputar seperti bor, disertai garis pasir
	for k = 1, 5 do
		local z = jauh - (k - 1) * 5.5
		if z > 2 then
			local lebar = 1.4 + math.tan(rad(a.sudut)) * z * 0.72
			for i = 1, 5 do
				local w = i * 1.257 + k * 0.9 + t * 7
				local b = (0.55 + 0.35 * acak(i + k * 7)) * pudar
				local cf = f * CF(cos(w) * lebar, 0.8 + sin(w) * math.min(3, lebar * 0.6), -z + 2 * acak(i + k)) * PUTAR(t * 14 + i, i, t * 9)
				kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", cf, V(b * 0.8, b * 0.8, b * 1.7))
			end
			kit:utuh("rok", if k % 2 == 1 then "tanah_pusar" else "angin_pusar", f * CF(0, 0.8, -z + 2) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 13 + k, 0), V(lebar * 1.35, 7, lebar * 1.35), (1.05 - 0.13 * k) * pudar)
		end
	end
	local depan = f * CF(0, 1, -jauh)
	kit:sembur(e.id .. "pasir", "pasir", depan * PUTAR(rad(-90), 0, 0), V(6, 0.5, 5), 110 * pudar, 2.2)
	kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 0.6, -jauh * 0.6), V(6, 1, jauh * 0.7), 46 * pudar, 1.3)
	kit:sembur(e.id .. "gores", "gores", depan * PUTAR(rad(-90), 0, 0), V(8, 0.5, 5), 40 * pudar, 2)
end
Habis["A.sapuan|tanah+angin"] = ya

-- ---------- Letusan Batu: gunung kecil yang meletus ----------
Gambar["A.ledakan|tanah+api"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur - a.tunda
	local hidup = sisa(umur, a.lama, 0.4)
	-- kerucut batu yang menggembung sebelum pecah
	local gembung = if u < 0 then 0.5 + 0.5 * lunak(umur / a.tunda) + 0.03 * sin(t * 60) else 1 - 0.55 * lunak(u / 0.25)
	for i = 1, 8 do
		local w = i * 0.785
		local d = V(cos(w), 0, sin(w))
		local q = pijak(kit, p + d * 4.6 * (if u > 0 then 1 + 0.6 * lunak(u * 5) else 1))
		kit:utuh("lempeng", if i % 2 == 0 then "lava_batu" else "batu_tua", CFrame.lookAt(q, q + d) * PUTAR(rad(26 + (if u > 0 then 30 * lunak(u * 5) else 0)), 0, 0) * CF(0, 3 * gembung, 0), V(2.4, 2.6 * gembung * hidup, 1.4))
	end
	if u < 0 then
		local s = umur / a.tunda
		alas(kit, "lingkar_api", p, a.r * (1.15 - 0.15 * s), t * 5, 1, 0.3)
		kit:utuh("retak", "retak_api", Hiasan.datar(kit, p, 0.2), V(a.r * s, 4, a.r * s))
		kit:utuh("bola", "api_bola", CF(p + V(0, 4.5, 0)), V(2.2, 2.2, 2.2) * s * (1 + 0.1 * sin(t * 40)))
		kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 5, 0)), V(3, 1, 3), 50, 1.2)
		return
	end
	if e:sekali("letus") then
		hantam(kit, e, p + V(0, 3, 0), "api", a.r, 2.2)
		kit:partikel("ledakan", p + V(0, 6, 0), 4, ATAS, 1.8)
		kit:partikel("debu_tanah", p + V(0, 3, 0), 14, ATAS, 1.8)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 5, 0), r = a.r * 0.9, n = 16, rupa = "lava_batu" })
		e.sisa:tambah("api", kit.kini, { p = p + V(0, 2, 0), r = a.r })
		for i = 1, 6 do
			local w = i * 1.047 + e.id
			e.sisa:tambah("bekas", kit.kini + 0.35, { p = pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * 0.75), r = 4.4, rupa = "gosong", umur = 2.6 })
		end
	end
	-- semburan lava: bongkah menyala melambung dan jatuh di tepi, tiang api di tengah
	local naik = rampas(u / 0.15) * (1 - lunak((u - 0.45) / 0.5))
	kit:utuh("tiang", "api_inti", CF(p) * PUTAR(0, -t * 9, 0), V(2.6, 24 * naik / 6.5, 2.6))
	kit:utuh("tiang", "api", CF(p) * PUTAR(0, -t * 6, 0), V(4.6, 20 * naik / 6.5, 4.6), 0.9)
	for i = 1, 12 do
		local w = i * 2.39996 + e.id
		local laju = a.r * (0.7 + 0.35 * acak(i)) / 1.05
		local v = u - 0.03 * (i % 4)
		if v > 0 and v < 1.05 then
			local q = p + V(cos(w) * laju * v, 5 + 34 * v - 37 * v * v, sin(w) * laju * v)
			local b = 0.8 + 0.7 * acak(i + 4)
			kit:utuh("batu", "lava", CF(q) * PUTAR(v * 9 + i, i, v * 7), V(b, b, b))
			if i % 3 == 0 then
				kit:sembur(e.id .. "s" .. i, "bara", CF(q), V(0.6, 0.6, 0.6), 24, 1.1)
			end
			e.catat["udara" .. i] = 1
		elseif v >= 1.05 and e:sekali("jatuh" .. i) then
			local q = pijak(kit, p + V(cos(w) * laju * 1.05, 0, sin(w) * laju * 1.05))
			kit:partikel("ledakan", q + V(0, 1, 0), 1, ATAS, 0.5)
			kit:partikel("kerikil", q + V(0, 0.6, 0), 4, ATAS, 0.8)
		end
	end
	alas(kit, "kolam", p, 6.5 * lunak(u * 4), t * 0.2, hidup, 0.35)
	alas(kit, "cahaya_api", p, a.r * 1.6, 0, hidup, 0.25)
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, 12, 0)), V(4, 4, 4), 14 * hidup, 2)
end
Habis["A.ledakan|tanah+api"] = ya

-- ---------- Tembok Duri ----------
Gambar["A.ledakan|tanah+es"] = function(kit, e, umur, m, t)
	local a = e.angka
	if e:sekali("naik") then
		hantam(kit, e, e.letak + V(0, 3, 0), "es", 11, 1.7)
		kit:bunyi("tanah", e.letak, 0.8)
	end
	local f, turun = tembokBatu(kit, e, umur, t, a.lebar, a.tinggi, "batu_es", "batu")
	-- tombak kristal yang menembus kedua mukanya, panjang pendek
	for i = 1, 16 do
		local x = ((i - 0.5) / 16 - 0.5) * a.lebar * 0.96
		local y = a.tinggi * (0.16 + 0.70 * ((i * 0.618) % 1))
		local tumbuh = kenyal((umur - 0.12 - 0.008 * i) / 0.14) * (1 - turun)
		if tumbuh > 0.03 then
			local q = pijak(kit, (f * CF(x, 0, 0)).Position)
			for s = -1, 1, 2 do
				local l = (5.6 + 3.4 * acak(i + s * 3)) * tumbuh
				kit:utuh("kristal", if (i + s) % 3 == 0 then "es_terang" else "es", CF(q + V(0, y, 0)) * f.Rotation * CF(0, 0, s * 1.2) * PUTAR(s * rad(68 + 18 * acak(i)), 0, rad(14) * (acak(i + 5) - 0.5)), V(1.9, l / 2.95, 1.9))
			end
		end
	end
	for i = 1, 6 do
		local x = (i - 3.5) / 6 * a.lebar
		local q = pijak(kit, (f * CF(x, 0, if i % 2 == 0 then 3.4 else -3.4)).Position)
		kit:utuh("gugus", "es", CF(q - V(0, 0.3, 0)) * PUTAR(0, i, 0), V(1.3, 1.5 * kenyal((umur - 0.3) / 0.2) * (1 - turun), 1.3))
	end
	for i = -1, 1 do
		alas(kit, "beku", (f * CF(i * a.lebar * 0.3, 0, 0)).Position, a.lebar * 0.34, i + e.id, 1 - turun)
	end
	alas(kit, "cahaya_es", f.Position, a.lebar * 0.7, 0, 0.7 * (1 - turun), 0.25)
	kit:sembur(e.id .. "kabut", "kabut", f * CF(0, 1, 0), V(a.lebar, 0.6, 5), 8, 0.9)
end
Habis["A.ledakan|tanah+es"] = function(kit, e, p, kini)
	robohBatu(kit, e, kini, e.angka.lebar, e.angka.tinggi, "batu_es")
	e.sisa:tambah("es", kini, { p = p + V(0, 5, 0), r = 10, n = 18 })
	kit:partikel("keping", p + V(0, 4, 0), 18, ATAS, 1.3)
	kit:bunyi("pecah", p, 0.8)
	return true
end

-- ================== racikan ==================
-- ---------- Bom Lava ----------
Gambar["R.serang|api+tanah"] = function(kit, e, umur, m, t)
	local r = e.angka.r * kenyal(umur / 0.18) * (1 + 0.05 * sin(t * 22))
	bolaLava(kit, e, umur, t, r)
	-- gelang api mengikatnya, sumbunya memercik
	local f = CFrame.lookAt(e.letak, e.letak + e.arah)
	kit:utuh("piring", "api_pusar_inti", f * PUTAR(t * 5, 0, rad(60)), V(r * 1.7, 1.5, r * 1.7), 0.9)
end
Habis["R.serang|api+tanah"] = function(kit, e, p, kini)
	pecahLava(kit, e, p, kini, e.angka.ledak)
	e.sisa:tambah("mahkota", kini, { p = pijak(kit, p), r = e.angka.ledak * 0.6, elemen = { "api", "tanah" }, n = 9 })
	return true
end

-- ---------- Tungku Lava: tembok kerak yang menumpahkan lava ----------
Gambar["R.tahan|api+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, turun = tembokBatu(kit, e, umur, t, a.lebar, a.tinggi, "lava_batu", "lava")
	local hidup = 1 - turun
	-- lava meluap di pucuknya dan mengalir turun di muka depan
	for i = 1, 6 do
		local x = (i - 3.5) / 6 * a.lebar
		local q = pijak(kit, (f * CF(x, 0, -1.9)).Position)
		local alir = lunak((umur - 0.4 - 0.1 * (i % 3)) / 0.8) * hidup
		kit:utuh("lembar", "api_bola", CF(q + V(0, a.tinggi * (1 - alir) + 0.2, 0)) * f.Rotation * PUTAR(rad(4), 0, 0), V(0.85 + 0.35 * sin(t * 2 + i), a.tinggi * alir * 0.98, 1), 1)
		Hiasan.api(kit, CF(q + V(0, a.tinggi * 0.96 * kenyal((umur - 0.3) / 0.3) * hidup, 0)) * f.Rotation * CF(0, 0, 1.6), 3.6 * hidup, t, i)
		if alir > 0.9 and (math.floor(t * 3) + i) % 4 == 0 then
			local u = (t * 3) % 1
			kit:utuh("bola", "api_bola", CF(q + V(0, a.tinggi * (1 - u * u), 0)) * f.Rotation * CF(0, 0, -1 - 1.5 * u), V(0.5, 0.7, 0.5))
		end
	end
	for i = -1, 1 do
		alas(kit, "kolam", (f * CF(i * a.lebar * 0.33, 0, -3.5)).Position, a.lebar * 0.22 * lunak((umur - 0.7) / 0.8), i + t * 0.05, hidup, 0.2)
	end
	alas(kit, "cahaya_api", f.Position, a.lebar * 0.75, 0, hidup, 0.3)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, a.tinggi, 0), V(a.lebar, 0.5, 2), 30 * hidup, 1.2)
	kit:sembur(e.id .. "asap", "asap", f * CF(0, a.tinggi + 1, 0), V(a.lebar * 0.8, 0.5, 1), 6 * hidup, 0.9)
end
Habis["R.tahan|api+tanah"] = function(kit, e, p, kini)
	robohBatu(kit, e, kini, e.angka.lebar, e.angka.tinggi, "lava_batu")
	return pecahLava(kit, e, p + V(0, 3, 0), kini, 11)
end

-- ---------- Kolam Lava ----------
local function kolamLava(kit, e, umur, t, r, lama, keras)
	local p = pijak(kit, e.letak)
	local buka = rampas(umur / 0.45)
	local hidup = sisa(umur, lama, 0.5)
	local beku = if keras then lunak((umur - keras) / 0.6) else 0
	alas(kit, "gosong", p, r * 1.2 * buka, e.id, hidup)
	alas(kit, "kolam", p, r * 1.04 * buka, e.id + 0.04 * sin(t), hidup * (1 - beku), 0.3)
	alas(kit, "cahaya_api", p, r * 1.6, 0, hidup * (1 - beku), 0.22)
	if beku > 0.02 then
		-- mengeras jadi pijakan batu hitam
		kit:utuh("panggung", "lava_beku", CF(p - V(0, 0.8 * (1 - beku) + 0.1, 0)) * PUTAR(0, e.id, 0), V(r * 0.70, 1.1, r * 0.70))
		alas(kit, "rengkah", p, r * 1.05, e.id, beku * hidup, 0.34)
	end
	-- gelembung yang menggembung lalu pecah
	if beku < 0.9 then
		for i = 1, 7 do
			local v = (t * 0.7 + i * 0.37) % 1
			local g = math.floor(t * 0.7 + i * 0.37)
			local w, d = acak(g * 7 + i) * 6.28, r * 0.75 * math.sqrt(acak(g + i * 3))
			local q = pijak(kit, p + V(cos(w), 0, sin(w)) * d)
			local b = (0.7 + 0.9 * acak(i + g)) * math.min(1, v * 1.6) * (if v > 0.85 then 0 else 1) * buka * (1 - beku)
			kit:utuh("bola", "api_bola", CF(q + V(0, b * 0.15, 0)), V(b, b * 0.8, b))
			if v > 0.85 and e:tiap("letup" .. i, kit.kini, 0.6) then
				kit:partikel("bara", q + V(0, 0.8, 0), 4, ATAS, 1)
			end
		end
	end
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.6, 0)), V(r * 1.4, 0.4, r * 1.4), 18 * hidup * (1 - beku), 1.1)
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, 1, 0)), V(r * 1.2, 0.4, r * 1.2), (4 + 14 * beku * (1 - beku) * 4) * hidup, 0.8)
end
Gambar["R.area|api+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	kolamLava(kit, e, umur, t, a.r, a.lama, a.keras)
	if e:sekali("buka") then
		hantam(kit, e, pijak(kit, e.letak) + V(0, 1, 0), "api", a.r * 0.8, 1.5)
	end
	-- bibir batu di sekelilingnya
	for i = 1, 14 do
		local w = i * 0.4488
		local b = (1.1 + 0.8 * acak(i)) * kenyal((umur - 0.02 * i) / 0.3) * sisa(umur, a.lama, 0.4)
		local q = pijak(kit, pijak(kit, e.letak) + V(cos(w), 0, sin(w)) * a.r)
		kit:utuh("batu", if i % 3 == 0 then "lava_batu" else "lava_beku", CF(q + V(0, b * 0.2, 0)) * PUTAR(i, i * 2, 0), V(b, b * 0.8, b))
	end
end
Habis["R.area|api+tanah"] = ya
for nama, r in { lava = 1, bara = 1, kawah = 1, lubang = 1 } do
	Gambar["G." .. nama] = function(kit, e, umur, m, t)
		kolamLava(kit, e, umur, t, e.angka.r, e.angka.lama, nil)
	end
	Habis["G." .. nama] = function(kit, e, p, kini)
		e.sisa:tambah("bekas", kini, { p = pijak(kit, p), r = e.angka.r, rupa = "gosong", umur = 1.6, lanjut = true })
		return r == 1
	end
end

-- ---------- Selancar Lava ----------
Gambar["R.gerak|api+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local dasar = pijak(kit, p)
	local f = hadap(p, e.arah)
	local buka = kenyal(umur / 0.25) * sisa(umur, e.angka.lama, 0.2)
	-- papan batu berpijar di atas ombak lava
	kit:utuh("lempeng", "lava_batu", CF(p - V(0, 3.1, 0)) * f.Rotation * PUTAR(rad(-90 + 8 * sin(t * 5)), 0, rad(6 * sin(t * 3))), V(1.7, 1.9, 0.7) * buka)
	kit:utuh("ombak", "lava", CF(dasar) * f.Rotation * CF(0, -0.2, 1.4), V(3.4, 3.2, 2.2) * buka)
	for s = -1, 1, 2 do
		for k = 1, 2 do
			local b = (2.8 + 1.2 * k) * buka
			kit:utuh("tebas", "api_tebas", CF(dasar + V(0, 0.8 + 0.4 * k, 0)) * f.Rotation * CF(s * (1.8 + 0.7 * k), 0, 0.8 + 1.4 * k) * PUTAR(0, s * rad(-46), s * rad(50 + 8 * sin(t * 7 + k))), V(b * 0.8, b * 1.4, b), 1 - 0.2 * k)
		end
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "api", "semburan", ekor * CF(0, 0, 2.4), V(4, 0.4, 1), 40, 1.1)
	kit:sembur(e.id .. "bara", "bara", ekor * CF(0, 0, 2), V(5, 0.4, 2), 40, 1.3)
	kit:sembur(e.id .. "kerikil", "kerikil", ekor * CF(0, 0, 2.6), V(5, 0.4, 1), 20, 1)
	if e:tiap("jejak", kit.kini, 0.1) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 4.4, rupa = "kolam", umur = 1.8, lanjut = true })
	end
	alas(kit, "cahaya_api", p, 11, 0, buka, 0.3)
end

-- ---------- Tombak Gunung ----------
Gambar["R.serang|es+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	local s = kenyal(umur / 0.15)
	local putar = PUTAR(0, 0, t * 9)
	-- puncak gunung bersalju yang terbang: badan batu, ujung kristal, selubung angin beku
	kit:utuh("tombak", "batu_es", f * CF(0, 0, 1.2) * putar, V(5.4, 5.4, 3.0) * s)
	kit:utuh("tombak", "es_terang", f * CF(0, 0, -2.6) * putar * PUTAR(0, 0, 0.5), V(4.0, 4.0, 2.1) * s)
	for i = 1, 6 do
		local g = f * putar * PUTAR(0, 0, i * 1.047)
		kit:utuh("kristal", if i % 2 == 0 then "es" else "batu", g * CF(0, 1.4, 1.5 + 0.6 * (i % 3)) * PUTAR(rad(58), 0, 0), V(1.3, 1.1, 1.3) * s)
	end
	for k = 1, 3 do
		local v = (t * 3.4 + k / 3) % 1
		local r = 1.6 + 3.6 * v
		kit:utuh("rok", if k == 2 then "tanah_pusar" else "es_pusar", f * CF(0, 0, 1 + 7 * v) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 11, 0), V(r, 3, r), 1 - v)
	end
	ekorBatu(kit, e, f, 2.2, 1.2)
	kit:sembur(e.id .. "kabut", "kabut", f * PUTAR(rad(90), 0, 0), V(2, 0.4, 2), 26, 0.9)
	kit:sembur(e.id .. "keping", "keping", f * PUTAR(rad(90), 0, 0), V(2.4, 0.4, 2.4), 34, 1.1)
	alas(kit, "cahaya_es", p, 9, 0, 0.9, 0.3)
end
Habis["R.serang|es+tanah"] = function(kit, e, p, kini)
	hantam(kit, e, p, "es", e.angka.ledak, 1.9)
	e.sisa:tambah("tanah", kini, { p = p, r = 9, n = 14, rupa = "batu_es" })
	e.sisa:tambah("es", kini, { p = p, r = 8, n = 16 })
	kit:partikel("debu_tanah", p, 7, ATAS, 1.3)
	kit:bunyi("tanah", p, 1)
	return true
end

-- ---------- Benteng Es ----------
Gambar["R.tahan|es+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.4)
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.3) or 0
	-- kubah tembus pandang di antara rusuk kristal, dasar batu bersusun
	local tutup = kenyal((umur - 0.1) / 0.3) * hidup
	kit:utuh("kubah", "es_pusar", CF(p) * PUTAR(0, t * 0.4, 0), V(a.r, a.r * 0.92 * tutup, a.r), 0.55 + 0.45 * goyah)
	for i = 1, 10 do
		local w = i * 0.628
		local d = V(cos(w), 0, sin(w))
		local naik = kenyal((umur - 0.02 * i) / 0.24) * hidup
		local q = pijak(kit, p + d * a.r)
		kit:utuh("lempeng", if i % 2 == 0 then "batu_es" else "batu", CFrame.lookAt(q + V(0, 1.2 * naik - 0.3, 0), q + V(0, 1.2 * naik - 0.3, 0) + d) * PUTAR(rad(12), 0, 0), V(2.7, 1.25 * naik, 1.2))
		-- rusuk melengkung dari tiga kristal bersambung ke pucuk
		if i % 2 == 0 then
			local lama = q + V(0, 1.5, 0)
			for k = 1, 3 do
				local s = rad(12 + 25 * k)
				local x = p + d * (cos(s) * a.r) + V(0, sin(s) * a.r * 0.95 * tutup, 0)
				local l = (x - lama).Magnitude
				if l > 0.2 then
					kit:utuh("kristal", if k == 2 then "es_terang" else "es", CFrame.lookAt(lama, x) * PUTAR(-pi / 2, 0, 0), V(1.25 - 0.2 * k, l * 1.15 / 2.95, 1.25 - 0.2 * k))
				end
				lama = x
			end
		end
	end
	kit:utuh("gugus", "es_terang", CF(p + V(0, a.r * 0.86 * tutup, 0)), V(1.1, 1.3, 1.1) * tutup)
	if e:sekali("naik") then
		hantam(kit, e, p + V(0, 2, 0), "es", a.r * 1.2, 1.5)
		kit:bunyi("tanah", p, 0.8)
	end
	alas(kit, "beku", p, a.r * 1.25, e.id, hidup)
	alas(kit, "lingkar_es", p, a.r * 1.1, t * 0.4, 0.8 * hidup, 0.3)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, a.r * 0.6, 0)), V(a.r * 2, a.r, a.r * 2), 14 * hidup, 1)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.6, 0)), V(a.r * 2.2, 0.4, a.r * 2.2), 10 * hidup, 1)
end
Habis["R.tahan|es+tanah"] = function(kit, e, p, kini)
	local r = e.angka.r
	hantam(kit, e, p + V(0, 3, 0), "es", r * 1.2, 1.8)
	e.sisa:tambah("es", kini, { p = p + V(0, 5, 0), r = r, n = 20 })
	e.sisa:tambah("tanah", kini, { p = p + V(0, 3, 0), r = r, n = 12, rupa = "batu_es" })
	return true
end

-- ---------- Ladang Taring ----------
Gambar["R.area|es+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.35)
	alas(kit, "rengkah", p, a.r * 1.08 * lunak(umur / 0.3), e.id, hidup)
	alas(kit, "beku", p, a.r * 0.9 * lunak(umur / 0.4), e.id + 1, 0.8 * hidup, 0.24)
	alas(kit, "lingkar_es", p, a.r, t * 0.7, 0.5 * hidup, 0.35)
	if umur < a.tunda then
		kit:sembur(e.id .. "getar", "kerikil", CF(p + V(0, 0.2, 0)), V(a.r * 1.6, 0.2, a.r * 1.6), 60, 0.8)
		return
	end
	if e:sekali("tumbuh") then
		hantam(kit, e, p + V(0, 1, 0), "es", a.r, 1.5)
		kit:bunyi("tanah", p, 0.7)
	end
	-- taring batu bertudung es menusuk bergelombang; gelombangnya berulang tiap detak
	local n = 26
	for i = 1, n do
		local r = a.r * 0.92 * math.sqrt((i - 0.4) / n)
		local w = i * 2.39996 + e.id
		local d = V(cos(w), 0, sin(w))
		local q = pijak(kit, p + d * r)
		local fase = ((umur - a.tunda - r * 0.018) / a.detak[1]) % 1
		local tusuk = if umur - a.tunda < r * 0.018 then 0 else 0.52 + 0.48 * (if fase < 0.16 then kenyal(fase / 0.16) else 1 - lunak((fase - 0.3) / 0.6))
		local h = (3.2 + 2.6 * acak(i) + 1.6 * (1 - r / a.r)) * tusuk * hidup
		if h > 0.2 then
			local g = CFrame.lookAt(q - V(0, 0.4, 0), q - V(0, 0.4, 0) + d) * PUTAR(0.16 * sin(i), 0, 0.16 * cos(i))
			kit:utuh("taring", if i % 3 == 0 then "es_terang" elseif i % 3 == 1 then "batu_es" else "batu", g, V(h / 3.1 * 1.35, h / 2.4, h / 3.1 * 1.35))
		end
	end
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.8, 0)), V(a.r * 1.5, 0.4, a.r * 1.5), 12 * hidup, 1)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 2, 0)), V(a.r * 1.5, 2, a.r * 1.5), 14 * hidup, 1.1)
end

-- ---------- Luncur Gletser ----------
Gambar["R.gerak|es+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local dasar = pijak(kit, p)
	local f = hadap(p, e.arah)
	local buka = kenyal(umur / 0.2) * sisa(umur, e.angka.lama, 0.2)
	local alur = CF(dasar) * f.Rotation
	-- haluan gletser: bongkah es dan batu yang membajak tanah di depannya
	kit:utuh("tombak", "es_terang", alur * CF(0, 0.9, -2.8) * PUTAR(rad(16), 0, 0), V(5.5, 4.6, 2.1) * buka)
	for s = -1, 1, 2 do
		for i = 1, 4 do
			local h = (4.2 - 0.6 * i) * buka * (1 + 0.1 * sin(t * 12 + i))
			kit:utuh("kristal", if i % 2 == 0 then "batu_es" else "es", alur * CF(s * (0.9 + 0.8 * i), -0.3, -2.4 + 1.5 * i) * PUTAR(rad(24), 0, s * rad(-28 - 7 * i)), V(1.7, h / 2.95, 1.5))
		end
		kit:utuh("tebas", "es_tebas", alur * CF(s * 2.4, 1.0, 0.8) * PUTAR(0, s * rad(-46), s * rad(56)), V(3.6, 5, 4.2) * buka, 0.9)
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "kabut", "kabut", ekor * CF(0, 0, 2.4), V(5, 0.4, 1), 34, 1.1)
	kit:sembur(e.id .. "keping", "keping", ekor * CF(0, 0, 2), V(5, 0.4, 2), 50, 1.2)
	kit:sembur(e.id .. "kerikil", "kerikil", ekor * CF(0, 0, 2.6), V(5, 0.4, 1), 26, 1.1)
	if e:tiap("jejak", kit.kini, 0.08) then
		-- taring es yang tertinggal di kedua sisi jalurnya
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 4, rupa = "beku", umur = 2.2, lanjut = true })
		e.sisa:tambah("tunas", kit.kini, { p = pijak(kit, (alur * CF(if math.floor(umur * 12) % 2 == 0 then 3 else -3, 0, 1)).Position), r = 2.4, arah = e.arah })
	end
	alas(kit, "cahaya_es", p, 9, 0, buka, 0.3)
end

-- ---------- Ketapel Angin ----------
Gambar["R.serang|angin+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local r = e.angka.r * kenyal(umur / 0.12) * 1.1
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("batu", if e.id % 2 == 0 then "batu" else "batu_tua", f * PUTAR(-t * 14, 0.5, t * 3), V(r, r, r))
	kit:utuh("piring", "angin_piring", f * CF(0, 0, 0.6) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 18, 0), V(r * 2.3, r * 2, r * 2.3), 0.9)
	kit:utuh("rok", "angin_pusar", f * CF(0, 0, r * 0.6) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 16, 0), V(r * 1.5, r * 5, r * 1.5), 0.85)
	ekorBatu(kit, e, f, r, 0.7)
	kit:sembur(e.id .. "gores", "gores", f * PUTAR(rad(90), 0, 0), V(r * 2.4, 0.4, r * 2.4), 40, 1.6)
	alas(kit, "cahaya_angin", p, r * 3, 0, 0.7, 0.3)
end
Habis["R.serang|angin+tanah"] = function(kit, e, p, kini)
	hantam(kit, e, p, "tanah", e.angka.ledak, 1.2)
	e.sisa:tambah("tanah", kini, { p = p, r = e.angka.ledak })
	e.sisa:tambah("angin", kini, { p = p, r = e.angka.ledak })
	return true
end

-- ---------- Batu Melayang ----------
Gambar["R.tahan|angin+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local hidup = sisa(umur, e.angka.lama, 0.3)
	local isi = e.isi or e.angka.lontar[1]
	for i = 1, isi do
		local w = t * 2.6 + i * 6.283 / math.max(1, isi)
		local buka = kenyal((umur - 0.08 * i) / 0.3) * hidup
		local q = p + V(cos(w) * 4.4 * buka, 0.6 + 0.6 * sin(t * 2 + i * 2), sin(w) * 4.4 * buka)
		kit:utuh("batu", if i % 2 == 0 then "batu_tua" else "batu", CF(q) * PUTAR(t * 1.5 + i, t * 2, 0), V(1.55, 1.7, 1.45) * buka)
		kit:utuh("rok", "angin_pusar", CF(q - V(0, 1.5, 0)) * PUTAR(pi, t * 12, 0), V(1.5, 3, 1.5) * buka, 0.85)
		kit:utuh("retak", "retak_tanah", CF(q) * PUTAR(t * 1.5 + i, t * 2, 0) * CF(0, 1.5 * buka, 0), V(1.1, 1.2, 1.1) * buka, 0.8)
	end
	kit:utuh("piring", "angin_piring", CF(p - V(0, 1.6, 0)) * PUTAR(0, t * 6, 0), V(5.6, 2, 5.6) * hidup, 0.8)
	kit:utuh("rok", "tanah_pusar", CF(p - V(0, 2.6, 0)) * PUTAR(0, t * 5, 0), V(4.6, 6, 4.6) * hidup, 0.6)
	kit:sembur(e.id .. "pasir", "pasir", CF(p - V(0, 1, 0)), V(8, 1, 8), 22 * hidup, 1.1)
	kit:sembur(e.id .. "daun", "daun", CF(p), V(8, 2, 8), 4 * hidup, 1)
	alas(kit, "lingkar_tanah", p, 6, t, 0.8 * hidup, 0.3)
end
Habis["R.tahan|angin+tanah"] = ya
Gambar["G.batu"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("batu", "batu", f * PUTAR(-t * 12, 0, t * 4), V(1.6, 1.7, 1.6))
	kit:utuh("rok", "angin_pusar", f * CF(0, 0, 1) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 15, 0), V(2.4, 8, 2.4), 0.9)
	ekorBatu(kit, e, f, 1.6, 0.8)
end
Habis["G.batu"] = function(kit, e, p, kini)
	hantam(kit, e, p, "tanah", 6, 1)
	e.sisa:tambah("tanah", kini, { p = p, r = 5 })
	return true
end

-- ---------- Hujan Kerikil ----------
Gambar["R.area|angin+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local hidup = sisa(umur, a.lama, 0.3)
	local buka = lunak(umur / 0.35) * hidup
	alas(kit, "rengkah", p, a.r * 1.05, e.id, buka)
	alas(kit, "lingkar_tanah", p, a.r, t * 0.8, buka, 0.3)
	-- gumpalan debu berputar di atas, batu jatuh miring terseret angin
	for k = 1, 2 do
		kit:utuh("piring", if k == 1 then "tanah_pusar" else "angin_piring", CF(p + V(0, 23 - 1.5 * k, 0)) * PUTAR(0, t * (3 + 2 * k), 0), V(a.r * (1.2 - 0.3 * k), 7, a.r * (1.2 - 0.3 * k)) * buka, 0.9)
	end
	kit:sembur(e.id .. "awan", "debu_tanah", CF(p + V(0, 22, 0)), V(a.r * 1.7, 2, a.r * 1.7), 20 * buka, 1.6)
	for i = 1, 22 do
		local g = t * 1.7 + i * 0.173
		local v, k = g % 1, math.floor(g)
		local w, d = acak(k * 5 + i) * 6.283, a.r * 0.95 * math.sqrt(acak(k + i * 7))
		local jatuh = pijak(kit, p + V(cos(w), 0, sin(w)) * d)
		local y = 22 * (1 - v / 0.55)
		local b = 0.5 + 0.75 * acak(i + 3)
		if v < 0.55 then
			kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", CF(jatuh + V(y * 0.25, y, y * 0.08)) * PUTAR(t * 9 + i, i, t * 6), V(b, b * 1.25, b) * buka)
		elseif v < 0.95 then
			-- memantul sebentar lalu mengecil
			local x = (v - 0.55) / 0.4
			kit:utuh("batu", "batu_tua", CF(jatuh + V(1.5 * x, 0.3 + 2.4 * x * (1 - x) * 2, 0)) * PUTAR(i + x * 6, i, 0), V(b, b, b) * 0.8 * (1 - x) * buka)
			if e:tiap("jatuh" .. i, kit.kini, 0.5) then
				kit:partikel("kerikil", jatuh + V(0, 0.5, 0), 3, ATAS, 0.8)
				if i % 3 == 0 then
					kit:partikel("debu_tanah", jatuh + V(0, 0.5, 0), 1, ATAS, 0.6)
					kit:bunyi("kena", jatuh, 0.2)
				end
			end
		end
	end
	kit:sembur(e.id .. "pasir", "pasir", CF(p + V(0, 18, 0)) * PUTAR(pi, 0, 0.2), V(a.r * 1.6, 1, a.r * 1.6), 40 * buka, 1.8)
end

-- ---------- Kapal Pasir ----------
Gambar["R.gerak|angin+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local dasar = pijak(kit, p)
	local f = hadap(p, e.arah)
	local buka = kenyal(umur / 0.3) * sisa(umur, e.angka.lama, 0.25)
	local kapal = CF(p - V(0, 2.6, 0)) * f.Rotation * PUTAR(rad(4 * sin(t * 4)), 0, rad(7 * sin(t * 2.6)))
	-- lambung batu tipis, haluan lancip, layar angin yang menggembung
	kit:utuh("lempeng", "batu", kapal * PUTAR(rad(-90), 0, 0), V(1.9, 2.1, 0.8) * buka)
	kit:utuh("taring", "batu_tua", kapal * CF(0, 0, -2.6) * PUTAR(rad(-72), 0, 0), V(1.5, 1.1, 1.2) * buka)
	kit:utuh("ruas", "panah", kapal * CF(0, 3.6, 0.8) * PUTAR(rad(90), 0, 0), V(0.35, 0.35, 6) * buka)
	kit:utuh("tirai", "pasir", kapal * CF(0, 1.2, 1.0) * PUTAR(rad(-8), 0, 0), V(3.0, 7.0 + 0.25 * sin(t * 9), 1.7) * buka)
	-- pasir yang terbelah di kiri kanan
	for s = -1, 1, 2 do
		kit:utuh("tebas", "tanah_tebas", CF(dasar + V(0, 0.9, 0)) * f.Rotation * CF(s * 2.4, 0, 0.4) * PUTAR(0, s * rad(-48), s * rad(54 + 8 * sin(t * 7))), V(3.8, 6, 4.4) * buka, 1)
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "debu", "debu_tanah", ekor * CF(0, 0, 2.4), V(6, 0.4, 1), 50, 1.7)
	kit:sembur(e.id .. "pasir", "pasir", ekor * CF(0, 0, 2), V(6, 0.4, 2), 60, 1.4)
	kit:sembur(e.id .. "gores", "gores", ekor, V(6, 0.4, 5), 20, 1.6)
	if e:tiap("jejak", kit.kini, 0.13) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 4, rupa = "rengkah", umur = 1.8, lanjut = true })
	end
end

-- ---------- Meriam Magnet ----------
Gambar["R.serang|petir+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	local awal = CFrame.lookAt(e.asal, e.asal + e.arah)
	-- rel magnet sepanjang jalurnya: cincin arus yang masih menyala di udara
	local L = lalu(e, 60)
	for k = 1, 6 do
		local z = k * 8
		if z < L then
			local u = math.clamp(1 - (L - z) / 60, 0, 1)
			local r = 2.2 + 2.6 * (1 - u)
			kit:utuh("rok", if k % 2 == 0 then "petir_pusar" else "petir_pusar2", f * CF(0, 0, z) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 12 + k, 0), V(r, 3, r), 0.3 + 0.7 * u)
		end
	end
	if L > 2 then
		sambung(kit, p + f.LookVector * -L, p, 1.3, t, 1)
	end
	kit:utuh("batu", "batu_tua", f * PUTAR(0, 0, t * 24), V(1.6, 1.6, 2.6))
	kit:utuh("retak", "retak_petir", f * PUTAR(0, 0, t * 24) * CF(0, 1.6, 0), V(1.4, 1, 2.2))
	kit:utuh("bola", "arus", f * PUTAR(t * 9, 0, t * 20), V(2.6, 2.6, 3.6))
	kit:sembur(e.id .. "percik", "percik_petir", f * PUTAR(rad(90), 0, 0), V(1.6, 0.4, 1.6), 60, 1.2)
	ekorBatu(kit, e, f, 1.6, 0.8)
	if umur < 0.2 then
		-- hentakan di mulut meriam
		local r = 2 + 22 * umur
		kit:utuh("piring", "petir_pusar", awal * CF(0, 0, -2) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 15, 0), V(r, 3, r), 1 - umur / 0.2)
		if e:sekali("lepas") then
			kit:partikel("kilat_petir", e.asal, 1, ATAS, 1.6)
			kit:partikel("debu_tanah", pijak(kit, e.asal) + V(0, 0.8, 0), 6, ATAS, 1)
			kit:getar(0.4, e.asal)
		end
	end
	alas(kit, "cahaya_petir", p, 9, 0, 1, 0.3)
end
Habis["R.serang|petir+tanah"] = function(kit, e, p, kini)
	hantam(kit, e, p, "petir", 9, 1.8)
	e.sisa:tambah("tanah", kini, { p = p, r = 8 })
	e.sisa:tambah("petir", kini, { p = p, r = 9 })
	e.sisa:tambah("kilat", kini, { h = { e.asal, p }, tebal = 1.6, umur = 0.32 })
	kit:partikel("debu_tanah", p, 6, ATAS, 1.2)
	kit:bunyi("tanah", p, 0.9)
	return true
end

-- ---------- Paku Bumi ----------
Gambar["R.tahan|petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local jatuh = math.clamp(umur / math.max(0.12, a.tunda or 0.3), 0, 1)
	local hidup = sisa(umur, a.lama, 0.4)
	-- paku raksasa yang jatuh dari langit lalu menancap dalam
	local y = 40 * (1 - jatuh * jatuh)
	local paku = CF(p + V(0, y, 0)) * PUTAR(rad(4), e.id, rad(-3))
	kit:utuh("pilar", "logam", paku * CF(0, -2, 0), V(1.5, a.tinggi * 0.85 / 4 * hidup, 1.5))
	kit:utuh("panggung", "logam", paku * CF(0, a.tinggi * 0.72 * hidup, 0), V(2.6, 2.4, 2.6))
	kit:utuh("retak", "retak_petir", paku * CF(0, a.tinggi * 0.72 * hidup + 2.0, 0), V(2.6, 1, 2.6))
	if jatuh < 1 then
		alas(kit, "lingkar_petir", p, a.r * (1.4 - 0.4 * jatuh), t * 4, 1, 0.3)
		kit:sembur(e.id .. "pasir", "gores", paku * CF(0, 8, 0), V(3, 6, 3), 50, 1.6)
		return
	end
	if e:sekali("tancap") then
		hantam(kit, e, p + V(0, 1.5, 0), "tanah", a.r, 2)
		kit:partikel("kilat_petir", p + V(0, 3, 0), 1, ATAS, 1.8)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.5, 0), r = 10, n = 14 })
		e.sisa:tambah("petir", kit.kini, { p = p + V(0, 0.5, 0), r = a.r })
	end
	-- rantai arus menjulur ke pasak-pasak di tepi
	for i = 1, 6 do
		local w = i * 1.047 + e.id
		local q = pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * 0.92)
		kit:utuh("taring", "logam", CFrame.lookAt(q, q + V(cos(w), 0, sin(w))) * PUTAR(-0.35, 0, 0), V(0.8, 0.9, 0.8) * kenyal((umur - 0.3) / 0.2) * hidup)
		sambung(kit, p + V(0, a.tinggi * 0.68, 0), q + V(0, 2.2, 0), 0.55, t, i, hidup)
	end
	alas(kit, "rengkah", p, a.r * 1.05, e.id, hidup)
	alas(kit, "sambar", p, a.r * 0.8, e.id + 2, hidup, 0.24)
	alas(kit, "lingkar_petir", p, a.r, t * 0.7, hidup, 0.34)
	alas(kit, "cahaya_petir", p, a.r * 1.2, 0, 0.6 * hidup, 0.2)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 3, 0)), V(a.r, 5, a.r), 16 * hidup, 1)
end
Habis["R.tahan|petir+tanah"] = function(kit, e, p)
	hantam(kit, e, p + V(0, 2, 0), "petir", 8, 0.9)
	return true
end

-- ---------- Lantai Magnet ----------
Gambar["R.area|petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal(umur / 0.4)
	local hidup = sisa(umur, a.lama, 0.35)
	alas(kit, "rengkah", p, a.r * 1.05 * buka, e.id, hidup)
	alas(kit, "sambar", p, a.r * 0.85 * buka, -t * 0.4, hidup, 0.26)
	-- cincin medan yang mengerut ke tengah, terus menerus
	for k = 0, 3 do
		local v = (t * 0.7 + k / 4) % 1
		alas(kit, if k % 2 == 0 then "lingkar_petir" else "lingkar_tanah", p, a.r * (1.1 - v) + 0.3, -t * 2, sin(pi * v) * hidup, 0.34 + 0.05 * k)
	end
	-- bijih logam melayang di garis medan: naik di tepi, melengkung, turun di tengah
	for i = 1, 18 do
		local v = (t * 0.5 + i * 0.618) % 1
		local w = i * 2.39996 + v * 1.2
		local r = a.r * (1 - v) * 0.95
		local y = 9 * sin(pi * v) + 0.6
		local b = (0.45 + 0.5 * acak(i)) * math.min(1, v * 8, (1 - v) * 8) * hidup
		local q = p + V(cos(w) * r, y, sin(w) * r)
		kit:utuh("batu", if i % 3 == 0 then "logam" else "batu_tua", CF(q) * PUTAR(t * 5 + i, i, t * 3), V(b, b, b))
		if (math.floor(t * 8) + i) % 6 == 0 then
			sambung(kit, q, p + V(0, 2.5, 0), 0.35, t, i, hidup)
		end
	end
	-- inti magnet
	local s = buka * hidup * (1 + 0.08 * sin(t * 11))
	kit:utuh("batu", "logam", CF(p + V(0, 2.6, 0)) * PUTAR(t, t * 1.4, 0), V(1.9, 1.9, 1.9) * s)
	kit:utuh("bola", "arus", CF(p + V(0, 2.6, 0)) * PUTAR(t * 5, t * 7, 0), V(3, 3, 3) * s)
	kit:utuh("rok", "petir_pusar2", CF(p) * PUTAR(0, -t * 8, 0), V(5.5, 12, 5.5) * s, 0.8)
	kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 2, 0)), V(a.r * 1.8, 4, a.r * 1.8), 60 * hidup, 1.6)
	alas(kit, "cahaya_petir", p, a.r * 1.3, 0, 0.7 * hidup, 0.2)
end

-- ---------- Kereta Magnet ----------
Gambar["R.gerak|petir+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local dasar = pijak(kit, p)
	local f = hadap(p, e.arah)
	local buka = kenyal(umur / 0.12)
	-- kereta batu melayang di atas dua rel kilat
	kit:utuh("lempeng", "batu_tua", CF(p - V(0, 2.9, 0)) * f.Rotation * PUTAR(rad(-90), 0, 0), V(1.7, 1.9, 0.9) * buka)
	kit:utuh("tombak", "logam", CF(p - V(0, 1.7, 0)) * f.Rotation * CF(0, 0, -2.4), V(4.6, 4, 1.5) * buka)
	kit:utuh("tebas", "petir_tebas", f * CF(0, -0.4, -2.6) * PUTAR(rad(-12), 0, 0), V(3.8, 7, 4.2) * buka)
	local L = math.min(26, 3 + lalu(e, 40))
	for s = -1, 1, 2 do
		local a = (CF(dasar + V(0, 0.5, 0)) * f.Rotation * CF(s * 1.7, 0, L)).Position
		local b = (CF(dasar + V(0, 0.5, 0)) * f.Rotation * CF(s * 1.7, 0, -7)).Position
		sambung(kit, a, b, 0.7, t, s + 3)
		sambung(kit, a, b, 0.5, t, s + 9, 0.8, "kilat_ungu")
	end
	for k = 1, 3 do
		local z = ((t * 3 + k / 3) % 1) * 12
		kit:utuh("rok", if k == 2 then "petir_pusar2" else "petir_pusar", f * CF(0, -0.5, z) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 13, 0), V(2.6 + z * 0.16, 3, 2.6 + z * 0.16), 1 - z / 12)
	end
	local ekor = f * PUTAR(rad(90), 0, 0)
	kit:sembur(e.id .. "percik", "percik_petir", ekor * CF(0, 0, 2.4), V(4, 0.4, 0.5), 70, 1.1)
	kit:sembur(e.id .. "debu", "debu_tanah", ekor * CF(0, 0, 2.6), V(4, 0.4, 0.5), 26, 0.9)
	kit:sembur(e.id .. "sengat", "sengat", f, V(4, 3, 5), 20, 0.8)
	if e:tiap("jejak", kit.kini, 0.06) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 3.8, rupa = "sambar", umur = 1.6, lanjut = true })
	end
	alas(kit, "cahaya_petir", p, 10, 0, 1, 0.3)
end

-- ================== Meteor ==================
Gambar["TIGA|angin+api+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = math.clamp(umur / a.tunda, 0, 1)
	if not e.darat and umur < a.tunda + 0.05 then
		-- tanah di bawahnya memerah dan retak, langit terbuka
		local r = a.r
		alas(kit, "lingkar_api", p, r * (1.15 - 0.1 * u), t * (1 + 5 * u), 1, 0.3)
		alas(kit, "lingkar_tanah", p, r * 0.75, -t * 3, 1, 0.4)
		alas(kit, "lingkar_api", p, r * (1 - u) + 0.4, t * 6, 1, 0.5)
		alas(kit, "cahaya_api", p, r * (0.4 + 1.3 * u * u), 0, u, 0.22)
		kit:utuh("retak", "retak_api", Hiasan.datar(kit, p, 0.24) * PUTAR(0, e.id, 0), V(r * 1.1 * u, 1 + 3 * u, r * 1.1 * u))
		kit:sembur(e.id .. "getar", "kerikil", CF(p + V(0, 0.2, 0)), V(r * 1.7, 0.2, r * 1.7), 90 * u, 0.7 + 0.8 * u)
		local v = u ^ 1.7
		local jauh = 150 * (1 - v)
		local arah = V(0.52, 1, -0.30).Unit
		local q = p + arah * jauh + V(0, 2, 0)
		local f = CFrame.lookAt(q, p)
		local R = 7.2
		kit:utuh("batu", "lava", f * PUTAR(t * 1.6, t * 1.1, 0), V(R, R, R))
		for i = 1, 5 do
			local w = i * 1.257 + t * 2
			local b = 1.3 + 0.9 * acak(i)
			kit:utuh("batu", "lava_batu", f * CF(cos(w) * R * 1.25, sin(w) * R * 1.25, 3 + 3 * i) * PUTAR(t * 3 + i, i, 0), V(b, b, b))
		end
		-- mahkota api yang terdorong ke belakang, dua lapis, dengan ekor panjang
		local ekor = f * PUTAR(rad(90), 0, 0)
		for i = 1, 8 do
			local w = i * 0.785 + t * 4
			local l = R * (if i % 2 == 0 then 1.9 else 1.35)
			kit:utuh("lidah", if i % 2 == 0 then "api_inti" else "api", ekor * CF(cos(w) * R * 0.55, -R * 0.25, sin(w) * R * 0.55) * PUTAR(rad(10) * sin(w), t * 5 + i, -rad(10) * cos(w)), V(l * 0.9, l, l * 0.9))
		end
		kit:utuh("tiang", "api", ekor * CF(0, R * 0.2, 0) * PUTAR(0, t * 8, 0), V(R * 0.85, R * 0.75, R * 0.85), 0.85)
		kit:utuh("tiang", "tanah_pusar", ekor * CF(0, R * 0.8, 0) * PUTAR(0, -t * 5, 0), V(R * 1.25, R * 0.95, R * 1.25), 0.6)
		-- angin yang terbelah di mukanya
		for k = 1, 2 do
			local w = R * (1.0 + 0.3 * k) * (1 + 0.05 * sin(t * 20))
			kit:utuh("piring", if k == 1 then "api_pusar_inti" else "angin_piring", f * CF(0, 0, -R * (1.02 - 0.12 * k)) * PUTAR(rad(90), 0, 0) * PUTAR(0, t * 10, 0), V(w, R * 3, w), 0.8)
		end
		kit:sembur(e.id .. "api", "semburan", ekor, V(R * 1.3, 0.5, R * 1.3), 90, 3)
		kit:sembur(e.id .. "asap", "asap", ekor * CF(0, 8, 0), V(R, 0.5, R), 40, 2.4)
		kit:sembur(e.id .. "bara", "bara", ekor, V(R * 1.6, 2, R * 1.6), 60, 2)
		kit:sembur(e.id .. "pijar", "pijar_api", CF(q), V(0.1, 0.1, 0.1), 20, 6)
		if e:tiap("getar", kit.kini, 0.12) then
			kit:getar(0.08 + 0.35 * u * u, p)
		end
		return
	end
	if e:sekali("jatuh") then
		local r = a.r
		kit:partikel("kilat", p + V(0, 4, 0), 3, ATAS, 5)
		hantam(kit, e, p + V(0, 3, 0), "api", r, 3)
		hantam(kit, e, p + V(0, 2, 0), "tanah", r * 1.4, 2.4)
		for i = 1, 10 do
			local w = i * 0.628
			kit:partikel("ledakan", p + V(cos(w), 0.3, sin(w)) * r * 0.55, 1, ATAS, 1.9)
			kit:partikel("debu_tanah", p + V(cos(w), 0.1, sin(w)) * r * 0.95, 1, ATAS, 2)
		end
		kit:partikel("gelombang", p + V(0, 0.8, 0), 2, ATAS, r / 6)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 2, 0), r = r * 0.95, n = 22, rupa = "lava_batu", umur = 1.5 })
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = r * 1.3, n = 14, umur = 1.4 })
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = r * 0.8, elemen = { "api", "tanah" }, n = 14 })
		e.sisa:tambah("tiang", kit.kini, { p = p, r = r * 0.8, rupa = { "api_pusar_inti", "api_pusar", "tanah_pusar" } })
		e.sisa:tambah("api", kit.kini, { p = p + V(0, 2, 0), r = r })
		for k = 0, 2 do
			e.sisa:tambah("cincin", kit.kini + 0.07 * k, { p = p + V(0, 1 + 2 * k, 0), r = r * (2 - 0.35 * k), arah = ATAS, rupa = if k == 1 then "tanah_pusar" else "api_pusar" })
		end
		kit:cahaya(p + V(0, 8, 0), Hiasan.CORAK.api.cahaya, 10, 120, 0.5)
		kit:bunyi("ledak", p, 1)
		kit:bunyi("tanah", p, 1)
		kit:getar(1, p)
		kit:jeda(0.12, p)
	end
	-- kawah: bibir lempeng yang terungkit, meteornya setengah terbenam dan mendingin
	local v = umur - a.tunda
	local hidup = sisa(umur, a.lama, 0.5)
	for i = 1, 14 do
		local w = i * 0.4488 + e.id
		local d = V(cos(w), 0, sin(w))
		local h = (5.5 + 2.5 * acak(i)) * kenyal(v / 0.12) * hidup
		local q = pijak(kit, p + d * a.r * (0.60 + 0.08 * (i % 2)))
		kit:utuh("lempeng", if i % 3 == 0 then "lava_batu" elseif i % 3 == 1 then "batu" else "batu_tua", CFrame.lookAt(q, q + d) * PUTAR(rad(-38 - 14 * acak(i + 5)), 0, 0) * CF(0, h * 0.25, 0), V(2.8, h / 3, 1.7))
	end
	kit:utuh("batu", "lava", CF(p + V(0, 1.2 - 2 * (1 - hidup), 0)) * PUTAR(0.4, e.id, 0.7), V(6.2, 6.2, 6.2) * hidup)
	alas(kit, "rengkah", p, a.r * 1.35, e.id, hidup)
	alas(kit, "kolam", p, a.r * 0.72, e.id, hidup, 0.34)
	alas(kit, "cahaya_api", p, a.r * 1.9, 0, hidup, 0.25)
	for i = 1, 9 do
		local w = i * 0.698
		Hiasan.api(kit, CF(pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * 0.46)), (4 + 3 * acak(i)) * hidup, t, i)
	end
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, 8, 0)), V(8, 3, 8), 22 * hidup, 2.6)
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 3, 0)), V(a.r, 2, a.r), 50 * hidup, 1.8)
end
Habis["TIGA|angin+api+tanah"] = ya

return { Gambar = Gambar, Habis = Habis, kolamLava = kolamLava, bolaLava = bolaLava, tembokBatu = tembokBatu, robohBatu = robohBatu, ekorBatu = ekorBatu }
