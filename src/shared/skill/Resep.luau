--!strict
-- Dibuat oleh scripts/buat-resep-skill.py dari rancangan combo. Kunci: nama elemen menurut abjad.
export type Resep = { nama: string, jumlah: number, status: { string }, utama: string?, versi: { [string]: string }? }
local resep: { [string]: Resep } = {
	["angin+api"] = { nama = "Slash Api", jumlah = 2, status = { "Terbakar" }, utama = "slash", versi = { slash = "Slash Api", bola = "Bola Kobar", tornado = "Tornado Kobar", terjang = "Terjang Kobar", tembok = "Tembok Kobar", lantai = "Lantai Kobar" } },
	["angin+es"] = { nama = "Tornado Beku", jumlah = 2, status = { "Tertarik", "Beku" }, utama = "tornado", versi = { slash = "Slash Beku", bola = "Bola Beku", tornado = "Tornado Beku", terjang = "Terjang Beku", tembok = "Tembok Beku", lantai = "Lantai Beku" } },
	["api+es"] = { nama = "Retak Suhu", jumlah = 2, status = { "Retak" }, utama = "bola", versi = { bola = "Retak Suhu", terjang = "Terjang Retak", tembok = "Tembok Retak", lantai = "Lantai Retak" } },
	["angin+api+es"] = { nama = "Tornado Aurora", jumlah = 3, status = { "Tertarik", "Terbakar", "Beku" } },
}
return resep
