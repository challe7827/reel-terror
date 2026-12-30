-- Central server coordinator for Reel Terror.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local reelTerror = ReplicatedStorage:WaitForChild("ReelTerror")
local Config = require(reelTerror:WaitForChild("Shared"):WaitForChild("Config"))
local modules = ServerStorage:WaitForChild("ReelTerror"):WaitForChild("Modules")
local WorldBuilder = require(modules:WaitForChild("WorldBuilder"))
local RabbitAI = require(modules:WaitForChild("RabbitAI"))
local ReelManager = require(modules:WaitForChild("ReelManager"))

local remotes = reelTerror:FindFirstChild("Remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = reelTerror
end

local function ensureRemote(name)
	local existing = remotes:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotes
	return remote
end

local CatchphraseEvent = ensureRemote("CatchphraseEvent")
local ReelCollectedEvent = ensureRemote("ReelCollectedEvent")
local RoundCompleteEvent = ensureRemote("RoundCompleteEvent")
local RoundResetEvent = ensureRemote("RoundResetEvent")
local CaptureEvent = ensureRemote("CaptureEvent")

local world
local rabbitAI
local reelManager
local roundState = "Playing"
local roundId = 0
local capturedPlayers = {}

local function setExitUnlocked(unlocked)
	local archive = world and world.Archive
	local door = archive and archive:FindFirstChild("ExitDoor")
	if not door then
		return
	end
	door:SetAttribute("Unlocked", unlocked)
	door.Color = unlocked and Color3.fromRGB(45, 130, 75) or Color3.fromRGB(105, 35, 40)
	door.CanCollide = not unlocked
end

local function resetRound()
	roundId += 1
	roundState = "Playing"
	local previouslyCaptured = capturedPlayers
	capturedPlayers = {}

	for _, player in ipairs(Players:GetPlayers()) do
		CaptureEvent:FireClient(player, false)
		if previouslyCaptured[player.UserId] and player.Parent then
			player:LoadCharacter()
		end
	end

	if reelManager then
		reelManager:Reset()
	end
	if rabbitAI then
		rabbitAI:Reset()
		rabbitAI:Start()
	end
	setExitUnlocked(false)
	RoundResetEvent:FireAllClients()
end

local function completeRound(player)
	if roundState ~= "Playing" then
		return
	end
	roundState = "Completed"
	reelManager:SetActive(false)
	rabbitAI:Stop()
	setExitUnlocked(true)
	local count = reelManager:GetCount(player)
	RoundCompleteEvent:FireAllClients(player.Name, count)

	local completedRound = roundId
	task.delay(Config.Round.RoundResetDelay, function()
		if roundId == completedRound and roundState == "Completed" then
			resetRound()
		end
	end)
end

local function capturePlayer(player)
	if roundState ~= "Playing" or not player or not player.Parent or capturedPlayers[player.UserId] then
		return
	end
	capturedPlayers[player.UserId] = true

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
	end

	CaptureEvent:FireClient(player, true, world.Rabbit.Name, world.Rabbit:GetPivot().Position)
	local captureRound = roundId
	task.delay(Config.Round.CaptureRespawnDelay, function()
		if captureRound ~= roundId or not capturedPlayers[player.UserId] then
			return
		end
		capturedPlayers[player.UserId] = nil
		if player.Parent then
			player:LoadCharacter()
			CaptureEvent:FireClient(player, false)
		end
	end)
end

world = WorldBuilder.build()
rabbitAI = RabbitAI.new(world.Rabbit, world.Waypoints, {
	OnCatchphrase = function(line, soundKey)
		CatchphraseEvent:FireAllClients(line, soundKey)
	end,
	OnCapture = capturePlayer,
})

reelManager = ReelManager.new(world.ReelSpawnPoints, world.Reels, {
	OnCollect = function(player, count, lore)
		ReelCollectedEvent:FireClient(player, count, Config.Round.RequiredReels, lore.Title, lore.Text)
		if count >= Config.Round.RequiredReels then
			completeRound(player)
		end
	end,
})

reelManager:SpawnAll()
rabbitAI:Start()
setExitUnlocked(false)

Players.PlayerRemoving:Connect(function(player)
	capturedPlayers[player.UserId] = nil
	if reelManager then
		reelManager:ClearPlayer(player)
	end
end)

print("[Reel Terror] Server started. Collect " .. Config.Round.RequiredReels .. " reels to unlock the exit.")
