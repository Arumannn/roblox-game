--!strict
-- Burung layang ekor pita: kawanan. Yang pertama memilih jalur, yang lain terbang sejajar di sampingnya.
return require(script.Parent.Terbang)({
	radius = 4,
	speed = 9,
	cruise = 21,
	mendarat = false,
	barisan = { { x = 7, z = 5.5 }, { x = -7.5, z = 5 } },
})
