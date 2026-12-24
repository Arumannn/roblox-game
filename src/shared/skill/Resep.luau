--!strict
-- Dibuat oleh scripts/buat-resep-skill.py dari rancangan sihir. ARENA: berdiri+pemicu. DUA dan TIGA: elemen menurut abjad.
local Resep = {}

Resep.ARENA = {
	["api+angin"] = { nama = "Slash Api", status = { "Terbakar" }, wujud = { sapuan = "Slash Api", ledakan = "Ledakan Api", terjang = "Terjang Api", pusaran = "Tornado Api" } },
	["api+es"] = { nama = "Kabut Panas", status = { "Kabur", "Terbakar" }, wujud = { sapuan = "Slash Uap", ledakan = "Kabut Panas", terjang = "Terjang Uap", pusaran = "Tornado Api" } },
	["angin+api"] = { nama = "Tornado Api", status = { "Tertarik", "Terbakar" }, wujud = { sapuan = "Slash Kobar", ledakan = "Ledakan Kobar", terjang = "Terjang Kobar", pusaran = "Tornado Api" } },
	["angin+es"] = { nama = "Tornado Beku", status = { "Tertarik", "Beku" }, wujud = { sapuan = "Slash Beku", ledakan = "Ledakan Beku", terjang = "Terjang Beku", pusaran = "Tornado Beku" } },
	["es+api"] = { nama = "Air Bah", status = { "Terpental", "Basah" }, wujud = { sapuan = "Air Bah", ledakan = "Ledakan Air Bah", terjang = "Terjang Air Bah", pusaran = "Tornado Beku" } },
	["es+angin"] = { nama = "Slash Serpihan", status = { "Lambat" }, wujud = { sapuan = "Slash Serpihan", ledakan = "Ledakan Serpihan", terjang = "Terjang Serpihan", pusaran = "Tornado Beku" } },
} :: { [string]: { nama: string, status: { string }, wujud: { [string]: string } } }

Resep.DUA = {
	["angin+api"] = { status = { "Terbakar" }, cara = { serang = "Roda Api", tahan = "Gapura Kobar", area = "Hujan Percik", gerak = "Sayap Bara" } },
	["api+es"] = { status = { "Retak" }, cara = { serang = "Retak Suhu", tahan = "Cermin Suhu", area = "Dua Musim", gerak = "Langkah Kontras" } },
	["angin+es"] = { status = { "Terpental", "Lambat" }, cara = { serang = "Kipas Salju", tahan = "Tirai Salju", area = "Pusar Salju", gerak = "Luncur Angin" } },
} :: { [string]: { status: { string }, cara: { [string]: string } } }

Resep.TIGA = {
	["angin+api+es"] = { nama = "Tornado Aurora", status = { "Tertarik", "Terbakar", "Beku" } },
} :: { [string]: { nama: string, status: { string } } }
Resep.CARA_TIGA = { serang = "Tajam", tahan = "Terjaga", area = "Luas", gerak = "Lincah" } :: { [string]: string }

return Resep
