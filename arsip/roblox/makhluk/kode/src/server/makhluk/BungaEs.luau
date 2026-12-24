--!strict
-- Bunga es: mekar dan menguncup menurut waktu, hampir bersamaan.
return require(script.Parent.Tumbuh)({
	radius = 2.2,
	serentak = 0.7,
	siklus = { { mode = "kuncup", seconds = 10 }, { mode = "mekar", seconds = 18 } },
})
