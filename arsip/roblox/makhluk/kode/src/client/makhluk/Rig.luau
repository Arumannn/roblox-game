--!strict
-- Kerangka makhluk. Tiap tulang punya satu part jangkar; part lain dilas ke situ, jadi cukup jangkarnya yang digerakkan.
local Makhluk = game:GetService("ReplicatedStorage"):WaitForChild("Makhluk")
local Shapes = require(Makhluk:WaitForChild("Shapes")) :: any
local newPart = require(Makhluk:WaitForChild("Instances")) :: any

type Bone = { root: BasePart, offset: CFrame }

local Rig = {}
Rig.__index = Rig

export type Pose = { [string]: CFrame }

function Rig.new(name: string, scale: number)
	local model = Instance.new("Model")
	model.Name = name
	return setmetatable({ model = model, scale = scale, bones = {} :: { [string]: Bone }, glow = {}, lights = {} }, Rig)
end

local function scaled(cframe: CFrame, scale: number): CFrame
	return cframe.Rotation + cframe.Position * scale
end

-- Penerima bentuk untuk satu tulang; ukuran ditulis dalam satuan gambar, lalu dikali `scale`.
function Rig.bone(self: any, name: string): (...any) -> BasePart
	return function(class, size, cframe, style)
		local part = newPart(class, (size * self.scale):Max(Vector3.one * 0.05), scaled(cframe, self.scale), style)
		part.Name = name
		if part.Material == Enum.Material.Neon then
			table.insert(self.glow, { part = part, color = part.Color, day = style.day, lamp = style.lamp })
			part:SetAttribute("Siang", style.day)
		end
		local bone = self.bones[name]
		if bone then
			part.Anchored = false
			local weld = Instance.new("Weld")
			weld.Part0 = bone.root
			weld.Part1 = part
			weld.C0 = bone.root.CFrame:Inverse() * part.CFrame
			weld.Parent = part
		else
			part.Anchored = true
			self.bones[name] = { root = part, offset = part.CFrame }
		end
		part.Parent = self.model
		return part
	end
end

-- Lampu kecil di satu tulang; terangnya diatur Cahaya menurut jam.
function Rig.light(self: any, name: string, color: Color3, range: number, brightness: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Shadows = false
	light.Parent = self.bones[name].root
	table.insert(self.lights, { light = light, brightness = brightness })
end

function Rig.pose(self: any, base: CFrame, pose: Pose)
	for name, bone in self.bones do
		bone.root.CFrame = base * scaled(pose[name], self.scale) * bone.offset
	end
end

Rig.frame = Shapes.frame
-- Letak untuk tulang yang sedang tidak boleh terlihat
Rig.HIDDEN = CFrame.new(0, -2000, 0)

return Rig
