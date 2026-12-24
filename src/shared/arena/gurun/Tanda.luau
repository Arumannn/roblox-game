--!strict
-- Dibuat oleh ekspor-arena.mjs, jangan diedit tangan.
-- Satuan stud dari titik tengah lantai. Tim A mulai di z positif dan menghadap z negatif, tim B sebaliknya.
return {
	radius = 46,
	tinggiBatas = 40,
	tim = { A = { satu = { { 0, 28 } }, dua = { { -9, 28 }, { 9, 28 } }, hadap = 0 }, B = { satu = { { 0, -28 } }, dua = { { 9, -28 }, { -9, -28 } }, hadap = 180 } },
	pelindung = { { x = 16.26, z = 16.26, putar = 45 }, { x = 16.26, z = -16.26, putar = 135 }, { x = -16.26, z = -16.26, putar = 225 }, { x = -16.26, z = 16.26, putar = 315 } },
	bidang = { { jenis = "pasir", bentuk = "sabit", arah = -90, setengahSudut = 38, r0 = 18, r1 = 38 }, { jenis = "pasir", bentuk = "sabit", arah = 90, setengahSudut = 38, r0 = 18, r1 = 38 } },
	halang = { { -1.7, 0, 2, 4.7 }, { 2.2, 0.7, 2.1, 2.7 } },
}
