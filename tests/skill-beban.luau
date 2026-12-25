--!nocheck
-- Semua jurus digambar dari lahir sampai habis: tidak ada yang galat, tidak ada yang kosong, dan bebannya di bawah batas HP.
-- lune run tests/skill-beban [bagian ke-] [dari berapa bagian]: dibagi supaya bisa dijalankan berdampingan.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Hitung = require("./skill-hitung")
local AKAR = if fs.isFile("default.project.json") then "." else ".."
local i, n = tonumber(process.args[1]) or 1, tonumber(process.args[2]) or 1

local B, jumlah, berat = Hitung.BATAS, 0, {}
for _, h in Hitung.semua(AKAR, i, n) do
	jumlah += 1
	if h.bingkai == 0 or h.potongan > B.potongan or h.segitiga > B.segitiga or h.partikel > B.partikel then
		table.insert(berat, `{h.nama} ({h.kode}): {h.potongan} potongan, {h.segitiga} segitiga, {h.partikel} partikel`)
	end
end
if #berat > 0 then
	error("GAGAL: beban atau gambar kosong: " .. table.concat(berat, "; "))
end
print(`{jumlah} jurus tergambar, semua di bawah {B.potongan} potongan dan {B.segitiga} segitiga (bagian {i} dari {n})`)
