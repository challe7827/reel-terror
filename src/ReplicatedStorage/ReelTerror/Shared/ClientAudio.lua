-- Client-only helper for original uploaded audio assets.

local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ReelTerror"):WaitForChild("Shared"):WaitForChild("Config"))

local ClientAudio = {}

function ClientAudio.Play(soundKey)
	if not soundKey then
		return nil
	end
	local soundId = Config.SoundIds[soundKey]
	if not soundId or soundId == "" then
		return nil
	end

	local ok, sound = pcall(function()
		return SoundService:CreateLocalSound(soundId)
	end)
	if not ok or not sound then
		return nil
	end
	sound.Volume = 0.8
	pcall(function()
		sound:Play()
	end)
	task.delay(20, function()
		if sound then
			sound:Destroy()
		end
	end)
	return sound
end

return ClientAudio
