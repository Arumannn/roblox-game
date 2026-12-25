--!strict
-- Yang tertinggal sebentar: ledakan, serpihan terlempar, bekas di tanah, jejak. Tiap sisa punya umur dan hilang sendiri.
local Hiasan = require(script.Parent.Hiasan) :: any
local acak, lunak, alas = Hiasan.acak, Hiasan.lunak, Hiasan.alas

local Sisa = {}
local sin, cos = math.sin, math.cos
local V = Vector3.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, s: any, u: number, t: number) -> () } = {}
local UMUR = { api = 0.42, angin = 0.55, es = 0.95, tiang = 0.5, garis = 3, pijak = 3, bekas = 2.8, kumpul = 0.35, cincin = 0.38, lecut = 1.3, taring = 2.9, mahkota = 1.5, tunas = 1.15, tancap = 1.7, genang = 2.6, batu = 1.1, petir = 0.5, tanah = 1.15, kilat = 0.3, runtuh = 1.5, tombol = 0.8 }

-- lidah api memancar ke segala arah lalu menyusut, di bawah gumpalan ledakannya
function Gambar.api(kit, s, u, t)
	local besar = lunak(u * 6) * (1 - lunak((u - 0.3) / 0.7))
	local n = 9
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local arah = V(cos(a), 0.05 + 1.1 * acak(i * 3 + s.benih * 7), sin(a)).Unit
		local p = s.p + arah * s.r * (0.05 + 0.55 * lunak(u * 2))
		local h = s.r * 0.30 * besar * (0.8 + 0.5 * acak(i + 20))
		kit:utuh("lidah", "api", CFrame.lookAt(p, p + arah) * PUTAR(-1.5708, 0, 0) * PUTAR(0, t * 7 + i, 0), V(h * 1.15, h, h * 1.15))
	end
end

function Gambar.angin(kit, s, u, t)
	local buka = 1 - (1 - u) ^ 3
	for i = 1, 3 do
		local r = s.r * (0.3 + 0.95 * buka) * (0.62 + 0.2 * i)
		kit:utuh("rok", if i == 2 then "angin_dua" else "angin_pusar", CFrame.new(s.p + V(0, i * 0.7 - 2, 0)) * PUTAR(0.08 * i, t * (8 + i) + i * 1.6, 0), V(r, s.r * (0.5 + 0.3 * i) * (1 - 0.5 * buka), r), 1 - lunak(u * 1.2 - 0.2))
	end
end

function Gambar.es(kit, s, u, t)
	local n = s.n or 14
	local umur = u * UMUR.es
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local laju = s.r * (1.3 + 1.7 * acak(i + 5))
		local arah = V(cos(a) * laju, s.r * (1.0 + 1.5 * acak(i + 11)), sin(a) * laju)
		local p = s.p + arah * umur * (1 - 0.35 * umur) + V(0, -30 * umur * umur, 0)
		if p.Y > s.p.Y - 7 then
			local b = (0.5 + 0.8 * acak(i + 2)) * (1 - lunak((u - 0.55) / 0.45)) * math.clamp(s.r / 6, 0.6, 1.9)
			kit:utuh("serpih", if i % 3 == 0 then "es_terang" else "es", CFrame.new(p) * PUTAR(umur * 11 + i, i, umur * 8), V(b, b * 1.7, b))
		end
	end
end

-- tiang tenaga untuk jurus gabungan: cincin tinggi yang melesat ke atas dan memudar
function Gambar.tiang(kit, s, u, t)
	local buka = 1 - (1 - u) ^ 2.5
	if s.uap then
		-- semburan uap: dua kepulan yang membuka ke atas, bukan corong
		for k = 1, 2 do
			local r = s.r * (0.45 + 0.55 * buka) * (1.15 - 0.3 * k)
			kit:utuh("tiang", "uap", CFrame.new(s.p) * PUTAR(0, t * (3 + 2 * k) + k * 2, 0), V(r, s.r * (0.25 + 0.42 * buka) * (0.7 + 0.3 * k), r), 1 - lunak((u - 0.2) / 0.8))
		end
		return
	end
	for k, rupa in s.rupa do
		local r = s.r * (0.35 + 0.75 * buka) * (1 - 0.22 * (k - 1))
		kit:utuh("rok", rupa, CFrame.new(s.p) * PUTAR(0, t * (9 + 3 * k), 0), V(r, s.r * (1.4 + 2.0 * buka) * (0.8 + 0.3 * k), r), 1 - lunak((u - 0.25) / 0.75))
	end
end

-- garis api bekas Slash Api
function Gambar.garis(kit, s, u, t)
	local ke = s.b - s.p
	local n = math.clamp(math.floor(ke.Magnitude / 9), 1, 8)
	local besar = 1 - lunak((u - 0.7) / 0.3)
	for i = 1, n do
		local q = s.p + ke * ((i - 0.5) / n)
		alas(kit, "gosong", q, 4.6, i * 2 + s.benih, besar)
	end
	local tengah = s.p + ke / 2
	tengah = V(tengah.X, kit.tinggi(tengah.X, tengah.Z) + 2.4, tengah.Z)
	local cf = CFrame.lookAt(tengah, V(s.b.X, tengah.Y, s.b.Z))
	kit:sembur("garis" .. s.nomor, "kobar", cf, V(1.2, 0.4, ke.Magnitude), 4.6 * n * besar, 0.8)
	kit:sembur("garisbara" .. s.nomor, "bara", cf, V(1.4, 0.4, ke.Magnitude), 2.4 * n * besar, 1)
end

function Gambar.pijak(kit, s, u, t)
	alas(kit, "beku", s.p, s.r * Hiasan.kenyal(u * 14), s.putar, 1 - lunak((u - 0.6) / 0.4), 0.18)
end

-- bekas di tanah: gosong atau beku, dengan garis retak menyala untuk jurus gabungan
function Gambar.bekas(kit, s, u, t)
	local pudar = 1 - lunak((u - 0.45) / 0.55)
	alas(kit, s.rupa, s.p, s.r * (if s.lanjut then 1.02 else lunak(u * 16)), s.benih, pudar)
	if s.retak then
		local r = s.r * 0.95 * lunak(u * 14)
		kit:utuh("retak", s.retak, Hiasan.datar(kit, s.p, 0.3) * PUTAR(0, s.benih, 0), V(r, 2.4 * pudar + 0.05, r), 1 - lunak(u * 1.8 - 0.4))
	end
end

-- dua jurus tersedot ke satu titik tepat sebelum bentuk barunya mekar
function Gambar.kumpul(kit, s, u, t)
	for k, rupa in s.rupa do
		local r = s.r * (1.15 - 0.85 * lunak(u)) * (1 - 0.2 * (k - 1))
		alas(kit, rupa, s.p, r, t * (if k % 2 == 0 then -7 else 7), 1 - lunak((u - 0.7) / 0.3), 0.3 + 0.12 * k)
	end
	kit:sembur("kumpul" .. s.nomor, "serap", CFrame.new(s.p + V(0, 3, 0)), V(9, 9, 9), 90, 1.5)
end

-- cincin tekanan yang melebar dan tipis; arah = porosnya
function Gambar.cincin(kit, s, u, t)
	local buka = 1 - (1 - u) ^ 3
	local r = s.r * (0.2 + 0.9 * buka)
	local d = if s.arah.Magnitude > 0.01 then s.arah.Unit else ATAS
	local cf = if math.abs(d.Y) > 0.99 then CFrame.new(s.p) else CFrame.lookAt(s.p, s.p + d) * PUTAR(-1.5708, 0, 0)
	kit:utuh("rok", s.rupa, cf * PUTAR(0, t * 9 + s.benih, 0), V(r, s.r * 0.35 * (1 - 0.5 * u), r), 1 - lunak((u - 0.3) / 0.7))
end

-- bekas lecutan cambuk: garis menyala di tanah
function Gambar.lecut(kit, s, u, t)
	local ke = s.b - s.p
	local besar = 1 - lunak((u - 0.45) / 0.55)
	for i = 1, 4 do
		local q = s.p + ke * ((i - 0.5) / 4)
		alas(kit, "gosong", q, 2.6 + 0.35 * i, i * 2 + s.benih, besar)
	end
	local tengah = s.p + ke / 2 + V(0, 1.3, 0)
	kit:sembur("lecut" .. s.nomor, "kobar", CFrame.lookAt(tengah, V(s.b.X, tengah.Y, s.b.Z)), V(0.8, 0.3, ke.Magnitude), 26 * besar, 0.5)
	kit:sembur("lecutbara" .. s.nomor, "bara", CFrame.lookAt(tengah, V(s.b.X, tengah.Y, s.b.Z)), V(0.8, 0.3, ke.Magnitude), 14 * besar, 0.9)
end

-- barisan taring yang keluar satu per satu, bertahan, lalu pecah berurutan. s.sudah = taring yang sudah keluar.
function Gambar.taring(kit, s, u, t)
	local umur = u * UMUR.taring
	local kanan = V(-s.arah.Z, 0, s.arah.X)
	local n = math.floor(s.jauh / 3.7)
	for i = 1, n do
		local x = i * 3.7 - 1.2
		local v = umur - x / s.laju
		if v > 0 then
			local besar = (4.0 + 4.4 * math.min(1, i / n * 1.1) + 1.4 * acak(i + s.benih)) * Hiasan.kenyal(v / 0.17)
			local hancur = (v - 0.95) / 0.22
			local sisi = if i % 2 == 0 then 1 else -1
			local p = s.p + s.arah * x + kanan * (sisi * (0.6 + 0.9 * acak(i * 3)))
			p = V(p.X, kit.tinggi(p.X, p.Z), p.Z)
			if hancur < 1 then
				local l = besar / 3.1 * (1 - 0.3 * math.max(0, hancur))
				local dasar = p - V(0, 0.3 + 2 * math.max(0, hancur), 0)
				kit:utuh("taring", if i % 3 == 0 then "es_terang" else "es", CFrame.lookAt(dasar, dasar + s.arah) * PUTAR(0, 0.5 * (acak(i * 7) - 0.5), 0), V(l * 1.1, l, l * 1.2))
				-- anak taring yang rebah ke luar, supaya barisannya rapat dan lebar
				local q = dasar - kanan * (sisi * (2.0 + 0.8 * acak(i + 5))) + s.arah * 1.4
				local k = l * (0.42 + 0.2 * acak(i + 11)) * Hiasan.kenyal((v - 0.05) / 0.2)
				if k > 0.1 then
					kit:utuh("taring", if i % 2 == 0 then "es_terang" else "es", CFrame.lookAt(q, q + s.arah - kanan * (sisi * 1.3)) * PUTAR(-0.25, 0, 0), V(k, k, k))
				end
			end
			if i > s.sudah then
				s.sudah = i
				kit:partikel("percik_es", p + V(0, 1.5, 0), 5, ATAS, 0.9)
				kit:partikel("keping", p + V(0, 1.5, 0), 4, ATAS, 1)
				if i % 2 == 0 then
					kit:partikel("debu", p + V(0, 0.5, 0), 2, ATAS, 0.7)
					alas(kit, "beku", p, 4, i, 1)
					kit:bunyi("es", p, 0.5)
				end
				kit:getar(0.14, p)
			elseif hancur > 0 and i > (s.pecah or 0) then
				s.pecah = i
				kit:partikel("keping", p + V(0, besar * 0.5, 0), 7, ATAS, 1.1)
				kit:partikel("kabut", p + V(0, 1.2, 0), 1, ATAS, 0.8)
			end
			if i % 2 == 1 then
				alas(kit, "beku", p, 4.2 * lunak(v * 6), i * 1.7, 1 - lunak((v - 1.5) / 0.6), 0.14)
			end
		end
	end
end

-- mahkota: taring atau lidah api yang mekar ke luar dari satu titik
function Gambar.mahkota(kit, s, u, t)
	local umur = u * UMUR.mahkota
	local n = s.n or 7
	local elemen = s.elemen or { "es" }
	for i = 1, n do
		local w = i / n * 6.283 + s.benih
		local v = umur - 0.03 * (i % 3)
		local besar = s.r * (0.75 + 0.4 * acak(i + 2)) * Hiasan.kenyal(v / 0.18) * (1 - lunak((v - 0.95) / 0.4))
		local d = V(cos(w), 0, sin(w))
		local q = s.p + d * s.r * 0.34
		q = V(q.X, kit.tinggi(q.X, q.Z) - 0.3, q.Z)
		local el = elemen[i % #elemen + 1]
		if besar > 0.2 then
			if el == "es" then
				kit:utuh("taring", if i % 2 == 0 then "es" else "es_terang", CFrame.lookAt(q, q + d) * PUTAR(-0.25, 0, 0), V(besar, besar * 1.05, besar) / 3.1)
			elseif el == "api" then
				kit:utuh("lidah", "api", CFrame.lookAt(q, q + d) * PUTAR(-0.5, 0, 0) * PUTAR(0, t * 8 + i, 0), V(besar * 0.9, besar, besar * 0.9) / 2.4)
			else
				kit:utuh("rok", "angin_pusar", CFrame.new(q) * PUTAR(0, t * 12 + i, 0), V(besar * 0.45, besar * 0.6, besar * 0.45), 0.8)
			end
		end
	end
end

-- gugusan kristal kecil yang tumbuh dari embun Sabit Beku
function Gambar.tunas(kit, s, u, t)
	local besar = s.r * Hiasan.kenyal(u * 7) * (1 - lunak((u - 0.65) / 0.35))
	if besar > 0.1 then
		local cf = CFrame.lookAt(s.p, V(s.p.X + s.arah.X, s.p.Y, s.p.Z + s.arah.Z))
		kit:utuh("gugus", "es_terang", cf * CFrame.new(0, -0.2, 0) * PUTAR(-0.4, s.benih, 0), V(besar * 0.7, besar, besar * 0.7))
	end
end

-- serpihan yang menancap di tanah setelah Slash Serpihan
function Gambar.tancap(kit, s, u, t)
	local d = V(s.arah.X, 0, s.arah.Z).Unit
	local besar = 1 - lunak((u - 0.6) / 0.4)
	for i = 1, 13 do
		local w = math.rad(s.sudut) * (acak(i + s.benih) * 2 - 1)
		local r = s.r * (0.35 + 0.62 * acak(i * 5 + 1))
		local a = V(d.X * cos(w) - d.Z * sin(w), 0, d.X * sin(w) + d.Z * cos(w))
		local q = s.p + a * r
		q = V(q.X, kit.tinggi(q.X, q.Z), q.Z)
		local b = (0.9 + 1.1 * acak(i + 8)) * besar
		kit:utuh("serpih", if i % 3 == 0 then "es_terang" else "es", CFrame.lookAt(q + V(0, 0.35 * b, 0), q + a + V(0, -1.1, 0)) * PUTAR(-1.5708, i, 0), V(b, b * 2, b))
	end
end

-- genangan air: buih yang berputar pelan lalu meresap
function Gambar.genang(kit, s, u, t)
	local pudar = 1 - lunak((u - 0.3) / 0.7)
	alas(kit, "genangan", s.p, s.r * (0.9 + 0.12 * lunak(u * 4)), s.benih, pudar, 0.12)
	alas(kit, "busa_tanah", s.p, s.r * 0.85, s.benih + t * 0.4, pudar * 0.55, 0.2)
end

-- bongkah tanah yang terlempar saat Pilar Api meletus
function Gambar.batu(kit, s, u, t)
	local umur = u * UMUR.batu
	for i = 1, 10 do
		local w = i * 0.628 + s.benih
		local laju = s.r * (1.1 + 1.3 * acak(i))
		local p = s.p + V(cos(w) * (s.r * 0.6 + laju * umur), 1 + (17 + 12 * acak(i + 6)) * umur - 34 * umur * umur, sin(w) * (s.r * 0.6 + laju * umur))
		if p.Y > s.p.Y - 1 then
			local b = (0.9 + 1.1 * acak(i + 3)) * (1 - lunak((u - 0.7) / 0.3))
			kit:utuh("bola", "bongkah", CFrame.new(p) * PUTAR(umur * 9 + i, i, umur * 6), V(b, b * 0.66, b * 0.82) * 0.8)
		end
	end
end

-- cabang kilat yang memancar dari titik hantam dan merayap di tanah
function Gambar.petir(kit, s, u, t)
	local pudar = 1 - lunak((u - 0.35) / 0.65)
	for i = 1, 6 do
		local w = i * 1.047 + s.benih + math.floor(t * 12) * 0.7
		local jauh = s.r * (0.7 + 0.6 * acak(i * 3 + math.floor(t * 16)))
		local q = s.p + V(cos(w) * jauh, 0, sin(w) * jauh)
		local naik = if i % 2 == 0 then s.r * 0.55 * acak(i + 4) + 0.4 else 0.4
		Hiasan.sambung(kit, s.p, V(q.X, kit.tinggi(q.X, q.Z) + naik, q.Z), 0.45, t, i, pudar)
	end
end

-- bongkah yang terlempar, jatuh, lalu diam sebentar di tanah
function Gambar.tanah(kit, s, u, t)
	local umur = u * UMUR.tanah
	local n = s.n or 11
	for i = 1, n do
		local w = i / n * 6.283 + s.benih
		local laju = s.r * (0.9 + 1.3 * acak(i + 5))
		local naik = 14 + 16 * acak(i + 11)
		local henti = naik * 2 / 72 + 0.12
		local v = math.min(umur, henti)
		local x, z = s.p.X + cos(w) * laju * v * 1.4, s.p.Z + sin(w) * laju * v * 1.4
		local y = math.max(kit.tinggi(x, z) + 0.2, s.p.Y - 1 + naik * v - 36 * v * v)
		local b = (0.35 + 0.65 * acak(i + 2) ^ 1.5) * math.clamp(s.r / 7, 0.5, 1.8) * (1 - lunak((u - 0.75) / 0.25))
		kit:utuh("batu", s.rupa or (if i % 3 == 0 then "batu_tua" else "batu"), CFrame.new(x, y, z) * PUTAR(v * 11 + i, i, v * 8), V(b, b * 0.85, b * 1.1))
	end
end

-- satu sambungan kilat lewat beberapa titik; menyala penuh lalu berkedip dua kali sebelum hilang
function Gambar.kilat(kit, s, u, t)
	local kedip = if u < 0.5 then 1 elseif math.floor(u * 14) % 2 == 0 then 0.9 * (1 - u) else 0.35 * (1 - u)
	for i = 2, #s.h do
		local a, b = s.h[i - 1], s.h[i]
		Hiasan.sambung(kit, a, b, s.tebal or 0.8, t, i + s.nomor, kedip, s.halo)
		if (s.tebal or 0.8) > 1 and u < 0.5 then
			Hiasan.sambung(kit, a, b, (s.tebal or 1) * 0.6, t + 3, i + s.nomor + 40, kedip * 0.8, "kilat_ungu")
		end
	end
	if s.langit then
		local p = s.h[#s.h]
		local r = 2.6 * (s.tebal or 1) * (1 - u * 0.6)
		kit:utuh("tiang", "arus", CFrame.new(p) * PUTAR(0, t * 5, 0), V(r, (s.h[1] - p).Magnitude / 6.5 * 0.6, r), kedip * 0.7)
	end
end

-- dinding atau pilar batu yang roboh jadi bongkahan. s.lebar = panjangnya, s.arah = hadapnya
function Gambar.runtuh(kit, s, u, t)
	local umur = u * UMUR.runtuh
	local kanan = V(-s.arah.Z, 0, s.arah.X)
	local n = s.n or 12
	for i = 1, n do
		local x = (acak(i * 3 + s.benih) - 0.5) * s.lebar
		local mulai = s.tinggi * (0.15 + 0.8 * acak(i + 9))
		local p = s.p + kanan * x + s.arah * ((acak(i + 4) - 0.5) * 7 * math.min(umur, 0.7))
		local dasar = kit.tinggi(p.X, p.Z)
		local b = (0.7 + 0.8 * acak(i + 2)) * (1 - lunak((u - 0.7) / 0.3)) * (s.tinggi / 10)
		p = V(p.X, math.max(dasar + b * 0.4, dasar + mulai - 45 * umur * umur), p.Z)
		local putar = math.min(umur, 0.6) * 5
		kit:utuh("batu", s.rupa or (if i % 3 == 0 then "batu_tua" else "batu"), CFrame.new(p) * PUTAR(putar + i, i * 2, putar * 0.7), V(b, b * 0.8, b * 1.15))
	end
end

-- rantai yang masih menghubungkan dua badan sesudah jurusnya selesai
function Gambar.rantai(kit, s, u, t)
	local e = s.e
	local b = e.badanKini and e.badanKini() or e.badan
	local ke = e.sasaranKini and e.sasaranKini() or e.kenai.p
	if b and u < 0.97 then
		s.gambar(kit, "rantai" .. s.nomor, b.Position + V(0, 0.7, 0), ke, t, math.clamp((ke - b.Position).Magnitude / 15, 0, 1))
	elseif not s.putus then
		s.putus = true
		kit:partikel("keping", ke, 10, ATAS, 1)
		kit:bunyi("pecah", ke, 0.5)
	end
end

function Sisa.baru(): any
	return setmetatable({ isi = {} :: { any }, nomor = 0 }, { __index = Sisa })
end

function Sisa.tambah(self: any, jenis: string, kini: number, s: any)
	self.nomor += 1
	s.jenis, s.mulai, s.benih, s.nomor = jenis, kini, s.benih or acak(kini * 3.7 + self.nomor) * 6.28, self.nomor
	-- batas keras supaya layar HP tidak penuh
	if #self.isi >= 36 then
		table.remove(self.isi, 1)
	end
	table.insert(self.isi, s)
	return s
end

function Sisa.gambar(self: any, kit: any, kini: number)
	for i = #self.isi, 1, -1 do
		local s = self.isi[i]
		local u = (kini - s.mulai) / (s.umur or UMUR[s.jenis])
		if u >= 1 then
			table.remove(self.isi, i)
		elseif u >= 0 then
			Gambar[s.jenis](kit, s, u, kini)
		end
	end
end

-- Hantaman: kilat, gelombang, isi elemennya, lalu bekas. Jurus gabungan lebih besar dan punya tiang tenaga.
function Sisa.pecah(self: any, kit: any, kini: number, p: Vector3, elemen: { string }, r: number)
	local dasar = V(p.X, kit.tinggi(p.X, p.Z), p.Z)
	local combo = #elemen > 1
	local s = math.clamp(r / 7, 0.55, 2.4)
	local tanah = p.Y - dasar.Y < r * 1.2
	local c1 = Hiasan.CORAK[elemen[1]]
	kit:partikel(c1.kilat, p, 1, ATAS, s * (if combo then 1.5 else 1.05))
	if tanah then
		for k, e in elemen do
			kit:partikel(Hiasan.CORAK[e].gelombang, dasar + V(0, 0.4 + 0.3 * k, 0), 1, ATAS, r / 9 * (1.25 - 0.25 * k))
		end
	end
	for k, e in elemen do
		local c = Hiasan.CORAK[e]
		self:tambah(e, kini, { p = p, r = r })
		kit:partikel(c.percik, p, if combo then 20 else 12, ATAS, s)
		kit:partikel(c.kecil, p, if combo then 16 else 10, ATAS, 1.2)
		kit:partikel(c.awan, p, if e == "angin" then 7 else 5, ATAS, s)
		if e == "api" then
			kit:partikel("ledakan", p, 1, ATAS, s * 1.15)
			for i = 1, if combo then 5 else 3 do
				local a = i * 2.1 + kini
				kit:partikel("ledakan", p + V(cos(a), 0.3 * sin(i * 3), sin(a)) * r * 0.42, 1, ATAS, s * 0.72)
			end
		end
		if tanah and c.bekas then
			self:tambah("bekas", kini, { p = dasar, r = r * (if combo then 1.05 else 0.9), rupa = c.bekas, retak = if combo and k == 1 then c.retak else nil })
		end
		kit:bunyi(c.pecah, p, if combo then 0.9 else 0.7)
		kit:cahaya(p, c.cahaya, if combo then 5 else 3, r * 3.5, 0.28)
	end
	if combo then
		local rupa = {}
		for _, e in elemen do
			table.insert(rupa, Hiasan.CORAK[e].pusar)
		end
		self:tambah("tiang", kini, { p = dasar, r = r * 0.8, rupa = rupa })
	end
	kit:getar(math.clamp(r / (if combo then 11 else 16), 0.12, 1), p)
	kit:jeda(if #elemen > 2 then 0.11 elseif combo then 0.075 elseif r >= 5 then 0.04 else 0, p)
end

return Sisa
