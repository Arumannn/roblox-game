--!strict
-- Dibuat oleh ekspor-arena.mjs, jangan diedit tangan.
-- Satuan stud dari titik tengah lantai. Tim A mulai di z positif dan menghadap z negatif, tim B sebaliknya.
return {
	radius = 46,
	tinggiBatas = 40,
	tim = { A = { satu = { { 0, 28 } }, dua = { { -9, 28 }, { 9, 28 } }, hadap = 0 }, B = { satu = { { 0, -28 } }, dua = { { 9, -28 }, { -9, -28 } }, hadap = 180 } },
	pelindung = { { x = 16.26, z = 16.26, putar = 45 }, { x = 16.26, z = -16.26, putar = 135 }, { x = -16.26, z = -16.26, putar = 225 }, { x = -16.26, z = 16.26, putar = 315 } },
	bidang = { { jenis = "licin", bentuk = "lingkaran", x = 0, z = 0, r = 19 } },
	halang = { { 0, 0, 2.6, 4.8 } },
}
