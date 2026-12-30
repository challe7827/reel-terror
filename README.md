# Reel Terror

An original Roblox Studio horror-cartoon game set in an abandoned 1930s animation studio and film archive basement. The mascot, **Morrow**, is an original primitive-model rabbit; the project does not use Disney characters, existing mascots, or copyrighted audio.

## Open and play

1. Install [Rojo](https://rojo.space/) and Roblox Studio.
2. From this folder, build the place:

   ```sh
   rojo build default.project.json --output "Reel Terror.rbxl"
   ```

3. Open `Reel Terror.rbxl` in Roblox Studio and select **Play**.
4. Find five film reels and hold each reel's **Collect film reel** prompt. The HUD tracks the local player's count and reveals lore.
5. Morrow patrols the archive, detects players with line-of-sight raycasts, chases, and captures on contact. A capture locks the camera, shows a short jumpscare, and respawns the player after a delay.
6. Collecting five reels completes the round, unlocks the exit door, and starts the round reset.

The map, rabbit, waypoints, reel spawn points, and reels are created by server scripts when Play begins. Existing Workspace content with the same names is reused where possible.

## Project layout

- `default.project.json` — Rojo DataModel manifest.
- `src/ServerScriptService/ReelTerror/GameManager.server.lua` — round, capture, respawn, and remote coordination.
- `src/ServerStorage/ReelTerror/Modules/` — world building, rabbit AI, and reel management.
- `src/ReplicatedStorage/ReelTerror/Shared/` — configuration and client audio helper.
- `src/ReplicatedStorage/ReelTerror/Remotes/` — replicated events used by the client.
- `src/StarterGui/ReelTerrorHud.client.lua` — reel, lore, catchphrase, and round HUD.
- `src/StarterPlayer/StarterPlayerScripts/CaptureHandler.client.lua` — capture camera lock and jumpscare.
- `src/StarterPlayer/StarterPlayerScripts/OldCartoonFilter.client.lua` — proximity sepia/color filter.
- `src/Workspace/` — conventional Workspace folders for custom map content.
- `assets/audio/` — original WAV cues and upload instructions.

## Audio setup

The game includes original WAV cues, but Roblox requires them to be uploaded as Roblox audio assets. Follow `assets/audio/README.md` and paste the resulting IDs into `Config.SoundIds`. Empty IDs are safe: catchphrase text and gameplay continue without sound.

## Validation

The source has been parsed with the Luau compiler and built successfully with Rojo. A final in-Studio runtime test is still recommended, especially for physics contact, camera behavior, and uploaded audio IDs.

## Repository note

The project is prepared for a new GitHub repository. No credentials are stored in this folder. If a repository or push is not available, the local source and built place can still be opened directly in Roblox Studio.
