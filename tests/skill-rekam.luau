--!nocheck
-- Merekam adegan skill jadi data gambar untuk klip: lune run skill-rekam <keluar.json> [adegan] [arena]
local process = require("@lune/process")
local Kamera = require("./skill-kamera")
local Adegan = require("./skill-adegan")

local KELUAR, PILIH = process.args[1], process.args[2]
local ringkas = {}
for nomorAdegan, ad in Adegan do
	if PILIH and not table.find(string.split(PILIH, ","), ad.id) then
		continue
	end
	local pemain = {}
	for i, p in ad.pemain do
		pemain[i] = { p[1], p[2] + 4, p[3] - 12, p[4] } -- sama dengan G di skill-adegan
	end
	local P = Kamera.panggung(pemain, { malam = ad.malam, arena = process.args[3] })
	local maks, tampil = 0, nil
	for i = 1, math.floor(ad.lama * 30) do
		local t = (i - 1) / 30
		for _, a in ad.aksi do
			if t >= a[1] and not a.sudah then
				a.sudah = true
				a[2](P)
			end
		end
		P:maju(1 / 30)
		maks = math.max(maks, #P.kit.gambar)
		local l = P.lahirTerakhir
		if l and l.t == P.t and (l.gabung or P.lepasTerakhir and P.lepasTerakhir.t == P.t) then
			tampil = { l.nama, P.t, l.gabung or #l.e.elemen > 1 }
		end
		local judul = { if tampil then tampil[1] else "", ad.judul, 1 }
		if tampil and tampil[3] then
			judul[4] = "#ffe07a"
			judul[5] = 1.15 + 0.5 * math.max(0, 1 - (P.t - tampil[2]) * 4)
		end
		Kamera.rekam(P, ad.kamera(P, t), judul)
	end
	table.insert(ringkas, string.format("%-16s %4d bingkai, paling banyak %d potongan", ad.id, math.floor(ad.lama * 30), maks))
end

Kamera.simpan(KELUAR)
print(table.concat(ringkas, "\n"))
