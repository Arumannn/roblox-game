--!strict
-- Burung hantu: bertengger, menoleh ke pemain, lalu pindah dahan.
return require(script.Parent.Terbang)({
	radius = 4.5,
	speed = 6.5,
	cruise = 6.5,
	mendarat = true,
	opening = 0.6,
	closing = 1,
	avoid = 9,
	rest = { 6, 11 },
	reach = 13,
	treeGap = 5.8,
})
