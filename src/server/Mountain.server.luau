-- Gunung dari Terrain, dibangun saat server mulai. Terlihat saat game dimainkan, bukan di mode edit Studio.
local CELL = 4 -- ukuran voxel Terrain
local CENTER_X, CENTER_Z = 0, -80 -- di depan spawn, masih di atas baseplate
local RADIUS = 48
local HEIGHT = 60
local ROCK_FROM = 16
local SNOW_FROM = 40

local minCorner = Vector3.new(CENTER_X - RADIUS, 0, CENTER_Z - RADIUS)
local maxCorner = Vector3.new(CENTER_X + RADIUS, HEIGHT + 8, CENTER_Z + RADIUS)
local size = (maxCorner - minCorner) / CELL

local function heightAt(x, z)
	local distance = math.sqrt((x - CENTER_X) ^ 2 + (z - CENTER_Z) ^ 2) / RADIUS
	if distance >= 1 then
		return 0
	end
	local slope = 1 - distance
	-- noise ikut mengecil ke tepi, jadi kaki gunung tidak melewati RADIUS
	return HEIGHT * slope ^ 1.3 + math.noise(x / 18, z / 18) * 12 * slope
end

local function materialAt(y)
	if y >= SNOW_FROM then
		return Enum.Material.Snow
	elseif y >= ROCK_FROM then
		return Enum.Material.Rock
	end
	return Enum.Material.Grass
end

local materials, occupancy = {}, {}
for ix = 1, size.X do
	materials[ix], occupancy[ix] = {}, {}
	for iy = 1, size.Y do
		materials[ix][iy], occupancy[ix][iy] = {}, {}
	end
	for iz = 1, size.Z do
		local height = heightAt(minCorner.X + (ix - 0.5) * CELL, minCorner.Z + (iz - 0.5) * CELL)
		for iy = 1, size.Y do
			local bottom = (iy - 1) * CELL
			local filled = math.clamp((height - bottom) / CELL, 0, 1)
			occupancy[ix][iy][iz] = filled
			materials[ix][iy][iz] = filled > 0 and materialAt(bottom) or Enum.Material.Air
		end
	end
end

workspace.Terrain:WriteVoxels(Region3.new(minCorner, maxCorner), CELL, materials, occupancy)
