-- Label kecil di layar, untuk memastikan versi terbaru sudah sampai di HP.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local build = require(ReplicatedStorage:WaitForChild("Build"))

local gui = Instance.new("ScreenGui")
gui.Name = "BuildLabel"
gui.ResetOnSpawn = false

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 4)
label.Size = UDim2.fromOffset(160, 24)
label.BackgroundTransparency = 0.5
label.BackgroundColor3 = Color3.new(0, 0, 0)
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 14
label.Text = "Versi " .. build
label.Parent = gui

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
