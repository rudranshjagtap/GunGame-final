# GunGame (Godot 4.7)

Open this folder in Godot 4.7 (Project Manager > Import > pick `project.godot`).
Press F5 to play.

## Test on one PC (two copies)
Debug menu > Customize Run Instances > tick Enable Multiple Instances > set 2 > OK.
Press F5: two windows open. Host in one, and type the code shown into Join in the other.

## Test on two PCs
Both PCs on the same Wi-Fi / router. One presses Host Lobby, the other types the 6-letter code.
The first time you host, Windows asks to let Godot through the firewall: click Allow
(tick Private networks).

## Play over the internet
Use playit.gg: the host makes a free UDP tunnel to port 7777, and friends type the
address it gives (like `name.ply.gg:12345`) into Join. Steps in `PLAY_ONLINE.md`.

## Make the .exe
The ready-made game is in `GunGame\Build`: double-click `MAKE_EXE.bat` once and it joins the
pieces into `GunGame.exe` (one file, about 130 MB, nothing else needed). Copy that file to the
other PC. To export again after changes: Project > Export > Windows > Export Project. The first
time, Godot asks for export templates: Editor > Manage Export Templates > Download and Install.
The `Build` folder is ignored by git, so the big .exe never gets committed.

## Where things are
- `net/net.gd`: how players connect (LAN code, or an online address such as playit.gg; swap this file for Steam later)
- `game/game.gd`: lobby, character select, match start/end
- `game/tuning.gd`: every gameplay number (HP, speed, damage, ammo, dash...)
- `game/player.gd`, `game/bullet.gd`, `game/hud.gd`, `scenes/match.gd`: the match
- `scenes/*.gd`: the screens (menu, join, waiting room, character select, results)
- `data/alley_map.gd`: wall shapes and spawn points, generated from `alley_arena.blend`
- `game/view.gd`: the tilted 2.5D camera (55 degrees). The game logic is still flat; only the picture is tilted
- `data/tilt_map.gd`, `assets/map/tilt/`: the map and its tall props rendered from the tilted camera
- `assets/chars/tilt/`: character sheets, 16 aim directions x (8 walk frames + idle)
- `game/prefs.gd`: this PC's settings (music, sound effects, blood, fullscreen) and the background music
- `game/hud.gd`: in-game HUD, including the match timer and the Esc menu (back to game, settings, quit = forfeit)
- `game/bot.gd`: the training arena's AI bots (Main menu > Training). Easy / Medium / Hard only change how
  well they play (reaction time, aim, bursts, strafing, dodging, going for heals and power-ups); the numbers
  are in `LEVELS` at the top. Training runs offline on one PC (`Net.offline`), no network needed
- `tests/autotest.gd`: automatic two-copy test used during development
  (training checks: `-- --autotest=train0|train1|train2` and `-- --autotest=duel0|duel1|duel2`)

## Credits
Some ability icons come from game-icons.net (CC BY 3.0). See `CREDITS.md`.
