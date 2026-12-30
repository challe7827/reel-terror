-- Shared configuration for Reel Terror.
-- Edit these values to tune the round without changing the systems.

local Config = {}

Config.Round = {
	RequiredReels = 5,
	CaptureRespawnDelay = 3,
	RoundResetDelay = 8,
}

Config.Rabbit = {
	ModelName = "Morrow",
	PatrolSpeed = 4,
	ChaseSpeed = 8,
	DetectionRange = 30,
	LostSightTime = 4,
	AttackRange = 2.25,
	AttackCooldown = 1,
	CatchphraseInterval = 4.5,
	EyeHeight = 2.5,
}

Config.Reel = {
	PickupRadius = 4,
}

-- Original catchphrases written for this project.
Config.Catchphrases = {
	{ Text = "Gosh, ain't life swell!", Sound = "CheerfulSwell" },
	{ Text = "Gee whiz, come on back now!", Sound = "ComeBackNow" },
	{ Text = "Keep smiling, little filmmaker!", Sound = "KeepSmiling" },
	{ Text = "Don't you wander off now!", Sound = "WanderOff" },
}

Config.ReelLore = {
	{
		Title = "The First Test Reel",
		Text = "The studio's first cartoon featured a singing rabbit who could never stop performing.",
	},
	{
		Title = "The Night Shift",
		Text = "The night crew left the projector running after the fire drill. Nobody came back for the reels.",
	},
	{
		Title = "The Broken Melody",
		Text = "A faulty spring made the mascot repeat its final song, even after the projector stopped.",
	},
	{
		Title = "The Missing Frame",
		Text = "One frame was scratched out of every print. Morrow kept asking the audience for it.",
	},
	{
		Title = "The Last Show",
		Text = "The audience never left. The archive kept rolling, and the cheerful song kept playing.",
	},
	{
		Title = "The Final Take",
		Text = "The last reel is labeled DO NOT SCREEN. The archive has been screening it anyway.",
	},
}

-- Paste Roblox asset IDs here after uploading original audio.
-- Empty strings disable sound playback without breaking catchphrase text.
Config.SoundIds = {
	CheerfulSwell = "",
	ComeBackNow = "",
	KeepSmiling = "",
	WanderOff = "",
	Jumpscare = "",
}

return Config
