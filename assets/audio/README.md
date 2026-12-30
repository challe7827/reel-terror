# Original audio assets

These WAV files are original synthesized cues created for Reel Terror. They contain no copyrighted recordings or samples.

- `CheerfulSwell.wav`
- `ComeBackNow.wav`
- `KeepSmiling.wav`
- `WanderOff.wav`
- `Jumpscare.wav`

## Enable sound in Roblox

Roblox does not load these local WAV files directly from a Repository. Upload each file as an audio asset in Roblox Studio/Creator Dashboard, then paste the resulting numeric asset IDs into `Config.SoundIds` in:

`src/ReplicatedStorage/ReelTerror/Shared/Config.lua`

Use IDs in this form, replacing the example values with your uploaded assets:

```lua
Config.SoundIds = {
	CheerfulSwell = "rbxassetid://1234567890",
	ComeBackNow = "rbxassetid://1234567891",
	KeepSmiling = "rbxassetid://1234567892",
	WanderOff = "rbxassetid://1234567893",
	Jumpscare = "rbxassetid://1234567894",
}
```

Empty IDs intentionally disable sound playback while preserving catchphrase text and all gameplay. Rebuild the place after changing the configuration.
