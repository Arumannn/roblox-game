-- Mencari bagian tubuh yang saling menembus: wedge dan balok dengan SAT, bola lonjong dengan titik sampel.
local Vector3 = require("@lune/roblox").Vector3

local Clip = {}

local WEDGE = { { -1, -1, -1 }, { 1, -1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { -1, 1, 1 }, { 1, 1, 1 } }
local BLOCK = {
	{ -1, -1, -1 },
	{ 1, -1, -1 },
	{ -1, -1, 1 },
	{ 1, -1, 1 },
	{ -1, 1, 1 },
	{ 1, 1, 1 },
	{ -1, 1, -1 },
	{ 1, 1, -1 },
}

function Clip.solid(part)
	local at, half = part.CFrame, part.Size / 2
	if part:FindFirstChildOfClass("SpecialMesh") then
		return {
			ellipsoid = true,
			at = at,
			half = half,
			center = at.Position,
			radius = math.max(half.X, half.Y, half.Z),
		}
	end
	local wedge = part.ClassName == "WedgePart"
	local points = {}
	for _, corner in if wedge then WEDGE else BLOCK do
		table.insert(points, at * Vector3.new(corner[1] * half.X, corner[2] * half.Y, corner[3] * half.Z))
	end
	local right, up, look = at.RightVector, at.UpVector, at.LookVector
	local normals, edges = { right, up, look }, { right, up, look }
	if wedge then
		local slope = (up * half.Y - look * half.Z).Unit
		table.insert(edges, slope)
		table.insert(normals, right:Cross(slope))
	end
	return { points = points, normals = normals, edges = edges, center = at.Position, radius = half.Magnitude }
end

local function overlapOn(axis, first, second)
	local lowA, highA, lowB, highB = math.huge, -math.huge, math.huge, -math.huge
	for _, point in first do
		local value = axis:Dot(point)
		lowA, highA = math.min(lowA, value), math.max(highA, value)
	end
	for _, point in second do
		local value = axis:Dot(point)
		lowB, highB = math.min(lowB, value), math.max(highB, value)
	end
	return math.min(highA - lowB, highB - lowA)
end

local function insideEllipsoid(solid, ellipsoid)
	local deepest = 0
	local points = solid.points
	for i = 1, #points do
		for j = i, #points do
			for step = 0, 4 do
				local point = ellipsoid.at:PointToObjectSpace(points[i]:Lerp(points[j], step / 4))
				local scaled = (point / ellipsoid.half).Magnitude
				if scaled < 1 then
					deepest =
						math.max(deepest, (1 - scaled) * math.min(ellipsoid.half.X, ellipsoid.half.Y, ellipsoid.half.Z))
				end
			end
		end
	end
	return deepest
end

-- Kedalaman tembus dalam stud, 0 kalau tidak bersentuhan.
function Clip.depth(first, second): number
	if (first.center - second.center).Magnitude > first.radius + second.radius then
		return 0
	end
	if first.ellipsoid and second.ellipsoid then
		return 0
	elseif first.ellipsoid then
		return insideEllipsoid(second, first)
	elseif second.ellipsoid then
		return insideEllipsoid(first, second)
	end
	local axes = table.clone(first.normals)
	table.move(second.normals, 1, #second.normals, #axes + 1, axes)
	for _, a in first.edges do
		for _, b in second.edges do
			local axis = a:Cross(b)
			if axis.Magnitude > 1e-3 then
				table.insert(axes, axis.Unit)
			end
		end
	end
	local least = math.huge
	for _, axis in axes do
		local overlap = overlapOn(axis, first.points, second.points)
		if overlap <= 0 then
			return 0
		end
		least = math.min(least, overlap)
	end
	return least
end

return Clip
