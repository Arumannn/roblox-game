--!nocheck
-- Beban saat ramai: empat petarung melepas jurus besar hampir bersamaan di satu arena. lune run tests/skill-ramai
-- Yang dihitung hanya gambar jurus; arena dan tokoh tidak ikut.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local V = roblox.Vector3.new
local AKAR = if fs.isFile("default.project.json") then "." else ".."
local BATAS = { potongan = 420, segitiga = 230000 }
local DT = 1 / 30

local function ramai(judul, kode)
	local P = Panggung.baru(AKAR)
	for i = 1, 4 do
		P:tambahPemain(i, (i % 2) * 40 - 20, if i <= 2 then 30 else -30, 0, if i <= 2 then "a" else "b")
	end
	for _, s in P.dunia.sasaran do
		s.tembak = math.huge
	end
	P:maju(DT)
	local dasar, tigaDasar = #P.kit.gambar, 0
	for _, g in P.kit.gambar do
		tigaDasar += P.Isi[g[1]].segitiga
	end
	local potongan, segitiga, jumlah, n = 0, 0, 0, 0
	for i = 1, 240 do
		local ke = math.floor((i - 1) / 12) + 1
		if (i - 1) % 12 == 0 and kode[ke] then
			local q = P.pemain[ke].cf.Position
			P.dunia:lepas(P.Racik.dariKode(kode[ke]), ke, q, V(q.X * 0.2, q.Y, q.Z * -0.3 + P.medan.asal.Z * 1.3), (P.medan.asal - q).Unit, P.t)
		end
		P:maju(DT)
		local tiga = -tigaDasar
		for _, g in P.kit.gambar do
			tiga += P.Isi[g[1]].segitiga
		end
		potongan, segitiga = math.max(potongan, #P.kit.gambar - dasar), math.max(segitiga, tiga)
		jumlah += tiga
		n += 1
	end
	print(string.format("%-34s puncak %3d potongan, %6d segitiga; rata-rata %6d segitiga", judul, potongan, segitiga, jumlah / n))
	if potongan > BATAS.potongan or segitiga > BATAS.segitiga then
		error(`GAGAL: {judul} terlalu berat`)
	end
end
ramai("4 skill biasa", { "api:serang", "es:tahan", "angin:area", "petir:serang" })
ramai("4 combo dan racikan", { "A.sapuan|api+angin", "R.serang|api+tanah", "R.serang|angin+api+es", "R.serang|es+petir" })
ramai("4 mantra Bintang", { "api:bintang", "angin:bintang", "petir:bintang", "tanah:bintang" })
ramai("4 campuran 4 dan 5 elemen", { "R.serang|angin+es+petir+tanah", "R.serang|api+es+petir+tanah", "R.serang|angin+api+petir+tanah", "R.serang|angin+api+es+petir+tanah" })
print("4 susunan ramai di bawah batas")
