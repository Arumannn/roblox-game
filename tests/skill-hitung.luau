--!nocheck
-- Menghitung beban gambar tiap jurus: potongan, segitiga, partikel, dan lampu paling banyak dalam satu bingkai.
-- Boneka dan api unggun tidak dihitung. Dipakai tes; tabelnya: lune run skill-hitung tabel [bagian ke-] [dari berapa bagian] [saring nama]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local V = roblox.Vector3.new

local Hitung = {}
local DT = 1 / 30
Hitung.BATAS = { potongan = 160, segitiga = 90000, partikel = 420 }

-- satu jurus dipasang langsung di arena, jadi semua wujud bisa dihitung tanpa disusun dulu
function Hitung.jalan(akar, hasil)
	local P = Panggung.baru(akar)
	local q = P:tambahPemain(1, 0, 44, 0)
	for _, s in P.dunia.sasaran do
		s.tembak = math.huge
	end
	P:maju(DT)
	local dasar, tigaDasar = #P.kit.gambar, 0
	for _, g in P.kit.gambar do
		tigaDasar += P.Isi[g[1]].segitiga
	end
	local h = { nama = hasil.nama, kode = hasil.kode, bentuk = hasil.bentuk, potongan = 0, segitiga = 0, partikel = 0, lampu = 0, bingkai = 0, lama = hasil.angka.lama }
	local hidup = {}
	local tuju = P.medan.dunia(0, 14) + V(0, 3, 0)
	P.dunia:lepas(hasil, 1, q.cf.Position, tuju, V(0, 0, -1), P.t)
	local n = math.ceil((math.min(hasil.angka.lama, 8) + 1.2) / DT)
	for i = 1, n do
		P:maju(DT)
		local tiga = 0
		for _, g in P.kit.gambar do
			tiga += P.Isi[g[1]].segitiga
		end
		-- butir yang masih hidup: { sampai bingkai, berapa }
		for _, s in P.kit.semprot do
			table.insert(hidup, { i * DT + P.Partikel[s[1]].umur[2], s[3] })
		end
		for nama, s in P.kit.pancar do
			if not string.find(nama, "boneka") and not string.find(nama, "unggun") then
				table.insert(hidup, { i * DT + P.Partikel[s[1]].umur[2], s[4] * DT })
			end
		end
		local jumlah = 0
		for j = #hidup, 1, -1 do
			if hidup[j][1] <= i * DT then
				table.remove(hidup, j)
			else
				jumlah += hidup[j][2]
			end
		end
		if #P.kit.gambar > dasar then
			h.bingkai += 1
		end
		h.potongan = math.max(h.potongan, #P.kit.gambar - dasar)
		h.segitiga = math.max(h.segitiga, tiga - tigaDasar)
		h.partikel = math.max(h.partikel, math.ceil(jumlah))
		h.lampu = math.max(h.lampu, math.min(3, #P.kit.lampu - 1))
	end
	return h
end

-- semua jurus yang bisa keluar: skill dasar, combo arena tiap wujud, racikan tiap cara
function Hitung.daftar(akar)
	local M = require("./skill-muat").baru(akar)
	local S = M.RS.Skill
	local Data, Racik, Resep = M.butuh(S.Data), M.butuh(S.Racik), M.butuh(S.Resep)
	local daftar = {}
	for _, e in Data.ELEMEN do
		for _, r in Data.PERAN do
			table.insert(daftar, Racik.dasar(Data.kunci(e, r)))
		end
	end
	local urut = {}
	for pasangan in Resep.ARENA do
		table.insert(urut, pasangan)
	end
	table.sort(urut)
	for _, pasangan in urut do
		local a, b = string.match(pasangan, "(%a+)%+(%a+)")
		for _, w in { "sapuan", "ledakan", "terjang", "pusaran" } do
			-- pusaran hanya terjadi kalau yang berdiri memang tornado
			if w ~= "pusaran" or a == "angin" then
				table.insert(daftar, Racik.arena(w, a, b))
			end
		end
	end
	for _, tabel in { Resep.DUA, Resep.TIGA, Resep.BESAR } do
		urut = {}
		for kunci in tabel do
			table.insert(urut, kunci)
		end
		table.sort(urut)
		for _, kunci in urut do
			for _, cara in { "serang", "tahan", "area", "gerak", "bantu" } do
				local h = Racik.tangan(cara, string.split(kunci, "+"))
				if h then
					table.insert(daftar, h)
					if tabel ~= Resep.DUA then
						break -- caranya hanya mengubah angka, bukan gambarnya
					end
				end
			end
		end
	end
	return daftar
end

-- bagian ke-i dari n, supaya bisa dijalankan berdampingan
function Hitung.semua(akar, i, n, saring)
	local hasil = {}
	for k, h in Hitung.daftar(akar) do
		if (k - 1) % (n or 1) == (i or 1) - 1 and (not saring or string.find(h.nama .. h.kode, saring)) then
			table.insert(hasil, Hitung.jalan(akar, h))
		end
	end
	return hasil
end

if process.args[1] == "tabel" then
	for _, h in Hitung.semua("..", tonumber(process.args[2]), tonumber(process.args[3]), process.args[4]) do
		local B = Hitung.BATAS
		local tanda = if h.bingkai == 0 then " KOSONG" elseif h.potongan > B.potongan or h.segitiga > B.segitiga or h.partikel > B.partikel then " BERAT" else ""
		print(string.format("| %s | %s | %d | %d | %d | %d |%s", h.nama, h.kode, h.potongan, h.segitiga, h.partikel, h.lampu, tanda))
	end
end
return Hitung
