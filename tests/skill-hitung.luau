--!nocheck
-- Menghitung beban gambar tiap skill: potongan, segitiga, partikel, dan lampu paling banyak dalam satu bingkai.
-- Boneka dan api unggun tidak dihitung. Dipakai tes; tabelnya dicetak dengan: lune run skill-hitung
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")

local Hitung = {}
local DT = 1 / 30

-- kunci: { { elemen, peran }, ... } ditekan berurutan dalam satu racikan
function Hitung.jalan(akar, kunci)
	local P = Panggung.baru(akar)
	P:tambahPemain(1, 0, 44, 0)
	for _, s in P.dunia.sasaran do
		s.tembak = math.huge
	end
	P:maju(DT)
	local dasar = #P.kit.gambar
	local tigaDasar = 0
	for _, g in P.kit.gambar do
		tigaDasar += P.Isi[g[1]].segitiga
	end
	local h = { potongan = 0, segitiga = 0, partikel = 0, laju = 0, lampu = 0, pemancar = 0 }
	local hidup = {}
	local tuju = P.medan.dunia(0, 20) + roblox.Vector3.new(0, 3, 0)
	for i = 1, 30 * 9 do
		local t = i * DT
		for k, q in kunci do
			if not q.sudah and t >= 0.1 + (k - 1) * 0.4 then
				q.sudah = true
				P:tekan(1, q[1], q[2], tuju)
			end
		end
		P:maju(DT)
		local tiga, laju, pemancar = 0, 0, 0
		for _, g in P.kit.gambar do
			tiga += P.Isi[g[1]].segitiga
		end
		-- butir yang masih hidup: { sampai kapan, berapa }
		for _, s in P.kit.semprot do
			table.insert(hidup, { t + P.Partikel[s[1]].umur[2], s[3] })
		end
		for nama, s in P.kit.pancar do
			if not string.find(nama, "boneka") and not string.find(nama, "unggun") then
				laju += s[4]
				pemancar += 1
				table.insert(hidup, { t + P.Partikel[s[1]].umur[2], s[4] * DT })
			end
		end
		local n = 0
		for j = #hidup, 1, -1 do
			if hidup[j][1] <= t then
				table.remove(hidup, j)
			else
				n += hidup[j][2]
			end
		end
		h.potongan = math.max(h.potongan, #P.kit.gambar - dasar)
		h.segitiga = math.max(h.segitiga, tiga - tigaDasar)
		h.partikel = math.max(h.partikel, math.ceil(n))
		h.laju = math.max(h.laju, math.ceil(laju))
		h.pemancar = math.max(h.pemancar, pemancar)
		h.lampu = math.max(h.lampu, math.min(3, #P.kit.lampu - 1))
	end
	h.nama = P.lahirTerakhir and P.lahirTerakhir.nama or "?"
	return h
end

Hitung.PASANG = {
	-- di arena: yang pertama berdiri, yang kedua mengenainya
	{ "api", "tahan", "angin", "serang" }, { "api", "tahan", "es", "area" }, { "angin", "area", "api", "serang" }, { "angin", "area", "es", "serang" }, { "es", "tahan", "api", "serang" }, { "es", "tahan", "angin", "serang" },
	-- di tangan: simbol terakhir menentukan wujudnya
	{ "api", "serang", "angin", "serang" }, { "api", "serang", "angin", "tahan" }, { "api", "serang", "angin", "area" }, { "api", "serang", "angin", "gerak" },
	{ "api", "serang", "es", "serang" }, { "api", "serang", "es", "tahan" }, { "api", "serang", "es", "area" }, { "api", "serang", "es", "gerak" },
	{ "angin", "serang", "es", "serang" }, { "angin", "serang", "es", "tahan" }, { "angin", "serang", "es", "area" }, { "angin", "serang", "es", "gerak" },
}
local function semua(akar)
	local daftar = {}
	local P = Panggung.baru(akar)
	for _, e in P.Data.ELEMEN do
		for _, r in P.Data.PERAN do
			table.insert(daftar, Hitung.jalan(akar, { { e, r } }))
		end
	end
	for _, k in Hitung.PASANG do
		table.insert(daftar, Hitung.jalan(akar, { { k[1], k[2] }, { k[3], k[4] } }))
	end
	table.insert(daftar, Hitung.jalan(akar, { { "api", "serang" }, { "angin", "serang" }, { "es", "serang" } }))
	return daftar
end
Hitung.semua = semua

if process.args[1] == "tabel" then
	print("| Skill | Potongan | Segitiga | Partikel hidup | Partikel per detik | Lampu |\n|---|---|---|---|---|---|")
	for _, h in semua("..") do
		print(string.format("| %s | %d | %d | %d | %d | %d |", h.nama, h.potongan, h.segitiga, h.partikel, h.laju, h.lampu))
	end
end
return Hitung
