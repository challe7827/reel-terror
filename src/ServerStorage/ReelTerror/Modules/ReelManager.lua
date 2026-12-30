-- Spawns film-reel pickups and tracks each player's collected count.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ReelTerror"):WaitForChild("Shared"):WaitForChild("Config"))

local ReelManager = {}
ReelManager.__index = ReelManager

function ReelManager.new(spawnPoints, reelsFolder, callbacks)
	return setmetatable({
		SpawnPoints = spawnPoints,
		ReelsFolder = reelsFolder,
		Callbacks = callbacks or {},
		Entries = {},
		Counts = {},
		Active = true,
	}, ReelManager)
end

function ReelManager:CreateReel(index, position)
	local lore = Config.ReelLore[((index - 1) % #Config.ReelLore) + 1]
	local model = Instance.new("Model")
	model.Name = "FilmReel_" .. index
	model.Parent = self.ReelsFolder

	local part = Instance.new("Part")
	part.Name = "Reel"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(1.4, 0.35, 1.4)
	part.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)
	part.Color = Color3.fromRGB(45, 45, 45)
	part.Material = Enum.Material.Metal
	part.Anchored = true
	part.CanCollide = false
	part.Parent = model
	model.PrimaryPart = part

	local hub = Instance.new("Part")
	hub.Name = "Hub"
	hub.Shape = Enum.PartType.Cylinder
	hub.Size = Vector3.new(0.45, 0.4, 0.45)
	hub.CFrame = part.CFrame
	hub.Color = Color3.fromRGB(150, 145, 135)
	hub.Material = Enum.Material.Metal
	hub.Anchored = true
	hub.CanCollide = false
	hub.Parent = model

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CollectPrompt"
	prompt.ActionText = "Collect film reel"
	prompt.ObjectText = lore.Title
	prompt.RequiresLineOfSight = true
	prompt.MaxActivationDistance = Config.Reel.PickupRadius
	prompt.HoldDuration = 0.25
	prompt.Parent = part

	local entry = {
		Model = model,
		Part = part,
		Index = index,
		Lore = lore,
		Collected = false,
	}
	prompt.Triggered:Connect(function(player)
		self:Collect(entry, player)
	end)
	table.insert(self.Entries, entry)
	return entry
end

function ReelManager:SpawnReelAt(position, index)
	return self:CreateReel(index or (#self.Entries + 1), position)
end

function ReelManager:SpawnAll()
	for _, entry in ipairs(self.Entries) do
		if entry.Model.Parent then
			entry.Model:Destroy()
		end
	end
	self.Entries = {}

	local points = {}
	for _, child in ipairs(self.SpawnPoints:GetChildren()) do
		if child:IsA("BasePart") and child:GetAttribute("ReelSpawnPoint") then
			table.insert(points, child)
		end
	end
	table.sort(points, function(a, b)
		return (a:GetAttribute("Order") or 0) < (b:GetAttribute("Order") or 0)
	end)
	for index, point in ipairs(points) do
		self:CreateReel(index, point.Position)
	end
end

function ReelManager:Collect(entry, player)
	if not self.Active or entry.Collected or not player or not player.Parent then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not entry.Part.Parent then
		return
	end
	if (root.Position - entry.Part.Position).Magnitude > Config.Reel.PickupRadius + 1 then
		return
	end

	entry.Collected = true
	entry.Model:Destroy()
	local count = (self.Counts[player.UserId] or 0) + 1
	self.Counts[player.UserId] = count
	if self.Callbacks.OnCollect then
		self.Callbacks.OnCollect(player, count, entry.Lore)
	end
end

function ReelManager:GetCount(player)
	return player and self.Counts[player.UserId] or 0
end

function ReelManager:SetActive(active)
	self.Active = active
	for _, entry in ipairs(self.Entries) do
		if entry.Part.Parent then
			local prompt = entry.Part:FindFirstChild("CollectPrompt")
			if prompt then
				prompt.Enabled = active
			end
		end
	end
end

function ReelManager:ClearPlayer(player)
	if player then
		self.Counts[player.UserId] = nil
	end
end

function ReelManager:Reset()
	self.Counts = {}
	self.Active = true
	self:SpawnAll()
end

return ReelManager
