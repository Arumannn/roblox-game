--!nocheck
-- Menulis SKILL.md dari kode yang dipakai game: semua skill, combo arena, dan racikan yang sudah bisa keluar, beserta bebannya.
-- cd tests && lune run skill-daftar <tabel beban.txt>   (tabel dari: lune run skill-hitung tabel)
local fs = require("@lune/fs")
local process = require("@lune/process")
local M = require("./skill-muat").baru("..")
local S = M.RS.Skill
local Data, Racik, Resep, Simbol = M.butuh(S.Data), M.butuh(S.Racik), M.butuh(S.Resep), M.butuh(S.Simbol)
local TOTAL = { 150, 64, 130 }
local NAMA_CARA = { serang = "Garis, Lembah, dan simbol serang lain", tahan = "Segitiga dan simbol tahan lain", area = "Lingkaran, Puncak, dan simbol area lain", gerak = "Zigzag dan simbol gerak lain", bantu = "Simbol bantu" }

local isi = { "# Daftar skill", "", "Dibuat oleh `tests/skill-daftar.luau` dari kode yang dipakai game, jadi jangan diubah dengan tangan. Rancangannya ada di `arsip/desain/skill/`.", "" }
local function tulis(...: string)
	table.insert(isi, table.concat({ ... }))
end
local function huruf(s: string): string
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

local dasar, arena, racik = 0, 0, 0
local badan = {}
do
	local judul, garis = { "Simbol" }, { "---" }
	for _, e in Data.ELEMEN do
		table.insert(judul, Data.NAMA_ELEMEN[e])
		table.insert(garis, "---")
	end
	table.insert(badan, "## Skill dasar\n\n| " .. table.concat(judul, " | ") .. " |\n| " .. table.concat(garis, " | ") .. " |")
	for _, s in Simbol do
		if s.peran then
			local baris = { huruf(s.nama) }
			for _, e in Data.ELEMEN do
				local x = Data.SKILL[Data.kunci(e, s.peran)]
				table.insert(baris, if x then x.nama else "")
				dasar += if x then 1 else 0
			end
			table.insert(badan, "| " .. table.concat(baris, " | ") .. " |")
		end
	end
end
do
	table.insert(badan, "\n## Combo di arena\n\nBenda yang berdiri dikenai jurus elemen lain. Simbol yang mengenainya menentukan wujudnya.\n\n| Berdiri + pemicu | Tebasan | Ledakan | Terjangan | Pusaran |\n| --- | --- | --- | --- | --- |")
	local nama = {}
	for _, a in Data.ELEMEN do
		for _, b in Data.ELEMEN do
			local r = Resep.ARENA[a .. "+" .. b]
			if r then
				local baris = { `{Data.NAMA_ELEMEN[a]} + {Data.NAMA_ELEMEN[b]}` }
				for _, w in { "sapuan", "ledakan", "terjang", "pusaran" } do
					local n = r.wujud[w]
					table.insert(baris, n or "")
					if n and not nama[n] and Racik.arena(w, a, b) then
						nama[n] = true
						arena += 1
					end
				end
				table.insert(badan, "| " .. table.concat(baris, " | ") .. " |")
			end
		end
	end
end
do
	local cara = {}
	for _, c in { "serang", "tahan", "area", "gerak", "bantu" } do
		for _, r in Resep.DUA do
			if r.cara[c] and not table.find(cara, c) then
				table.insert(cara, c)
			end
		end
	end
	local judul, garis = { "Elemen" }, { "---" }
	for _, c in cara do
		table.insert(judul, NAMA_CARA[c])
		table.insert(garis, "---")
	end
	table.insert(badan, "\n## Racikan dua elemen\n\nDilukis beruntun di tangan. Simbol terakhir menentukan wujudnya.\n\n| " .. table.concat(judul, " | ") .. " |\n| " .. table.concat(garis, " | ") .. " |")
	local kunci = {}
	for k in Resep.DUA do
		table.insert(kunci, k)
	end
	table.sort(kunci)
	local function sebut(k: string): string
		local n = {}
		for _, e in string.split(k, "+") do
			table.insert(n, Data.NAMA_ELEMEN[e])
		end
		return table.concat(n, " + ")
	end
	for _, k in kunci do
		local baris = { sebut(k) }
		for _, c in cara do
			local h = Racik.tangan(c, string.split(k, "+"))
			table.insert(baris, if h then h.nama else "")
			racik += if h then 1 else 0
		end
		table.insert(badan, "| " .. table.concat(baris, " | ") .. " |")
	end
	table.insert(badan, "\n## Racikan tiga elemen atau lebih\n\nJurusnya sama untuk semua simbol; simbol terakhir menambah satu sifat.\n\n| Elemen | Jurus | Sifat yang bisa dipilih |\n| --- | --- | --- |")
	local besar = {}
	for _, t in { Resep.TIGA, Resep.EMPAT or {}, Resep.LIMA or {} } do
		for k in t do
			table.insert(besar, k)
		end
	end
	table.sort(besar, function(a, b)
		return if #string.split(a, "+") ~= #string.split(b, "+") then #string.split(a, "+") < #string.split(b, "+") else a < b
	end)
	for _, k in besar do
		local sifat, nama = {}, nil
		for _, c in { "serang", "tahan", "area", "gerak", "bantu" } do
			local h = Racik.tangan(c, string.split(k, "+"))
			if h then
				nama = h.nama
				table.insert(sifat, h.sifat)
				racik += 1
			end
		end
		if nama then
			table.insert(badan, `| {sebut(k)} | {nama} | {table.concat(sifat, ", ")} |`)
		end
	end
end
tulis("| Jenis | Sudah jadi | Rancangan |\n| --- | --- | --- |")
tulis(`| Skill dasar | {dasar} | {TOTAL[1]} |`)
tulis(`| Combo arena | {arena} | {TOTAL[2]} |`)
tulis(`| Racikan 2 sampai 5 elemen | {racik} | {TOTAL[3]} |`)
tulis("\n\"Jadi\" berarti aturan, gambar, dan geraknya ada di kode dan lulus tes simulasi, belum tentu sudah dicoba di Roblox.\n")
tulis(table.concat(badan, "\n"))
if process.args[1] then
	tulis("\n## Beban gambar\n\nPaling banyak dalam satu bingkai, dihitung dari kode. Batasnya 160 potongan, 90.000 segitiga, dan 420 partikel per detik untuk satu jurus.\n\n| Jurus | Kode | Potongan | Segitiga | Partikel per detik | Lampu |\n| --- | --- | --- | --- | --- | --- |")
	for _, baris in string.split(fs.readFile(process.args[1]), "\n") do
		local k = string.split(baris, " | ")
		if #k >= 6 then
			k[2] = "`" .. string.gsub(k[2], "|", " ") .. "`"
			tulis(table.concat(k, " | "))
		end
	end
end
fs.writeFile("../SKILL.md", table.concat(isi, "\n") .. "\n")
print(dasar, arena, racik)
