-- Builds a reusable default archive and original primitive mascot.
-- Existing map parts/models are reused when present.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ReelTerror"):WaitForChild("Shared"):WaitForChild("Config"))

local WorldBuilder = {}

local function ensureFolder(parent, name)
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function makePart(parent, name, size, position, color, material, anchored, canCollide)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material
	part.Anchored = anchored
	part.CanCollide = canCollide
	part.Parent = parent
	return part
end

local function buildArchive()
	local archive = ensureFolder(Workspace, "Archive")
	if archive:FindFirstChild("Floor") then
		return archive
	end

	local wallColor = Color3.fromRGB(60, 58, 55)

	makePart(archive, "Floor", Vector3.new(60, 1, 60), Vector3.new(0, -0.5, 0), Color3.fromRGB(70, 68, 64), Enum.Material.Concrete, true, true)
	makePart(archive, "Ceiling", Vector3.new(60, 1, 60), Vector3.new(0, 12, 0), Color3.fromRGB(45, 44, 42), Enum.Material.Concrete, true, true)
	-- Leave a doorway in the north wall so the unlocked exit is functional.
	makePart(archive, "WallNorthLeft", Vector3.new(27, 12, 1), Vector3.new(-16.5, 6, -30), wallColor, Enum.Material.Concrete, true, true)
	makePart(archive, "WallNorthRight", Vector3.new(27, 12, 1), Vector3.new(16.5, 6, -30), wallColor, Enum.Material.Concrete, true, true)
	makePart(archive, "WallNorthTop", Vector3.new(6, 6, 1), Vector3.new(0, 9, -30), wallColor, Enum.Material.Concrete, true, true)
	makePart(archive, "WallSouth", Vector3.new(60, 12, 1), Vector3.new(0, 6, 30), wallColor, Enum.Material.Concrete, true, true)
	makePart(archive, "WallEast", Vector3.new(1, 12, 60), Vector3.new(30, 6, 0), wallColor, Enum.Material.Concrete, true, true)
	makePart(archive, "WallWest", Vector3.new(1, 12, 60), Vector3.new(-30, 6, 0), wallColor, Enum.Material.Concrete, true, true)

	-- Film shelves and projector tables make the space readable as an archive.
	for index = -2, 2 do
		local x = index * 10
		makePart(archive, "ShelfBack_" .. index, Vector3.new(8, 5, 1), Vector3.new(x, 2.5, -27), Color3.fromRGB(55, 48, 42), Enum.Material.Wood, true, true)
		for level = 1, 3 do
			makePart(archive, "Shelf_" .. index .. "_" .. level, Vector3.new(8, 0.25, 3), Vector3.new(x, level * 1.5, -25), Color3.fromRGB(75, 65, 55), Enum.Material.Wood, true, true)
		end
	end

	for index = -1, 1 do
		local x = index * 14
		makePart(archive, "ProjectorTable_" .. index, Vector3.new(5, 0.5, 3), Vector3.new(x, 1.5, 8), Color3.fromRGB(65, 60, 55), Enum.Material.Wood, true, true)
		makePart(archive, "Projector_" .. index, Vector3.new(2.5, 1.5, 2), Vector3.new(x, 2.5, 8), Color3.fromRGB(45, 45, 45), Enum.Material.Metal, true, true)
	end

	for index = 1, 6 do
		local angle = (index - 1) * math.pi / 3
		local light = Instance.new("PointLight")
		light.Name = "ArchiveLight_" .. index
		light.Color = Color3.fromRGB(255, 220, 170)
		light.Brightness = 2
		light.Range = 18
		light.Position = Vector3.new(math.cos(angle) * 20, 9, math.sin(angle) * 20)
		light.Parent = archive
	end

	Lighting.Ambient = Color3.fromRGB(35, 35, 35)
	Lighting.OutdoorAmbient = Color3.fromRGB(45, 45, 45)
	Lighting.Brightness = 1.5
	Lighting.GlobalShadows = true
	return archive
end

local function buildRabbit(models)
	local existing = models:FindFirstChild(Config.Rabbit.ModelName)
	if existing and existing:IsA("Model") then
		return existing
	end

	local rabbit = Instance.new("Model")
	rabbit.Name = Config.Rabbit.ModelName
	rabbit.Parent = models

	local root = makePart(rabbit, "RootPart", Vector3.new(1, 1, 1), Vector3.new(0, 2, 0), Color3.fromRGB(180, 180, 180), Enum.Material.SmoothPlastic, true, false)
	root.Transparency = 1
	root.CanQuery = false
	rabbit.PrimaryPart = root

	makePart(rabbit, "Body", Vector3.new(2.4, 2.8, 1.4), Vector3.new(0, 3.4, 0), Color3.fromRGB(190, 190, 185), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "Belly", Vector3.new(1.5, 1.8, 0.15), Vector3.new(0, 3.3, -0.75), Color3.fromRGB(215, 215, 205), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "Head", Vector3.new(2.6, 2.2, 1.8), Vector3.new(0, 5.4, 0), Color3.fromRGB(200, 200, 195), Enum.Material.SmoothPlastic, true, false)

	local leftEar = makePart(rabbit, "LeftEar", Vector3.new(0.6, 2.8, 0.5), Vector3.new(-0.7, 7.2, 0), Color3.fromRGB(190, 190, 185), Enum.Material.SmoothPlastic, true, false)
	leftEar.Orientation = Vector3.new(0, 0, 10)
	local rightEar = makePart(rabbit, "RightEar", Vector3.new(0.6, 2.8, 0.5), Vector3.new(0.7, 7.2, 0), Color3.fromRGB(190, 190, 185), Enum.Material.SmoothPlastic, true, false)
	rightEar.Orientation = Vector3.new(0, 0, -10)

	local innerEarColor = Color3.fromRGB(115, 35, 40)
	local leftInner = makePart(rabbit, "LeftInnerEar", Vector3.new(0.25, 1.8, 0.08), Vector3.new(-0.7, 7.2, -0.28), innerEarColor, Enum.Material.SmoothPlastic, true, false)
	leftInner:SetAttribute("GoreAccent", true)
	local rightInner = makePart(rabbit, "RightInnerEar", Vector3.new(0.25, 1.8, 0.08), Vector3.new(0.7, 7.2, -0.28), innerEarColor, Enum.Material.SmoothPlastic, true, false)
	rightInner:SetAttribute("GoreAccent", true)

	makePart(rabbit, "LeftEye", Vector3.new(0.35, 0.35, 0.12), Vector3.new(-0.55, 5.65, -0.96), Color3.fromRGB(15, 15, 15), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "RightEye", Vector3.new(0.35, 0.35, 0.12), Vector3.new(0.55, 5.65, -0.96), Color3.fromRGB(15, 15, 15), Enum.Material.SmoothPlastic, true, false)
	local leftPupil = makePart(rabbit, "LeftPupil", Vector3.new(0.12, 0.12, 0.08), Vector3.new(-0.55, 5.65, -1.04), Color3.fromRGB(180, 25, 30), Enum.Material.Neon, true, false)
	leftPupil:SetAttribute("GoreAccent", true)
	local rightPupil = makePart(rabbit, "RightPupil", Vector3.new(0.12, 0.12, 0.08), Vector3.new(0.55, 5.65, -1.04), Color3.fromRGB(180, 25, 30), Enum.Material.Neon, true, false)
	rightPupil:SetAttribute("GoreAccent", true)

	makePart(rabbit, "Muzzle", Vector3.new(1.2, 0.7, 0.25), Vector3.new(0, 5.0, -1.0), Color3.fromRGB(225, 225, 215), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "Teeth", Vector3.new(0.8, 0.35, 0.1), Vector3.new(0, 4.75, -1.15), Color3.fromRGB(235, 235, 220), Enum.Material.SmoothPlastic, true, false)

	local bowLeft = makePart(rabbit, "BowLeft", Vector3.new(0.65, 0.45, 0.15), Vector3.new(-0.35, 4.1, -0.8), Color3.fromRGB(130, 30, 35), Enum.Material.SmoothPlastic, true, false)
	bowLeft:SetAttribute("GoreAccent", true)
	local bowRight = makePart(rabbit, "BowRight", Vector3.new(0.65, 0.45, 0.15), Vector3.new(0.35, 4.1, -0.8), Color3.fromRGB(130, 30, 35), Enum.Material.SmoothPlastic, true, false)
	bowRight:SetAttribute("GoreAccent", true)

	local leftArm = makePart(rabbit, "LeftArm", Vector3.new(0.5, 2.2, 0.5), Vector3.new(-1.5, 3.5, 0), Color3.fromRGB(185, 185, 180), Enum.Material.SmoothPlastic, true, false)
	leftArm.Orientation = Vector3.new(0, 0, 20)
	local rightArm = makePart(rabbit, "RightArm", Vector3.new(0.5, 2.2, 0.5), Vector3.new(1.5, 3.5, 0), Color3.fromRGB(185, 185, 180), Enum.Material.SmoothPlastic, true, false)
	rightArm.Orientation = Vector3.new(0, 0, -20)

	makePart(rabbit, "LeftLeg", Vector3.new(0.7, 1.8, 0.8), Vector3.new(-0.65, 1.2, 0), Color3.fromRGB(175, 175, 170), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "RightLeg", Vector3.new(0.7, 1.8, 0.8), Vector3.new(0.65, 1.2, 0), Color3.fromRGB(175, 175, 170), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "LeftFoot", Vector3.new(0.9, 0.35, 1.3), Vector3.new(-0.65, 0.35, -0.25), Color3.fromRGB(160, 160, 155), Enum.Material.SmoothPlastic, true, false)
	makePart(rabbit, "RightFoot", Vector3.new(0.9, 0.35, 1.3), Vector3.new(0.65, 0.35, -0.25), Color3.fromRGB(160, 160, 155), Enum.Material.SmoothPlastic, true, false)

	-- An invisible touch volume makes contact capture reliable without blocking movement.
	local captureZone = makePart(rabbit, "CaptureZone", Vector3.new(3.8, 4.5, 3.8), Vector3.new(0, 2.5, 0), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, true, false)
	captureZone.Transparency = 1
	captureZone.CanQuery = false
	captureZone.CanTouch = true

	local label = Instance.new("StringValue")
	label.Name = "DisplayName"
	label.Value = "Morrow"
	label.Parent = rabbit
	-- Start away from the player spawn so the round does not begin with an instant capture.
	rabbit:PivotTo(CFrame.new(0, 2, -20))
	return rabbit
end

local function ensureExitDoor(archive)
	local existing = archive:FindFirstChild("ExitDoor")
	if existing then
		return existing
	end
	local door = makePart(archive, "ExitDoor", Vector3.new(6, 6, 1), Vector3.new(0, 3, -30), Color3.fromRGB(105, 35, 40), Enum.Material.Metal, true, true)
	door:SetAttribute("Unlocked", false)
	return door
end

local function ensureSpawnLocation(archive)
	local existing = Workspace:FindFirstChild("ArchiveSpawn") or archive:FindFirstChild("ArchiveSpawn")
	if existing then
		return existing
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "ArchiveSpawn"
	spawn.Size = Vector3.new(4, 1, 4)
	spawn.Position = Vector3.new(0, 0.5, 20)
	spawn.Color = Color3.fromRGB(70, 110, 75)
	spawn.Anchored = true
	spawn.CanCollide = true
	-- A direct Workspace child is recognized reliably by Roblox's spawn system.
	spawn.Parent = Workspace
	return spawn
end

local function ensureWaypoints()
	local folder = ensureFolder(Workspace, "Waypoints")
	local count = 0
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("BasePart") and child:GetAttribute("PatrolWaypoint") then
			count += 1
		end
	end
	if count > 0 then
		return folder
	end

	local positions = {
		Vector3.new(-20, 2, -20),
		Vector3.new(20, 2, -20),
		Vector3.new(20, 2, 20),
		Vector3.new(-20, 2, 20),
		Vector3.new(0, 2, 0),
	}
	for index, position in ipairs(positions) do
		local point = makePart(folder, "Patrol_" .. index, Vector3.new(1, 1, 1), position, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, true, false)
		point.Transparency = 1
		point.CanQuery = false
		point:SetAttribute("PatrolWaypoint", true)
		point:SetAttribute("Order", index)
	end
	return folder
end

local function ensureReelSpawnPoints()
	local folder = ensureFolder(Workspace, "ReelSpawnPoints")
	local count = 0
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("BasePart") and child:GetAttribute("ReelSpawnPoint") then
			count += 1
		end
	end
	if count > 0 then
		return folder
	end

	local positions = {
		Vector3.new(-24, 2, -10),
		Vector3.new(24, 2, 10),
		Vector3.new(-10, 2, 24),
		Vector3.new(10, 2, -24),
		Vector3.new(0, 2, 18),
		Vector3.new(18, 2, 0),
	}
	for index, position in ipairs(positions) do
		local point = makePart(folder, "ReelSpawn_" .. index, Vector3.new(1, 1, 1), position, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, true, false)
		point.Transparency = 1
		point.CanQuery = false
		point:SetAttribute("ReelSpawnPoint", true)
		point:SetAttribute("Order", index)
	end
	return folder
end

function WorldBuilder.build()
	local archive = buildArchive()
	ensureExitDoor(archive)
	ensureSpawnLocation(archive)
	local models = ensureFolder(Workspace, "Models")
	local rabbit = buildRabbit(models)
	local waypoints = ensureWaypoints()
	local reelSpawnPoints = ensureReelSpawnPoints()
	local reels = ensureFolder(Workspace, "Reels")
	return {
		Archive = archive,
		Rabbit = rabbit,
		Waypoints = waypoints,
		ReelSpawnPoints = reelSpawnPoints,
		Reels = reels,
	}
end

return WorldBuilder
