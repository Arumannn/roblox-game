--!strict
-- Bentuk bersegi dari WedgePart, jadi makhluk dan pohon tidak perlu mesh yang diunggah.
-- Tiap fungsi memanggil `add` sekali untuk setiap part.

-- `day` = warna siang untuk bagian Neon; tanpa itu warna nyalanya dibuat lebih kalem
export type Style = {
	color: Color3,
	day: Color3?,
	material: Enum.Material?,
	transparency: number?,
	shadow: boolean?,
	lamp: boolean?, -- lentera: menyala lebih awal dari tanda dan mata
}
export type Add = (class: string, size: Vector3, cframe: CFrame, style: Style) -> ()

local Shapes = {}

-- Titik nol di `origin`, sumbu Y mengikuti `direction`, sumbu Z sedekat mungkin ke `facing`.
function Shapes.frame(origin: Vector3, direction: Vector3, facing: Vector3): CFrame
	local up = direction.Unit
	local right = up:Cross(facing)
	if right.Magnitude < 1e-4 then
		right = up:Cross(if math.abs(up.X) < 0.9 then Vector3.xAxis else Vector3.zAxis)
	end
	right = right.Unit
	return CFrame.fromMatrix(origin, right, up, right:Cross(up))
end

-- Segitiga setebal `thickness`. Dengan `facing`, permukaan luarnya tepat di titik-titiknya dan tebalnya ke dalam,
-- jadi dua bidang yang bertemu di tepi miring tidak meninggalkan celah.
function Shapes.triangle(
	add: Add,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	thickness: number,
	style: Style,
	facing: Vector3?
)
	local shift = Vector3.zero
	if facing then
		local normal = (b - a):Cross(c - a).Unit
		shift = normal * (if normal:Dot(facing) > 0 then -thickness / 2 else thickness / 2)
	end
	-- segitiga siku-siku cukup satu wedge
	for _, corner in { { a, b, c }, { b, c, a }, { c, a, b } } do
		local u, v = corner[2] - corner[1], corner[3] - corner[1]
		if math.abs(u.Unit:Dot(v.Unit)) < 1e-3 then
			local up, back = u.Unit, -v.Unit
			add(
				"WedgePart",
				Vector3.new(thickness, u.Magnitude, v.Magnitude),
				CFrame.fromMatrix(corner[1] + (u + v) / 2 + shift, up:Cross(back), up, back),
				style
			)
			return
		end
	end
	-- sisi terpanjang jadi alas, supaya garis tingginya jatuh di dalam segitiga
	local ab, bc, ca = (b - a).Magnitude, (c - b).Magnitude, (a - c).Magnitude
	if ab >= bc and ab >= ca then
		a, b, c = c, a, b
	elseif ca >= bc and ca >= ab then
		a, b, c = b, c, a
	end
	local toB, toC, base = b - a, c - a, c - b
	local right = toC:Cross(toB).Unit
	local up = base:Cross(right).Unit
	local back = base.Unit
	local height = math.abs(toB:Dot(up))
	add(
		"WedgePart",
		Vector3.new(thickness, height, math.abs(toB:Dot(back))),
		CFrame.fromMatrix((a + b) / 2 + shift, right, up, back),
		style
	)
	add(
		"WedgePart",
		Vector3.new(thickness, height, math.abs(toC:Dot(back))),
		CFrame.fromMatrix((a + c) / 2 + shift, -right, up, -back),
		style
	)
end

-- Daun lancip: tulang daun ke +Y, sisi luar ke +Z, kedua sayapnya terlipat ke -Z sebesar `fold`.
-- `top` = lebar di pangkal; 0 berarti pangkalnya juga lancip.
function Shapes.leaf(
	add: Add,
	at: CFrame,
	length: number,
	width: number,
	middle: number,
	fold: number,
	thickness: number,
	style: Style,
	otherStyle: Style?,
	top: number?
)
	local shoulder, half, narrow = Vector3.new(0, length * middle, 0), width / 2, (top or 0) / 2
	for _, side in { 1, -1 } do
		local across = Vector3.new(side * math.cos(fold), 0, -math.sin(fold))
		local normal = Vector3.new(side * math.sin(fold), 0, math.cos(fold))
		local facing = at:VectorToWorldSpace(normal)
		local color = if side < 0 and otherStyle then otherStyle else style
		local function point(value: Vector3): Vector3
			return at * value
		end
		local edge = shoulder + across * half
		if narrow > 0 then
			local inner = shoulder + across * narrow
			add(
				"Part",
				Vector3.new(thickness, length * middle, narrow),
				at
					* CFrame.fromMatrix(
						(inner - normal * thickness) / 2,
						normal,
						Vector3.yAxis,
						normal:Cross(Vector3.yAxis)
					),
				color
			)
			Shapes.triangle(add, point(inner), point(across * narrow), point(edge), thickness, color, facing)
		else
			Shapes.triangle(add, point(shoulder), point(Vector3.zero), point(edge), thickness, color, facing)
		end
		Shapes.triangle(add, point(shoulder), point(Vector3.new(0, length, 0)), point(edge), thickness, color, facing)
	end
end

-- Ruas yang menyempit dari `wide` ke `narrow`, setebal `depth`.
function Shapes.taper(
	add: Add,
	from: Vector3,
	to: Vector3,
	wide: number,
	narrow: number,
	depth: number,
	style: Style,
	facing: Vector3?
)
	local at = Shapes.frame(from, to - from, facing or Vector3.zAxis)
	local length = (to - from).Magnitude
	add("Part", Vector3.new(narrow, length, depth), at * CFrame.new(0, length / 2, 0), style)
	for _, side in { 1, -1 } do
		Shapes.triangle(
			add,
			at * Vector3.new(side * narrow / 2, 0, 0),
			at * Vector3.new(side * wide / 2, 0, 0),
			at * Vector3.new(side * narrow / 2, length, 0),
			depth,
			style
		)
	end
end

-- Batang persegi dari `from` ke `to`.
function Shapes.rod(add: Add, from: Vector3, to: Vector3, width: number, style: Style, facing: Vector3?)
	local at = Shapes.frame(from, to - from, facing or Vector3.zAxis)
	local length = (to - from).Magnitude
	add("Part", Vector3.new(width, length, width), at * CFrame.new(0, length / 2, 0), style)
end

-- Badan bersegi dari cincin-cincin. Tiap cincin: pusat, lalu jari-jari ke `side` dan ke `front`.
-- Jari-jari 0 berarti ujung lancip.
export type Ring = { center: Vector3, wide: number, deep: number }
function Shapes.loft(
	add: Add,
	rings: { Ring },
	sides: number,
	turn: number,
	side: Vector3,
	front: Vector3,
	thickness: number,
	style: (band: number, face: number) -> Style
)
	local function corner(ring: Ring, index: number): Vector3
		local angle = turn + index / sides * 2 * math.pi
		return ring.center + side * (math.sin(angle) * ring.wide) + front * (math.cos(angle) * ring.deep)
	end
	for band = 1, #rings - 1 do
		local from, to = rings[band], rings[band + 1]
		local middle = (from.center + to.center) / 2
		for face = 0, sides - 1 do
			local a, b = corner(from, face), corner(from, face + 1)
			local c, d = corner(to, face), corner(to, face + 1)
			local outward = (a + b + c + d) / 4 - middle
			local color = style(band, face)
			if (d - c).Magnitude < 1e-4 then
				Shapes.triangle(add, a, b, c, thickness, color, outward)
			elseif (b - a).Magnitude < 1e-4 then
				Shapes.triangle(add, a, c, d, thickness, color, outward)
			else
				Shapes.quad(add, a, b, d, c, thickness, color, outward)
			end
		end
	end
end

-- Titik di permukaan badan `loft` bersisi enam dengan turn = 30 derajat.
-- `at` = nomor cincin (boleh pecahan), `angle` = 0 di sisi `front`, positif ke arah `side`.
function Shapes.onLoft(
	rings: { Ring },
	side: Vector3,
	front: Vector3,
	at: number,
	angle: number,
	out: number
): (Vector3, Vector3)
	local band = math.clamp(math.floor(at), 1, #rings - 1)
	local mix = at - band
	local from, to = rings[band], rings[band + 1]
	local wide, deep = from.wide + (to.wide - from.wide) * mix, from.deep + (to.deep - from.deep) * mix
	local sixth = math.pi / 3
	local offset = angle - math.round(angle / sixth) * sixth
	local reach = math.cos(math.pi / 6) / math.cos(offset)
	local normal = (side * math.sin(angle) / wide + front * math.cos(angle) / deep).Unit
	local point = side * (math.sin(angle) * wide * reach) + front * (math.cos(angle) * deep * reach)
	return from.center:Lerp(to.center, mix) + point + normal * out, normal
end

-- Helai bulu: satu wedge yang rebah di badan `loft`, dari cincin `at` ke arah cincin `toward`.
function Shapes.fur(
	add: Add,
	rings: { Ring },
	side: Vector3,
	front: Vector3,
	at: number,
	toward: number,
	angle: number,
	length: number,
	width: number,
	lift: number,
	style: Style
)
	local base, normal = Shapes.onLoft(rings, side, front, at, angle, 0.03)
	local next = Shapes.onLoft(rings, side, front, at + (toward - at) * 0.2, angle, 0.03)
	local along = ((next - base).Unit + normal * lift).Unit
	local across = along:Cross(normal).Unit * width
	Shapes.triangle(add, base - across / 2, base + across / 2, base - across / 2 + along * length, 0.07, style)
end

-- Segi empat a-b-c-d. Trapesium sama kaki jadi satu balok dan dua wedge; bentuk lain dibelah dua.
function Shapes.quad(
	add: Add,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	thickness: number,
	style: Style,
	facing: Vector3
)
	local bottom, top = b - a, c - d
	local rise = (d + c) / 2 - (a + b) / 2
	local even = bottom.Unit:Dot(top.Unit) > 0.9999 and math.abs(rise.Unit:Dot(bottom.Unit)) < 1e-3
	if not even then
		Shapes.triangle(add, a, b, c, thickness, style, facing)
		Shapes.triangle(add, a, c, d, thickness, style, facing)
		return
	end
	local across, narrow = bottom.Unit, math.min(bottom.Magnitude, top.Magnitude)
	local normal = across:Cross(rise).Unit
	if normal:Dot(facing) < 0 then
		normal = -normal
	end
	local base, tip = (a + b) / 2, (c + d) / 2
	add(
		"Part",
		Vector3.new(thickness, rise.Magnitude, narrow),
		CFrame.fromMatrix((base + tip) / 2 - normal * thickness / 2, normal, rise.Unit, normal:Cross(rise.Unit)),
		style
	)
	if math.abs(bottom.Magnitude - top.Magnitude) > 1e-3 then
		local wide = if bottom.Magnitude > top.Magnitude then base else tip
		local far = if bottom.Magnitude > top.Magnitude then tip else base
		for _, edge in { 1, -1 } do
			local inner = across * (edge * narrow / 2)
			local outer = across * (edge * math.max(bottom.Magnitude, top.Magnitude) / 2)
			Shapes.triangle(add, wide + inner, wide + outer, far + inner, thickness, style, facing)
		end
	end
end

-- Kristal: dua belah ketupat bersilang.
function Shapes.gem(add: Add, at: CFrame, height: number, width: number, style: Style)
	for _, turn in { 0, math.pi / 2 } do
		Shapes.leaf(
			add,
			at * CFrame.Angles(0, turn, 0) * CFrame.new(0, -height / 2, width * 0.15),
			height,
			width,
			0.5,
			0,
			width * 0.3,
			style
		)
	end
end

function Shapes.ellipsoid(add: Add, center: Vector3, size: Vector3, style: Style)
	add("Ellipsoid", size, CFrame.new(center), style)
end

return Shapes
