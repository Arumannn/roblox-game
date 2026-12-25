--!strict
-- Satu ruang bertarung: arenanya, dunia skillnya, dan siapa saja di dalamnya. Tidak menyentuh Instance, jadi bisa dites di luar Roblox.
-- Tiap ruang punya kabar sendiri, jadi pertandingan yang berjalan bersamaan tidak saling mengganggu.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Medan = require(bersama:WaitForChild("Medan")) :: any
local Cast = require(script.Parent.Cast) :: any
local Dunia = require(script.Parent.Dunia) :: any

local Ruang = {}
Ruang.__index = Ruang

-- letak & hadap diisi tiap langkah dari badan aslinya; nil berarti badannya sedang tidak ada
export type Anggota = { id: number, tim: string, cast: any, tuju: Vector3?, letak: Vector3?, hadap: Vector3?, bot: any? }

function Ruang.baru(nomor: number, nama: string, latihan: boolean): any
	local medan = Medan.baru(nama, Skill.ASAL + Vector3.new(nomor * Skill.JARAK_RUANG, 0, 0))
	local dunia = Dunia.baru(medan)
	local self = setmetatable({
		nomor = nomor, nama = nama, latihan = latihan, medan = medan, dunia = dunia,
		anggota = {} :: { [number]: Anggota }, letakLama = {} :: { [number]: Vector3 }, laga = nil :: any,
	}, Ruang)
	if latihan then
		for _, b in Medan.BONEKA do
			local p = medan.dunia(b.x, b.z)
			local jalan = nil
			if b.jalan then
				local a, z = medan.dunia(b.jalan[1], b.jalan[2]), medan.dunia(b.jalan[3], b.jalan[4])
				jalan = { a.X, a.Z, z.X, z.Z }
			end
			dunia:tambahSasaran({ id = b.id, jenis = b.jenis, x = p.X, z = p.Z, r = Medan.R_BONEKA * b.skala, tinggi = Medan.T_BONEKA * b.skala, darah = b.darah, jalan = jalan })
		end
		local p = medan.dunia(Medan.UNGGUN.x, Medan.UNGGUN.z)
		dunia:bendaDunia("api", p.X, p.Z, Medan.UNGGUN.r)
	end
	return self
end

function Ruang.masuk(self: any, id: number, tim: string): Anggota
	local a: Anggota = { id = id, tim = tim, cast = Cast.baru() }
	self.anggota[id] = a
	local s = self.dunia:tambahPetarung(id, tim, self.latihan)
	self.dunia:kirim({ j = "petarung", s = id, tim = tim, h = s.darah })
	return a
end

function Ruang.keluar(self: any, id: number, kini: number)
	if not self.anggota[id] then
		return
	end
	self:batal(id)
	self.anggota[id] = nil
	self.dunia:buangPetarung(id, kini)
	self.dunia:kirim({ j = "pergi", s = id })
end

-- Darah penuh, isi ulang kosong, dan tidak sedang meracik: untuk awal ronde
function Ruang.segarkan(self: any, id: number)
	self:batal(id)
	local a, s = self.anggota[id], self.dunia:cari(id)
	if a and s then
		a.cast = Cast.baru()
		self.dunia:segar(s)
	end
end

function Ruang.batal(self: any, id: number)
	local a = self.anggota[id]
	if a and a.cast.racik then
		a.cast:batal()
		self.dunia:kirim({ j = "batal", p = id })
	end
end

-- Hasil: nil kalau diterima, atau kabar penolakan untuk pemainnya sendiri.
function Ruang.tekan(self: any, id: number, elemen: string, peran: string, tuju: Vector3, kini: number): any?
	local a = self.anggota[id]
	if not a then
		return nil
	end
	a.tuju = tuju
	if self.laga and not self.laga:bolehMeracik() then
		return { j = "tolak", e = elemen, s = "belum mulai" }
	end
	if not self.dunia:bisaMeracik(id, kini) then
		return { j = "tolak", e = elemen, s = "tidak bisa" }
	end
	local jadi, alasan = a.cast:tekan(elemen, peran, kini)
	if not jadi then
		return { j = "tolak", e = elemen, s = alasan, u = a.cast.siap[elemen] }
	end
	local r = a.cast.racik
	self.dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar })
	return nil
end

function Ruang.tahan(self: any, id: number, kini: number)
	local a = self.anggota[id]
	if a and a.cast:tahan(kini) then
		local r = a.cast.racik
		self.dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar, lanjut = true })
	end
end

function Ruang.langkah(self: any, dt: number, kini: number)
	local dunia = self.dunia
	for id, a in self.anggota do
		dunia.pemain[id] = a.letak
		if not a.letak then
			continue
		end
		if a.bot then
			a.bot:langkah(self, kini)
		end
		if a.cast.racik and not dunia:bisaMeracik(id, kini) then
			self:batal(id) -- beku atau tumbang memutus racikan
		end
		local diri = dunia:cari(id)
		if a.cast.racik and diri and diri.putus and diri.putus >= a.cast.racik.mulai then
			self:batal(id) -- tersetrum saat menyusun mantra
			dunia:kirim({ j = "putus", s = id })
		end
		local isi = a.cast.racik
		local hasil = a.cast:maju(kini)
		if hasil then
			local siap = {}
			for _, e in isi.elemen do
				siap[e] = a.cast.siap[e]
			end
			local hadap = a.hadap or Vector3.new(0, 0, -1)
			dunia:kirim({ j = "lepas", p = id, k = hasil.kode, siap = siap })
			local r = a.cast.racik
			if r then
				-- skill yang menunggu giliran mulai diracik
				dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar })
			end
			dunia:lepas(hasil, id, a.letak, a.tuju or (a.letak + hadap * 30), hadap, kini)
		end
	end
	dunia:maju(dt, kini)
	-- Cakar Kilat dan sejenisnya: isi ulang satu elemen dipercepat
	for _, q in dunia.percepat do
		local a = self.anggota[q[1]]
		local siap = a and a.cast.siap[q[2]]
		if a and siap and siap > kini then
			a.cast.siap[q[2]] = math.max(kini, siap - q[3])
			dunia:kirim({ j = "siap", s = q[1], e = q[2], u = a.cast.siap[q[2]] })
		end
	end
	table.clear(dunia.percepat)
	if self.laga then
		self.laga:langkah(kini)
	end
end

-- Boneka yang bergeser sejak kiriman terakhir, sebagai (nomor, x, z). HP menghaluskan geraknya sendiri.
function Ruang.goyang(self: any): { Vector3 }
	local isi = {}
	for _, s in self.dunia.sasaran do
		if not s.petarung then
			local p = Vector3.new(s.x, 0, s.z)
			if not self.letakLama[s.id] or (self.letakLama[s.id] - p).Magnitude > 0.05 then
				self.letakLama[s.id] = p
				table.insert(isi, Vector3.new(s.id, s.x, s.z))
			end
		end
	end
	return isi
end

-- Semua yang perlu diketahui HP yang baru masuk
function Ruang.potret(self: any): { any }
	local k = { { j = "ruang", n = self.nama, r = self.nomor, a = self.medan.asal, latihan = self.latihan } :: any }
	table.move(self.dunia:potret(), 1, 1000, 2, k)
	if self.laga then
		table.insert(k, self.laga:kabar())
	end
	return k
end

return Ruang
