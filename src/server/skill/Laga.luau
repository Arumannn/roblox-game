--!strict
-- Satu pertandingan: hitung mundur, ronde, skor, hasil. Tidak menyentuh Instance, jadi bisa dites di luar Roblox.
-- Menang ronde = semua lawan tumbang, atau sisa darah lebih banyak saat waktu habis. Dua ronde duluan menang.
local Laga = {}
Laga.__index = Laga

Laga.SIAP = 3 -- detik hitung mundur
Laga.RONDE = 90
Laga.JEDA = 3 -- detik memperlihatkan pemenang ronde
Laga.MENANG = 2
Laga.MAKS_RONDE = 5 -- ronde seri tidak memberi angka, jadi pertandingannya tetap harus ada ujungnya

export type Sisi = { A: { number }, B: { number } }

-- mulaiRonde(ronde) dipanggil tiap ronde akan mulai, untuk menaruh semua orang di tempatnya
function Laga.baru(ruang: any, sisi: Sisi, nama: { [number]: string }, mulaiRonde: (number) -> (), kini: number): any
	local self = setmetatable({ ruang = ruang, sisi = sisi, nama = nama, mulaiRonde = mulaiRonde, fase = "siap", sampai = 0, ronde = 0, skor = { A = 0, B = 0 }, menang = nil :: string? }, Laga)
	ruang.laga = self
	self:ulang(kini)
	return self
end

function Laga.kabar(self: any): any
	local tim = {}
	for t, daftar in self.sisi do
		tim[t] = {}
		for i, id in daftar do
			tim[t][i] = { s = id, n = self.nama[id] or "Bot" }
		end
	end
	return { j = "laga", f = self.fase, r = self.ronde, u = self.sampai, l = Laga.RONDE, a = self.skor.A, b = self.skor.B, m = self.menang, tim = tim }
end

local function ganti(self: any, fase: string, sampai: number)
	self.fase, self.sampai = fase, sampai
	self.ruang.dunia:kirim(self:kabar())
end

local function siapkanRonde(self: any, kini: number)
	self.ronde += 1
	self.menang = nil
	local dunia = self.ruang.dunia
	dunia:bersihkan(kini)
	for _, daftar in self.sisi do
		for _, id in daftar do
			self.ruang:segarkan(id)
		end
	end
	self.mulaiRonde(self.ronde)
	ganti(self, "siap", kini + Laga.SIAP)
end

function Laga.ulang(self: any, kini: number)
	self.ronde, self.skor = 0, { A = 0, B = 0 }
	siapkanRonde(self, kini)
end

function Laga.bolehMeracik(self: any): boolean
	return self.fase == "main"
end

-- jumlah yang masih berdiri dan sisa darah satu tim
local function sisa(self: any, tim: string): (number, number)
	local berdiri, darah = 0, 0
	for _, id in self.sisi[tim] do
		local s = self.ruang.dunia:cari(id)
		if s and not s.jatuh then
			berdiri += 1
			darah += s.darah
		end
	end
	return berdiri, darah
end

local function tutupRonde(self: any, menang: string, kini: number)
	self.menang = menang
	if self.skor[menang] then
		self.skor[menang] += 1
	end
	for _, daftar in self.sisi do
		for _, id in daftar do
			self.ruang:batal(id)
		end
	end
	ganti(self, "jeda", kini + Laga.JEDA)
end

function Laga.langkah(self: any, kini: number)
	if self.fase == "siap" then
		if kini >= self.sampai then
			ganti(self, "main", kini + Laga.RONDE)
		end
	elseif self.fase == "main" then
		local na, da = sisa(self, "A")
		local nb, db = sisa(self, "B")
		if na == 0 or nb == 0 then
			tutupRonde(self, if na == nb then "seri" elseif na > 0 then "A" else "B", kini)
		elseif kini >= self.sampai then
			tutupRonde(self, if math.abs(da - db) < 0.05 then "seri" elseif da > db then "A" else "B", kini)
		end
	elseif self.fase == "jeda" and kini >= self.sampai then
		local a, b = self.skor.A, self.skor.B
		if a >= Laga.MENANG or b >= Laga.MENANG or self.ronde >= Laga.MAKS_RONDE then
			self.menang = if a == b then "seri" elseif a > b then "A" else "B"
			ganti(self, "selesai", kini)
		else
			siapkanRonde(self, kini)
		end
	end
end

-- Pemain keluar di tengah pertandingan. Kalau timnya habis, lawannya langsung menang.
function Laga.keluar(self: any, id: number, kini: number)
	for tim, daftar in self.sisi do
		local i = table.find(daftar, id)
		if i then
			table.remove(daftar, i)
			if #daftar == 0 and self.fase ~= "selesai" then
				self.menang = if tim == "A" then "B" else "A"
				ganti(self, "selesai", kini)
			end
			return
		end
	end
end

return Laga
