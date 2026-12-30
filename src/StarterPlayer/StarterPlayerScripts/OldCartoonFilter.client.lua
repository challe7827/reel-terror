-- Safe areas are sepia/black-and-white; nearby danger restores color.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ReelTerror"):WaitForChild("Shared"):WaitForChild("Config"))

local filter = Lighting:FindFirstChild("ReelTerrorFilter")
if not filter then
	filter = Instance.new("ColorCorrectionEffect")
	filter.Name = "ReelTerrorFilter"
	filter.Parent = Lighting
end
filter.Enabled = true

local sepia = Color3.fromRGB(205, 190, 155)
local white = Color3.new(1, 1, 1)
local threat = 0

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function lerpColor(a, b, t)
	return Color3.new(lerp(a.R, b.R, t), lerp(a.G, b.G, t), lerp(a.B, b.B, t))
end

RunService.RenderStepped:Connect(function(dt)
	local models = Workspace:FindFirstChild("Models")
	local rabbit = models and models:FindFirstChild(Config.Rabbit.ModelName)
	local camera = Workspace.CurrentCamera
	local targetThreat = 0
	if rabbit and camera then
		local distance = (camera.CFrame.Position - rabbit:GetPivot().Position).Magnitude
		targetThreat = math.clamp(1 - (distance - 8) / 20, 0, 1)
	end
	threat += (targetThreat - threat) * math.clamp(dt * 4, 0, 1)

	filter.Saturation = lerp(-1, 1, threat)
	filter.TintColor = lerpColor(sepia, white, threat)
	filter.Contrast = lerp(0.15, 0.35, threat)
	filter.Brightness = lerp(-0.05, 0.05, threat)
end)
