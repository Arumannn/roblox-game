--!strict
-- Gambar skill bab 4 bagian pertama: pemulih (daun), lompatan (dua puncak), dan penyambung (simpul).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam, isyarat = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam, Alat.isyarat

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
local function tubuh(kit, e): (CFrame, Vector3)
	local b = if e.badan then e.badan else hadap(e.letak, e.arah)
	return hadap(b.Position, b.LookVector), pijak(kit, b.Position)
end
local function baru(e, k): boolean
	if k and k ~= e.ketukLalu then
		e.ketukLalu = k
		return true
	end
	return false
end
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end
-- butir cahaya hangat yang melayang ke badan yang dipulihkan
local function pulih(kit, e, p: Vector3, warna: string)
	kit:partikel("kerlip", p + V(0, 1, 0), 8, ATAS, 1.1)
	kit:partikel(warna, p, 6, ATAS, 0.8)
end

-- ================== Daun: memulihkan ==================
-- ---------- Api Unggun: api kemah besar berpagar batu, kelopak hangatnya melebar tiap denyut ----------
Gambar["api:semanggi"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.5)
	local besar = kenyal((umur - 0.12) / 0.4) * tutup
	kit:utuh("kayubakar", "kayu", CF(p) * PUTAR(0, e.id, 0), V(1.15, 1.15, 1.15) * kenyal(umur / 0.25) * math.max(0.02, tutup))
	for i = 1, 7 do
		-- batu pagar berloncatan masuk dari luar
		local v = rampas((umur - 0.03 * i) / 0.3)
		local w = i * 0.898 + e.id
		local q = p + V(cos(w), 0, sin(w)) * (3.3 + 5 * (1 - v)) + V(0, 0.15 + 3 * sin(pi * v), 0)
		local b = 0.62 + 0.2 * acak(i)
		kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", CF(q) * PUTAR(i, i * 2 + 4 * (1 - v), 0), V(b, b * 0.8, b) * math.max(0.05, tutup))
	end
	for i = 1, 6 do
		local w = i * 1.047 + 0.3
		local r = if i % 2 == 0 then 0.75 else 0.35
		Hiasan.api(kit, CF(p + V(cos(w) * r, 0.7, sin(w) * r)), (5.4 + 1.6 * acak(i)) * besar, t, i)
	end
	kit:utuh("lidah", "api_inti", CF(p + V(0, 0.8, 0)) * PUTAR(0, t * 5, 0), V(1.3, 1.9, 1.3) * besar)
	-- empat kelopak cahaya di tanah seperti semanggi, berdenyut tiap kali memulihkan
	local denyut = ((umur - a.tunda) % a.hangat.tiap) / a.hangat.tiap
	for i = 1, 4 do
		local w = i * pi / 2 + 0.785
		local d = V(cos(w), 0, sin(w))
		alas(kit, "cahaya_api", p + d * a.hangat.jari * 0.46, a.hangat.jari * 0.56 * besar, 0, 0.55 + 0.35 * (1 - denyut), 0.22)
	end
	alas(kit, "lingkar_api", p, a.hangat.jari * besar, t * 0.35, 0.85, 0.3)
	alas(kit, "lingkar_api", p, a.hangat.jari * (0.25 + 0.75 * rampas(denyut)) * tutup, -t * 0.6, 1 - denyut, 0.36)
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 2, 0)), V(3, 2, 3), 22 * besar, 1.1)
	kit:sembur(e.id .. "hangat", "kerlip", CF(p + V(0, 1, 0)), V(a.hangat.jari * 1.5, 0.6, a.hangat.jari * 1.5), 10 * besar, 0.8)
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, 7, 0)), V(1, 1, 1), 3 * besar, 0.8)
	if e:tiap("denyut", kit.kini, a.hangat.tiap) then
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = a.hangat.jari * 0.9, arah = ATAS, rupa = "api_pusar_inti" })
	end
end
Habis["api:semanggi"] = function(kit, e, p, kini)
	kit:partikel("asap", p + V(0, 2, 0), 6, ATAS, 1.1)
	kit:partikel("bara", p + V(0, 1.5, 0), 18, ATAS, 1.1)
	return true
end

-- ---------- Napas Segar: angin pagi berputar naik, membawa kelopak dan mengangkat semua noda ----------
Gambar["angin:semanggi"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local u = umur / e.angka.lama
	local pudar = 1 - lunak((u - 0.6) / 0.4)
	if e:sekali("hembus") then
		kit:partikel("gelombang_angin", kaki + V(0, 0.5, 0), 1, ATAS, 2)
		kit:partikel("daun", f.Position, 26, ATAS, 1.4)
		kit:partikel("kerlip", f.Position, 18, ATAS, 1.3)
		kit:bunyi("angin", f.Position, 1)
		for k = 1, 3 do
			e.sisa:tambah("cincin", kit.kini + 0.09 * k, { p = kaki + V(0, 0.8 * k, 0), r = 5 + 5 * k, arah = ATAS, rupa = if k == 2 then "angin_dua" else "angin_pusar" })
		end
	end
	-- semanggi empat daun dari empat pusaran, mekar lalu terangkat
	local r = 2 + 4.5 * rampas(u * 1.6)
	for i = 1, 4 do
		local w = i * pi / 2 + t * 1.4
		local q = kaki + V(cos(w) * r, 0.3 + 5 * lunak(u), sin(w) * r)
		kit:utuh("corong", "angin_dua", CF(q) * PUTAR(0, t * 9 + i, 0), V(2.1, 1.5 + 0.8 * u, 2.1), pudar)
		kit:utuh("rok", "angin_pusar", CF(q + V(0, 0.4, 0)) * PUTAR(0.2, -t * 11, 0), V(2.6, 2.4, 2.6), pudar)
		for j = 1, 3 do
			local x = w + j * 2.094 + t * 5
			Hiasan.layang.angin(kit, CF(q + V(cos(x) * 1.7, 1.5 * j - 1, sin(x) * 1.7)), 1.5, t, i * 4 + j)
		end
	end
	kit:utuh("heliks", "angin_dua", CF(kaki) * PUTAR(0, -t * 8, 0), V(2.4, 1.6, 2.4), pudar)
	kit:utuh("heliks", "angin_tebas", CF(kaki) * PUTAR(0, t * 7, 0), V(3.2, 1.3, 3.2), pudar)
	alas(kit, "lingkar_angin", kaki, 5 + 9 * rampas(u), t * 2, pudar, 0.3)
	kit:sembur(e.id .. "segar", "gores", CF(kaki + V(0, 2, 0)), V(9, 3, 9), 46 * pudar, 1.1)
	kit:sembur(e.id .. "daun", "daun", CF(kaki + V(0, 3, 0)), V(8, 3, 8), 22 * pudar, 1)
end
Habis["angin:semanggi"] = ya

-- ---------- Embun: teratai kristal menjulang, tiga butir embun raksasa di kelopaknya ----------
Gambar["es:semanggi"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal((umur - 0.1) / 0.45) * sisa(umur, a.lama, 0.4)
	-- batang dan kelopak
	kit:utuh("kristal", "es_terang", CF(p) * PUTAR(0, t * 0.3, 0), V(1.9, 1.75, 1.9) * buka)
	kit:utuh("permata", "es_terang", CF(p + V(0, 5.4 * buka + 0.25 * sin(t * 2), 0)) * PUTAR(0, t * 1.5, 0), V(1.2, 1.2, 1.2) * buka)
	for lapis = 0, 1 do
		for i = 1, 6 do
			local w = i * 1.047 + lapis * 0.52
			local d = V(cos(w), 0, sin(w))
			kit:utuh("taring", if lapis == 0 then "es" else "es_terang", CFrame.lookAt(p + d * 0.7, p + d * 3) * PUTAR(-0.95 + 0.4 * lapis, 0, 0), V(1.35, 1.5 - 0.35 * lapis, 1.1) * buka)
		end
	end
	for i = 1, a.embun.banyak do
		local q = pijak(kit, p + Lintas.jerat(a.embun, i))
		local ambil = e.terinjak and e.terinjak[i]
		if ambil then
			if e:sekali("ambil" .. i) then
				e.sisa:tambah("cincin", kit.kini, { p = q + V(0, 2, 0), r = 5, arah = ATAS, rupa = "es_pusar" })
				kit:partikel("tetes", q + V(0, 2, 0), 18, ATAS, 1)
				pulih(kit, e, q + V(0, 1.5, 0), "keping")
				kit:bunyi("es", q, 0.8)
			end
			continue
		end
		-- terlempar dari teratai lalu menggantung bergoyang seperti tetes besar
		local v = rampas((umur - a.tunda - 0.08 * i) / 0.35)
		if v > 0 then
			local r = (p + V(0, 5, 0)):Lerp(q + V(0, 2.1 + 0.25 * sin(t * 2.2 + i * 2), 0), v) + V(0, 3 * sin(pi * v), 0)
			local g = 1 + 0.08 * sin(t * 5 + i)
			local s = 1.45 * buka
			kit:utuh("bola", "es_tetes", CF(r), V(s / g, s * g, s / g))
			kit:utuh("bola", "es_terang", CF(r + V(-0.3, 0.35, -0.3) * s), V(0.24, 0.32, 0.24) * s)
			kit:utuh("lidah", "es_tetes", CF(r + V(0, s * 0.62, 0)), V(1.7, 0.42, 1.7) * s)
			kit:utuh("rok", "es_pusar", CF(r - V(0, 0.3, 0)) * PUTAR(0.2 * sin(t * 2 + i), t * 3, 0), V(1.5, 1.1, 1.5) * s, 0.8)
			alas(kit, "lingkar_es", q, a.embun.jari * buka, t * (i % 2 * 2 - 1), 1, 0.3)
			alas(kit, "cahaya_es", q, 2.2 * buka, 0, 0.9, 0.24)
			kit:sembur(e.id .. "tetes" .. i, "kerlip", CF(r), V(1.6, 2, 1.6), 5, 0.8)
		end
	end
	alas(kit, "beku", p, 4.4 * buka, e.id, 1)
	alas(kit, "lingkar_es", p, a.embun.sebar * 1.35 * buka, t * 0.4, 0.8, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.4, 0)), V(9, 0.3, 9), 8 * buka, 0.6)
end
Habis["es:semanggi"] = function(kit, e, p, kini)
	e.sisa:tambah("es", kini, { p = p + V(0, 2.5, 0), r = 5, n = 14 })
	kit:partikel("keping", p + V(0, 2, 0), 12, ATAS, 1)
	kit:bunyi("pecah", p, 0.5)
	return true
end

-- ---------- Kejut Jantung: dua telapak kilat, lalu jantung listrik berdetak di badan teman ----------
local function jantung(kit, g: CFrame, s: number, t: number, pudar: number)
	-- garis kilat sepanjang bentuk jantung, isinya dua bola arus dan ujung runcing
	local function tepi(i: number): Vector3
		local w = i / 14 * 2 * pi
		return (g * CF(1.0 * sin(w) ^ 3 * s, (0.81 * cos(w) - 0.31 * cos(2 * w) - 0.125 * cos(3 * w) - 0.06 * cos(4 * w)) * s, 0)).Position
	end
	for i = 1, 14 do
		local a, b = tepi(i - 1), tepi(i)
		kit:utuh("bola", "retak_petir", CFrame.lookAt((a + b) / 2, b), V(0.10 * s, 0.10 * s, (b - a).Magnitude * 0.6), pudar)
	end
	for sisi = -1, 1, 2 do
		kit:utuh("bola", "arus", g * CF(sisi * 0.42 * s, 0.30 * s, 0) * PUTAR(0, 0, sisi * 0.5), V(0.44, 0.5, 0.3) * s, pudar)
	end
	kit:utuh("kristal", "arus", g * CF(0, 0.42 * s, 0) * PUTAR(pi, 0, 0), V(1.7, 0.42, 0.9) * s, pudar)
end
Gambar["petir:semanggi"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local teman = e.ujung and e.ujung()
	local pusat = if teman then teman + V(0, 1, 0) else f.Position
	local saat = if teman then 0.45 else 0.1
	local pudar = sisa(umur, e.angka.lama, 0.3)
	if umur < saat and teman then
		-- arus mengalir dari kedua tangan
		for sisi = -1, 1, 2 do
			local tangan = (f * CF(sisi * 1.2, 0.6, -1.4)).Position
			sambung(kit, tangan, pusat, 0.9, t, sisi + 3)
			kit:utuh("bola", "arus", CF(tangan), V(0.6, 0.6, 0.6))
		end
		isyarat(kit, pijak(kit, pusat), 4.5, "petir", umur / saat, t)
	elseif umur >= saat then
		if e:sekali("detak") then
			local bawah = pijak(kit, pusat)
			Alat.petirLangit(kit, e, bawah, 46, if teman then 1.2 else 0.6)
			hantam(kit, e, pusat, "petir", if teman then 8 else 4, if teman then 1.4 else 0.6)
			e.sisa:tambah("mahkota", kit.kini, { p = bawah, r = 5, elemen = { "angin" }, n = 6 })
			for k = 1, if teman then 3 else 1 do
				e.sisa:tambah("cincin", kit.kini + 0.12 * k, { p = bawah + V(0, 0.6, 0), r = 4 + 4 * k, arah = ATAS, rupa = "petir_pusar" })
			end
			pulih(kit, e, pusat, "sengat")
		end
		-- dua detak cepat, lalu diam, seperti monitor jantung
		local d = ((umur - saat) * 2.2) % 1
		local detak = 1 + 0.42 * math.max(0, 1 - math.abs(d - 0.12) / 0.1) + 0.28 * math.max(0, 1 - math.abs(d - 0.36) / 0.1)
		local g = CFrame.lookAt(pusat + V(0, 4.4, 0), pusat + V(0, 4.4, 0) + V(f.LookVector.X, 0, f.LookVector.Z))
		jantung(kit, g, 2.0 * detak * kenyal((umur - saat) / 0.2), t, pudar)
		for i = 1, 4 do
			local w = i * pi / 2 + t * 2
			sambung(kit, g.Position, pusat + V(cos(w) * 1.8, -2.4, sin(w) * 1.8), 0.4 * pudar, t, i + 20, pudar)
		end
		alas(kit, "lingkar_petir", pusat, 4.6, t * 3, pudar, 0.3)
		alas(kit, "cahaya_petir", pusat, 7 * detak, 0, 0.8 * pudar, 0.25)
		kit:sembur(e.id .. "sengat", "sengat", CF(pusat), V(3, 5, 3), 26 * pudar, 0.8)
	end
end
Habis["petir:semanggi"] = ya

-- ---------- Batu Hangat: tiga menhir bertulisan menyala, memancarkan hawa hangat ----------
Gambar["tanah:semanggi"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local denyut = 0.7 + 0.3 * sin(t * 2.4)
	for i, q in a.padat do
		local v = rampas((umur - a.tunda * 0.4 - 0.08 * (i - 1)) / 0.3)
		if v > 0 then
			local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) * 0.05 else 0
			local g = f * CF(q[5], q[2] * (v - 1), q[4]) * PUTAR(goyah * sin(t * 80), rad(q[6]), goyah * sin(t * 70))
			-- menhir: dua lempeng bertumpuk miring, pucuknya batu bulat
			kit:utuh("lempeng", "batu", g * CF(0, q[2] * 0.5, 0) * PUTAR(0, 0, 0.05 * (i - 2)), V(q[1] / 2.05, q[2] / 3.05, q[3] / 1.35))
			kit:utuh("lempeng", "batu_tua", g * CF(0, q[2] * 0.24, -0.35) * PUTAR(0.06, 0, -0.06), V(q[1] / 1.8, q[2] / 5.6, q[3] / 1.35))
			for sisi = -1, 1, 2 do
				kit:utuh("batu", "batu_tua", g * CF(sisi * q[1] * 0.47, 0.35, 0.3) * PUTAR(i, sisi, 0), V(0.8, 0.65, 0.8))
			end
			-- tulisan yang menyala di kedua muka
			for sisi = 0, 1 do
				local muka = g * PUTAR(0, sisi * pi, 0)
				kit:utuh("retak", "retak_tanah", muka * CF(0, q[2] * 0.55, -q[3] * 0.51) * PUTAR(pi / 2, 0, i), V(1.25, 1.6, 1.5), denyut)
				kit:utuh("gelang", "retak_tanah", muka * CF(0, q[2] * 0.55, -q[3] * 0.52) * PUTAR(pi / 2, 0, 0), V(1.35, 0.4, 1.35), denyut)
			end
			kit:sembur(e.id .. "hangat" .. i, "bara", CF(g.Position + V(0, q[2] * 0.8, 0)), V(3, 2, 2), 5, 0.8)
			if e:sekali("tegak" .. i) then
				hantam(kit, e, g.Position + V(0, 0.6, 0), "tanah", 4.5, 0.7)
				e.sisa:tambah("tanah", kit.kini, { p = pijak(kit, g.Position) + V(0, 0.6, 0), r = 3.4, n = 6 })
			end
		end
	end
	local tutup = sisa(umur, a.lama, 0.4) * lunak((umur - 0.3) / 0.4)
	local v = ((umur - a.tunda) % a.hangat.tiap) / a.hangat.tiap
	alas(kit, "cahaya_tanah", p, a.hangat.jari * 0.95 * tutup, 0, 0.9, 0.22)
	alas(kit, "lingkar_tanah", p, a.hangat.jari * 0.8 * tutup, t * 0.3, 0.9, 0.3)
	alas(kit, "lingkar_tanah", p, a.hangat.jari * rampas(v) * tutup, -t * 0.5, 1 - v, 0.36)
	kit:sembur(e.id .. "kerlip", "kerlip", CF(p + V(0, 1, 0)), V(12, 1, 12), 9 * tutup, 0.8)
end
Habis["tanah:semanggi"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, p), e.arah)
	for _, q in e.angka.padat do
		Alat.roboh(kit, e, kini, (f * CF(q[5], 0, q[4])).Position, q[1], q[2])
	end
	return true
end

-- ================== Dua puncak: naik ==================
-- ---------- Roket Api: kedua kaki jadi roket, melengkung tinggi, jatuh seperti meteor ----------
Gambar["api:bintang4"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local p = f.Position
	local a = e.angka
	local u = math.clamp(umur / a.lama, 0, 1)
	-- arah geraknya: naik di awal, menukik di ujung
	local laju = V(f.LookVector.X * 1.1, 1.6 - 3.4 * u, f.LookVector.Z * 1.1).Unit
	if e:sekali("lepas") then
		hantam(kit, e, kaki + V(0, 1, 0), "api", 8, 1.2)
		kit:partikel("ledakan", kaki + V(0, 1.5, 0), 2, ATAS, 1.1)
		e.sisa:tambah("mahkota", kit.kini, { p = kaki, r = 5, elemen = { "api" }, n = 8 })
	end
	for sisi = -1, 1, 2 do
		local kakinya = (f * CF(sisi * 0.6, -2.3, 0.2)).Position
		for i = 1, 3 do
			lidahKe(kit, kakinya, -laju + V(0.12 * sin(t * 31 + i), 0, 0.12 * cos(t * 27 + i)), 9 - 1.8 * i, t, i + sisi * 3, if i == 3 then "api_inti" else nil)
		end
	end
	local g = CFrame.lookAt(p, p + laju) * PUTAR(-pi / 2, 0, 0)
	-- selubung panas saat menukik
	local tukik = lunak((u - 0.5) / 0.3)
	kit:utuh("corong", "api_pusar", g * CF(0, 1.6, 0) * PUTAR(pi, t * 14, 0), V(2.6, 1.7 + 1.2 * tukik, 2.6) * (0.55 + 0.45 * tukik), 0.45 + 0.5 * tukik)
	kit:utuh("rok", "api_pusar_inti", g * CF(0, 1.4 * tukik, 0) * PUTAR(0, -t * 17, 0), V(1.9, 3, 1.9), 0.5 + 0.5 * tukik)
	kit:sembur(e.id .. "kobar", "kobar", CF(p - laju * 4), V(1.4, 1.4, 1.4), 60, 1)
	kit:sembur(e.id .. "asap", "asap", CF(p - laju * 8), V(2, 2, 2), 34, 1.2)
	kit:sembur(e.id .. "percik", "percik", CFrame.lookAt(p, p - laju) * PUTAR(-pi / 2, 0, 0), V(1, 0.4, 1), 60, 1.1)
	kit:cahaya(p, Hiasan.CORAK.api.cahaya, 4, 40)
	if e.ke then
		isyarat(kit, pijak(kit, e.ke), a.ledak, "api", u, t)
	end
end
Habis["api:bintang4"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	hantam(kit, e, q + V(0, 1.5, 0), "api", e.angka.ledak * 1.5, 1.8)
	e.sisa:pecah(kit, kini, q + V(0, 2, 0), { "api" }, e.angka.ledak * 1.2)
	e.sisa:tambah("tanah", kini, { p = q + V(0, 1, 0), r = e.angka.ledak, rupa = "lava", n = 14 })
	e.sisa:tambah("mahkota", kini, { p = q, r = e.angka.ledak * 0.9, elemen = { "api" }, n = 10 })
	e.sisa:tambah("bekas", kini, { p = q, r = e.angka.ledak * 1.2, rupa = "gosong", retak = "retak_api" })
	return true
end

-- ---------- Lompat Awan: awan kecil empuk di bawah kaki, dua lagi menunggu mengitari ----------
local function awanKecil(kit, p: Vector3, s: number, t: number, benih: number, pudar: number)
	for i = 1, 6 do
		local w = i * 1.047 + benih
		local r = if i == 6 then 0 else 0.95
		local b = (0.85 + 0.25 * acak(i + benih)) * s
		kit:utuh("bola", "awan_putih", CF(p + V(cos(w) * r, 0.12 * sin(t * 3 + i) + (if i == 6 then 0.35 else 0), sin(w) * r) * s), V(b, b * 0.62, b), pudar)
	end
	kit:utuh("rok", "angin_dua", CF(p - V(0, 0.35 * s, 0)) * PUTAR(0, t * 7 + benih, 0), V(1.9 * s, 1.5 * s, 1.9 * s), pudar)
end
Gambar["angin:bintang4"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local k = e.ketukan[#e.ketukan]
	local pakai = if k then k.n else 0
	local buka = kenyal(umur / 0.3) * sisa(umur, a.lama, 0.3)
	e.jejakAwan = e.jejakAwan or { { p = kaki, t = kit.kini } }
	if e:sekali("mulai") or baru(e, k) then
		local q = if k then k.a else kaki
		table.insert(e.jejakAwan, { p = q, t = kit.kini })
		kit:partikel("gelombang_angin", q + V(0, 0.3, 0), 1, ATAS, 0.9)
		kit:partikel("debu", q, 5, ATAS, 0.8)
		kit:partikel("gores", q, 16, ATAS, 1.3)
		e.sisa:tambah("cincin", kit.kini, { p = q, r = 6, arah = ATAS, rupa = "angin_dua" })
		kit:bunyi("angin", q, 0.9)
	end
	-- awan yang baru dipijak tertinggal, gepeng lalu mengembang
	for i, q in e.jejakAwan do
		local v = (kit.kini - q.t) / 1.1
		if v < 1 then
			awanKecil(kit, q.p, (1.5 + 1.1 * v) * (0.75 + 0.25 * kenyal(v / 0.25)), t, i * 2, 1 - lunak((v - 0.35) / 0.65))
		end
	end
	for i = pakai + 1, a.awan[1] do
		local w = t * 1.8 + i * pi
		awanKecil(kit, f.Position + V(cos(w) * 2.7, -1.6 + 0.3 * sin(t * 2 + i), sin(w) * 2.7), 0.85 * buka, t, i + 7, 1)
	end
	-- sayap angin kecil di mata kaki
	for sisi = -1, 1, 2 do
		for j = 1, 2 do
			kit:utuh("tebas", "angin_dua", f * CF(sisi * 1.1, -2.3 + 0.35 * j, 0.6) * PUTAR(0, sisi * (1.2 + 0.25 * sin(t * 13)), sisi * 0.5 * j), V(0.9, 5, 1.1) * buka)
		end
	end
	kit:sembur(e.id .. "gores", "gores", CF(kaki + V(0, 0.4, 0)), V(3, 0.4, 3), 18 * buka, 0.9)
end
Habis["angin:bintang4"] = function(kit, e, p, kini)
	kit:partikel("debu", tubuh(kit, e).Position - V(0, 2.4, 0), 6, ATAS, 0.9)
	return true
end

-- ---------- Tangga Es: tujuh lempeng kristal muncul berurutan, bertiang duri di bawahnya ----------
Gambar["es:bintang4"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	for i, q in a.padat do
		local v = (umur - a.tunda * 0.5 - 0.06 * (i - 1)) / 0.26
		if v > 0 then
			local u = kenyal(v) * (1 - lunak((umur - a.lama + 0.35) / 0.3))
			local atas = q[7] + q[2]
			local g = f * CF(q[5], q[7] + q[2] / 2, q[4])
			kit:utuh("bongkah", "es", g, V(q[1] / 2 * u, q[2] / 2, q[3] / 2))
			kit:utuh("bongkah", "es_terang", g * CF(0, q[2] * 0.42, 0), V(q[1] * 0.46 * u, 0.12, q[3] * 0.44))
			-- duri menggantung di bawah pijakan dan tiang kristal ke tanah
			for sisi = -1, 1 do
				kit:utuh("kristal", if sisi == 0 then "es_terang" else "es", g * CF(sisi * q[1] * 0.32, -q[2] * 0.3, 0) * PUTAR(pi, sisi, 0), V(1.1, 0.42 + 0.16 * acak(i + sisi), 1.1) * u)
			end
			if i > 1 then
				kit:utuh("kristal", "es", f * CF(q[5] + (i % 2 * 2 - 1) * q[1] * 0.3, 0, q[4]) * PUTAR(0, i, (i % 2 * 2 - 1) * 0.10), V(1.5, atas / 3.1 * u, 1.5))
			end
			-- pagar duri kecil di tepi
			for sisi = -1, 1, 2 do
				kit:utuh("gugus", "es_terang", g * CF(sisi * q[1] * 0.47, q[2] * 0.3, 0) * PUTAR(0, i * 2, -sisi * 0.35), V(0.42, 0.42, 0.42) * u)
			end
			if e:sekali("anak" .. i) then
				kit:partikel("percik_es", g.Position, 8, ATAS, 0.9)
				kit:partikel("kabut", g.Position, 1, ATAS, 0.7)
				if i % 2 == 1 then
					kit:bunyi("es", g.Position, 0.5)
				end
			end
			if i % 2 == 0 then
				kit:sembur(e.id .. "salju" .. i, "keping", g * CF(0, 0.8, 0), V(q[1], 0.4, q[3]), 4 * u, 0.6)
			end
		end
	end
	alas(kit, "beku", p, 7 * rampas(umur / 0.4), e.id, sisa(umur, a.lama, 0.4))
end
Habis["es:bintang4"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, p), e.arah)
	for i, q in e.angka.padat do
		if i % 2 == 1 then
			local g = (f * CF(q[5], q[7] + 0.5, q[4])).Position
			e.sisa:tambah("es", kini, { p = g, r = 4, n = 8 })
			kit:partikel("keping", g, 7, ATAS, 1)
		end
	end
	kit:bunyi("pecah", p, 0.8)
	return true
end

-- ---------- Langkah Kilat: bayangan ungu dan emas tertinggal di belakang yang berlari ----------
Gambar["petir:bintang4"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.2) * sisa(umur, e.angka.lama, 0.3)
	e.jejak = e.jejak or {}
	if e:sekali("mulai") then
		hantam(kit, e, f.Position, "petir", 5, 0.8)
		Alat.petirLangit(kit, e, kaki, 34, 0.45)
	end
	local lalu = e.jejak[#e.jejak]
	if not lalu or (lalu.g.Position - f.Position).Magnitude > 2.6 then
		table.insert(e.jejak, { g = f, t = kit.kini })
		if #e.jejak > 7 then
			table.remove(e.jejak, 1)
		end
		if lalu then
			kit:partikel("percik_petir", kaki + V(0, 0.4, 0), 4, -f.LookVector, 0.8)
		end
	end
	for i, q in e.jejak do
		local v = (kit.kini - q.t) / 0.55
		if v > 0.06 and v < 1 then
			kit:utuh("patung", if i % 2 == 0 then "bayang_ungu" else "bayang_emas", q.g * CF(0, -3, 0), V(0.82, 0.82, 0.82), 1 - v)
		end
		local s = e.jejak[i + 1]
		local akhir = if s then s.g.Position else f.Position
		if v < 1 then
			for tinggi = -1, 1, 2 do
				sambung(kit, q.g.Position + V(0, tinggi * 1.2, 0), akhir + V(0, tinggi * 1.2, 0), 0.75 * (1 - v), t, i * 2 + tinggi, 1 - v, if tinggi > 0 then "kilat_ungu" else nil)
			end
		end
	end
	-- cincin petir di kaki dan busur di betis
	for sisi = -1, 1, 2 do
		local q = (f * CF(sisi * 0.5, -2.2, 0)).Position
		kit:utuh("gelang", "retak_petir", CF(q) * PUTAR(0.4 * sisi, t * 14, 0), V(0.62, 0.35, 0.62) * buka)
		sambung(kit, q + V(0, 1.8, 0), q + V(0.8 * sin(t * 20), -0.6, 0.8 * cos(t * 23)), 0.35, t, sisi + 5, buka)
	end
	kit:utuh("rok", "petir_pusar", CF(kaki + V(0, 0.3, 0)) * PUTAR(0, t * 13, 0), V(2.1, 3, 2.1) * buka, 0.9)
	alas(kit, "lingkar_petir", kaki, 2.9 * buka, -t * 5, 1, 0.3)
	kit:sembur(e.id .. "sengat", "sengat", f, V(3, 4, 3), 18 * buka, 0.6)
	kit:sembur(e.id .. "percik", "percik_petir", CF(kaki + V(0, 0.4, 0)), V(2, 0.3, 2), 26 * buka, 0.8)
end
Habis["petir:bintang4"] = ya

-- ---------- Ketapel Batu: menunggang bongkah yang dilontar lengan batu ----------
Gambar["tanah:bintang4"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local u = math.clamp(umur / a.lama, 0, 1)
	if e:sekali("lontar") then
		e.pangkal = hadap(pijak(kit, f.Position), e.arah)
		hantam(kit, e, e.pangkal.Position + V(0, 1, 0), "tanah", 7, 1.1)
		e.sisa:tambah("tanah", kit.kini, { p = e.pangkal.Position + V(0, 1, 0), r = 5, n = 12 })
	end
	-- lengan ketapel: papan batu yang menyentak ke depan
	local v = math.min(1, umur / 0.16)
	local turun = lunak((umur - 0.5) / 0.4)
	if turun < 1 then
		local g = e.pangkal * CF(0, -3 * turun, 2.4) * PUTAR(0.35 - 1.15 * rampas(v) + 0.12 * sin(t * 30) * (1 - turun), 0, 0)
		kit:utuh("lempeng", "batu", g * CF(0, 3.2, 0), V(1.7, 2.1, 0.8))
		kit:utuh("lempeng", "batu_tua", g * CF(0, 6.2, -0.3), V(2.1, 0.6, 1.3))
		for sisi = -1, 1, 2 do
			kit:utuh("batu", "batu_tua", e.pangkal * CF(sisi * 2.2, 0.5 - 3 * turun, 2.4) * PUTAR(sisi, 1, 0), V(1.3, 1.3, 1.5))
		end
	end
	-- bongkah tunggangan yang berputar, retaknya menyala
	local g = f * CF(0, -4.1, 0)
	kit:utuh("batu", "batu", g * PUTAR(-t * 5, 0, 0.3), V(2.1, 1.6, 2.1))
	kit:utuh("retak", "retak_tanah", g * PUTAR(-t * 5, 0, 0.3) * CF(0, 1.5, 0), V(1.6, 2, 1.6))
	for i = 1, 5 do
		local w = i * 1.257 + t * 4
		local b = 0.4 + 0.25 * acak(i)
		kit:utuh("batu", "batu_tua", g * CF(cos(w) * 2.9, sin(w * 1.3) * 0.9, sin(w) * 2.9) * PUTAR(t * 6, i, 0), V(b, b, b))
	end
	kit:sembur(e.id .. "debu", "debu_tanah", g * CF(0, 0, 2), V(2, 1.5, 2), 40, 1)
	kit:sembur(e.id .. "kerikil", "kerikil", g, V(3, 1, 3), 30, 1)
	if e.ke then
		isyarat(kit, pijak(kit, e.ke), a.ledak, "tanah", u, t)
	end
end
Habis["tanah:bintang4"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	hantam(kit, e, q + V(0, 1, 0), "tanah", e.angka.ledak * 1.5, 1.7)
	e.sisa:tambah("tanah", kini, { p = q + V(0, 1, 0), r = e.angka.ledak * 1.1, n = 18 })
	e.sisa:tambah("bekas", kini, { p = q, r = e.angka.ledak * 1.2, rupa = "rengkah", retak = "retak_tanah" })
	for k = 1, 2 do
		e.sisa:tambah("cincin", kini + 0.08 * k, { p = q + V(0, 0.8, 0), r = 5 + 5 * k, arah = ATAS, rupa = "tanah_pusar" })
	end
	return true
end

-- ================== Simpul: menyambungkan ==================
-- ---------- Sumbu Api: sumbu menyala merambat di tanah ----------
Gambar["api:sabit2"] = function(kit, e, umur, m, t)
	local dari, ke = if e.titik then e.titik[1] else pijak(kit, e.letak), if e.titik then e.titik[2] else nil
	if not ke then
		return
	end
	local d = ke - dari
	local u = math.clamp(1 - (e.saat - kit.kini) / math.max(0.05, e.saat - e.mulai), 0, 1)
	local n = math.clamp(math.floor(d.Magnitude / 3.4), 3, 26)
	local samping = V(-d.Z, 0, d.X).Unit
	local function titik(v: number): Vector3
		-- tali sumbunya meliuk, kedua ujungnya lurus
		return pijak(kit, dari + d * v + samping * (sin(v * d.Magnitude * 0.42) * 1.5 * sin(pi * v)))
	end
	for i = 1, n do
		local v = (i - 0.5) / n
		local p, q = titik((i - 1) / n), titik(i / n)
		local g = CFrame.lookAt((p + q) / 2 + V(0, 0.28, 0), q + V(0, 0.28, 0))
		if v > u then
			kit:utuh("bongkah", "tembaga", g, V(0.16, 0.16, (q - p).Magnitude * 0.5))
			if i % 2 == 0 then
				kit:utuh("gelang", "panah", g * PUTAR(pi / 2, 0, 0), V(0.3, 0.7, 0.3))
			end
		else
			-- yang sudah lewat terbakar jadi garis api
			local s = 3.4 * (1 - 0.65 * (u - v) / math.max(u, 0.01))
			Hiasan.api(kit, CF(p:Lerp(q, 0.5)), s, t, i)
			if i % 3 == 0 then
				alas(kit, "gosong", p, 1.9, i, 1)
			end
		end
	end
	local kepala = titik(u) + V(0, 0.9, 0)
	for i = 1, 4 do
		lidahKe(kit, kepala, V(cos(i * 1.57 + t * 9), 0.9, sin(i * 1.57 + t * 9)) - d.Unit, 4.2, t, i, if i == 1 then "api_inti" else nil)
	end
	kit:utuh("bola", "api_bola", CF(kepala) * PUTAR(t * 9, t * 7, 0), V(0.85, 0.85, 0.85))
	kit:sembur(e.id .. "percik", "percik", CFrame.lookAt(kepala, kepala - d) * PUTAR(-pi / 2 + 0.5, 0, 0), V(0.5, 0.3, 0.5), 90, 1.1)
	kit:sembur(e.id .. "bara", "bara", CF(kepala), V(1, 1, 1), 40, 1)
	kit:cahaya(kepala, Hiasan.CORAK.api.cahaya, 3.5, 30)
	isyarat(kit, ke, 8, "api", u, t)
end
Habis["api:sabit2"] = ya
Gambar["G.ledaksumbu"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	if e:sekali("ledak") then
		hantam(kit, e, p + V(0, 2.5, 0), "api", a.r * 1.7, 2)
		e.sisa:pecah(kit, kit.kini, p + V(0, 3, 0), { "api" }, a.r * 1.3)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = a.r, elemen = { "api" }, n = 11 })
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1.5, 0), r = a.r * 1.1, rupa = "lava", n = 14 })
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r * 1.2, rupa = "gosong", retak = "retak_api" })
		for k = 1, 3 do
			kit:partikel("ledakan", p + V(cos(k * 2.1) * 4, 2 + 2 * k, sin(k * 2.1) * 4), 1, ATAS, 1.3)
		end
	end
	-- tiang api simpul: dua lidah besar saling memilin ke atas
	local u = umur / a.lama
	local h = rampas(umur / 0.2) * (1 - lunak((u - 0.45) / 0.55))
	for i = 1, 6 do
		local w = i * 1.047 + t * 7
		Hiasan.api(kit, CF(p + V(cos(w), 0, sin(w)) * 2.2), 11 * h, t, i)
	end
	kit:utuh("heliks", "api_tebas", CF(p) * PUTAR(0, t * 13, 0), V(4.2, 2.4 * h + 0.05, 4.2), 1 - u)
	kit:utuh("tiang", "api", CF(p) * PUTAR(0, -t * 6, 0), V(2.6, 2.3 * h + 0.05, 2.6), 1 - 0.6 * u)
end
Habis["G.ledaksumbu"] = ya

-- ---------- Tali Angin: dua untai angin yang saling memilin ke ujungnya ----------
Gambar["angin:sabit2"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = (f * CF(0.9, 0.7, -1.2)).Position
	local ujung = e.ujung and e.ujung()
	local pudar = 1
	if not ujung then
		ujung = a + e.arah * 26 * rampas(umur / 0.2)
		pudar = 1 - lunak(umur / 0.5)
	else
		ujung += V(0, 1.5, 0)
	end
	local d = (ujung :: Vector3) - a
	local jauh = d.Magnitude
	if jauh > 1 then
		local lempar = rampas(umur / 0.18)
		local n = math.clamp(math.floor(jauh / 3), 4, 22)
		local poros = CFrame.lookAt(a, a + d)
		for untai = 0, 1 do
			local lalu
			for i = 0, n do
				local v = i / n * lempar
				local w = v * jauh * 0.5 - t * 15 + untai * pi
				local r = 0.95 * sin(pi * math.min(1, v * 1.02)) + 0.15
				local q = (poros * CF(cos(w) * r, sin(w) * r - 1.2 * sin(pi * v), -v * jauh)).Position
				if lalu then
					kit:utuh("bola", if untai == 0 then "angin_padat" else "angin_dua", CFrame.lookAt((lalu + q) / 2, q), V(0.33, 0.33, (q - lalu).Magnitude * 0.64), pudar)
				end
				lalu = q
			end
		end
		for i = 1, 4 do
			-- cincin yang berlari dari ujung ke tangan: tarikannya
			local v = (i / 4 - t * 1.6) % 1 * lempar
			local q = poros * CF(0, -1.2 * sin(pi * v), -v * jauh) * PUTAR(pi / 2, 0, 0)
			kit:utuh("rok", "angin_dua", q * PUTAR(0, t * 13, 0), V(1.8, 2.6, 1.8), pudar * sin(pi * v))
		end
		kit:sembur(e.id .. "gores", "gores", CFrame.lookAt((a + ujung) / 2, a) * PUTAR(-pi / 2, 0, 0), V(1.5, jauh, 1.5), math.min(60, jauh * 1.6) * pudar, 1.1)
		kit:sembur(e.id .. "daun", "daun", CFrame.lookAt((a + ujung) / 2, a) * PUTAR(-pi / 2, 0, 0), V(2, jauh, 2), 14 * pudar, 0.9)
	end
	if e.ujung then
		local kakiUjung = pijak(kit, ujung :: Vector3)
		alas(kit, "lingkar_angin", kakiUjung, 4, -t * 4, 1, 0.3)
		kit:utuh("heliks", "angin_dua", CF(kakiUjung) * PUTAR(0, t * 10, 0), V(1.9, 1.1, 1.9))
	end
	alas(kit, "lingkar_angin", kaki, 3, t * 3, pudar, 0.3)
	if e:sekali("lempar") then
		kit:partikel("gores", a, 14, d.Unit, 1.5)
		kit:bunyi("angin", a, 1)
	end
end
Habis["angin:sabit2"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	kit:partikel("daun", f.Position + f.LookVector * 3, 10, ATAS, 1)
	return true
end

-- ---------- Jembatan Es: jalur es mengilap yang tumbuh ke depan, bertepi kristal ----------
Gambar["es:sabit2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local f = hadap(p, e.arah)
	local jauh = a.persegi[1] * rampas(umur / 0.5)
	local tutup = sisa(umur, a.lama, 0.5)
	local n = math.ceil(jauh / 5.2)
	for i = 1, n do
		local z = (i - 0.5) * 5.2
		local v = kenyal((umur - 0.03 * i) / 0.25) * tutup
		local g = hadap(pijak(kit, (f * CF(0, 0, -z)).Position), e.arah)
		kit:utuh("bongkah", "es", g * CF(0, 0.02, 0) * PUTAR(0, 0.05 * (acak(i) - 0.5), 0), V(a.persegi[2] * 0.96 * v, 0.24, 2.7))
		kit:utuh("bongkah", "es_kaca", g * CF(0, 0.26, 0), V(a.persegi[2] * 0.86 * v, 0.06, 2.62), 0.9)
		for sisi = -1, 1, 2 do
			local h = 0.5 + 0.4 * acak(i * 3 + sisi)
			kit:utuh("kristal", if (i + sisi) % 3 == 0 then "es_terang" else "es", g * CF(sisi * a.persegi[2] * v, 0, 1.2 * (acak(i) - 0.5)) * PUTAR(0, i, -sisi * 0.45), V(1.2, h, 1.2) * v)
			kit:utuh("gugus", "es_terang", g * CF(sisi * (a.persegi[2] - 0.2) * v, 0, 2.1) * PUTAR(0, i * 2, -sisi * 0.6), V(0.55, 0.5, 0.55) * v)
		end
		if e:sekali("ruas" .. i) then
			kit:partikel("percik_es", g.Position + V(0, 0.8, 0), 6, e.arah, 1)
			kit:partikel("kabut", g.Position + V(0, 0.6, 0), 2, ATAS, 0.9)
			if i % 3 == 1 then
				kit:bunyi("es", g.Position, 0.6)
			end
		end
		-- kilau yang meluncur sepanjang jalur
		if i % 2 == 0 then
			local s = (t * 0.9 + i * 0.2) % 1
			kit:utuh("bola", "putih", g * CF((s * 2 - 1) * a.persegi[2] * 0.7, 0.34, 0) * PUTAR(0, 0.5, 0), V(0.12, 0.03, 2.2), sin(pi * s) * 0.7 * tutup)
		end
	end
	local tengah = f * CF(0, 0.8, -jauh / 2)
	kit:sembur(e.id .. "kabut", "kabut", tengah, V(a.persegi[2] * 2, 0.4, jauh), 16 * tutup, 0.8)
	kit:sembur(e.id .. "keping", "keping", tengah, V(a.persegi[2] * 2, 0.4, jauh), 14 * tutup, 0.8)
end
Habis["es:sabit2"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, e.asal), e.arah)
	for i = 0, 3 do
		local q = (f * CF(0, 0.6, -6 - 11 * i)).Position
		e.sisa:tambah("es", kini, { p = q, r = 5, n = 8 })
		kit:partikel("keping", q, 8, ATAS, 1)
	end
	kit:bunyi("pecah", p, 0.8)
	return true
end

-- ---------- Rantai Petir: tombak kilat bermata rantai emas ----------
Gambar["petir:sabit2"] = function(kit, e, umur, m, t)
	local g = Alat.telapak(e, 1.8)
	local pudar = 1 - lunak((umur - 0.25) / 0.35)
	local ujung = if e.kenai then e.kenai.p else g.Position + e.arah * math.min(e.angka.jarak, 46)
	if e.kenai then
		Alat.rantai(kit, g.Position, ujung, "retak_petir", 1.25 * math.max(0.1, pudar), t, 0.03)
		sambung(kit, g.Position, ujung, 1.4, t, e.id, pudar, "kilat_ungu")
		alas(kit, "lingkar_petir", pijak(kit, ujung), 4.5, t * 6, pudar, 0.3)
		for i = 1, 3 do
			kit:utuh("rok", "petir_pusar", CF(ujung) * PUTAR(i, t * 9 + i, t * 5), V(2, 2, 2) * (1 + 0.3 * i) * 0.7, pudar)
		end
	else
		sambung(kit, g.Position, ujung, 1.1, t, e.id, pudar)
	end
	kit:utuh("bola", "arus", g * PUTAR(t * 9, 0, t * 7), V(0.8, 0.8, 0.8) * pudar)
	for i = 1, 2 do
		kit:utuh("rok", if i == 1 then "petir_pusar" else "petir_pusar2", g * PUTAR(pi / 2, 0, 0) * CF(0, -1.1 * i, 0) * PUTAR(0, t * 11, 0), V(0.9 + 0.5 * i, 1.4, 0.9 + 0.5 * i), pudar)
	end
	kit:sembur(e.id .. "sengat", "sengat", g, V(2, 2, 2), 20 * pudar, 0.8)
	if e:sekali("lepas") then
		kit:partikel("kilat_petir", g.Position, 1, ATAS, 1.1)
		kit:partikel("percik_petir", g.Position, 16, e.arah, 1.2)
	end
end
Habis["petir:sabit2"] = ya

-- ---------- Retakan: garis menyala merambat, lalu tanah menganga dan lempengnya terungkit ----------
Gambar["tanah:sabit2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(pijak(kit, e.asal), e.arah)
	local jauh = a.persegi[1]
	local n = 11
	local jalan = math.clamp(umur / (a.tunda * 0.8), 0, 1)
	local v = umur - a.tunda
	local tutup = sisa(umur, a.lama, 0.6)
	if v >= 0 and e:sekali("menganga") then
		for i = 1, 4 do
			local q = pijak(kit, (f * CF(0, 0, -jauh * (i - 0.5) / 4)).Position)
			hantam(kit, e, q + V(0, 1, 0), "tanah", 6, if i == 2 then 1.4 else 0.7)
			e.sisa:tambah("tanah", kit.kini, { p = q + V(0, 1, 0), r = 5, n = 8 })
		end
	end
	for i = 1, n do
		local z = (i - 0.5) / n
		if z <= jalan then
			local belok = 1.3 * sin(i * 2.4 + e.id)
			local p = pijak(kit, (f * CF(belok, 0, -z * jauh)).Position)
			local g = hadap(p, e.arah)
			-- celah menyala di dasar
			kit:utuh("retak", "retak_tanah", g * CF(0, 0.22, 0) * PUTAR(0, i * 1.7, 0), V(if v > 0 then 2.9 else 1.6, 2.2, 3.2), tutup)
			if v > 0 then
				local u = kenyal((v - 0.012 * i) / 0.2) * tutup
				for sisi = -1, 1, 2 do
					-- lempeng di kedua tepi terungkit ke luar, pucuknya bergerigi
					local b = 1.15 + 0.5 * acak(i * 5 + sisi)
					kit:utuh("lempeng", if (i + sisi) % 3 == 0 then "batu_tua" else "batu", g * CF(sisi * (2.1 + 0.4 * acak(i)), 1.1 * b * u - 0.5, 0) * PUTAR(0.15 * (acak(i) - 0.5), sisi * 1.4, 0) * PUTAR(-0.62, 0, 0.12 * sisi), V(1.35 * b, 0.95 * b, 0.9) * math.max(0.05, u))
				end
				-- semburan tanah dari celahnya
				local h = math.max(0, 1 - v / 0.55)
				if h > 0 then
					kit:utuh("tiang", "tanah_pusar", CF(p) * PUTAR(0, t * 5 + i, 0), V(1.5, 1.9 * rampas(v / 0.12) * h + 0.02, 1.5), h)
				end
				if i % 2 == 0 then
					alas(kit, "cahaya_tanah", p, 4.4, 0, 0.9 * tutup, 0.2)
				end
			end
			alas(kit, "rengkah", p, 3.4, i * 1.3, tutup, 0.14)
			if e:sekali("rambat" .. i) then
				kit:partikel("kerikil", p + V(0, 0.5, 0), 5, ATAS, 0.8)
				kit:partikel("debu_tanah", p + V(0, 0.5, 0), 1, ATAS, 0.7)
				kit:getar(0.08, p)
				if i % 4 == 1 then
					kit:bunyi("tanah", p, 0.5)
				end
			end
		end
	end
	if v < 0 then
		local ujung = f * CF(0, 0.8, -jalan * jauh)
		kit:sembur(e.id .. "kepala", "kerikil", ujung, V(3, 0.4, 2), 40, 1)
		kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 0.6, -jalan * jauh / 2), V(3, 0.3, jalan * jauh), 16, 0.8)
	else
		kit:sembur(e.id .. "nyala", "bara", f * CF(0, 0.8, -jauh / 2), V(3, 0.4, jauh), 30 * tutup, 1)
	end
end
Habis["tanah:sabit2"] = function(kit, e, p, kini)
	kit:partikel("debu_tanah", (hadap(e.asal, e.arah) * CF(0, 1, -e.angka.persegi[1] / 2)).Position, 8, ATAS, 1.2)
	return true
end

return { Gambar = Gambar, Habis = Habis }
