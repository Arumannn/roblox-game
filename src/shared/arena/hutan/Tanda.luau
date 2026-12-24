--!strict
-- Dibuat oleh ekspor-arena.mjs, jangan diedit tangan.
-- Satuan stud dari titik tengah lantai. Tim A mulai di z positif dan menghadap z negatif, tim B sebaliknya.
return {
	radius = 46,
	tinggiBatas = 40,
	tim = { A = { satu = { { 0, 28 } }, dua = { { -9, 28 }, { 9, 28 } }, hadap = 0 }, B = { satu = { { 0, -28 } }, dua = { { 9, -28 }, { -9, -28 } }, hadap = 180 } },
	pelindung = { { x = 16.26, z = 16.26, putar = 45 }, { x = 16.26, z = -16.26, putar = 135 }, { x = -16.26, z = -16.26, putar = 225 }, { x = -16.26, z = 16.26, putar = 315 } },
	bidang = {  },
	halang = { { 0, 0, 3.1, 4 }, { 3.9, 0.5, 1.9, 2.1 } },
}
