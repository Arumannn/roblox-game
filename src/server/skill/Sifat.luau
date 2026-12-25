--!strict
-- Sifat jurus yang lebih dari sekadar kena: meloncat, beruntun, menyusul, mengurung, menelan peluru, dan seterusnya.
-- Tiap sifat dinyalakan oleh satu angka di Data atau Racik, jadi skill baru tinggal memakainya. "self" selalu Dunia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any

local Sifat = {}
local V = Vector3.new

local function tengah(s: any): Vector3
	return V(s.x, s.y + s.tinggi * 0.55, s.z)
end
Sifat.tengah = tengah

-- lawan terdekat dari titik p; lewati = yang sudah kena
function Sifat.terdekat(self: any, e: any, p: Vector3, jari: number, lewati: { [number]: any }?): any?
	local pilih, dekat = nil, jari
	for _, s in self.sasaran do
		if self:musuh(e, s) and not (lewati and lewati[s.id]) then
			local d = math.max(0, (V(s.x, 0, s.z) - V(p.X, 0, p.Z)).Magnitude - s.r)
			if d < dekat then
				pilih, dekat = s, d
			end
		end
	end
	return pilih
end

-- Kilat untuk digambar HP: titik-titik yang disambungnya
function Sifat.kilat(self: any, e: any, titik: { Vector3 }, gaya: string?)
	if e.bentuk == "rantai" and not table.find(e.hasil.elemen, "petir") then
		return -- kait dan rantai digambar sebagai rantainya sendiri
	end
	self:kirim({ j = "sambar", id = e.id, h = titik, w = gaya })
end

-- Meloncat dari titik p ke lawan yang belum kena
function Sifat.loncat(self: any, e: any, p: Vector3, kini: number)
	local l = e.angka.loncat
	if not l then
		return
	end
	local titik = { p }
	for _ = 1, l[3] do
		local s = Sifat.terdekat(self, e, titik[#titik], l[1], e.kena)
		if not s then
			break
		end
		e.kena[s.id] = kini
		table.insert(titik, tengah(s))
		self:kenakan(s, l[2], { { "Tersetrum", 0.5 } }, kini, e, s.x - p.X, s.z - p.Z)
	end
	if #titik > 1 then
		Sifat.kilat(self, e, titik)
	end
end

-- Menara listrik milik sendiri mengulang jurus listrik yang jatuh di dekatnya
function Sifat.menara(self: any, e: any, p: Vector3, kini: number)
	local M = Data.MENARA
	if #e.hasil.elemen > 1 or e.hasil.elemen[1] ~= "petir" then
		return
	end
	for _, q in self.urut do
		if q.hasil.kode == "petir:puncak" and q ~= e and self:kawan(q.pemilik, e.pemilik) and kini - q.mulai > q.angka.tunda and kini - (q.ulang or -9) > M.jeda and (q.asal - p).Magnitude < M.dekat + (e.angka.r or 0) then
			q.ulang = kini
			local pucuk = q.asal + V(0, q.angka.tinggi, 0)
			self:nanti(kini + 0.3, function(t: number)
				local s = Sifat.terdekat(self, e, q.asal, M.jari)
				if s then
					self:kenakan(s, e.angka.luka * M.bagian, e.angka.status, t, q, s.x - pucuk.X, s.z - pucuk.Z)
					Sifat.kilat(self, q, { pucuk, tengah(s) }, "menara")
				end
			end)
		end
	end
end

-- Meninggalkan sesuatu di lantai: genangan, kawah, cermin
function Sifat.tinggalkan(self: any, e: any, nama: string?, p: Vector3, kini: number)
	if nama then
		local q = self.medan.batasi(V(p.X, 0, p.Z), 2)
		self:pasang(Racik.anak(nama, e.hasil.elemen), e.pemilik, V(q.X, self.tinggi(q.X, q.Z), q.Z), V(e.arah.X, 0, e.arah.Z), kini)
	end
end

-- Benda lawan yang menahan jurus di titik p. asal = dari mana jurusnya datang, untuk kubah yang dimasuki dari luar.
function Sifat.penahan(self: any, e: any, p: Vector3, asal: Vector3): any?
	for _, q in self.urut do
		local a = q.angka
		if not q.tahan or q == e or q.abadi or self:kawan(q.pemilik, e.pemilik) then
			continue
		end
		local di0 = if a.laju ~= 0 and q.bentuk == "tugu" then self:letak(q, self.kini) else q.asal -- golemnya berjalan
		if p.Y > di0.Y + a.tinggi or p.Y < di0.Y - 3 then
			continue
		end
		if q.bentuk == "tembok" then
			local r = Lintas.ruas("tembok", a, q.asal, q.arah)
			if Lintas.titikRuas(p.X, p.Z, r[1], r[2], r[3], r[4]) < 1.3 then
				return q
			end
		else
			local jari = if a.padat and #a.padat == 1 then a.padat[1][1] / 2 else a.r
			local di = (p.X - di0.X) ^ 2 + (p.Z - di0.Z) ^ 2 < jari * jari
			if di and (q.bentuk ~= "kubah" or (asal.X - q.asal.X) ^ 2 + (asal.Z - q.asal.Z) ^ 2 > jari * jari) then
				return q
			end
		end
	end
	return nil
end

-- Benda berdiri yang terkikis luka; habis = roboh
function Sifat.kikis(self: any, q: any, luka: number, p: Vector3, kini: number)
	q.tahan -= luka
	self:kirim({ j = "tahan", id = q.id, a = p })
	if q.tahan <= 0 then
		q.habis = kini
	end
end

-- Tinju Batu dan sejenisnya: benda lawan yang kena langsung roboh
function Sifat.remuk(self: any, e: any, p: Vector3, jari: number, kini: number)
	for _, q in table.clone(self.urut) do
		if (q.bentuk == "tembok" or q.bentuk == "tugu" or q.bentuk == "kubah") and not q.abadi and q.hasil.elemen[1] ~= "angin" and not self:kawan(q.pemilik, e.pemilik) then
			local r = Lintas.ruas(q.bentuk, q.angka, q.asal, q.arah)
			if Lintas.titikRuas(p.X, p.Z, r[1], r[2], r[3], r[4]) < jari + r[5] then
				self:padam(q, kini, "remuk", q.asal)
			end
		end
	end
end

-- Peluru yang dekat dengan Tembok Magnet atau Badai Pasir lawan. Hasil: true kalau pelurunya habis.
function Sifat.telan(self: any, e: any, p: Vector3, kini: number): boolean
	for _, q in self.urut do
		local a = q.angka
		if (a.magnet or a.telan) and kini > q.mulai + 0.2 and not self:kawan(q.pemilik, e.pemilik) then
			local pq = self:letak(q, kini)
			if (p.X - pq.X) ^ 2 + (p.Z - pq.Z) ^ 2 < (a.magnet or a.r) ^ 2 then
				self:padam(e, kini, "telan", p)
				if a.magnet and #e.hasil.elemen < 3 and (q.simpan or 0) < 4 then
					q.simpan = (q.simpan or 0) + 1
					self:nanti(kini + 0.55, function(t: number)
						q.simpan -= 1
						local dari = pq + V(0, a.tinggi * 0.6, 0)
						local badan = self.pemain[e.pemilik]
						local ke = if badan then badan - dari else -e.arah
						if self.jurus[q.id] and ke.Magnitude > 1 then
							local arah = if e.angka.berat then Lintas.lempar(dari, badan or p, e.angka.laju, e.angka.berat) else ke.Unit
							self:pasang(e.hasil, q.pemilik, dari + ke.Unit * 2, arah, t).dilewat = true
						end
					end)
				end
				return true
			end
		end
	end
	return false
end

-- Tombak Petir, Prisma Kilat: menyusuri garis sekali jalan. Hasil: true kalau bertemu benda berdiri dan jadi combo.
function Sifat.rantai(self: any, e: any, kini: number, temu: (any, any, Vector3, number) -> boolean, buntu: (any, Vector3, number) -> boolean): boolean
	local a = e.angka
	local n, sudut = 1, 0
	if a.cabang then
		n, sudut = a.cabang[1], math.rad(a.cabang[2])
	end
	for i = 1, n do
		local q = (i - (n + 1) / 2) * sudut + math.rad(a.cabang and a.cabang[3] or 0)
		local c, s = math.cos(q), math.sin(q)
		local arah = V(e.arah.X * c - e.arah.Z * s, e.arah.Y, e.arah.X * s + e.arah.Z * c)
		local ujung, kena, titik = nil, nil, { e.asal }
		for d = 1.5, a.jarak, 1.5 do
			local p = e.asal + arah * d
			if (n == 1 or a.keliling) and temu(self, e, p, kini) then
				Sifat.kilat(self, e, { e.asal, p })
				return true
			end
			local dinding = Sifat.penahan(self, e, p, e.asal)
			if dinding then
				Sifat.kikis(self, dinding, a.luka * 2, p, kini)
			end
			for _, x in self.sasaran do
				if self:musuh(e, x) and not e.kena[x.id] and p.Y > x.y - 1 and p.Y < x.y + x.tinggi + 1 and (p.X - x.x) ^ 2 + (p.Z - x.z) ^ 2 < (x.r + a.r) ^ 2 then
					kena = x
					break
				end
			end
			if kena or dinding or buntu(self, p, 0.5) or p.Y < self.tinggi(p.X, p.Z) or select(2, self.medan.batasi(p)) then
				ujung = p
				break
			end
		end
		ujung = ujung or e.asal + arah * a.jarak
		if kena then
			e.kena[kena.id] = kini
			ujung = tengah(kena)
			self:kenakan(kena, a.luka, a.status, kini, e, arah.X, arah.Z)
		end
		table.insert(titik, ujung)
		Sifat.kilat(self, e, titik)
		if kena then
			Sifat.loncat(self, e, ujung, kini)
		elseif a.lewatBenda then
			-- Rantai Petir: tidak kena siapa pun, jadi meloncat dari benda sendiri yang dilewatinya
			local pilih, dekat = nil, a.lewatBenda
			for _, q in self.urut do
				if q ~= e and Racik.berdiri(q.hasil) and self:kawan(q.pemilik, e.pemilik) then
					local pq = self:letak(q, kini)
					local d = Lintas.titikRuas(pq.X, pq.Z, e.asal.X, e.asal.Z, ujung.X, ujung.Z)
					if d < dekat then
						pilih, dekat = pq, d
					end
				end
			end
			if pilih then
				local pucuk = pilih + V(0, 4, 0)
				Sifat.kilat(self, e, { e.asal, pucuk })
				Sifat.loncat(self, e, pucuk, kini)
			end
		end
		Sifat.menara(self, e, ujung, kini)
	end
	return false
end

-- Ledakan kecil beruntun di sekitar titiknya; HP menghitung titik yang sama
function Sifat.rentet(self: any, e: any, kini: number)
	local r = e.angka.rentet
	local hitung = {}
	for i = 1, r[1] do
		self:nanti(e.mulai + (e.angka.tunda or 0) + i * r[2], function(t: number)
			local p = e.asal + Lintas.sebar(e.id, i, e.angka.r)
			for _, s in self.sasaran do
				if self:musuh(e, s) and (hitung[s.id] or 0) < r[5] and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 < (r[4] + s.r) ^ 2 and s.y - p.Y < 9 then
					hitung[s.id] = (hitung[s.id] or 0) + 1
					self:kenakan(s, r[3], e.angka.status, t, e, s.x - p.X, s.z - p.Z)
				end
			end
		end)
	end
end

-- Muncul di bawah kaki lawan sesaat kemudian. Titiknya ditandai dulu, jadi yang bergerak bisa lolos.
function Sifat.susul(self: any, e: any, kini: number)
	local u = e.angka.susul
	local titik, dipilih = {}, {}
	for _ = 1, u[2] do
		local s = Sifat.terdekat(self, e, e.asal, u[1], dipilih)
		if not s then
			break
		end
		dipilih[s.id] = true
		table.insert(titik, V(s.x, self.tinggi(s.x, s.z), s.z))
	end
	if #titik == 0 then
		titik[1] = e.asal
	end
	self:kirim({ j = "titik", id = e.id, h = titik, t = kini + u[3] })
	self:nanti(kini + u[3], function(t: number)
		local sudah = {}
		for _, p in titik do
			for _, s in self.sasaran do
				if self:musuh(e, s) and not sudah[s.id] and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 < (u[4] + s.r) ^ 2 and s.y - p.Y < 6 then
					sudah[s.id] = true
					self:kenakan(s, u[5], e.angka.status, t, e, s.x - p.X, s.z - p.Z)
				end
			end
		end
	end)
end

-- Slash Kilat: kilat menyambar jalur yang baru dilewati sabitnya
function Sifat.jalur(self: any, e: any, kini: number)
	local j = e.angka.jalur
	self:nanti(kini + j[1], function(t: number)
		local a, b = e.asal, self:letak(e, t)
		self:kirim({ j = "jalur", id = e.id, a = a, b = b })
		for _, s in self.sasaran do
			if self:musuh(e, s) and Lintas.titikRuas(s.x, s.z, a.X, a.Z, b.X, b.Z) < j[3] + s.r and s.y - a.Y < 12 then
				self:kenakan(s, j[2], { { "Tersetrum", 0.5 } }, t, e, e.arah.X, e.arah.Z)
			end
		end
	end)
end

-- Yang menyambar lawan terdekat setiap beberapa saat: Badai Petir, Obor Badai, Awan Guntur
function Sifat.sambar(self: any, e: any, p: Vector3, kini: number)
	local s = e.angka.sambar
	if not e.sambarKe then
		e.sambarKe = e.mulai + (e.angka.tunda or 0) + s[1]
	end
	if kini >= e.sambarKe then
		e.sambarKe += s[1]
		local x = Sifat.terdekat(self, e, p, s[3])
		if x then
			self:kenakan(x, s[2], { { "Tersetrum", 0.4 } }, kini, e, x.x - p.X, x.z - p.Z)
			Sifat.kilat(self, e, { p + V(0, (e.angka.tinggi or 8) * (if e.bentuk == "tornado" then 0.55 else 0.92), 0), tengah(x) }, "awan")
		end
	end
end

-- Sangkar Badai: yang ada di dalam saat tertutup, lalu mencoba keluar, tersetrum dan terdorong masuk lagi
function Sifat.kurung(self: any, e: any, kini: number)
	local a, p = e.angka, e.asal
	if not e.dalam then
		e.dalam = {}
		for _, s in self.sasaran do
			if self:musuh(e, s) and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 < a.r * a.r then
				e.dalam[s.id] = 0
			end
		end
	end
	for _, s in self.sasaran do
		local lalu = e.dalam[s.id]
		if lalu and self:musuh(e, s) then
			local dx, dz = p.X - s.x, p.Z - s.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > a.r + 6 then
				e.dalam[s.id] = nil -- sudah lolos
			elseif d > a.r - 1.2 and kini - lalu > 0.9 then
				e.dalam[s.id] = kini
				self:kenakan(s, a.luka / 2, { { "Tersetrum", 0.5 }, { "Terpental", 0.3 } }, kini, e, dx, dz)
			end
		end
	end
end

-- Batu Melayang: satu per satu dilepas ke lawan terdekat
function Sifat.lontar(self: any, e: any, p: Vector3, kini: number)
	local l = e.angka.lontar
	local n = e.lontarKe or 0
	if n < l[1] and kini - e.mulai >= l[2] + n * l[3] then
		local s = Sifat.terdekat(self, e, p, l[4])
		if s then
			e.lontarKe = n + 1
			local dari = p + V(0, 3.4, 0)
			self:pasang(Racik.anak(l[5], e.hasil.elemen), e.pemilik, dari, (tengah(s) - dari).Unit, kini)
			self:kirim({ j = "sisa", id = e.id, n = l[1] - n - 1 })
		end
	end
end

-- Bongkah Salju: yang tersentuh menempel dan ikut terbawa
function Sifat.seret(self: any, e: any, p: Vector3, kini: number)
	local r = Lintas.jari(e.angka, kini - e.mulai)
	e.bawa = e.bawa or {}
	for _, s in self.sasaran do
		if not self:musuh(e, s) then
			e.bawa[s.id] = nil
			continue
		end
		if not e.bawa[s.id] and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 < (r + s.r) ^ 2 and s.y - (p.Y - r) < r * 2 then
			e.bawa[s.id] = true
			self:kenakan(s, e.angka.seret, { { "Lambat", 1.5 }, { "Tertarik", 0.5 } }, kini, e, e.arah.X, e.arah.Z)
		elseif e.bawa[s.id] and s.petarung and kini - (s.seretLagi or 0) > 0.4 then
			s.seretLagi = kini
			self:kenakan(s, 0, { { "Tertarik", 0.5 } }, kini, e, e.arah.X, e.arah.Z)
		end
		if e.bawa[s.id] and not s.petarung then
			-- boneka digeser di sini; petarung digeser HP-nya sendiri lewat status Tertarik
			s.x, s.z, s.tertarik, s.terakhir = p.X + e.arah.X * r * 0.8, p.Z + e.arah.Z * r * 0.8, true, kini
		end
	end
end

return Sifat
