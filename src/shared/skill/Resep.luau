--!strict
-- Dibuat oleh scripts/buat-resep-skill.py dari rancangan sihir. ARENA: berdiri+pemicu. DUA, TIGA, dan BESAR (empat dan lima): elemen menurut abjad.
local Resep = {}

Resep.ARENA = {
	["api+angin"] = { nama = "Slash Api", status = { "Terbakar" }, wujud = { sapuan = "Slash Api", ledakan = "Ledakan Api", terjang = "Terjang Api", pusaran = "Tornado Api" } },
	["api+es"] = { nama = "Kabut Panas", status = { "Kabur", "Terbakar" }, wujud = { sapuan = "Slash Uap", ledakan = "Kabut Panas", terjang = "Terjang Uap", pusaran = "Tornado Api" } },
	["api+petir"] = { nama = "Api Biru", status = { "Terbakar", "Tersetrum" }, wujud = { sapuan = "Slash Api Biru", ledakan = "Api Biru", terjang = "Terjang Api Biru", pusaran = "Tornado Api" } },
	["api+tanah"] = { nama = "Bola Lava", status = { "Terbakar", "Lambat" }, wujud = { sapuan = "Bola Lava", ledakan = "Ledakan Lava", terjang = "Terjang Lava", pusaran = "Tornado Api" } },
	["angin+api"] = { nama = "Tornado Api", status = { "Tertarik", "Terbakar" }, wujud = { sapuan = "Slash Kobar", ledakan = "Ledakan Kobar", terjang = "Terjang Kobar", pusaran = "Tornado Api" } },
	["angin+es"] = { nama = "Tornado Beku", status = { "Tertarik", "Beku" }, wujud = { sapuan = "Slash Beku", ledakan = "Ledakan Beku", terjang = "Terjang Beku", pusaran = "Tornado Beku" } },
	["angin+petir"] = { nama = "Badai Petir", status = { "Tertarik", "Tersetrum" }, wujud = { sapuan = "Slash Badai", ledakan = "Ledakan Badai", terjang = "Terjang Badai", pusaran = "Badai Petir" } },
	["angin+tanah"] = { nama = "Badai Pasir", status = { "Tertarik", "Kabur" }, wujud = { sapuan = "Slash Pasir", ledakan = "Ledakan Pasir", terjang = "Terjang Pasir", pusaran = "Badai Pasir" } },
	["es+api"] = { nama = "Air Bah", status = { "Terpental", "Basah" }, wujud = { sapuan = "Air Bah", ledakan = "Ledakan Air Bah", terjang = "Terjang Air Bah", pusaran = "Tornado Beku" } },
	["es+angin"] = { nama = "Slash Serpihan", status = { "Lambat" }, wujud = { sapuan = "Slash Serpihan", ledakan = "Ledakan Serpihan", terjang = "Terjang Serpihan", pusaran = "Tornado Beku" } },
	["es+petir"] = { nama = "Prisma Kilat", status = { "Tersetrum" }, wujud = { sapuan = "Prisma Kilat", ledakan = "Ledakan Prisma", terjang = "Terjang Prisma", pusaran = "Tornado Beku" } },
	["es+tanah"] = { nama = "Bongkah Salju", status = { "Terpental", "Lambat" }, wujud = { sapuan = "Bongkah Salju", ledakan = "Ledakan Salju", terjang = "Terjang Salju", pusaran = "Tornado Beku" } },
	["petir+api"] = { nama = "Kembang Ledak", status = { "Terbakar" }, wujud = { sapuan = "Slash Kembang", ledakan = "Kembang Ledak", terjang = "Terjang Kembang", pusaran = "Badai Petir" } },
	["petir+es"] = { nama = "Petir Membeku", status = { "Beku" }, wujud = { sapuan = "Slash Ranting", ledakan = "Petir Membeku", terjang = "Terjang Ranting", pusaran = "Badai Petir" } },
	["petir+angin"] = { nama = "Jaring Kilat", status = { "Tersetrum", "Terikat" }, wujud = { sapuan = "Jaring Kilat", ledakan = "Ledakan Jaring", terjang = "Terjang Jaring", pusaran = "Badai Petir" } },
	["petir+tanah"] = { nama = "Arus Tanah", status = { "Tersetrum", "Terangkat" }, wujud = { sapuan = "Slash Arus", ledakan = "Arus Tanah", terjang = "Terjang Arus", pusaran = "Badai Petir" } },
	["tanah+api"] = { nama = "Letusan Batu", status = { "Terbakar", "Terpental" }, wujud = { sapuan = "Slash Letusan", ledakan = "Letusan Batu", terjang = "Terjang Letusan", pusaran = "Badai Pasir" } },
	["tanah+es"] = { nama = "Tembok Duri", status = { "Lambat" }, wujud = { sapuan = "Slash Duri", ledakan = "Tembok Duri", terjang = "Terjang Duri", pusaran = "Badai Pasir" } },
	["tanah+angin"] = { nama = "Badai Kerikil", status = { "Retak" }, wujud = { sapuan = "Badai Kerikil", ledakan = "Ledakan Kerikil", terjang = "Terjang Kerikil", pusaran = "Badai Pasir" } },
	["tanah+petir"] = { nama = "Tembok Magnet", status = { "Tertarik" }, wujud = { sapuan = "Slash Magnet", ledakan = "Tembok Magnet", terjang = "Terjang Magnet", pusaran = "Badai Pasir" } },
} :: { [string]: { nama: string, status: { string }, wujud: { [string]: string } } }

Resep.DUA = {
	["angin+api"] = { status = { "Terbakar" }, cara = { serang = "Roda Api", tahan = "Gapura Kobar", area = "Hujan Percik", gerak = "Sayap Bara", bantu = "Kipas Api" } },
	["api+es"] = { status = { "Retak" }, cara = { serang = "Retak Suhu", tahan = "Cermin Suhu", area = "Dua Musim", gerak = "Langkah Kontras", bantu = "Tongkat Dua Suhu" } },
	["api+petir"] = { status = { "Kabur", "Terbakar" }, cara = { serang = "Kilat Surya", tahan = "Obor Badai", area = "Medan Percikan", gerak = "Ekor Komet", bantu = "Tinju Surya" } },
	["api+tanah"] = { status = { "Terbakar", "Terpental" }, cara = { serang = "Bom Lava", tahan = "Tungku Lava", area = "Kolam Lava", gerak = "Selancar Lava", bantu = "Sarung Magma" } },
	["angin+es"] = { status = { "Terpental", "Lambat" }, cara = { serang = "Kipas Salju", tahan = "Tirai Salju", area = "Pusar Salju", gerak = "Luncur Angin", bantu = "Napas Salju" } },
	["es+petir"] = { status = { "Tersetrum" }, cara = { serang = "Jarum Kilat", tahan = "Tembok Prisma", area = "Danau Kaca", gerak = "Kedip Cermin", bantu = "Tongkat Kristal" } },
	["es+tanah"] = { status = { "Beku" }, cara = { serang = "Tombak Gunung", tahan = "Benteng Es", area = "Ladang Taring", gerak = "Luncur Gletser", bantu = "Palu Beku" } },
	["angin+petir"] = { status = { "Tersetrum" }, cara = { serang = "Slash Kilat", tahan = "Sangkar Badai", area = "Awan Guntur", gerak = "Langkah Badai", bantu = "Tongkat Guntur" } },
	["angin+tanah"] = { status = { "Perisai", "Terpental" }, cara = { serang = "Ketapel Angin", tahan = "Batu Melayang", area = "Hujan Kerikil", gerak = "Kapal Pasir", bantu = "Sarung Kerikil" } },
	["petir+tanah"] = { status = { "Terikat", "Tersetrum" }, cara = { serang = "Meriam Magnet", tahan = "Paku Bumi", area = "Lantai Magnet", gerak = "Kereta Magnet", bantu = "Palu Guntur" } },
} :: { [string]: { status: { string }, cara: { [string]: string } } }

Resep.TIGA = {
	["angin+api+es"] = { nama = "Tornado Aurora", status = { "Tertarik", "Terbakar", "Beku" } },
	["angin+api+tanah"] = { nama = "Meteor", status = { "Terpental", "Terbakar" } },
	["angin+api+petir"] = { nama = "Pedang Fajar", status = { "Terbakar", "Tersetrum" } },
	["api+es+tanah"] = { nama = "Duri Obsidian", status = { "Retak" } },
	["api+es+petir"] = { nama = "Garis Putih", status = { "Retak" } },
	["api+petir+tanah"] = { nama = "Palu Tempa", status = { "Retak", "Terangkat" } },
	["angin+es+tanah"] = { nama = "Bor Gletser", status = { "Retak" } },
	["angin+es+petir"] = { nama = "Hujan Jarum", status = { "Tersetrum", "Lambat" } },
	["angin+petir+tanah"] = { nama = "Badai Besi", status = { "Perisai" } },
	["es+petir+tanah"] = { nama = "Tugu Kutub", status = { "Tertarik", "Terpental" } },
} :: { [string]: { nama: string, status: { string } } }
Resep.BESAR = {
	["angin+api+es+tanah"] = { nama = "Bulan Pecah", status = { "Terbakar", "Beku" } },
	["angin+api+petir+tanah"] = { nama = "Hujan Meteor", status = { "Terpental", "Terbakar" } },
	["angin+api+es+petir"] = { nama = "Tombak Langit", status = { "Terbakar", "Tersetrum" } },
	["angin+es+petir+tanah"] = { nama = "Seribu Pedang", status = { "Retak", "Lambat" } },
	["api+es+petir+tanah"] = { nama = "Raksasa Penjaga", status = { "Perisai", "Terangkat" } },
	["angin+api+es+petir+tanah"] = { nama = "Hujan Bintang", status = { "Terpental", "Terbakar", "Beku" } },
} :: { [string]: { nama: string, status: { string } } }
Resep.CARA_TIGA = { serang = "Tajam", tahan = "Terjaga", area = "Luas", gerak = "Lincah", bantu = "Berbagi" } :: { [string]: string }

return Resep
