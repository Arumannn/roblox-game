--!strict
-- Kelinci bersayap: pemalu. Melompat menjauh sambil membuka sayap kalau pemain mendekat.
return require(script.Parent.Darat)({
	radius = 2.5,
	sikap = "pemalu",
	walkSpeed = 3.6,
	runSpeed = 13,
	notice = 12,
	pause = { 2, 5 },
})
