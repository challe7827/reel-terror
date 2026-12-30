-- Camera lock and an original UI-based jumpscare for the captured player.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local reelTerror = ReplicatedStorage:WaitForChild("ReelTerror")
local remotes = reelTerror:WaitForChild("Remotes")
local captureEvent = remotes:WaitForChild("CaptureEvent")
local resetEvent = remotes:WaitForChild("RoundResetEvent")
local ClientAudio = require(reelTerror:WaitForChild("Shared"):WaitForChild("ClientAudio"))

local cameraConnection
local jumpscareGui
local captured = false

local function stopCapture()
	captured = false
	if cameraConnection then
		cameraConnection:Disconnect()
		cameraConnection = nil
	end
	if jumpscareGui then
		jumpscareGui:Destroy()
		jumpscareGui = nil
	end
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
end

local function makeLabel(parent, text, size, position, textSize, color)
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextScaled = false
	label.Parent = parent
	return label
end

local function showJumpscare(rabbitName)
	if jumpscareGui then
		jumpscareGui:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ReelTerrorJumpscare"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = player:WaitForChild("PlayerGui")
	jumpscareGui = gui

	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.fromRGB(125, 0, 0)
	flash.BackgroundTransparency = 0.15
	flash.Parent = gui

	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(1, 1)
	shade.Position = UDim2.fromScale(0, 0)
	shade.BackgroundColor3 = Color3.fromRGB(10, 0, 0)
	shade.BackgroundTransparency = 0.65
	shade.Parent = gui

	makeLabel(gui, rabbitName .. " SEES YOU", UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.3), 64, Color3.fromRGB(255, 240, 220))
	makeLabel(gui, "SMILE!", UDim2.fromScale(1, 0.25), UDim2.fromScale(0, 0.52), 96, Color3.fromRGB(255, 220, 210))
	makeLabel(gui, "the show must go on", UDim2.fromScale(1, 0.1), UDim2.fromScale(0, 0.8), 28, Color3.fromRGB(230, 210, 200))

	ClientAudio.Play("Jumpscare")
end

local function startCameraLock(rabbitName, rabbitPosition)
	if cameraConnection then
		cameraConnection:Disconnect()
	end
	cameraConnection = RunService.RenderStepped:Connect(function()
		if not captured then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		camera.CameraType = Enum.CameraType.Scriptable
		local models = Workspace:FindFirstChild("Models")
		local rabbit = models and models:FindFirstChild(rabbitName)
		local targetPart = rabbit and (rabbit:FindFirstChild("Head") or rabbit.PrimaryPart)
		local target = targetPart and targetPart.Position or rabbitPosition
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		local eye = head and head.Position or camera.CFrame.Position
		local shake = Vector3.new(math.sin(os.clock() * 45) * 0.08, math.cos(os.clock() * 37) * 0.08, 0)
		camera.CFrame = CFrame.lookAt(eye + shake, target) * CFrame.Angles(0, 0, math.sin(os.clock() * 30) * 0.025)
	end)
end

captureEvent.OnClientEvent:Connect(function(active, rabbitName, rabbitPosition)
	if active then
		captured = true
		showJumpscare(rabbitName or "Morrow")
		startCameraLock(rabbitName or "Morrow", rabbitPosition or Vector3.new(0, 2, 0))
	else
		stopCapture()
	end
end)

resetEvent.OnClientEvent:Connect(stopCapture)
player.CharacterAdded:Connect(function()
	if not captured and Workspace.CurrentCamera then
		Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
end)
