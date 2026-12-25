--!strict
-- Tanda status di badan yang kena: terbakar, beku, lambat, retak, licin, terangkat, kabur, basah, gesit, perisai. Dipakai boneka dan petarung.
local Hiasan = require(script.Parent.Hiasan) :: any
local V = Vector3.new
local PUTAR = CFrame.Angles

local Status = {}
-- lama tampilnya di HP, sama dengan aturan server
Status.LAMA = { Terbakar = 3, Lambat = 1.5, Beku = 1.2, Licin = 1, Retak = 4, Tertarik = 0.5, Terangkat = 0.8, Kabur = 1.5, Basah = 4, Gesit = 3, Perisai = 6, Tersetrum = 0.7, Terikat = 2.2, Berat = 4, Diam = 1.5, Tertahan = 0.45, Kukuh = 3, Sunyi = 0.6, Teguh = 0.8, Menunggang = 8 } :: { [string]: number }

function Status.punya(b: any, nama: string, kini: number): boolean
	local s = b.status[nama]
	return s ~= nil and s > kini
end
local punya = Status.punya

-- daftar = nama status dari server, lama = detiknya kalau lain dari biasanya
function Status.beri(b: any, daftar: { string }, kini: number, lama: number?)
	for _, nama in daftar do
		if Status.LAMA[nama] then
			b.status[nama] = math.max(b.status[nama] or 0, kini + (lama or Status.LAMA[nama]))
			if nama == "Terikat" and lama then
				b.status.Rantai = b.status.Terikat -- terikat ke tangan pemiliknya: rantainya digambar jurusnya
			end
		end
	end
end

-- Tanda yang menempel di badan lawan: cap, bisik, kunci, petir, beban
function Status.tandai(b: any, k: any)
	b.tanda = b.tanda or {}
	b.tanda[k.n] = if k.u > 0 then { sampai = k.u, oleh = k.p } else nil
end
function Status.tanda(b: any, nama: string, kini: number): any?
	local t = b.tanda and b.tanda[nama]
	return if t and t.sampai > kini then t else nil
end

-- Tanda bidikan yang masih menempel. pusat = tengah badan
function Status.gambarTanda(kit: any, b: any, tegak: CFrame, s: number, kini: number)
	local id = tostring(b.id)
	local g = s * 1.45 -- lebih besar dari badannya, supaya terbaca dari kejauhan di layar HP
	local function sisa(nama: string): number?
		local t = b.tanda and b.tanda[nama]
		return if t and t.sampai > kini then t.sampai - kini else nil
	end
	if sisa("cap") then
		-- cap menyala di dada dan punggung, berdenyut makin cepat menjelang habis
		local d = 1 + 0.12 * math.sin(kini * (9 + 14 / math.max(0.6, sisa("cap") :: number)))
		for sisi = -1, 1, 2 do
			local f = tegak * CFrame.new(0, 3.1 * s, sisi * 1.0 * s) * PUTAR(1.571, 0, 0)
			kit:utuh("alas", "lingkar_api", f * PUTAR(0, kini * 2, 0), V(1.35, 4, 1.35) * g * d)
			kit:utuh("lidah", "api_inti", tegak * CFrame.new(0, 2.55 * s, sisi * 1.1 * s), V(0.42, 0.5, 0.3) * g * d)
		end
		kit:sembur("tanda" .. id .. "cap", "bara", tegak * CFrame.new(0, 3 * s, 0), V(1.6, 1, 1.6) * g, 9, 0.7)
	end
	if sisa("bisik") then
		-- benang angin yang melilit ke telinga
		kit:utuh("heliks", "angin_tebas", tegak * CFrame.new(0.2 * s, 4.1 * s, 0) * PUTAR(0, -kini * 6, 0.5), V(0.75, 0.42, 0.75) * g, 0.9)
		kit:utuh("piring", "angin_piring", tegak * CFrame.new(0.95 * s, 4.9 * s, 0) * PUTAR(0, 0, 1.571) * PUTAR(0, kini * 9, 0), V(0.7, 0.7, 0.7) * g)
		-- lingkaran suara yang mengambang di atas kepalanya
		local atas = tegak * CFrame.new(0, (7.0 + 0.2 * math.sin(kini * 3)) * s, 0)
		for i = 0, 1 do
			local v = (kini * 0.9 + i * 0.5) % 1
			kit:utuh("alas", "lingkar_angin", atas * CFrame.new(0, 0.5 * v * s, 0) * PUTAR(0, kini * 2, 0), V(0.7 + 1.0 * v, 5, 0.7 + 1.0 * v) * g, 1 - v * v)
		end
		kit:utuh("rok", "angin_tebas", atas * PUTAR(0, kini * 7, 0), V(0.75, 1.1, 0.75) * g)
		kit:sembur("tanda" .. id .. "bisik", "gores", tegak * CFrame.new(0, 5 * s, 0), V(1.4, 0.6, 1.4) * g, 7, 0.5)
	end
	if sisa("kunci") then
		-- dua gelang es mengunci badannya, dan gembok di depan kedua tangan
		for i = -1, 1, 2 do
			kit:utuh("gelang", if i > 0 then "es_terang" else "es", tegak * CFrame.new(0, 2.7 * s, 0) * PUTAR(0.38 * i, 0, 0.28 * i) * PUTAR(0, kini * 1.5 * i, 0), V(1.05, 0.9, 1.05) * g)
		end
		local f = tegak * CFrame.new(0, (2.6 + 0.08 * math.sin(kini * 3)) * s, -1.75 * s) * PUTAR(0, 0.12 * math.sin(kini * 2), 0)
		kit:utuh("gelang", "es_terang", f * CFrame.new(0, 0.5 * g, 0) * PUTAR(1.571, 0, 0), V(0.42, 0.55, 0.5) * g)
		kit:utuh("bongkah", "es", f, V(0.62, 0.52, 0.30) * g)
		kit:utuh("alas", "lingkar_es", f * CFrame.new(0, 0, -0.34 * g) * PUTAR(1.571, 0, 0) * PUTAR(0, kini * 1.4, 0), V(0.42, 2, 0.42) * g)
		kit:sembur("tanda" .. id .. "kunci", "kabut", f, V(1, 0.4, 0.4) * g, 4, 0.22)
	end
	local bom = sisa("bom")
	if bom then
		-- jam pasir bara di atas kepala; cincin hitung mundurnya menyusut dan berkedip makin cepat
		local u = math.clamp(bom / 3, 0, 1)
		local denyut = 1 + 0.16 * math.max(0, math.sin(kini * (8 + 22 * (1 - u))))
		local p = tegak * CFrame.new(0, 8.2 * s, 0) * PUTAR(0, kini * 2, 0)
		for sisi = -1, 1, 2 do
			local h = if sisi > 0 then p else p * PUTAR(math.pi, 0, 0)
			local penuh = if sisi > 0 then u else 1 - u
			kit:utuh("corong", "api_pusar", h, V(0.72, 0.44, 0.72) * g * denyut, 0.85)
			kit:utuh("gelang", "besi_hitam", h * CFrame.new(0, 1.36 * g * denyut, 0), V(0.68, 0.8, 0.68) * g * denyut)
			if penuh > 0.05 then
				kit:utuh("bola", "api_inti", h * CFrame.new(0, (if sisi > 0 then 0.75 * penuh else 1.25 - 0.4 * penuh) * g, 0), V(0.5, 0.42 * penuh, 0.5) * g)
			end
		end
		for sisi = -1, 1 do
			kit:utuh("bola", "besi_hitam", p * PUTAR(0, sisi * 2.094, 0) * CFrame.new(0, 0, 0.8 * g), V(0.09, 1.36, 0.09) * g)
		end
		kit:utuh("alas", "lingkar_api", p * PUTAR(1.571, 0, 0), V(1.2 + 1.7 * u, 4, 1.2 + 1.7 * u) * g)
		kit:utuh("alas", "lingkar_api", CFrame.new(tegak.Position + V(0, 0.35, 0)) * PUTAR(0, -kini * 4, 0), V(1.6 + 2.6 * u, 3, 1.6 + 2.6 * u) * g)
		kit:sembur("tanda" .. id .. "bom", "bara", p, V(1, 1.6, 1) * g, 8 + 26 * (1 - u), 0.8)
	end
	if sisa("petir") then
		-- bola kecil yang berderak di atas kepala
		local p = tegak * CFrame.new(0, (7.1 + 0.15 * math.sin(kini * 4)) * s, 0)
		kit:utuh("bola", "arus", p * PUTAR(kini * 3, kini * 5, 0), V(0.5, 0.5, 0.5) * g)
		kit:utuh("rok", "petir_pusar", p * PUTAR(0.4, kini * 10, 0) * CFrame.new(0, -0.2 * g, 0), V(1.0, 0.9, 1.0) * g)
		for i = 1, 2 do
			local a = Hiasan.acak(math.floor(kini * 14) + i * 3) * 6.28
			Hiasan.sambung(kit, p.Position, (p * CFrame.new(math.cos(a) * 1.1 * g, -0.9 * g, math.sin(a) * 1.1 * g)).Position, 0.26, kini, i)
		end
	end
end

-- tegak = tempat berpijak, arah atasnya ikut miring badan; dasar = titik di lantai; s = ukuran badan (boneka kecil 1)
function Status.gambar(kit: any, b: any, tegak: CFrame, dasar: Vector3, s: number, kini: number)
	local id = tostring(b.id)
	local acak = b.id % 7
	local cf = CFrame.new(dasar)
	if punya(b, "Terbakar", kini) then
		for i = 1, 3 do
			local a = i * 2.094 + 0.5
			local r = 0.8 * s
			Hiasan.api(kit, tegak * CFrame.new(math.cos(a) * r, (1.3 + 0.8 * (i % 3)) * s, math.sin(a) * r), 2.3 * s, kini, i + acak)
		end
		local kotak = tegak * CFrame.new(0, 2.6 * s, 0)
		kit:sembur("status" .. id .. "api", "kobar", kotak, V(1.6, 2.6, 1.6) * s, 11, 0.41 * s)
		kit:sembur("status" .. id .. "bara", "bara", kotak, V(1.6, 2.6, 1.6) * s, 8, 0.8)
		kit:sembur("status" .. id .. "asap", "asap", kotak * CFrame.new(0, 2.4 * s, 0), V(1, 0.5, 1) * s, 2.5, 0.5)
		Hiasan.alas(kit, "cahaya_api", dasar, 4 * s, 0, 0.7, 0.25)
	end
	if punya(b, "Beku", kini) then
		-- terkurung kristal
		for i = 1, 6 do
			local a = i * 1.047 + acak
			local r = 1.0 * s
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * r, -0.2, math.sin(a) * r) * PUTAR(-math.sin(a) * 0.10, a, math.cos(a) * 0.10), V(0.95, (1.45 + 0.35 * (i % 3)), 0.95) * s)
		end
		Hiasan.alas(kit, "beku", dasar, 3 * s, acak, 1, 0.2)
		kit:sembur("status" .. id .. "kabut", "kabut", cf * CFrame.new(0, 1.3, 0), V(3, 0.5, 3) * s, 5, 0.6)
	elseif punya(b, "Lambat", kini) then
		for i = 1, 5 do
			local a = i * 1.257 + acak
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * 1.15 * s, -0.15, math.sin(a) * 1.15 * s) * PUTAR(math.sin(a) * 0.4, a, -math.cos(a) * 0.4), V(0.5, 0.42 + 0.12 * (i % 3), 0.5) * s)
		end
		Hiasan.alas(kit, "beku", dasar, 2.3 * s, acak, 0.8, 0.2)
	end
	if punya(b, "Retak", kini) then
		-- garis retak putih menempel di depan dan belakang badan
		for _, sisi in { -1, 1 } do
			kit:utuh("retak", "putih", tegak * CFrame.new(0, 2.9 * s, sisi * 0.86 * s) * PUTAR(1.571, 0, 0), V(0.95, 2.2, 1.25) * s)
		end
	end
	if punya(b, "Terangkat", kini) then
		kit:sembur("status" .. id .. "naik", "gores", tegak, V(2, 0.5, 2) * s, 26, 1.1)
		kit:utuh("rok", "angin_pusar", CFrame.new(tegak.Position) * PUTAR(math.pi, kini * 13, 0), V(1.5, 2.6, 1.5) * s, 0.7)
	end
	if punya(b, "Kabur", kini) then
		kit:sembur("status" .. id .. "uap", "uap", tegak * CFrame.new(0, 4.8 * s, 0), V(1.2, 0.6, 1.2) * s, 9, 0.24 * s)
	end
	if punya(b, "Basah", kini) then
		kit:sembur("status" .. id .. "tetes", "tetes", tegak * CFrame.new(0, 3 * s, 0) * PUTAR(math.pi, 0, 0), V(1.8, 2.4, 1.8) * s, 14, 0.5)
		Hiasan.alas(kit, "genangan", dasar, 2 * s, acak, 0.8, 0.2)
	end
	if punya(b, "Gesit", kini) then
		Hiasan.alas(kit, "lingkar_angin", dasar, 1.9 * s, -kini * 6, 0.9, 0.2)
		kit:sembur("status" .. id .. "gesit", "gores", tegak * CFrame.new(0, 1.2 * s, 0), V(1.4, 1.6, 1.4) * s, 10, 0.7)
	end
	if punya(b, "Perisai", kini) then
		-- dua gelang bening yang mengitari badan
		for i = 0, 1 do
			kit:utuh("rok", if i == 0 then "es_pusar" else "angin_pusar", CFrame.new(tegak.Position + V(0, (2.9 - 2.4 * i) * s, 0)) * PUTAR(i * math.pi * 0, kini * (4 - 8 * i), 0), V(2.3, 3.1, 2.3) * s, 0.75)
		end
		Hiasan.alas(kit, "lingkar_es", dasar, 2.6 * s, kini * 2, 0.9, 0.2)
	end
	if punya(b, "Tersetrum", kini) then
		-- busur yang menggelepar di sekujur badan, dan mantra yang putus di atas kepala
		for i = 1, 3 do
			local g = math.floor(kini * 14) * 2.3 + i * 5.1 + acak
			local a1, a2 = Hiasan.acak(g) * 6.28, Hiasan.acak(g + 1) * 6.28
			local dari = (tegak * CFrame.new(math.cos(a1) * 1.1 * s, (0.6 + 4 * Hiasan.acak(g + 2)) * s, math.sin(a1) * 1.1 * s)).Position
			Hiasan.sambung(kit, dari, (tegak * CFrame.new(math.cos(a2) * 1.2 * s, (0.6 + 4 * Hiasan.acak(g + 3)) * s, math.sin(a2) * 1.2 * s)).Position, 0.2, kini, i)
		end
		kit:sembur("status" .. id .. "setrum", "sengat", tegak * CFrame.new(0, 2.6 * s, 0), V(2, 4, 2) * s, 22, 0.62 * s)
	end
	if punya(b, "Tertahan", kini) then
		-- waktunya nyaris berhenti: cincin embun diam melingkari badan, kepingan tergantung
		for i = 0, 1 do
			kit:utuh("rok", "es_pusar", CFrame.new(tegak.Position + V(0, (1.2 + 2.2 * i) * s, 0)) * PUTAR(0.2 - 0.4 * i, i, 0), V(1.7, 1.2, 1.7) * s, 0.85)
		end
		for i = 1, 6 do
			local a = i * 1.047 + acak
			kit:utuh("serpih", "es_terang", tegak * CFrame.new(math.cos(a) * 1.7 * s, (0.8 + 3.8 * Hiasan.acak(i)) * s, math.sin(a) * 1.7 * s) * PUTAR(i, a, 0), V(0.5, 0.8, 0.5) * s)
		end
	end
	if punya(b, "Terikat", kini) and not punya(b, "Rantai", kini) then
		-- tali kilat dari kaki ke empat titik di tanah
		for i = 1, 4 do
			local a = i * 1.571 + acak
			local q = dasar + V(math.cos(a), 0, math.sin(a)) * 3.4 * s
			Hiasan.sambung(kit, V(q.X, kit.tinggi(q.X, q.Z) + 0.1, q.Z), tegak.Position + V(0, 1.6 * s, 0), 0.25, kini, i)
		end
		Hiasan.alas(kit, "lingkar_petir", dasar, 3.6 * s, kini * 2, 0.9, 0.2)
	end
	if punya(b, "Berat", kini) then
		-- gelang batu di kedua kaki, tertahan garis ke tanah
		for sisi = -1, 1, 2 do
			local q = tegak * CFrame.new(sisi * 0.55 * s, 0.55 * s, 0)
			kit:utuh("gelang", "batu_tua", q * PUTAR(0.12 * sisi, kini * 1.5 * sisi, 0.1), V(0.95, 1.9, 0.95) * s)
			kit:utuh("batu", "batu", q * CFrame.new(sisi * 0.85 * s, -0.25 * s, 0.1) * PUTAR(b.id, sisi, 0), V(0.72, 0.6, 0.72) * s)
		end
		-- bongkah yang menindih dari atas, dengan garis jatuh di sekelilingnya
		local atas = tegak * CFrame.new(0, (6.9 + 0.12 * math.sin(kini * 5)) * s, 0)
		kit:utuh("batu", "batu", atas * PUTAR(0.2, b.id, 0.15), V(1.5, 1.05, 1.5) * s)
		kit:utuh("gelang", "batu_tua", atas * PUTAR(0.1, kini, 0), V(1.45, 1.8, 1.45) * s)
		kit:sembur("status" .. id .. "tindih", "gores", atas * PUTAR(3.1416, 0, 0), V(3.4, 0.4, 3.4) * s, 14, 0.8)
		Hiasan.alas(kit, "rengkah", dasar, 2.6 * s, acak, 0.9, 0.2)
		kit:sembur("status" .. id .. "berat", "kerikil", cf * CFrame.new(0, 0.2, 0), V(2, 0.2, 2) * s, 6, 0.6)
	end
	if punya(b, "Sunyi", kini) then
		-- mulutnya dibungkam: pita perak melingkar di kepala, dan satu cincin yang tidak pernah selesai di atasnya
		kit:utuh("gelang", "awan_putih", tegak * CFrame.new(0, 4.55 * s, 0) * PUTAR(0.08, kini * 2, 0), V(1.0, 1.5, 1.0) * s)
		local atas = tegak * CFrame.new(0, 7.0 * s, 0)
		kit:utuh("alas", "lingkar_angin", atas * PUTAR(1.571, 0, 0), V(1.15, 4, 1.15) * s)
		kit:utuh("bola", "awan_putih", atas * PUTAR(0, 0, 0.785), V(1.15, 0.12, 0.12) * s)
	end
	if punya(b, "Teguh", kini) then
		-- akar batu kecil mencengkeram tanah di sekeliling kakinya
		for i = 1, 5 do
			local a = i * 1.257 + acak
			kit:utuh("lempeng", "batu", cf * CFrame.new(math.cos(a) * 1.5 * s, 0.1, math.sin(a) * 1.5 * s) * PUTAR(0, -a + 1.571, 0) * PUTAR(-0.45, 0, 0), V(0.55, 0.42, 0.5) * s)
		end
		Hiasan.alas(kit, "lingkar_tanah", dasar, 2.2 * s, kini, 1, 0.2)
	end
	if b.tanda then
		Status.gambarTanda(kit, b, tegak, s, kini)
	end
	if punya(b, "Licin", kini) then
		Hiasan.alas(kit, "beku", dasar, 2 * s, acak, 0.9, 0.2)
	end
end

return Status
