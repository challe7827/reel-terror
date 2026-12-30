-- Server-authoritative patrol, line-of-sight detection, chase, and contact capture.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ReelTerror"):WaitForChild("Shared"):WaitForChild("Config"))

local RabbitAI = {}
RabbitAI.__index = RabbitAI

function RabbitAI.new(model, waypoints, callbacks)
	local root = model.PrimaryPart or model:FindFirstChild("RootPart")
	assert(root, "Rabbit model needs a RootPart PrimaryPart")
	if not model.PrimaryPart then
		model.PrimaryPart = root
	end
	local self = setmetatable({
		Model = model,
		Root = root,
		Waypoints = waypoints,
		Callbacks = callbacks or {},
		State = "Patrol",
		WaypointIndex = 1,
		TargetPlayer = nil,
		LastKnownPosition = nil,
		LastSeenAt = -100,
		LastCatchphraseAt = -100,
		LastAttackAt = -100,
		DetectionAccumulator = 0,
		Running = false,
		Connection = nil,
		CaptureConnection = nil,
		HomeCFrame = model:GetPivot(),
	}, RabbitAI)
	return self
end

function RabbitAI:GetWaypointList()
	local list = {}
	for _, child in ipairs(self.Waypoints:GetChildren()) do
		if child:IsA("BasePart") and child:GetAttribute("PatrolWaypoint") then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a, b)
		return (a:GetAttribute("Order") or 0) < (b:GetAttribute("Order") or 0)
	end)
	return list
end

function RabbitAI:GetPlayerPosition(player)
	local character = player and player.Character
	if not character then
		return nil
	end
	local part = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
	return part and part.Position or nil
end

function RabbitAI:IsAlive(player)
	local character = player and player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.Health > 0
end

function RabbitAI:HasLineOfSight(player)
	local character = player and player.Character
	if not character then
		return false
	end
	local target = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
	if not target then
		return false
	end

	local origin = self.Root.Position + Vector3.new(0, Config.Rabbit.EyeHeight, 0)
	local direction = target.Position - origin
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { self.Model }
	params.IgnoreWater = true
	local result = Workspace:Raycast(origin, direction, params)
	return not result or result.Instance:IsDescendantOf(character)
end

function RabbitAI:FindVisiblePlayer()
	local closest = nil
	local closestDistance = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		if self:IsAlive(player) then
			local position = self:GetPlayerPosition(player)
			if position and (position - self.Root.Position).Magnitude <= Config.Rabbit.DetectionRange and self:HasLineOfSight(player) then
				local distance = (position - self.Root.Position).Magnitude
				if distance < closestDistance then
					closest = player
					closestDistance = distance
				end
			end
		end
	end
	return closest
end

function RabbitAI:MoveToward(destination, speed, dt)
	local current = self.Root.Position
	local offset = destination - current
	offset.Y = 0
	local distance = offset.Magnitude
	if distance < 0.05 then
		return true
	end

	local direction = offset.Unit
	local step = math.min(speed * dt, distance)
	local nextPosition = current + direction * step
	nextPosition.Y = current.Y
	local lookTarget = nextPosition + direction
	local ok, err = pcall(function()
		self.Model:PivotTo(CFrame.lookAt(nextPosition, lookTarget))
	end)
	if not ok then
		warn("Reel Terror rabbit movement failed:", err)
	end
	return distance <= step + 0.1
end

function RabbitAI:Patrol(dt)
	local waypoints = self:GetWaypointList()
	if #waypoints == 0 then
		return
	end
	if self.WaypointIndex > #waypoints then
		self.WaypointIndex = 1
	end
	local waypoint = waypoints[self.WaypointIndex]
	local arrived = self:MoveToward(waypoint.Position, Config.Rabbit.PatrolSpeed, dt)
	if arrived or (waypoint.Position - self.Root.Position).Magnitude < 1.5 then
		self.WaypointIndex = self.WaypointIndex % #waypoints + 1
	end
end

function RabbitAI:UpdateTarget(now)
	local visible = self:FindVisiblePlayer()
	if visible then
		self.TargetPlayer = visible
		self.LastKnownPosition = self:GetPlayerPosition(visible)
		self.LastSeenAt = now
	elseif self.TargetPlayer then
		if not self:IsAlive(self.TargetPlayer) or now - self.LastSeenAt > Config.Rabbit.LostSightTime then
			self.TargetPlayer = nil
			self.LastKnownPosition = nil
		end
	end
end

function RabbitAI:TryCapture(player)
	if not self.Running or not self:IsAlive(player) then
		return
	end
	local now = os.clock()
	if now - self.LastAttackAt < Config.Rabbit.AttackCooldown then
		return
	end
	self.LastAttackAt = now
	self.State = "Attack"
	if self.Callbacks.OnCapture then
		self.Callbacks.OnCapture(player)
	end
end

function RabbitAI:ConnectCaptureZone()
	if self.CaptureConnection then
		return
	end
	local zone = self.Model:FindFirstChild("CaptureZone")
	if not zone then
		return
	end
	self.CaptureConnection = zone.Touched:Connect(function(hit)
		if not self.Running or not hit then
			return
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if character and hit:IsDescendantOf(character) and self:IsAlive(player) then
				self:TryCapture(player)
				return
			end
		end
	end)
end

function RabbitAI:MaybeCatchphrase(now)
	if self.State ~= "Chase" and self.State ~= "Attack" then
		return
	end
	if now - self.LastCatchphraseAt < Config.Rabbit.CatchphraseInterval then
		return
	end
	self.LastCatchphraseAt = now
	local phrase = Config.Catchphrases[math.random(#Config.Catchphrases)]
	if self.Callbacks.OnCatchphrase then
		self.Callbacks.OnCatchphrase(phrase.Text, phrase.Sound)
	end
end

function RabbitAI:Tick(dt)
	if not self.Running or not self.Model.Parent then
		return
	end
	local now = os.clock()
	self.DetectionAccumulator += dt
	if self.DetectionAccumulator >= 0.15 then
		self.DetectionAccumulator = 0
		self:UpdateTarget(now)
	end

	if self.TargetPlayer and self.LastKnownPosition then
		local targetPosition = self:GetPlayerPosition(self.TargetPlayer)
		local distance = targetPosition and (targetPosition - self.Root.Position).Magnitude or math.huge
		if targetPosition and distance <= Config.Rabbit.AttackRange and self:HasLineOfSight(self.TargetPlayer) then
			self.State = "Attack"
			self:TryCapture(self.TargetPlayer)
		else
			self.State = "Chase"
			self:MoveToward(self.LastKnownPosition, Config.Rabbit.ChaseSpeed, dt)
		end
	else
		self.State = "Patrol"
		self:Patrol(dt)
	end

	self.Model:SetAttribute("State", self.State)
	self:MaybeCatchphrase(now)
end

function RabbitAI:Start()
	if self.Running then
		return
	end
	self.Running = true
	self:ConnectCaptureZone()
	self.Connection = RunService.Heartbeat:Connect(function(dt)
		self:Tick(dt)
	end)
end

function RabbitAI:Stop()
	self.Running = false
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	if self.CaptureConnection then
		self.CaptureConnection:Disconnect()
		self.CaptureConnection = nil
	end
end

function RabbitAI:Reset()
	self.State = "Patrol"
	self.TargetPlayer = nil
	self.LastKnownPosition = nil
	self.LastSeenAt = -100
	self.LastCatchphraseAt = -100
	self.LastAttackAt = -100
	self.DetectionAccumulator = 0
	self.WaypointIndex = 1
	self.Model:PivotTo(self.HomeCFrame)
	self.Model:SetAttribute("State", self.State)
end

return RabbitAI
