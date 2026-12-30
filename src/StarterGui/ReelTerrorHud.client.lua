-- Minimal HUD for reel counts, lore, catchphrases, and round state.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local reelTerror = ReplicatedStorage:WaitForChild("ReelTerror")
local Config = require(reelTerror:WaitForChild("Shared"):WaitForChild("Config"))
local ClientAudio = require(reelTerror:WaitForChild("Shared"):WaitForChild("ClientAudio"))
local remotes = reelTerror:WaitForChild("Remotes")
local collectedEvent = remotes:WaitForChild("ReelCollectedEvent")
local catchphraseEvent = remotes:WaitForChild("CatchphraseEvent")
local completeEvent = remotes:WaitForChild("RoundCompleteEvent")
local resetEvent = remotes:WaitForChild("RoundResetEvent")

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ReelTerrorHud")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "ReelTerrorHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.Parent = playerGui

local function makeFrame(name, size, position, transparency)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	frame.BackgroundTransparency = transparency
	frame.Parent = gui
	return frame
end

local function makeLabel(parent, name, text, size, position, textSize, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local statusFrame = makeFrame("Status", UDim2.fromOffset(320, 150), UDim2.fromOffset(16, 16), 0.25)
makeLabel(statusFrame, "Title", "REEL TERROR", UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.05), 26, Color3.fromRGB(235, 225, 205))
local countLabel = makeLabel(statusFrame, "Count", "Reels: 0 / " .. Config.Round.RequiredReels, UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.28), 20, Color3.fromRGB(255, 255, 255))
local loreLabel = makeLabel(statusFrame, "Lore", "Find the scattered film reels.", UDim2.fromScale(1, 0.45), UDim2.fromScale(0, 0.5), 16, Color3.fromRGB(220, 210, 195))

local catchphraseFrame = makeFrame("Catchphrase", UDim2.fromOffset(600, 80), UDim2.new(0.5, -300, 1, -110), 0.35)
local catchphraseLabel = makeLabel(catchphraseFrame, "Line", "", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), 24, Color3.fromRGB(255, 245, 220))
catchphraseLabel.TextXAlignment = Enum.TextXAlignment.Center
catchphraseFrame.Visible = false

local roundLabel = makeLabel(gui, "Round", "", UDim2.fromScale(1, 0.15), UDim2.fromScale(0, 0.35), 42, Color3.fromRGB(255, 230, 210))
roundLabel.TextXAlignment = Enum.TextXAlignment.Center
roundLabel.Visible = false

local function showTemporary(label, text, duration, container)
	label.Text = text
	label.Visible = true
	if container then
		container.Visible = true
	end
	task.delay(duration, function()
		if label.Text == text then
			label.Visible = false
			if container then
				container.Visible = false
			end
		end
	end)
end

collectedEvent.OnClientEvent:Connect(function(count, required, title, lore)
	countLabel.Text = "Reels: " .. count .. " / " .. required
	showTemporary(loreLabel, title .. "\n" .. lore, 7)
end)

catchphraseEvent.OnClientEvent:Connect(function(line, soundKey)
	showTemporary(catchphraseLabel, "\"" .. line .. "\"", 3.5, catchphraseFrame)
	ClientAudio.Play(soundKey)
end)

completeEvent.OnClientEvent:Connect(function(winnerName, count)
	roundLabel.Text = winnerName .. " collected " .. count .. " reels!\nThe exit is unlocked."
	roundLabel.Visible = true
end)

resetEvent.OnClientEvent:Connect(function()
	countLabel.Text = "Reels: 0 / " .. Config.Round.RequiredReels
	loreLabel.Text = "Find the scattered film reels."
	loreLabel.Visible = true
	roundLabel.Visible = false
	catchphraseFrame.Visible = false
end)
