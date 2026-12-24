--!strict
-- Membuat part dari Shapes. "Ellipsoid" memakai SpecialMesh bola supaya bisa lonjong.
local Shapes = require(script.Parent.Shapes)

return function(class: string, size: Vector3, cframe: CFrame, style: Shapes.Style): BasePart
	local part = Instance.new(if class == "WedgePart" then "WedgePart" else "Part") :: BasePart
	part.Size = size
	part.CFrame = cframe
	part.Color = style.color
	part.Material = style.material or Enum.Material.SmoothPlastic
	part.Transparency = style.transparency or 0
	part.CastShadow = style.shadow ~= false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if class == "Ellipsoid" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	return part
end
