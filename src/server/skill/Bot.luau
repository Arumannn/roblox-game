--!strict
-- Pikiran bot: mau berjalan ke mana, kapan melompat, dan jurus apa. Memakai aturan yang sama dengan pemain lewat Ruang.tekan.
-- Tidak menyentuh Instance, jadi bisa dites di luar Roblox. Badannya digerakkan BotBadan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Resep = require(bersama:WaitForChild("Resep")) :: any

local Bot = {}
Bot.__index = Bot

-- sengaja tidak sempurna supaya enak dilawan
local PIKIR = 0.25 -- detik antar keputusan gerak
local JEDA = { 1.6, 3.4 } -- detik antar jurus
local MELESET = { 1, 5 } -- stud
local HINDAR = 0.55 -- peluang menyadari jurus yang datang
local DEKAT, JAUH = 24, 58 -- jarak yang disukai
local TERBANG = "angin:gerak" -- belum bisa dikendalikan bot
local TERTIPU = 0.75 -- peluang mengira patung pengecoh sebagai lawannya
local KABUR = 4 -- bidikan meleset sekian kali lipat saat pandangannya tertutup uap

-- Enam simbol seperti pemain: tiga yang pasti berguna, sisanya diacak supaya tiap bot terasa lain
local function pilihBekal(acak: any): { string }
	local bawa, sisa = { "serang", "tahan", "area" }, {}
	for _, peran in Data.PERAN do
		if not table.find(bawa, peran) and peran ~= Data.BINTANG then
			table.insert(sisa, peran)
		end
	end
	while #bawa < Data.BEKAL do
		table.insert(bawa, table.remove(sisa, acak:NextInteger(1, #sisa)) :: string)
	end
	return bawa
end

function Bot.baru(id: number, benih: number): any
	return setmetatable({ id = id, acak = Random.new(benih), bawa = pilihBekal(Random.new(benih + 7)), pikir = 0, jurus = 0, putar = 1, arah = Vector3.zero, lompat = false, lihat = {} :: { [number]: boolean }, rencana = nil :: any }, Bot)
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
	for _, e in if pilih then ruang.dunia.urut else {} do
		if e.angka.umpan and e.pemilik == pilih.id then
			if self.lihat[e.id] == nil then
				self.lihat[e.id] = self.acak:NextNumber() < TERTIPU
			end
			if self.lihat[e.id] then
				letak = e.asal + Vector3.new(0, 3, 0)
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

-- Dinding es dan batu menahan badan: menyusuri dindingnya, bukan menembus
local function tahanDinding(ruang: any, p: Vector3, arah: Vector3): Vector3
	for _, e in ruang.dunia.urut do
		local padat = e.angka.padat
		if padat and padat[1][7] then
			continue -- batu melayang bisa dilewati di bawahnya
		end
		if padat or (e.bentuk == "tembok" and table.find(e.hasil.elemen, "es")) then
			local depan = datar(e.arah)
			depan = if depan.Magnitude > 0.01 then depan.Unit else Vector3.zAxis
			local sisi = Vector3.new(-depan.Z, 0, depan.X)
			local ke = datar(p - e.asal)
			local lebar, tebal = if padat then padat[1][1] else e.angka.lebar, if padat then padat[1][3] else 2
			local jauh, masuk = ke:Dot(depan), arah:Dot(depan)
			if math.abs(ke:Dot(sisi)) < lebar / 2 + 1.5 and math.abs(jauh) < tebal / 2 + 2.2 and jauh * masuk < 0 then
				arah = satuan(sisi * (if arah:Dot(sisi) >= 0 then 1 else -1))
			end
		end
	end
	return arah
end

-- Seberapa ingin memakai satu skill pada jarak ini. Dihitung dari angkanya, jadi skill baru langsung bisa dipakai bot.
local function minat(s: any, jarak: number, darah: number): number
	local luka = s.nilai or s.luka
	local jangkau = s.jarak + (s.r or 0) * 0.5
	local keluarga = Data.KELUARGA[s.peran]
	if s.bentuk == "terjang" then
		return if s.bebas then 0 elseif luka > 0 then (if jarak < s.jarak + 6 then 0.8 else 0) else (if jarak > 70 then 1.2 else 0.3)
	elseif s.panggil then
		return if jarak < 34 then 1.6 else 0.2
	elseif s.umpan or s.peti or (s.jarak < 35 and (keluarga == "tahan" or s.bentuk == "badan" or s.bentuk == "kubah")) then
		return if darah < 45 then 1.3 else 0.3
	elseif s.dorongNaik or (luka == 0 and not s.tanda and not s.hampa) then
		return 0.25
	elseif jarak > jangkau then
		return 0
	elseif s.bentuk == "kipas" then
		return 3.5
	elseif keluarga == "serang" then
		return 3
	end
	return if s.jarak < 34 then 2.4 else 1.5
end

-- Jurus berikutnya: daftar { elemen, peran, tunggu } yang ditekan berurutan
local function pilihJurus(self: any, anggota: any, jarak: number, darah: number, kini: number, gema: number): { any }?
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
	local E = Data.ELEMEN
	local e1, e2, e3 = E[a:NextInteger(1, #E)], E[a:NextInteger(1, #E)], E[a:NextInteger(1, #E)]
	-- Gemanya cukup: kadang disimpan, kadang dilepas jadi mantra Bintang atau campuran empat elemen
	if gema >= Data.ATURAN.GEMA.perlu.bintang and a:NextNumber() < 0.45 then
		if a:NextNumber() < 0.6 then
			if bisa(e1) and jarak < 70 then
				return { { e1, Data.BINTANG, 0 } }
			end
		else
			local lewat = a:NextInteger(1, #E)
			local urut = {}
			for i, e in E do
				if i ~= lewat and bisa(e) then
					table.insert(urut, { e, "serang", if #urut == 0 then 0 else 0.55 })
				end
			end
			if #urut == 4 and jarak > 16 then
				return urut
			end
		end
	end
	if e1 ~= e2 and bisa(e1, e2) then
		if v < 0.28 and jarak > 14 and jarak < 66 and Resep.ARENA[e1 .. "+" .. e2] then
			-- pasang sesuatu yang berdiri, lalu hantam dengan elemen lain
			local berdiri = Data.SKILL[Data.kunci(e1, "tahan")]
			if berdiri.bentuk == "tembok" and berdiri.lama > 1.5 then
				return { { e1, "tahan", 0, 10 }, { e2, "serang", 0.8 } }
			elseif jarak < 60 and Data.SKILL[Data.kunci(e1, "area")].lama > 3 then
				return { { e1, "area", 0 }, { e2, "serang", 0.8 } }
			end
		elseif v < 0.52 then
			-- campuran di tangan; simbol terakhir menentukan wujudnya
			local peran = if jarak < 60 then self.bawa[a:NextInteger(1, Data.BEKAL)] else "serang"
			return { { e1, "serang", 0 }, { e2, peran, 0.7 } }
		elseif v < 0.57 and e3 ~= e1 and e3 ~= e2 and bisa(e3) then
			local urut = { e1, e2, e3 }
			table.sort(urut)
			if Resep.TIGA[table.concat(urut, "+")] then
				return { { e1, "serang", 0 }, { e2, "serang", 0.6 }, { e3, self.bawa[a:NextInteger(1, Data.BEKAL)], 0.7 } }
			end
		end
	end
	local pilihan: { any } = {}
	for _, elemen in E do
		if bisa(elemen) then
			for _, peran in self.bawa do
				local kunci = Data.kunci(elemen, peran)
				if kunci ~= TERBANG then
					table.insert(pilihan, { { elemen, peran, 0 }, minat(Data.SKILL[kunci], jarak, darah) })
				end
			end
		end
	end
	local jumlah = 0
	for _, q in pilihan do
		jumlah += q[2]
	end
	local u = a:NextNumber() * jumlah
	for _, q in pilihan do
		u -= q[2]
		if u <= 0 and q[2] > 0 then
			local s = Data.SKILL[Data.kunci(q[1][1], q[1][2])]
			if s.tendang then
				-- batunya dipasang, lalu ditendang satu per satu
				return { q[1], { q[1][1], q[1][2], 0.9 }, { q[1][1], q[1][2], 0.6 }, { q[1][1], q[1][2], 0.6 } }
			end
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
		local r: any = pilihJurus(self, anggota, jarak, diri.darah, kini, ruang.dunia.gema[self.id] or 0)
		if r then
			r.kapan = kini
			self.rencana = r
		else
			self.jurus = kini + 0.5
		end
	end
end

return Bot
