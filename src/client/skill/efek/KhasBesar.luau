--!strict
-- Gambar jurus sebesar arena: lima mantra Bintang (Naga Api, Topan Raksasa, Zaman Es, Murka Langit, Gempa) dan enam campuran 4 dan 5 elemen.
-- Patokannya: dari kamera pemain bentuknya harus langsung dikenali.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam, isyarat = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam, Alat.isyarat

local sin, cos, pi = math.sin, math.cos, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function tubuh(kit, e): (CFrame, Vector3)
	local b = if e.badan then e.badan else hadap(e.letak, e.arah)
	return hadap(b.Position, b.LookVector), pijak(kit, b.Position)
end
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end
local function tegakKe(kit, mesh: string, rupa: string, p: Vector3, arah: Vector3, s: Vector3, putar: number?, pudar: number?)
	local d = arah.Unit
	local cf = if math.abs(d.Y) > 0.999 then CF(p) * PUTAR(if d.Y < 0 then pi else 0, 0, 0) else CFrame.lookAt(p, p + d) * PUTAR(-pi / 2, 0, 0)
	kit:utuh(mesh, rupa, cf * PUTAR(0, putar or 0, 0), s, pudar)
end
local function datar(d: Vector3): Vector3
	local q = V(d.X, 0, d.Z)
	return if q.Magnitude > 1e-6 then q.Unit else V(0, 0, -1)
end
local function halus(e, nama: string, ke: Vector3, kini: number, laju: number): Vector3
	-- menyusul nilai dari server dengan halus
	local h = e[nama]
	if h then
		h.p = h.p:Lerp(ke, 1 - math.exp(-math.clamp(kini - h.t, 0, 0.1) * laju))
		h.t = kini
		return h.p
	end
	e[nama] = { p = ke, t = kini }
	return ke
end

-- ================== Bintang api: Naga Api ==================
-- Kepalanya di titik server, badannya menyusuri jalan yang sudah dilewati kepala, keluar dari gerbang api.
local RUAS = 18
Gambar["api:bintang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.3)
	local dasar = pijak(kit, e.letak)
	if not e.jalur then
		e.jalur, e.panjang = {}, 0
		e.gerbang, e.gerbangArah = dasar, datar(e.arah)
	end
	local S = 3.3
	-- terbang meliuk: kepala naik turun, menukik sedikit ke tanah
	local tinggi = 7.6 + 1.9 * sin(umur * 3.1) - 1.2 * lunak((umur - a.lama + 0.5) / 0.5)
	local sisi = V(-datar(e.arah).Z, 0, datar(e.arah).X)
	local kepala = halus(e, "halus", dasar + V(0, tinggi, 0) + sisi * (1.9 * sin(umur * 5.2)), kit.kini, 22)
	local lalu = e.jalur[#e.jalur]
	if not lalu or (kepala - lalu.p).Magnitude > 0.35 then
		e.panjang += if lalu then (kepala - lalu.p).Magnitude else 0
		table.insert(e.jalur, { p = kepala, s = e.panjang })
		while #e.jalur > 260 do
			table.remove(e.jalur, 1)
		end
	end
	-- titik di jalan yang jauhnya x stud di belakang kepala; nil kalau masih di dalam gerbang
	local j = #e.jalur
	local function di(x: number): Vector3?
		local s = e.panjang - x
		if s < 0 then
			return nil
		end
		while j > 1 and e.jalur[j].s > s do
			j -= 1
		end
		while j < #e.jalur and e.jalur[j + 1].s < s do
			j += 1
		end
		local q, r = e.jalur[j], e.jalur[math.min(#e.jalur, j + 1)]
		return if r.s > q.s then q.p:Lerp(r.p, math.clamp((s - q.s) / (r.s - q.s), 0, 1)) else q.p
	end
	local depan = di(1.6)
	local d = if depan and (kepala - depan).Magnitude > 0.05 then (kepala - depan).Unit else datar(e.arah)
	local g = CFrame.lookAt(kepala, kepala + d) * PUTAR(0.05 * sin(t * 6), 0, 0.12 * sin(umur * 5.2))
	-- kepala, rahang yang menggigit, mata, kumis
	local nganga = 0.32 + 0.22 * sin(t * 7)
	kit:utuh("kepalanaga", "lava_batu", g, V(S, S, S))
	kit:utuh("rahangnaga", "lava_batu", g * CF(0, -0.28 * S, 0.1 * S) * PUTAR(-nganga, 0, 0), V(S, S, S))
	for k = -1, 1, 2 do
		kit:utuh("bola", "putih", g * CF(k * 0.36 * S, 0.30 * S, -0.22 * S), V(0.13, 0.11, 0.17) * S)
		lidahKe(kit, (g * CF(k * 0.38 * S, 0.34 * S, -0.1 * S)).Position, -d + ATAS * 0.5 + g.RightVector * k * 0.35, 1.0 * S, t, k + 3, "api_inti")
		-- surai pipi dan kumis panjang yang tertiup
		for i = 1, 3 do
			lidahKe(kit, (g * CF(k * 0.52 * S, (0.35 - 0.3 * i) * S, 0.75 * S)).Position, -d + g.RightVector * k * (0.75 - 0.12 * i) + ATAS * (0.5 - 0.3 * i), (1.75 - 0.2 * i) * S, t, i * 3 + k, if i == 2 then "api_inti" else nil)
		end
		lidahKe(kit, (g * CF(k * 0.2 * S, 0.02 * S, -1.45 * S)).Position, -d * 0.7 + g.RightVector * k * (0.9 + 0.2 * sin(t * 8)) + ATAS * 0.25 * sin(t * 6 + k), 1.5 * S, t, k + 30, "api_inti")
	end
	-- badan: ruas membesar di dada lalu meruncing ke ekor
	local lebar = 1.02 * S
	local ekor = kepala
	for i = 1, RUAS do
		local x = 1.5 * S + (i - 1) * lebar
		local p, p2 = di(x), di(x + 1.1)
		if not p then
			break
		end
		ekor = p
		local arah = if p2 and (p - p2).Magnitude > 0.05 then (p - p2).Unit else d
		local u = i / RUAS
		local besar = (0.86 + 0.36 * sin(pi * math.min(1, u * 2.4)) - 0.62 * u ^ 1.6) * S * (0.6 + 0.4 * tutup)
		-- gelombang badannya sendiri
		local b = CFrame.lookAt(p, p + arah) * CF(0, 0.5 * sin(t * 6 - i * 0.7), 0)
		kit:utuh("badannaga", if i % 2 == 0 then "lava" else "lava_batu", b, V(besar, besar, S * 1.12))
		if i % 2 == 1 then
			lidahKe(kit, (b * CF(0, 0.75 * besar, 0)).Position, -arah + ATAS * 0.8, 1.55 * besar, t, i, if i % 4 == 1 then "api_inti" else nil)
		end
		if i == 4 or i == 11 then
			-- cakar
			for k = -1, 1, 2 do
				kit:utuh("kait", "lava_batu", b * CF(k * 0.85 * besar, -0.55 * besar, 0) * PUTAR(-0.7 + 0.35 * sin(t * 6 + k + i), k * 0.5, 0), V(0.62, 0.8, 0.75) * besar)
			end
		end
	end
	for i = 1, 3 do
		lidahKe(kit, ekor, -d + V(0.4 * sin(t * 6 + i * 2), 0.2, 0.4 * cos(t * 5 + i)), (4.6 - 0.7 * i) * tutup, t, i + 50, if i == 2 then "api_inti" else nil)
	end
	-- napasnya menyembur ke bidikan
	local mulut = (g * CF(0, -0.12 * S, -1.5 * S)).Position
	for i = 1, 4 do
		lidahKe(kit, mulut + d * (0.4 * i), d + V(0.12 * sin(t * 13 + i), -0.22, 0.12 * cos(t * 11 + i)), (3.0 + 1.1 * i) * (0.8 + 0.2 * sin(t * 15)), t, i + 60, if i < 3 then "api_inti" else nil)
	end
	kit:sembur(e.id .. "napas", "semburan", CFrame.lookAt(mulut, mulut + d + V(0, -0.2, 0)) * PUTAR(-pi / 2, 0, 0), V(1, 0.5, 1), 44 * tutup, 1.5)
	kit:sembur(e.id .. "bara", "bara", CF(kepala:Lerp(ekor, 0.4)), V(9, 4, 9), 60 * tutup, 1.3)
	kit:sembur(e.id .. "asap", "asap", CF(ekor), V(2, 1, 2), 9 * tutup, 1)
	-- tanah di bawahnya terbakar
	alas(kit, "cahaya_api", dasar, 9, 0, 0.8 * tutup, 0.25)
	if e:tiap("jejak", kit.kini, 0.11) then
		e.sisa:tambah("bekas", kit.kini, { p = dasar, r = 4.4, rupa = "gosong", umur = 2.4 })
		if e:sekali("auman") then
			kit:bunyi("ledak", kepala, 1)
			kit:bunyi("api", kepala, 1)
			kit:getar(0.8, kepala)
		end
	end
	-- gerbang api yang dilaluinya
	local gb = 1 - lunak((umur - 1.1) / 0.5)
	if gb > 0.02 then
		local f = CFrame.lookAt(e.gerbang + V(0, 5.6, 0), e.gerbang + V(0, 5.6, 0) + e.gerbangArah) * PUTAR(pi / 2, 0, 0)
		local r = 5.6 * kenyal(umur / 0.3) * gb
		kit:utuh("kompas", "retak_api", f * PUTAR(0, t * 1.6, 0), V(r, 3, r))
		kit:utuh("rok", "api_pusar", f * PUTAR(0, t * 7, 0), V(r * 1.12, 5, r * 1.12), gb)
		for i = 1, 10 do
			local w = i * 0.628 + t * 2
			local q = f * CF(cos(w) * r, 0, sin(w) * r)
			lidahKe(kit, q.Position, q.Position - f.Position + ATAS * 2, 3.6 * gb, t, i + 70, if i % 2 == 0 then "api_inti" else nil)
		end
	end
	kit:cahaya(kepala, Hiasan.CORAK.api.cahaya, 4, 46)
end
Habis["api:bintang"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:pecah(kit, kini, q + V(0, 3, 0), { "api" }, 11)
	-- badannya terurai jadi kembang api di sepanjang jalannya
	local n = if e.jalur then #e.jalur else 0
	for i = 1, 6 do
		local x = e.jalur and e.jalur[math.max(1, n - i * 11)]
		if x then
			e.sisa:tambah("api", kini + 0.05 * i, { p = x.p, r = 4.5 })
			kit:partikel("ledakan", x.p, 1, ATAS, 1)
			kit:partikel("bara", x.p, 7, ATAS, 1.3)
		end
	end
	kit:getar(0.8, q)
	return true
end

-- ================== Bintang angin: Topan Raksasa ==================
Gambar["angin:bintang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.45)
	local naik = rampas(umur / 0.9)
	local R, H = a.r * tutup, a.tinggi * 0.82 * naik
	local d = datar(e.arah)
	-- poros yang meliuk: pucuknya tertinggal di belakang jalannya
	local function poros(u: number): Vector3
		return p + V(sin(t * 1.7 + u * 4) * 3.5 * u, u * H, cos(t * 1.4 + u * 3.5) * 3.5 * u) - d * (7 * u * u)
	end
	for i = 0, 8 do
		local u = i / 8
		local r = R * (0.24 + 0.16 * u + 0.62 * u ^ 2.6)
		local c = poros(u)
		kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", CF(c) * PUTAR(0.06 * sin(t * 2 + i), t * (8 - 0.55 * i), 0), V(r, H / 8 * 3.4, r), 0.95)
		-- pita tegas yang membelit, supaya batangnya terbaca di siang hari
		for k = 0, 1 do
			local w = t * (6.5 - 0.4 * i) + k * pi + i * 0.9
			kit:utuh("tebas", "angin_tebas", CF(c + V(0, H / 18, 0)) * PUTAR(0.10, w, 0.10), V(r * 1.1, 22 + 10 * u, r * 1.1), 0.95)
		end
	end
	for i = 0, 11 do
		-- tali angin gelap yang memilin dari kaki ke payung
		local u = (i + (t * 1.6) % 1) / 12
		local r = R * (0.24 + 0.16 * u + 0.62 * u ^ 2.6) * 1.03
		kit:utuh("rok", "rusuk_angin", CF(poros(u)) * PUTAR(0.16 * sin(i * 1.3), t * 6 + i, 0.16 * cos(i * 1.3)), V(r, 1.6 + 2.6 * u, r))
	end
	-- payung awan di pucuknya
	local atas = poros(1) + V(0, 3, 0)
	for i = 1, 9 do
		local w = i * 0.698 + t * 0.9
		local r = R * (1.0 + 0.32 * (i % 2))
		local b = R * (0.34 + 0.1 * acak(i)) * naik
		kit:utuh("bola", "awan_putih", CF(atas + V(cos(w) * r, 2 * sin(i * 2), sin(w) * r)) * PUTAR(0, w, 0), V(b, b * 0.52, b), tutup)
	end
	kit:utuh("piring", "angin_piring", CF(atas - V(0, 1.5, 0)) * PUTAR(0, t * 2.2, 0), V(R * 1.5, 14, R * 1.5) * naik, 0.85)
	-- empat anak pusaran di kakinya
	for i = 1, 4 do
		local w = i * pi / 2 + t * 1.5
		local q = pijak(kit, p + V(cos(w) * R * 0.86, 0, sin(w) * R * 0.86))
		kit:utuh("corong", "angin_dua", CF(q) * PUTAR(0.12 * sin(w), t * 10 + i, 0.12 * cos(w)), V(2.5, 4.2, 2.5) * naik * tutup)
		kit:utuh("heliks", "rusuk_angin", CF(q) * PUTAR(0, t * 9 + i, 0), V(2.1, 2.1, 2.1) * naik * tutup)
	end
	-- yang tersedot: bongkah, batang kayu, atap, dan daun
	for i = 1, 14 do
		local u = (t * (0.16 + 0.1 * acak(i)) + acak(i + 4)) % 1
		local w = t * (4.2 - 1.6 * u) + i * 2.4
		local r = R * (0.42 + 0.5 * u + 0.12 * acak(i + 7))
		local q = poros(u * 0.8) + V(cos(w) * r, 0, sin(w) * r)
		local b = (1.0 + 0.9 * acak(i + 2)) * tutup * math.min(1, u * 8) * math.min(1, (1 - u) * 6)
		if i % 3 == 0 then
			kit:utuh("batu", "batu_tua", CF(q) * PUTAR(t * 3 + i, i, t * 2), V(b, b * 0.8, b))
		elseif i % 3 == 1 then
			kit:utuh("lempeng", "batu", CF(q) * PUTAR(t * 4 + i, i, t * 3), V(b, b, b) * 0.6)
		else
			Hiasan.layang.angin(kit, CF(q), 4 * b, t, i)
		end
	end
	-- kaki: dinding debu dan lingkar hisap
	kit:utuh("rok", "angin_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 5, 0), V(R, 9, R), 0.95)
	kit:utuh("rok", "tanah_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 6.4, 0), V(R * 0.72, 11, R * 0.72), 0.85)
	alas(kit, "lingkar_angin", p, R * 1.08, t * 2.4, 1, 0.35)
	alas(kit, "cahaya_angin", p, R, 0, 1, 0.2)
	kit:sembur(e.id .. "debu", "debu", CF(p + V(0, 1, 0)), V(R * 1.9, 0.6, R * 1.9), 60 * tutup, 1.7)
	kit:sembur(e.id .. "daun", "daun", CF(p + V(0, 9, 0)), V(R * 1.4, 12, R * 1.4), 46 * tutup, 1.4)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 5, 0)), V(R * 1.7, 7, R * 1.7), 60 * tutup, 1.7)
	kit:dengung(e.id, p + V(0, 6, 0))
	if e:tiap("getar", kit.kini, 0.4) then
		kit:getar(0.22, p)
	end
end
Habis["angin:bintang"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	kit:dengung(e.id, nil)
	e.sisa:pecah(kit, kini, q + V(0, 4, 0), { "angin" }, e.angka.ledak)
	for i = 0, 3 do
		e.sisa:tambah("cincin", kini + 0.06 * i, { p = q + V(0, 1 + 9 * i, 0), r = e.angka.ledak * (1.5 - 0.22 * i), arah = ATAS, rupa = if i % 2 == 0 then "angin_pusar" else "angin_dua" })
	end
	kit:partikel("daun", q + V(0, 14, 0), 30, ATAS, 1.8)
	kit:partikel("debu", q + V(0, 2, 0), 16, ATAS, 2.4)
	kit:bunyi("angin", q, 1)
	kit:getar(0.9, q)
	return true
end

-- ================== Bintang es: Zaman Es ==================
-- Gelombang beku menyapu arena, gunung es tumbuh di belakangnya, lalu aurora membentang di langit.
Gambar["es:bintang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local tutup = sisa(umur, a.lama, 0.6)
	local gel = a.gelang[1]
	local R = math.clamp(gel[2] + (gel[3] - gel[2]) * (umur - gel[1]) / gel[4], 0, gel[3])
	local tepi = kit.medan and 78 or 78
	-- lantai membeku: ubin beku yang muncul saat gelombangnya lewat
	for i = 0, 18 do
		local cincin = if i == 0 then 0 elseif i <= 6 then 1 else 2
		local w = if cincin == 1 then i * pi / 3 else (i - 6) * pi / 6 + 0.2
		local jauh = cincin * 30
		local q = p + V(cos(w) * jauh, 0, sin(w) * jauh)
		local u = kenyal((R - jauh) / 30) * tutup
		if u > 0.05 then
			alas(kit, "beku", q, 21 * u, i * 1.3, 1, 0.13 + 0.01 * (i % 3))
		end
	end
	alas(kit, "cahaya_es", p, math.min(R, tepi) * 0.9, 0, 0.55 * tutup, 0.24)
	-- dinding gelombangnya: gigi es yang berlari keluar
	if umur > gel[1] and R < tepi + 10 then
		local n = 30
		local s = 1.5 + 2.6 * math.min(1, R / 45)
		for i = 1, n do
			local w = i / n * 2 * pi
			local q = pijak(kit, p + V(cos(w) * R, 0, sin(w) * R))
			tegakKe(kit, "taring", if i % 2 == 0 then "es" else "es_terang", q - V(0, 0.6, 0), V(cos(w) * 0.75, 1, sin(w) * 0.75), V(s * math.max(1, R / 26), s * (0.9 + 0.35 * acak(i)), s), i)
		end
		kit:utuh("rok", "es_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 1.2, 0), V(R, 16, R), 0.9)
		kit:utuh("rok", "tirai_salju", CF(p + V(0, 0.2, 0)) * PUTAR(0, -t, 0), V(R * 0.96, 24, R * 0.96), 0.8)
		if e:tiap("deru", kit.kini, 0.16) then
			kit:getar(0.35, p)
			local w = acak(math.floor(t * 20)) * 6.28
			kit:partikel("kabut", p + V(cos(w) * R, 2, sin(w) * R), 3, ATAS, 2)
		end
	end
	-- gunung es: tiap gugus tumbuh begitu gelombangnya lewat
	for i = 1, 11 do
		local w = i * 2.399963 + e.id
		local jauh = 19 + 50 * math.sqrt(i / 11)
		local u = kenyal((R - jauh) / 40) * tutup
		if u > 0.03 then
			local q = pijak(kit, p + V(cos(w) * jauh, 0, sin(w) * jauh))
			local b = (2.6 + 2.4 * acak(i + 3)) * u
			tegakKe(kit, "gugus", if i % 2 == 0 then "es" else "es_terang", q - V(0, 0.6, 0), V(0.12 * sin(i), 1, 0.12 * cos(i)), V(b, b * 1.25, b), i * 2)
			tegakKe(kit, "taring", "es_terang", q + V(cos(w + 1) * b * 1.2, -0.5, sin(w + 1) * b * 1.2), V(cos(w + 1) * 0.5, 1, sin(w + 1) * 0.5), V(b, b, b) * 0.62, i)
			if u > 0.5 and e:sekali("g" .. i) then
				kit:partikel("percik_es", q + V(0, 3, 0), 6, ATAS, 1.4)
				kit:bunyi("es", q, 0.5)
			end
		end
	end
	-- takhta di titik mulanya: bunga es raksasa
	local buka = kenyal((umur - 0.1) / 0.5) * tutup
	for i = 0, 7 do
		local w = i * pi / 4 + 0.2
		local b = (if i % 2 == 0 then 2.7 else 1.8) * math.max(0.02, buka)
		tegakKe(kit, "taring", if i % 2 == 0 then "es_terang" else "es", p + V(cos(w) * 5.4, -0.4, sin(w) * 5.4), V(cos(w) * 0.55, 1, sin(w) * 0.55), V(b, b * 1.1, b), i)
	end
	kit:utuh("kompas", "retak_es", CF(p + V(0, 0.5, 0)) * PUTAR(0, t * 0.35, 0), V(9, 3, 9) * math.max(0.02, buka))
	-- aurora: tirai cahaya yang bergelombang di atas arena
	local nyala = lunak((umur - 0.9) / 1.2) * tutup
	if nyala > 0.02 then
		for i = 1, 9 do
			local w = -pi / 2 + (i - 5) * 0.34
			local q = p + V(cos(w) * 58, 33 + 3 * sin(t * 0.9 + i), sin(w) * 58 + 4 * sin(t * 0.7 + i * 1.3))
			kit:utuh("lembar", "aurora", CFrame.lookAt(q, V(p.X, q.Y + 6, p.Z)) * PUTAR(0, 0.35 * sin(t * 0.8 + i * 1.1), 0), V(11.5, 24 + 6 * sin(t * 1.1 + i), 1), 0.75 * nyala)
		end
	end
	local f = tubuh(kit, e)
	kit:sembur(e.id .. "salju", "keping", CF(f.Position + V(0, 12, -8)), V(46, 2, 46), 90 * tutup, 1.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(f.Position + V(0, -1.5, -10)), V(50, 0.5, 50), 18 * tutup, 1.8)
end
Habis["es:bintang"] = function(kit, e, p, kini)
	local q = pijak(kit, e.asal)
	for i = 1, 6 do
		local w = i * 2.399963 + e.id
		local jauh = 19 + 50 * math.sqrt(i / 11)
		local x = pijak(kit, q + V(cos(w) * jauh, 0, sin(w) * jauh))
		e.sisa:tambah("es", kini, { p = x + V(0, 3, 0), r = 6, n = 9 })
		kit:partikel("kabut", x + V(0, 2, 0), 2, ATAS, 1.6)
	end
	kit:bunyi("pecah", q, 1)
	return true
end

-- ================== Bintang petir: Murka Langit ==================
-- Awan badai bermata menggantung di atas arena; yang ditatapnya disambar.
Gambar["petir:bintang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.5)
	if not e.pusatAwan then
		e.pusatAwan = kaki + datar(e.arah) * 26
	end
	local baru = e.ketukan[#e.ketukan]
	local tatap = halus(e, "tatap", if baru then baru.a else e.pusatAwan, kit.kini, 7)
	local c = e.pusatAwan + V(0, 37 - 12 * (1 - rampas(umur / 0.8)), 0)
	local buka = rampas(umur / 0.8) * tutup
	-- badan awan: gumpal gelap berputar pelan, tepinya disepuh cahaya
	for i = 1, 14 do
		local lapis = if i <= 9 then 1 else 0
		local w = if lapis == 1 then i * 0.698 + t * 0.16 else i * 1.257 - t * 0.22
		local r = (if lapis == 1 then 24 else 11) * buka
		local b = (if lapis == 1 then 10.5 else 11.5) * (0.85 + 0.3 * acak(i)) * buka
		kit:utuh("bola", "awan_badai", CF(c + V(cos(w) * r, 2.2 * sin(i * 2.1) + (if lapis == 0 then 2 else 0), sin(w) * r)) * PUTAR(0, w, 0), V(b, b * 0.55, b), tutup)
	end
	kit:utuh("piring", "badai_pusar", CF(c - V(0, 4.4, 0)) * PUTAR(0, t * 0.8, 0), V(30, 12, 30) * buka, 0.9)
	kit:utuh("rok", "petir_pusar2", CF(c - V(0, 5.4, 0)) * PUTAR(0, -t * 1.6, 0), V(22, 12, 22) * buka, 0.55)
	-- dua mata marah dan mulut kilat, menghadap yang memanggil lalu melirik sasaran
	local lirik = datar(tatap - e.pusatAwan)
	local muka = CFrame.lookAt(c, kaki + V(0, 6, 0) + lirik * 6)
	local kedip = if baru and kit.kini - baru.t < 0.3 then 1.35 else 1
	for k = -1, 1, 2 do
		local g = muka * CF(k * 8.6, 0.6, -10.8) * PUTAR(0, 0, k * 0.42)
		kit:utuh("bola", "bayang_ungu", g, V(5.0, 2.3, 1.4) * buka * kedip)
		kit:utuh("bola", "retak_petir", g * CF(0, 0, -0.9), V(4.2, 1.6, 1.3) * buka * kedip)
		kit:utuh("bola", "bayang_ungu", g * CF(-k * 0.5, 0, -1.95), V(0.75, 1.45, 0.6) * buka)
		-- alis awan yang menukik ke tengah
		kit:utuh("bola", "awan_badai", muka * CF(k * 8.8, 3.6, -11.6) * PUTAR(0, 0, k * 0.5), V(7.2, 1.9, 2.6) * buka)
	end
	local lalu: Vector3? = nil
	for i = 0, 6 do
		local q = (muka * CF((i - 3) * 3.1, -5.4 + (if i % 2 == 0 then 1.1 else -1.1), -10.6)).Position
		if lalu and buka > 0.6 then
			sambung(kit, lalu, q, 0.9, t, i, tutup)
		end
		lalu = q
	end
	-- kilat yang merayap di perut awan
	for i = 1, 4 do
		local w = math.floor(t * 5 + i) * 2.1 + i
		sambung(kit, c + V(cos(w) * 9, -5, sin(w) * 9), c + V(cos(w + 0.9) * 22, -4, sin(w + 0.9) * 22), 0.6, t, i + 20, tutup, "kilat_ungu")
	end
	-- pemanggilnya: tangan ke langit, kilat naik dari badannya
	alas(kit, "lingkar_petir", kaki, 5 * buka, t * 2, 1, 0.35)
	alas(kit, "cahaya_petir", kaki, 7 * buka, 0, 1, 0.2)
	kit:utuh("kompas", "retak_petir", CF(kaki + V(0, 0.4, 0)) * PUTAR(0, -t, 0), V(4.4, 2, 4.4) * math.max(0.02, buka))
	if umur < 1.1 then
		sambung(kit, f.Position + V(0, 3, 0), c - V(0, 5, 0), 1.3 * buka, t, 40, 1)
	end
	kit:sembur(e.id .. "sengat", "sengat", CF(f.Position), V(4, 5, 4), 14 * tutup, 0.9)
	kit:sembur(e.id .. "awan", "awan_badai", CF(c - V(0, 5, 0)), V(46, 3, 46), 22 * tutup, 2.2)
	-- sambarannya
	for i, k in e.ketukan do
		local u = (kit.kini - k.t) / a.hujan.tunda
		if u < 1 then
			isyarat(kit, k.a, a.hujan.r, "petir", u, t)
			if u > 0.55 then
				sambung(kit, k.a + V(0, 7 * u, 0), k.a, 0.4 * u, t, i + 60, u)
			end
		elseif not k.sambar then
			k.sambar = true
			local dari = c + (k.a - e.pusatAwan) * V(0.3, 0, 0.3) - V(0, 6, 0)
			for x = 0, 2 do
				local geser = V(cos(x * 2.1) * 1.6, 0, sin(x * 2.1) * 1.6) * (if x == 0 then 0 else 1)
				e.sisa:tambah("kilat", kit.kini, { h = { dari + geser * 2, k.a + geser }, tebal = if x == 0 then 2.6 else 1.2, umur = 0.42, langit = x == 0, halo = if x == 2 then "kilat_ungu" else nil })
			end
			e.sisa:tambah("petir", kit.kini, { p = k.a + V(0, 0.8, 0), r = a.hujan.r * 1.5 })
			e.sisa:tambah("cincin", kit.kini, { p = k.a + V(0, 0.8, 0), r = a.hujan.r * 1.7, arah = ATAS, rupa = "petir_pusar" })
			hantam(kit, e, k.a + V(0, 1, 0), "petir", a.hujan.r, 1.3)
		end
	end
end
Habis["petir:bintang"] = function(kit, e, p, kini)
	local c = (e.pusatAwan or p) + V(0, 34, 0)
	for i = 1, 6 do
		kit:partikel("awan_badai", c + V(cos(i) * 16, 0, sin(i) * 16), 4, ATAS, 2.6)
	end
	kit:partikel("kilat_petir", c, 1, ATAS, 2.4)
	kit:bunyi("petir", c, 0.8)
	return true
end

-- ================== Bintang tanah: Gempa ==================
-- Tinju ke tanah, retakan berlari, lalu bumi terbelah: lempengnya terangkat miring di dua sisi jurang.
Gambar["tanah:bintang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local d = datar(e.arah)
	local sisi = V(-d.Z, 0, d.X)
	local tutup = sisa(umur, a.lama, 0.5)
	local tepi = a.persegi[1]
	if not e.jauhGempa then
		-- berhenti di batas arena
		e.jauhGempa = tepi
		for x = 6, tepi, 6 do
			local _, keluar = kit.medan.batasi(e.asal + d * x, 1)
			if keluar then
				e.jauhGempa = x
				break
			end
		end
	end
	local jauh = e.jauhGempa
	-- tanda: garis retak menyala berlari duluan
	local lari = jauh * rampas(umur / 0.7)
	local n = math.min(6, math.floor(jauh / 11))
	for i = 0, n do
		local x = i * 12 + 9
		if x < lari then
			local q = pijak(kit, p + d * x)
			local belah = kenyal((umur - a.tunda - x / 200) / 0.3) * tutup
			local r = lunak((lari - x) / 14)
			if belah < 0.5 then
				kit:utuh("retak", "retak_tanah", CF(q + V(0, 0.35, 0)) * PUTAR(0, i * 1.7, 0), V(6 * r, 3, 6 * r))
			end
			alas(kit, "rengkah", q, 9 * r, i, tutup, 0.14)
			if belah > 0.03 then
				-- jurang yang menganga: dasar lava menyala di antara dua bibir gelap
				local g = CFrame.lookAt(q, q + d)
				kit:utuh("bongkah", "besi_hitam", g * CF(0, -0.15, 0) * PUTAR(0, 0.12 * (acak(i) - 0.5), 0), V(3.4 * belah, 0.5, 5.9))
				kit:utuh("bola", "lava", g * CF(0, 0.1, 0) * PUTAR(0, 0.2 * (acak(i + 3) - 0.5), 0), V(2.5 * belah, 0.62, 6.2))
				kit:utuh("bola", "fajar_tepi", g * CF(0, 0.32, 0) * PUTAR(0, 0.3 * (acak(i + 5) - 0.5), 0), V(1.1 * belah * (0.85 + 0.15 * sin(t * 6 + i)), 0.6, 6.0))
				for k = -1, 1, 2 do
					-- lempeng bumi terungkit: bibir dalamnya naik, ekornya masih menempel di tanah
					local y = -0.9 + 0.4 * acak(i * 3 + k)
					local f = CFrame.lookAt(q + sisi * (k * 6.6) + V(0, y * belah, 0), q + sisi * (k * 6.6) + V(0, y * belah, 0) + d) * PUTAR(0, 0.3 * (acak(i * 2 + k) - 0.5), k * (0.27 + 0.16 * acak(i + k)) * belah)
					kit:utuh("panggung", if (i + k) % 3 == 0 then "batu_tua" else "batu", f, V(3.5 + 0.8 * acak(i * 3 + k), 2.1, 5.2))
					if (i + k) % 4 < 2 then
						tegakKe(kit, "taring", if i % 2 == 0 then "batu_tua" else "batu", q + sisi * (k * (9.5 + 2 * acak(i + k))) - V(0, 0.6, 0) + d * (3 * acak(i * 5 + k)), sisi * (k * 0.5) + ATAS, V(1.5, 1.2 + 0.9 * acak(i + 5 + k), 1.5) * belah, i)
					end
				end
				if e:sekali("b" .. i) then
					kit:partikel("debu_tanah", q + sisi * 7 + V(0, 1, 0), 2, ATAS, 1.4)
					kit:partikel("debu_tanah", q - sisi * 7 + V(0, 1, 0), 2, ATAS, 1.4)
					kit:partikel("kerikil", q + V(0, 1, 0), 9, ATAS, 1.4)
					kit:partikel("bara", q + V(0, 1, 0), 6, ATAS, 1.3)
					if i % 3 == 0 then
						e.sisa:tambah("tanah", kit.kini, { p = q + V(0, 2, 0), r = 8, n = 5 })
						kit:bunyi("tanah", q, 0.8)
						kit:getar(0.55, q)
					end
				end
			end
		end
	end
	kit:sembur(e.id .. "bara", "bara", CFrame.lookAt(p + d * jauh * 0.45 + V(0, 1, 0), p + d * jauh + V(0, 1, 0)), V(4, 0.5, jauh * 0.8), if umur > a.tunda then 50 * tutup else 0, 1.4)
	if e:sekali("tinju") then
		hantam(kit, e, p + V(0, 1, 0), "tanah", 9, 1.6)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = 15, arah = ATAS, rupa = "tanah_pusar" })
	end
	-- arena berguncang sepanjang jurusnya
	if umur < a.lama - 0.8 and e:tiap("guncang", kit.kini, 0.18) then
		kit:getar(0.4, p + d * math.min(30, jauh / 2))
	end
	-- tempat tembok akan muncul: tanah menggembung
	for _, k in e.ketukan do
		local u = (kit.kini - k.t) / 0.55
		if u < 1 then
			isyarat(kit, k.a, a.gempa.r, "tanah", u, t)
			kit:utuh("bongkah", "batu_tua", CF(k.a + V(0, -1.4 + 1.2 * u + 0.15 * sin(t * 50), 0)) * PUTAR(0, k.n, 0), V(5.4, 1.5, 3.4) * u)
		end
	end
	kit:sembur(e.id .. "debu", "debu_tanah", CFrame.lookAt(p + d * jauh * 0.4 + V(0, 1, 0), p + d * jauh + V(0, 1, 0)), V(22, 0.5, jauh * 0.8), 9 * tutup, 1.2)
end
Habis["tanah:bintang"] = function(kit, e, p, kini)
	local d = datar(e.arah)
	for i = 0, 4 do
		kit:partikel("debu_tanah", pijak(kit, e.asal + d * (8 + 13 * i)) + V(0, 1, 0), 4, ATAS, 1.7)
	end
	kit:bunyi("tanah", p, 0.7)
	return true
end

-- Tembok yang ditinggalkan gempa: tiga lempeng patah yang berdiri tidak rata
Gambar["G.tembokgempa"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.35)
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) else 0
	local BAGIAN = { { -3.7, 0.86, 0.11, 1.0 }, { 0.1, 1.08, -0.05, 1.1 }, { 3.8, 0.72, -0.16, 0.95 } }
	for i, b in BAGIAN do
		local u = kenyal((umur - 0.05 * (i - 1)) / 0.24) * tutup
		if u > 0.02 then
			local h = a.tinggi * b[2]
			local g = f * CF(b[1] + goyah * 0.12 * sin(t * 70 + i), h * (u - 0.5), 0.3 * (i % 2)) * PUTAR(0.04 * i, 0.10 * (i - 2), b[3])
			kit:utuh("lempeng", if i == 2 then "batu" else "batu_tua", g, V(2.05 * b[4], h / 3.1, 1.35))
			tegakKe(kit, "taring", "batu", (g * CF(0.5, h * 0.36, 0)).Position, g.UpVector + g.RightVector * 0.25, V(0.95, 0.85, 0.95) * u, i)
		end
	end
	for i = 1, 4 do
		local x = (i - 2.5) * 2.8
		local b = (0.62 + 0.3 * acak(i)) * math.min(1, umur * 8) * tutup
		tegakKe(kit, "taring", if i % 2 == 0 then "batu" else "batu_tua", (f * CF(x, -0.3, if i % 2 == 0 then 1.5 else -1.5)).Position, ATAS + f.LookVector * (if i % 2 == 0 then -0.7 else 0.7), V(b, b, b), i)
	end
	alas(kit, "rengkah", p, 7.5 * tutup, e.id, 1, 0.14)
	if e:sekali("muncul") then
		hantam(kit, e, p + V(0, 1.5, 0), "tanah", 6, 1.2)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 2, 0), r = 5, n = 2 })
		kit:partikel("debu_tanah", p + V(0, 1, 0), 5, ATAS, 1.4)
	end
end
Habis["G.tembokgempa"] = function(kit, e, p, kini)
	Alat.roboh(kit, e, kini, p, e.angka.lebar, e.angka.tinggi)
	return true
end

-- ================== Empat elemen: Bulan Pecah ==================
-- Bulan separuh lava separuh es. Setengah bola "kubah" dipakai dua kali, tutupnya piring batu.
local function separuh(kit, g: CFrame, r: number, rupa: string, isi: string, pudar: number)
	-- g menghadap ke luar belahannya lewat +Y
	kit:utuh("kubah", rupa, g, V(r, r, r), pudar)
	kit:utuh("piring", isi, g * CF(0, -0.06 * r, 0), V(r * 0.985, r * 0.7, r * 0.985), pudar)
	for i = 1, 4 do
		-- kawah
		local w = i * 1.57 + 0.5
		local v = 0.55 + 0.28 * (i % 2)
		local n = V(cos(w) * cos(v), sin(v), sin(w) * cos(v))
		local q = g * CF(n * r * 0.99)
		kit:utuh("gelang", if rupa == "lava" then "lava_batu" else "es_terang", CFrame.lookAt(q.Position, q.Position + (g - g.Position) * n) * PUTAR(pi / 2, 0, 0), V(r * (0.15 + 0.06 * (i % 3)), r * 0.11, r * (0.15 + 0.06 * (i % 3))), pudar)
	end
end
Gambar["TIGA|angin+api+es+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local sisi = Lintas.kanan(e.arah)
	local r = 10.5
	local meledak = #e.ketukan > 0
	if not e.darat then
		-- turun dari langit: makin cepat, berputar, diselubungi angin
		local u = math.clamp(umur / a.tunda, 0, 1)
		local c = p + V(0, r + 58 * (1 - u ^ 1.7), 0) + datar(e.arah) * (52 * (1 - u ^ 1.4))
		local s = r * kenyal(umur / 0.5)
		local gulir = CF(c) * PUTAR(0.9 * (1 - u), 0, 0)
		local f = CFrame.lookAt(V(0, 0, 0), sisi)
		separuh(kit, gulir * f * PUTAR(pi / 2, 0, 0), s, "lava", "lava_batu", 1)
		separuh(kit, gulir * f * PUTAR(-pi / 2, 0, 0), s, "es", "batu_es", 1)
		kit:utuh("retak", "retak_api", gulir * CF(0, 0, 0) * CF(datar(e.arah) * -s * 0.96) * f * PUTAR(0, 0, pi / 2), V(s * 0.8, 6, s * 0.8), lunak((u - 0.5) * 2))
		for i = 1, 3 do
			kit:utuh("rok", if i == 2 then "angin_dua" else "angin_pusar", CF(c + V(0, (i - 2.2) * s * 0.55, 0)) * PUTAR(0.2 * sin(t * 2 + i), t * (5 + i), 0.2 * cos(t * 2 + i)), V(s * (1.24 + 0.08 * i), s * 0.95, s * (1.24 + 0.08 * i)), 0.8)
		end
		for i = 1, 8 do
			local w = i * pi / 4 + t
			local q = c + V(cos(w) * s * 0.75, s * 0.75, sin(w) * s * 0.75)
			if (q - c):Dot(sisi) < 0 then
				lidahKe(kit, q, V(cos(w) * 0.25, 1, sin(w) * 0.25), 11 + 2 * sin(t * 8 + i), t, i, if i % 2 == 0 then "api_inti" else nil)
			else
				tegakKe(kit, "serpih", "es_terang", q + V(0, 3 + 2 * sin(t * 3 + i), 0), ATAS, V(1.6, 2.4, 1.6), t * 3 + i)
			end
		end
		isyarat(kit, p, a.r, "tanah", u, t)
		alas(kit, "lingkar_api", p + sisi * -a.belah.geser * 0.5, a.r * 0.6 * u, t, 1, 0.5)
		alas(kit, "lingkar_es", p + sisi * a.belah.geser * 0.5, a.r * 0.6 * u, -t, 1, 0.5)
		kit:sembur(e.id .. "bara", "bara", CF(c - sisi * s * 0.6), V(s, s, s), 18, 1.8)
		kit:sembur(e.id .. "keping", "keping", CF(c + sisi * s * 0.6), V(s, s, s), 18, 1.6)
		kit:sembur(e.id .. "gores", "gores", CF(c + V(0, s, 0)), V(s * 1.6, 2, s * 1.6), 26, 2.2)
		return
	end
	local v = kit.kini - e.darat
	if e:sekali("jatuh") then
		e.sisa:pecah(kit, kit.kini, p + V(0, 2.5, 0), { "tanah", "api" }, a.r * 1.15)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 1, 0), r = a.r * 2, arah = ATAS, rupa = "tanah_pusar" })
		e.sisa:tambah("cincin", kit.kini + 0.06, { p = p + V(0, 3, 0), r = a.r * 1.7, arah = ATAS, rupa = "angin_pusar" })
		kit:partikel("debu_tanah", p + V(0, 2, 0), 12, ATAS, 2.6)
		kit:getar(1, p)
		kit:jeda(0.12, p)
	end
	if not meledak then
		-- retak, lalu dua belahannya rebah dan terguling ke samping
		local u = math.clamp(v / a.belah.jeda, 0, 1)
		local buka = lunak((u - 0.18) / 0.82)
		for k = -1, 1, 2 do
			local c = p + sisi * (k * a.belah.geser * buka) + V(0, r * (0.86 - 0.32 * buka), 0)
			-- dari berdiri berdampingan sampai muka belahnya menghadap ke atas
			local g = CFrame.lookAt(c, c + sisi * k) * PUTAR(-pi / 2 - (pi / 2) * buka, 0, 0)
			separuh(kit, g, r * (1 + 0.05 * sin(t * 30) * u), if k < 0 then "lava" else "es", if k < 0 then "lava" else "es_terang", 1)
			alas(kit, if k < 0 then "cahaya_api" else "cahaya_es", p + sisi * (k * a.belah.geser), a.belah.r * u, 0, 1, 0.3)
			alas(kit, if k < 0 then "lingkar_api" else "lingkar_es", p + sisi * (k * a.belah.geser), a.belah.r * (1.5 - 0.5 * u), t * 4 * k, 1, 0.4)
			for i = 1, 5 do
				local w = i * 1.257 + t
				local q = c + V(cos(w) * r * 0.6, r * 0.3 * buka, sin(w) * r * 0.6)
				if k < 0 then
					lidahKe(kit, q, V(cos(w) * 0.3, 1, sin(w) * 0.3), 7.5 * (0.4 + u), t, i, if i % 2 == 0 then "api_inti" else nil)
				else
					tegakKe(kit, "gugus", "es_terang", q, V(cos(w) * 0.5, 1, sin(w) * 0.5), V(1.5, 1.7, 1.5) * (0.3 + u), i)
				end
			end
		end
		alas(kit, "rengkah", p, a.r * 1.5, 1, 1, 0.14)
		kit:sembur(e.id .. "bara", "bara", CF(p - sisi * 9 + V(0, 5, 0)), V(16, 6, 16), 34, 1.8)
		kit:sembur(e.id .. "keping", "keping", CF(p + sisi * 9 + V(0, 5, 0)), V(16, 6, 16), 34, 1.6)
	elseif e:sekali("ledak") then
		for k = -1, 1, 2 do
			local q = p + sisi * (k * a.belah.geser)
			local el = if k < 0 then "api" else "es"
			e.sisa:pecah(kit, kit.kini, q + V(0, 4, 0), { el, "tanah" }, a.belah.r)
			e.sisa:tambah("mahkota", kit.kini, { p = q, r = a.belah.r * 0.9, elemen = { el }, n = 11 })
			e.sisa:tambah("cincin", kit.kini, { p = q + V(0, 1, 0), r = a.belah.r * 1.6, arah = ATAS, rupa = if k < 0 then "api_pusar" else "es_pusar" })
		end
		kit:getar(1, p)
	else
		-- sisa: kabut dan bara di dua kawah
		local u = sisa(umur, a.lama, 0.6)
		for k = -1, 1, 2 do
			kit:sembur(e.id .. "sisa" .. k, if k < 0 then "kobar" else "kabut", CF(p + sisi * (k * a.belah.geser) + V(0, 1, 0)), V(16, 0.5, 16), (if k < 0 then 22 else 12) * u, 1.2)
		end
	end
end
Habis["TIGA|angin+api+es+tanah"] = function(kit, e, p, kini)
	return true
end

-- ================== Hujan dari langit: Hujan Meteor dan Hujan Bintang ==================
-- Satu benda jatuh ke k.a, u = 0 sampai 1. Mengembalikan letaknya dan arah jatuhnya.
local function jatuh(k: any, u: number, tinggi: number, serong: Vector3): (Vector3, Vector3)
	local dari = k.a + V(0, tinggi, 0) + serong
	local v = u ^ 1.35
	return dari:Lerp(k.a, v), (k.a - dari).Unit
end
Gambar["TIGA|angin+api+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local h = a.hujan
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.5)
	local buka = kenyal(umur / 0.7) * tutup
	if not e.langit then
		e.langit = kaki + datar(e.arah) * 20
	end
	local tuju = halus(e, "atas", if e.ketukan[#e.ketukan] then e.ketukan[#e.ketukan].a else e.langit, kit.kini, 2)
	-- langit terbakar: gerbang rune raksasa tempat meteornya keluar
	local c = tuju + V(0, 52, 0) - datar(e.arah) * 12
	local g = CF(c) * PUTAR(-0.32, 0, 0)
	kit:utuh("kompas", "retak_api", g * PUTAR(0, t * 0.5, 0), V(24, 8, 24) * math.max(0.02, buka))
	kit:utuh("kompas", "bayang_ungu", g * CF(0, 1.5, 0) * PUTAR(0, -t * 0.8, 0), V(15, 8, 15) * math.max(0.02, buka))
	kit:utuh("piring", "api_pusar", g * CF(0, 2.5, 0) * PUTAR(0, t * 1.4, 0), V(23, 12, 23) * math.max(0.02, buka), 0.8)
	kit:utuh("rok", "badai_pusar", g * PUTAR(0, -t * 0.7, 0), V(29, 16, 29) * math.max(0.02, buka), 0.85)
	for i = 1, 6 do
		local w = i * 1.047 + t * 0.3
		kit:utuh("bola", "awan_badai", g * CF(cos(w) * 28, 1, sin(w) * 28) * PUTAR(0, w, 0), V(9.5, 5, 9.5) * math.max(0.02, buka))
	end
	for i = 1, 3 do
		local w = math.floor(t * 6 + i) * 1.9 + i
		sambung(kit, (g * CF(cos(w) * 12, -1, sin(w) * 12)).Position, (g * CF(cos(w + 0.8) * 25, -1, sin(w + 0.8) * 25)).Position, 0.8, t, i, tutup)
	end
	for i, k in e.ketukan do
		local u = (kit.kini - k.t) / h.tunda
		if u < 1 then
			local p, d = jatuh(k, u, 50, -datar(e.arah) * 22 + V(9 * sin(i * 2.1), 0, 0))
			local b = 2.5 + 0.7 * acak(i)
			isyarat(kit, k.a, h.r, "api", u, t)
			kit:utuh("bongkah", "lava", CF(p) * PUTAR(t * 5 + i, i, t * 4), V(b, b, b))
			kit:utuh("batu", "lava_batu", CF(p) * PUTAR(t * 5 + i, i + 1, t * 4), V(b * 0.98, b * 1.02, b * 0.96) * 1.02)
			-- ekor api panjang dan kepala yang membara
			for x = 1, 5 do
				lidahKe(kit, p - d * (b * 0.3 + x * 1.1), -d + V(0.13 * sin(t * 9 + x), 0, 0.13 * cos(t * 8 + x)), b * (3.9 - 0.25 * x), t, i * 5 + x, if x % 2 == 0 then "api_inti" else nil)
			end
			kit:utuh("rok", "api_pusar", CFrame.lookAt(p, p + d) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 9, 0), V(b * 1.5, b * 4.6, b * 1.5), 0.85)
			sambung(kit, p - d * 3, p - d * 15, 0.7, t, i + 50, 0.9, "kilat_ungu")
			kit:sembur(e.id .. "asap" .. i % 3, "asap", CF(p - d * 7), V(2, 2, 2), 14, 1.4)
			kit:sembur(e.id .. "bara" .. i % 3, "bara", CF(p - d * 3), V(2, 2, 2), 24, 1.5)
		elseif not k.kena then
			k.kena = true
			e.sisa:pecah(kit, kit.kini, k.a + V(0, 1.6, 0), { "api" }, h.r)
			e.sisa:tambah("tanah", kit.kini, { p = k.a + V(0, 1.6, 0), r = h.r * 0.9, rupa = "lava_batu", n = 9 })
			if i % 2 == 0 then
				e.sisa:tambah("petir", kit.kini, { p = k.a + V(0, 1, 0), r = h.r })
			end
			kit:partikel("debu_tanah", k.a + V(0, 1, 0), 5, ATAS, 1.5)
			kit:getar(0.6, k.a)
		end
	end
	alas(kit, "lingkar_api", kaki, 5 * math.min(1, buka), t * 2, 1, 0.35)
	alas(kit, "cahaya_api", kaki, 6 * math.min(1, buka), 0, 1, 0.2)
	kit:sembur(e.id .. "naik", "bara", CF(f.Position), V(5, 4, 5), 22 * tutup, 1.2)
end
Habis["TIGA|angin+api+petir+tanah"] = function(kit, e, p, kini)
	return true
end

local WARNA_BINTANG = { api = { "fajar_tepi", "api_pusar" }, angin = { "rusuk_angin", "angin_pusar" }, es = { "es_terang", "es_pusar" }, petir = { "arus", "petir_pusar" }, tanah = { "emas", "tanah_pusar" } }
local URUT = { "api", "es", "petir", "angin", "tanah" }
Gambar["TIGA|angin+api+es+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local h = a.hujan
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.6)
	local buka = kenyal(umur / 0.9) * tutup
	if not e.langit then
		e.langit = kaki + datar(e.arah) * 24
	end
	-- lambang bintang raksasa di langit: lima sudutnya lima elemen
	local c = e.langit + V(0, 50, 0)
	local g = CFrame.lookAt(c, kaki + V(0, 8, 0)) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 0.35, 0)
	local s = math.max(0.02, buka)
	kit:utuh("bintang5", "fajar", g, V(8.5, 6, 8.5) * s)
	kit:utuh("kompas", "retak_petir", g * CF(0, 1.2, 0) * PUTAR(0, -t * 0.7, 0), V(25, 8, 25) * s)
	kit:utuh("rok", "aurora", g * PUTAR(0, t * 0.5, 0), V(27, 14, 27) * s, 0.8)
	local ujung = {}
	for i = 1, 5 do
		local w = i * 1.2566
		ujung[i] = (g * CF(cos(w) * 21 * s, 0, sin(w) * 21 * s)).Position
		local x = WARNA_BINTANG[URUT[i]]
		kit:utuh("bola", x[1], CF(ujung[i]) * PUTAR(t, t * 2, 0), V(3, 3, 3) * s)
		kit:utuh("rok", x[2], CF(ujung[i]) * PUTAR(0.6, t * 6, 0), V(5, 3.4, 5) * s, 0.85)
	end
	for i = 1, 5 do
		-- garis bintangnya
		local b, d = ujung[i], ujung[(i + 1) % 5 + 1]
		kit:utuh("pedang", "fajar_tepi", CFrame.lookAt(b, d), V(9 * s, 14, (d - b).Magnitude))
	end
	for i, k in e.ketukan do
		local u = (kit.kini - k.t) / h.tunda
		local besar = k.n == h.banyak
		local el = URUT[k.n % 5 + 1]
		if u < 1 then
			local p, d = jatuh(k, u, 48, (e.langit - k.a) * V(0.35, 0, 0.35))
			local b = if besar then 7.5 else 2.5
			local x = WARNA_BINTANG[el]
			isyarat(kit, k.a, if besar then h.puncak.r else h.r, el, u, t)
			local q = CFrame.lookAt(p, p + d) * PUTAR(-pi / 2, 0, 0)
			kit:utuh("bintang5", if besar then "fajar" else x[1], q * PUTAR(0.5, t * 7 + i, 0.3), V(b, b * 1.2, b))
			-- ekor komet: kerucut cahaya menjulur ke belakang
			tegakKe(kit, "lidah", "fajar", p, -d, V(b * 1.1, b * 3.2, b * 1.1), t * 3, 0.9)
			tegakKe(kit, "corong", x[2], p + d * b * 0.3, -d, V(b * 0.95, b * 2.6, b * 0.95), t * 8, 0.8)
			if besar then
				for y = 1, 5 do
					tegakKe(kit, "lidah", WARNA_BINTANG[URUT[y]][1], p - d * 3, -d + V(cos(y * 1.257 + t) * 0.35, 0, sin(y * 1.257 + t) * 0.35), V(4, 11, 4), t + y, 0.95)
				end
			end
			kit:sembur(e.id .. "kerlip" .. i % 4, "kerlip", CF(p - d * 4), V(2, 2, 2), 26, 1.7)
		elseif not k.kena then
			k.kena = true
			if besar then
				e.sisa:pecah(kit, kit.kini, k.a + V(0, 3, 0), { "api", "es", "petir" }, h.puncak.r)
				for y = 1, 5 do
					e.sisa:tambah("cincin", kit.kini + 0.05 * y, { p = k.a + V(0, 0.8 + 1.6 * y, 0), r = h.puncak.r * (1.9 - 0.2 * y), arah = ATAS, rupa = WARNA_BINTANG[URUT[y]][2] })
				end
				kit:partikel("kerlip", k.a + V(0, 4, 0), 34, ATAS, 2.4)
				kit:getar(1, k.a)
				kit:jeda(0.14, k.a)
			else
				hantam(kit, e, k.a + V(0, 1.4, 0), el, h.r, 1.1)
				e.sisa:tambah(el, kit.kini, { p = k.a + V(0, 1.4, 0), r = h.r * 0.8 })
				e.sisa:tambah("cincin", kit.kini, { p = k.a + V(0, 0.8, 0), r = h.r * 1.4, arah = ATAS, rupa = WARNA_BINTANG[el][2] })
				kit:partikel("kerlip", k.a + V(0, 2, 0), 10, ATAS, 1.6)
			end
		end
	end
	-- pemiliknya diselubungi cahaya lima warna
	for i = 1, 5 do
		local w = i * 1.2566 + t * 2
		kit:utuh("bintang5", WARNA_BINTANG[URUT[i]][1], CF(f.Position + V(cos(w) * 3.4, 0.6 * sin(t * 3 + i), sin(w) * 3.4)) * PUTAR(pi / 2 - 0.3, w, 0), V(0.62, 0.7, 0.62) * math.min(1, buka))
	end
	alas(kit, "cahaya_petir", kaki, 7 * math.min(1, buka), 0, 0.8, 0.2)
	kit:utuh("kompas", "retak_petir", CF(kaki + V(0, 0.4, 0)) * PUTAR(0, t, 0), V(4.6, 2, 4.6) * s)
	kit:sembur(e.id .. "kerlip", "kerlip", CF(f.Position + V(0, 1, 0)), V(6, 6, 6), 16 * tutup, 1)
end
Habis["TIGA|angin+api+es+petir+tanah"] = function(kit, e, p, kini)
	return true
end

-- ================== Empat elemen: Tombak Langit ==================
-- Pilar cahaya dari langit yang diseret bidikan, dikelilingi empat mata tombak.
Gambar["TIGA|angin+api+es+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = halus(e, "halus", pijak(kit, e.letak), kit.kini, 16)
	local tutup = sisa(umur, a.lama, 0.4)
	local siap = math.clamp(umur / a.tunda, 0, 1)
	local nyala = rampas((umur - a.tunda) / 0.15) * tutup
	local H = 62
	local c = p + V(0, H, 0)
	-- cakram langit
	kit:utuh("kompas", "retak_petir", CF(c) * PUTAR(0, t * 0.9, 0), V(17, 8, 17) * kenyal(siap * 1.4) * tutup)
	kit:utuh("rok", "aurora", CF(c - V(0, 4, 0)) * PUTAR(0, -t * 1.2, 0), V(19, 18, 19) * kenyal(siap * 1.4) * tutup, 0.8)
	-- empat tombak elemen: berkumpul dulu di atas, lalu mengitari pilarnya
	local ISI = { { "fajar_tepi", "api" }, { "es_terang", "es" }, { "arus", "petir" }, { "rusuk_angin", "angin" } }
	for i, x in ISI do
		local w = i * pi / 2 + t * (1.4 + 2.2 * nyala)
		local r = 15 - 7.5 * lunak(siap)
		local y = if nyala > 0 then 13 + 1.6 * sin(t * 3 + i) else 34 - 20 * lunak(siap)
		local q = p + V(cos(w) * r, y, sin(w) * r)
		local turun = CFrame.lookAt(q, q - V(-cos(w) * 0.12, 1, -sin(w) * 0.12))
		kit:utuh("tombak", x[1], turun, V(3.4, 3.4, 4.6) * kenyal(siap * 2) * tutup)
		kit:utuh("gelang", x[1], turun * CF(0, 0, 5) * PUTAR(pi / 2, 0, 0), V(1.5, 1.6, 1.5) * tutup)
		if nyala > 0 and i % 2 == 1 then
			sambung(kit, q - V(0, 7, 0), p + V(0, 2, 0), 0.6, t, i, tutup)
		end
	end
	if nyala > 0 then
		if e:sekali("turun") then
			e.sisa:pecah(kit, kit.kini, p + V(0, 2, 0), { "api", "es", "petir" }, 12)
			kit:getar(1, p)
		end
		-- pilar: inti putih, selubung emas, pilin es dan kilat
		local k = 1 + 0.06 * sin(t * 31)
		kit:utuh("tiang", "fajar", CF(p) * PUTAR(0, t * 6, 0), V(a.r * 0.36 * k, H / 6.5, a.r * 0.36 * k) * V(nyala, 1, nyala))
		kit:utuh("tiang", "fajar_tepi", CF(p) * PUTAR(0, -t * 4, 0), V(a.r * 0.66 * k, H / 6.5, a.r * 0.66 * k) * V(nyala, 1, nyala), 0.75)
		for i = 0, 2 do
			kit:utuh("heliks", ({ "es_pusar", "petir_pusar", "angin_tebas" })[i + 1], CF(p) * PUTAR(0, t * (7 + i) + i * 2.1, 0), V(a.r * (0.86 + 0.12 * i), H / 5.23, a.r * (0.86 + 0.12 * i)) * V(nyala, 1, nyala))
		end
		for i = 0, 3 do
			local u = (t * 1.4 + i / 4) % 1
			kit:utuh("rok", if i % 2 == 0 then "api_pusar_inti" else "es_pusar", CF(p + V(0, 40 * (1 - u), 0)) * PUTAR(0, t * 5, 0), V(a.r * 1.15, 6, a.r * 1.15), math.min(1, u * 4) * tutup)
		end
		-- pertemuannya dengan tanah
		for i = 1, 8 do
			local w = i * pi / 4 + t * 3
			local q = p + V(cos(w) * a.r * 0.75, 0.2, sin(w) * a.r * 0.75)
			if i % 2 == 0 then
				lidahKe(kit, q, V(cos(w) * 0.9, 0.8, sin(w) * 0.9), 5.4 * tutup, t, i, "api_inti")
			else
				tegakKe(kit, "taring", "es_terang", q, V(cos(w) * 0.8, 1, sin(w) * 0.8), V(1.1, 1.2, 1.1) * tutup, i)
			end
		end
		alas(kit, "cahaya_petir", p, a.r * 2, 0, 1, 0.3)
		alas(kit, "lingkar_api", p, a.r * 1.5, t * 4, 1, 0.4)
		alas(kit, "lingkar_es", p, a.r * 1.9, -t * 3, 1, 0.45)
		kit:sembur(e.id .. "percik", "percik", CF(p + V(0, 1, 0)), V(6, 0.5, 6), 34 * tutup, 1.3)
		kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 3, 0)), V(9, 4, 9), 26 * tutup, 1.2)
		kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 2, 0)), V(8, 1, 8), 26 * tutup, 1.6)
		if e:tiap("bakar", kit.kini, 0.14) then
			e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r * 1.1, rupa = "gosong", umur = 2.6, retak = "retak_api" })
			kit:getar(0.3, p)
		end
	else
		isyarat(kit, p, a.r * 1.3, "petir", siap, t)
		kit:sembur(e.id .. "serap", "serap", CF(c - V(0, 12, 0)), V(26, 10, 26), 80, 3)
	end
end
Habis["TIGA|angin+api+es+petir"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:pecah(kit, kini, q + V(0, 2, 0), { "api", "petir" }, 10)
	kit:partikel("kerlip", q + V(0, 12, 0), 24, ATAS, 2)
	return true
end

-- ================== Empat elemen: Seribu Pedang ==================
local function pedang(kit, g: CFrame, s: number, i: number, lengkap: boolean)
	-- bilah menghadap -Z, gagangnya di belakang
	kit:utuh("pedang", if i % 3 == 0 then "es_terang" elseif i % 3 == 1 then "es_zirah" else "logam", g, V(s * 1.5, s * 1.9, s))
	if lengkap then
		kit:utuh("ruas", if i % 2 == 0 then "emas" else "tembaga", g, V(s * 0.42, s * 0.07, s * 0.055))
		kit:utuh("ruas", "besi_hitam", g * CF(0, 0, s * 0.10), V(s * 0.05, s * 0.05, s * 0.17))
	end
end
Gambar["TIGA|angin+es+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local q = a.pedang
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local n = #e.ketukan
	local JATUH = 0.22
	-- barisan yang menunggu di langit, semuanya menunjuk ke bawah dan makin turun menjelang gilirannya
	local lagi = q.gelombang - n
	if lagi > 0 then
		local menuju = q.mulai + n * q.jeda
		local u = math.clamp(1 - (menuju - umur) / q.jeda, 0, 1)
		for i = 1, q.isi do
			local d = Lintas.pedang(q, n + 1, i)
			local muncul = kenyal((umur - 0.05 * i) / 0.4)
			local jatuh = math.clamp((umur - menuju + JATUH) / JATUH, 0, 1)
			local x = p + d + V(0, 27 + 1.2 * sin(t * 3 + i) + 3 * lunak(u) - 27 * jatuh ^ 1.6 + 1, 0)
			if muncul > 0.03 then
				pedang(kit, CFrame.lookAt(x, x - V(0.02, 1, 0.02)) * PUTAR(0, 0, i + t * 0.6 * (1 - u)), 11.5 * muncul, i, true)
				if jatuh > 0 then
					kit:utuh("tebas", "angin_tebas", CF(x + V(0, 9, 0)) * PUTAR(0, i, pi / 2), V(3.5, 12, 3), 0.8)
				end
			end
			alas(kit, "lingkar_es", p + d, q.r * (1.35 - 0.45 * u), t * 3 + i, 0.35 + 0.65 * u, 0.3)
		end
		-- barisan cadangan di belakangnya, membentuk lingkaran besar
		local cadang = math.min(18, (lagi - 1) * 9)
		for i = 1, cadang do
			local w = i / 18 * 2 * pi + t * 0.35
			local r = 17 + 7 * (i % 2)
			local x = p + V(cos(w) * r, 40 + 3 * (i % 2) + 0.8 * sin(t * 2 + i), sin(w) * r)
			local s = 11 * kenyal((umur - 0.03 * i) / 0.45)
			if s > 0.3 then
				pedang(kit, CFrame.lookAt(x, V(p.X + cos(w) * r * 0.6, p.Y, p.Z + sin(w) * r * 0.6)), s, i + 4, false)
			end
		end
	end
	-- yang sudah menancap: dua gelombang terakhir saja, supaya HP tetap ringan
	for g = math.max(1, n - 1), n do
		local k = e.ketukan[g]
		local v = kit.kini - k.t
		local pudar = if g < n then 1 - lunak((kit.kini - e.ketukan[g + 1].t) / 0.5 - 0.1) else tutup
		for i = 1, q.isi do
			local d = Lintas.pedang(q, g, i)
			local x = pijak(kit, p + d)
			if pudar > 0.03 then
				local miring = PUTAR(0.22 * (acak(i + g) - 0.5) + 0.05 * math.exp(-v * 7) * sin(v * 60), 0, 0.22 * (acak(i * 3 + g) - 0.5))
				-- ujungnya terbenam, gagangnya berdiri
				pedang(kit, CF(x + V(0, 9.2 * pudar - 0.4, 0)) * miring * PUTAR(-pi / 2, 0, 0) * PUTAR(0, 0, i), 11.5 * pudar, i, g == n)
			end
			if not k.kena then
				kit:partikel("percik_es", x + V(0, 1, 0), 3, ATAS, 1.1)
				kit:partikel("debu_tanah", x + V(0, 0.6, 0), 1, ATAS, 1.1)
				if i % 3 == 1 then
					e.sisa:tambah("kilat", kit.kini, { h = { x + V(0, 9, 0), pijak(kit, p + Lintas.pedang(q, g, i % q.isi + 1)) + V(0, 9, 0) }, tebal = 0.9, umur = 0.35 })
					e.sisa:tambah("bekas", kit.kini, { p = x, r = q.r, rupa = "rengkah", umur = 1.8, retak = "retak_es" })
				end
			end
		end
		if not k.kena then
			k.kena = true
			hantam(kit, e, p + V(0, 2, 0), "es", a.r * 0.6, 1.2)
			e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = a.r * 1.2, arah = ATAS, rupa = "angin_pusar" })
			kit:bunyi("pecah", p, 1)
			kit:bunyi("petir", p, 0.6)
			kit:getar(0.7, p)
		end
	end
	kit:utuh("kompas", "retak_es", CF(p + V(0, 0.4, 0)) * PUTAR(0, t * 0.3, 0), V(a.r, 3, a.r) * math.max(0.02, kenyal(umur / 0.5) * tutup))
	alas(kit, "cahaya_es", p, a.r * tutup, 0, 0.8, 0.2)
	alas(kit, "lingkar_petir", p, a.r * 1.06 * tutup, -t * 0.6, 0.9, 0.3)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 30, 0)), V(a.r * 1.8, 8, a.r * 1.8), 30 * tutup, 1.7)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 22, 0)), V(a.r * 1.8, 6, a.r * 1.8), 30 * tutup, 1.3)
end
Habis["TIGA|angin+es+petir+tanah"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("es", kini, { p = q + V(0, 5, 0), r = 14, n = 18 })
	kit:partikel("keping", q + V(0, 6, 0), 26, ATAS, 1.7)
	kit:bunyi("pecah", q, 1)
	return true
end

-- ================== Empat elemen: Raksasa Penjaga ==================
-- Penunggangnya berdiri di tengkuk, 11 stud di atas tanah. Tangan kanan lava, tangan kiri es, mata dan jantungnya petir.
Gambar["TIGA|api+es+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.4)
	local naik = rampas(umur / 0.7)
	local S = 2.55
	local k = e.ketukan[#e.ketukan]
	local v = if k then (kit.kini - k.t) / 1.05 else 9
	-- mukanya ikut badan, tapi saat meninju mengarah ke sasaran
	local d = datar(halus(e, "hadap", if v < 0.75 then k.d else f.LookVector, kit.kini, 10))
	local jalan = 0
	if e.kakiLalu then
		jalan = math.min(3, V(kaki.X - e.kakiLalu.X, 0, kaki.Z - e.kakiLalu.Z).Magnitude)
	end
	e.kakiLalu = kaki
	e.tempuh = (e.tempuh or 0) + jalan
	local fase = e.tempuh * 0.4
	-- tinju: diangkat 0,3 detik, mendarat tepat di 0,5 detik, lalu ditarik
	local pukul = if v < 1 then (if v < 0.3 then lunak(v / 0.3) elseif v < 0.476 then 1 - ((v - 0.3) / 0.176) ^ 2 * 1.75 elseif v < 0.66 then -0.75 else -0.75 * (1 - lunak((v - 0.66) / 0.34))) else 0
	local condong = 0.30 * math.max(0, -pukul) - 0.16 * math.max(0, pukul)
	local dasar = CFrame.lookAt(kaki, kaki + d) * CF(0, -16 * (1 - naik) - 9 * (1 - tutup), -1.25 * S)
	local g = dasar * CF(0.1 * sin(fase) * S, (3.45 + 0.10 * math.abs(cos(fase))) * S, 0) * PUTAR(-condong - 0.04, 0.05 * sin(fase), 0.04 * sin(fase))
	kit:utuh("golem", "batu", g, V(S * 1.08, S, S))
	-- pelana batu di tengkuk
	kit:utuh("piring", "batu_tua", CF(kaki + V(0, 10.6 - 16 * (1 - naik), 0)) * PUTAR(0, t * 0, 0), V(2.1, 4, 2.1))
	local kanan = if k then k.n % 2 == 1 else true
	for sisi = -1, 1, 2 do
		local ini = (sisi > 0) == kanan
		local ayun = if v < 1 and ini then 2.75 * math.max(0, pukul) + 1.35 * math.max(0, -pukul) else 0.34 * sin(fase + (if sisi > 0 then 0 else pi)) + 0.1
		local lebar = if ini and v < 1 then 0.12 else 0.42
		local bahu = g * CF(sisi * 1.95 * S, 0.62 * S, 0) * PUTAR(ayun, 0, sisi * lebar)
		local rupa = if sisi > 0 then "lava" else "es"
		kit:utuh("lengan", rupa, bahu, V(S * 1.28, S * 1.05, S * 1.28))
		kit:utuh("gelang", if sisi > 0 then "besi_hitam" else "batu_tua", bahu * CF(0, -1.3 * S, 0), V(0.72, 0.9, 0.7) * S)
		-- pundak: tumpukan batu dengan mahkota api atau kristal
		kit:utuh("bongkah", "batu_tua", g * CF(sisi * 1.85 * S, 0.95 * S, 0.05 * S) * PUTAR(0, sisi, sisi * 0.3), V(0.78, 0.55, 0.78) * S)
		for i = 1, 3 do
			local q = (g * CF(sisi * (1.45 + 0.3 * i) * S, (1.35 - 0.10 * i) * S, (i - 2) * 0.32 * S)).Position
			if sisi > 0 then
				lidahKe(kit, q, V(0.2 * sin(t * 5 + i), 1, 0) + g.RightVector * 0.3, 1.9 * S, t, i, if i == 2 then "api_inti" else nil)
			else
				tegakKe(kit, "kristal", "es_terang", q - V(0, 0.4, 0), ATAS - g.RightVector * (0.18 * i), V(0.95, 0.62 - 0.08 * i, 0.95) * S * 0.9, i)
			end
		end
		local kepal = (bahu * CF(0, -2.35 * S, 0)).Position
		kit:sembur(e.id .. "tangan" .. sisi, if sisi > 0 then "bara" else "keping", CF(kepal), V(2.5, 2.5, 2.5), 18 * tutup, 1.2)
		if sisi > 0 then
			lidahKe(kit, kepal, ATAS + V(0.2 * sin(t * 6), 0, 0), 2.2 * S, t, 20)
		end
		-- kaki
		local x = fase + (if sisi > 0 then pi else 0)
		kit:utuh("lengan", "batu_tua", dasar * CF(sisi * 0.78 * S, (2.62 + 0.28 * math.max(0, cos(x))) * S, 0.1) * PUTAR(0.36 * sin(x), 0, 0), V(S * 1.12, S * 0.86, S * 1.1))
	end
	-- mata dan jantung petir
	for sisi = -1, 1, 2 do
		kit:utuh("bola", "arus", g * CF(sisi * 0.24 * S, 1.58 * S, -1.12 * S), V(0.2, 0.12, 0.1) * S)
	end
	kit:utuh("bola", "arus", g * CF(0, 0.12 * S, -0.8 * S) * PUTAR(t * 2, t * 3, 0), V(0.42, 0.42, 0.32) * S)
	kit:utuh("retak", "retak_petir", g * CF(0, 0.05 * S, -0.84 * S) * PUTAR(pi / 2, 0, 0.5), V(1.05, 1.8, 1.0) * S)
	kit:utuh("retak", "retak_petir", g * CF(0, 0.35 * S, 0.95 * S) * PUTAR(-pi / 2, 0, 1.5), V(1.05, 1.8, 1.0) * S)
	if math.floor(t * 8) % 3 == 0 then
		sambung(kit, (g * CF(-1.9 * S, 1.2 * S, 0)).Position, (g * CF(1.9 * S, 1.2 * S, 0)).Position, 0.7, t, 5, tutup)
	end
	alas(kit, "rengkah", kaki, 7.5 * naik * tutup, e.id, 1, 0.14)
	alas(kit, "lingkar_tanah", kaki, 7 * naik * tutup, t * 0.5, 1, 0.3)
	if e:sekali("bangkit") then
		e.sisa:pecah(kit, kit.kini, kaki + V(0, 1.5, 0), { "tanah" }, 11)
		kit:getar(0.9, kaki)
	end
	local tapak = math.floor(fase / pi)
	if tapak ~= (e.tapak or 0) and naik >= 1 then
		e.tapak = tapak
		local q = pijak(kit, kaki + dasar.RightVector * ((if tapak % 2 == 0 then 1 else -1) * 2) + d * 1.5)
		kit:partikel("debu_tanah", q + V(0, 0.5, 0), 5, ATAS, 1.3)
		e.sisa:tambah("bekas", kit.kini, { p = q, r = 3.4, rupa = "rengkah", umur = 2.4 })
		kit:getar(0.28, q)
		kit:bunyi("tanah", q, 0.6)
	end
	if k and v < 0.476 then
		isyarat(kit, pijak(kit, k.a), a.tunggang.r, if kanan then "api" else "es", v / 0.476, t)
	elseif k and not k.kena then
		k.kena = true
		local q = pijak(kit, k.a)
		local el = if kanan then "api" else "es"
		e.sisa:pecah(kit, kit.kini, q + V(0, 1.5, 0), { el, "tanah" }, a.tunggang.r)
		e.sisa:tambah("mahkota", kit.kini, { p = q, r = a.tunggang.r * 0.8, elemen = { el }, n = 9 })
		e.sisa:tambah("petir", kit.kini, { p = q + V(0, 1, 0), r = a.tunggang.r })
	end
end
Habis["TIGA|api+es+petir+tanah"] = function(kit, e, p, kini)
	local _, kaki = tubuh(kit, e)
	for i = 0, 2 do
		e.sisa:tambah("tanah", kini, { p = kaki + V(0, 2 + 4 * i, 0), r = 8, n = 11 })
	end
	kit:partikel("debu_tanah", kaki + V(0, 6, 0), 14, ATAS, 2.2)
	kit:bunyi("tanah", kaki, 1)
	kit:getar(0.6, kaki)
	return true
end

return { Gambar = Gambar, Habis = Habis }
