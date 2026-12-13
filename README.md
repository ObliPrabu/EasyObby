# Easy Obby: 100 Levels

A Roblox obby with 100 easy levels (9 kinds: stepping stones, zigzag, balance beam, lava hops, stairs, ladder, round stones, snake path, up and down).

- 101 checkpoint pads with a flag beside each one (red until you reach it, green after).
- Progress saved per player; lava respawns you at your last checkpoint.
- Optional "Skip Level" developer product (20 Robux). The owner skips free in Studio.

The map itself (parts, levels, flags) is built in Roblox Studio and lives in the place, not in this repo. This repo holds the scripts:

- `src/ServerScriptService/ObbyServer.server.luau` - progress, checkpoints, lava, saving, skip purchase
- `src/StarterPlayer/StarterPlayerScripts/ObbyUI.client.luau` - level label, respawn / skip / play again buttons, flag colors
