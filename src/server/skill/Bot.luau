--!strict
-- Pikiran bot: mau berjalan ke mana, kapan melompat, dan jurus apa. Memakai aturan yang sama dengan pemain lewat Ruang.tekan.
-- Tidak menyentuh Instance, jadi bisa dites di luar Roblox. Badannya digerakkan BotBadan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any

local Bot = {}
Bot.__index = Bot

-- sengaja tidak sempurna supaya enak dilawan
local PIKIR = 0.25 -- detik antar keputusan gerak
local JEDA = { 1.6, 3.4 } -- detik antar jurus
local MELESET = { 1, 5 } -- stud
local HINDAR = 0.55 -- peluang menyadari jurus yang datang
local DEKAT, JAUH = 24, 58 -- jarak yang disukai
local TERBANG = "angin:gerak" -- belum bisa dikendalikan bot
local KABUR = 4 -- bidikan meleset sekian kali lipat saat pandangannya tertutup uap

function Bot.baru(id: number, benih: number): any
	return setmetatable({ id = id, acak = Random.new(benih), pikir = 0, jurus = 0, putar = 1, arah = Vector3.zero, lompat = false, lihat = {} :: { [number]: boolean }, rencana = nil :: any }, Bot)
end

local function datar(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function satuan(v: Vector3): Vector3
	return if v.Magnitude > 1e-3 then v.Unit else Vector3.zero
end

function Bot.lawan(self: any, ruang: any): (any, Vector3?)
	local saya = ruang.dunia.pemain[self.id]
	local tim = ruang.dunia.tim[self.id]
	local pilih, letak, dekat = nil, nil, math.huge
	for _, s in ruang.dunia.sasaran do
		local p = ruang.dunia.pemain[s.id]
		if s.petarung and not s.jatuh and p and saya and ruang.dunia.tim[s.id] ~= tim then
			local d = (p - saya).Magnitude
			if d < dekat then
				pilih, letak, dekat = s, p, d
			end
		end
	end
	return pilih, letak
end

-- Jurus lawan yang sedang menuju ke sini
local function ancaman(self: any, ruang: any, saya: Vector3, kini: number): any
	for _, e in ruang.dunia.urut do
		if Data.BERGERAK[e.bentuk] and e.bentuk ~= "terjang" and not e.abadi and ruang.dunia.tim[e.pemilik] ~= ruang.dunia.tim[self.id] then
			local ke = datar(saya - ruang.dunia:letak(e, kini))
			local d = ke.Magnitude
			local r = (e.angka.lebar or (e.angka.r or 1) * 2) / 2 + 3
			local maju = ke:Dot(datar(e.arah).Unit)
			if d < 40 and maju > 0 and math.sqrt(math.max(0, d * d - maju * maju)) < r then
				if self.lihat[e.id] == nil then
					self.lihat[e.id] = self.acak:NextNumber() < HINDAR
				end
				if self.lihat[e.id] then
					return e, ke
				end
			end
		end
	end
	return nil
end

-- Arah yang aman: menjauh dari batas dan pelindung di depannya
local function amankan(ruang: any, p: Vector3, arah: Vector3): Vector3
	local m = ruang.medan
	local keTengah = datar(m.asal - p)
	if keTengah.Magnitude > m.radius - 14 then
		arah = satuan(arah + satuan(keTengah) * 1.6)
	end
	for _, h in m.penghalang() do
		local ke = Vector3.new(h[1] - p.X, 0, h[2] - p.Z)
		if ke.Magnitude < h[3] + 6 and ke:Dot(arah) > 0 then
			-- menyusuri pinggirnya, ke sisi yang searah
			local samping = Vector3.new(-ke.Z, 0, ke.X).Unit
			arah = satuan(samping * (if samping:Dot(arah) >= 0 then 1 else -1) - satuan(ke) * 0.3)
		end
	end
	return arah
end

local function siap(anggota: any, elemen: string, kini: number): boolean
	return (anggota.cast.siap[elemen] or 0) <= kini
end

-- Dinding es menahan badan: menyusuri dindingnya, bukan menembus
local function tahanDinding(ruang: any, p: Vector3, arah: Vector3): Vector3
	for _, e in ruang.dunia.urut do
		if e.bentuk == "tembok" and table.find(e.hasil.elemen, "es") then
			local depan = datar(e.arah).Unit
			local sisi = Vector3.new(-depan.Z, 0, depan.X)
			local ke = datar(p - e.asal)
			local jauh, masuk = ke:Dot(depan), arah:Dot(depan)
			if math.abs(ke:Dot(sisi)) < e.angka.lebar / 2 + 1.5 and math.abs(jauh) < 3.2 and jauh * masuk < 0 then
				arah = satuan(sisi * (if arah:Dot(sisi) >= 0 then 1 else -1))
			end
		end
	end
	return arah
end

-- Jurus berikutnya: daftar { elemen, peran, tunggu } yang ditekan berurutan
local function pilihJurus(self: any, anggota: any, jarak: number, darah: number, kini: number): { any }?
	local a = self.acak
	local function bisa(...: string): boolean
		for _, e in { ... } do
			if not siap(anggota, e, kini) then
				return false
			end
		end
		return true
	end
	local v = a:NextNumber()
	-- combo: tembok lalu tebas, tornado lalu tombak, atau campuran di tangan
	if v < 0.12 and jarak > 18 and bisa("api", "angin") then
		return { { "api", "tahan", 0, 10 }, { "angin", "serang", 0.8 } }
	elseif v < 0.19 and jarak < 60 and bisa("angin", "es") then
		return { { "angin", "area", 0 }, { "es", "serang", 0.8 } }
	elseif v < 0.26 and jarak > 14 and jarak < 62 and bisa("es", "api") then
		-- dindingnya dilelehkan jadi Air Bah
		return { { "es", "tahan", 0, 9 }, { "api", "serang", 0.8 } }
	elseif v < 0.31 and jarak < 44 and bisa("es", "angin") then
		return { { "es", "tahan", 0, 9 }, { "angin", "serang", 0.8 } }
	elseif v < 0.37 and bisa("api", "angin") then
		return { { "api", "serang", 0 }, { "angin", "serang", 0.7 } }
	elseif v < 0.42 and jarak < 44 and bisa("es", "angin") then
		return { { "angin", "serang", 0 }, { "es", "silang", 0.7 } }
	elseif v < 0.47 and bisa("api", "es") then
		return { { "api", "serang", 0 }, { "es", "serang", 0.7 } }
	elseif v < 0.50 and bisa("api", "angin", "es") then
		return { { "api", "serang", 0 }, { "angin", "serang", 0.6 }, { "es", "serang", 0.7 } }
	end
	local pilihan: { any } = {}
	local function tambah(elemen: string, peran: string, bobot: number)
		if bisa(elemen) and elemen .. ":" .. peran ~= TERBANG then
			table.insert(pilihan, { { elemen, peran, 0 }, bobot })
		end
	end
	tambah("api", "serang", 3)
	tambah("es", "serang", 3)
	tambah("angin", "serang", if jarak < 88 then 3 else 0)
	tambah("api", "area", if jarak < 78 then 1.5 else 0)
	tambah("es", "area", if jarak < 78 then 1.5 else 0)
	tambah("angin", "area", if jarak < 60 then 1.2 else 0)
	tambah("es", "tahan", if darah < 45 then 1.5 else 0.3)
	tambah("angin", "tahan", if darah < 45 then 1 else 0.3)
	tambah("api", "gerak", if jarak < 48 then 0.8 else 0)
	tambah("es", "gerak", if jarak > 70 then 1.5 else 0.4)
	tambah("api", "silang", if jarak < 25 then 4 else 0)
	tambah("es", "silang", if jarak < 19 then 4 else 0)
	tambah("angin", "silang", if jarak < 50 then 2 else 0)
	tambah("api", "puncak", if jarak < 78 then 1.5 else 0)
	tambah("es", "puncak", if jarak < 64 then 2 else 0)
	tambah("angin", "puncak", if jarak < 30 then 0.6 else 0)
	local jumlah = 0
	for _, q in pilihan do
		jumlah += q[2]
	end
	local u = a:NextNumber() * jumlah
	for _, q in pilihan do
		u -= q[2]
		if u <= 0 and q[2] > 0 then
			return { q[1] }
		end
	end
	return nil
end

-- Dipanggil tiap langkah server. Mengisi self.arah (nol = diam) dan self.lompat.
function Bot.langkah(self: any, ruang: any, kini: number)
	local anggota = ruang.anggota[self.id]
	local saya = ruang.dunia.pemain[self.id]
	local diri = ruang.dunia:cari(self.id)
	self.lompat = false
	if not anggota or not saya or not diri or diri.jatuh or (ruang.laga and not ruang.laga:bolehMeracik()) then
		self.arah, self.rencana = Vector3.zero, nil
		self.jurus = math.max(self.jurus, kini + 0.8)
		return
	end
	local lawan, letak = self:lawan(ruang)
	if not lawan or not letak then
		self.arah = Vector3.zero
		return
	end
	local ke = datar(letak - saya)
	local jarak = ke.Magnitude

	if kini >= self.pikir then
		self.pikir = kini + PIKIR
		if self.acak:NextNumber() < 0.12 then
			self.putar = -self.putar
		end
		local bahaya, dari = ancaman(self, ruang, saya, kini)
		local samping = Vector3.new(-ke.Z, 0, ke.X)
		if bahaya then
			-- minggir ke sisi terdekat dari jalur jurusnya; slash lebar lebih baik dilompati
			local d = datar(bahaya.arah).Unit
			local s = Vector3.new(-d.Z, 0, d.X)
			self.arah = s * (if s:Dot(dari) >= 0 then 1 else -1)
			self.lompat = (bahaya.bentuk == "slash" or bahaya.bentuk == "gelombang") and dari.Magnitude < 22
		else
			local maju = if jarak > JAUH then 1 elseif jarak < DEKAT then -1 else 0.1
			self.arah = satuan(satuan(ke) * maju + satuan(samping) * self.putar * 0.8)
			self.lompat = self.acak:NextNumber() < 0.03
		end
		-- tersangkut di pinggir panggung atau batu: lompat dan putar balik
		if self.arah.Magnitude > 0 and self.dulu and datar(saya - self.dulu).Magnitude < 0.6 and not diri.status.Beku then
			self.macet = (self.macet or 0) + 1
			if self.macet >= 3 then
				self.macet, self.putar, self.lompat = 0, -self.putar, true
				self.arah = satuan(datar(ruang.medan.asal - saya))
			end
		else
			self.macet = 0
		end
		self.dulu = saya
		self.arah = amankan(ruang, saya, self.arah)
	end
	self.arah = tahanDinding(ruang, saya, self.arah)

	-- bidikannya ikut lawan, meleset sedikit
	local m = self.meleset or Vector3.zero
	anggota.tuju = letak + m
	if self.rencana then
		local r = self.rencana
		local q = r[1]
		if kini >= r.kapan then
			local tuju = letak + m
			if q[4] then
				tuju = saya + satuan(ke) * q[4] -- tembok dipasang di depan sendiri, supaya bisa ditebas
			end
			ruang:tekan(self.id, q[1], q[2], tuju, kini)
			table.remove(r, 1)
			if #r == 0 then
				self.rencana = nil
				self.jurus = kini + self.acak:NextNumber(JEDA[1], JEDA[2])
			else
				r.kapan = kini + r[1][3]
			end
		end
	elseif kini >= self.jurus then
		self.meleset = self.acak:NextUnitVector() * self.acak:NextNumber(MELESET[1], MELESET[2]) * (if diri.status.Kabur and diri.status.Kabur.sampai > kini then KABUR else 1) * Vector3.new(1, 0.2, 1)
		local r: any = pilihJurus(self, anggota, jarak, diri.darah, kini)
		if r then
			r.kapan = kini
			self.rencana = r
		else
			self.jurus = kini + 0.5
		end
	end
end

return Bot
