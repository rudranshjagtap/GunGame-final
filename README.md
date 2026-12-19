# GunGame

A top-down (tilted 2.5D) free-for-all shooter made in **Godot 4.7**. Up to 8 players
fight in the Alley Arena: grab power-up coins, rack up kills, top the scoreboard.
Every player is for themselves. Play with friends on the same Wi-Fi, over the
internet with playit.gg, or alone against AI bots in the training arena.

## Features

- **Free-for-all matches** for 2 to 8 players, 5 to 15 minutes, most kills wins.
- **8 characters**: All these charecters were based on my friends while i was learning about blender,
  each rendered in 16 aim directions with walk animations.
- **Player profiles**: pick your own name once (Main menu > Profile). It shows over
  your head, in the kill feed and on the scoreboard, whichever character you play.
- **15 abilities** from power-up coins that drop in waves: Ricochet, Piercing,
  Splitter, Phantom Rounds, Boomerang, Seeker, Long Shot, Twin Barrel, Shotgun Burst,
  Cluster Shot, Frost Rounds, Incendiary, Gravity Well, Big Bore and Shock Chain.
  Hold two at once and they combine.
- **Hit zones**: head, body and limb shots do different damage. Heal packs drop where a player dies.
- **Dash** (two charges), reload, spawn shield, and wrap-around arena edges (costs a little HP).
- **Alley Arena** map with cars whose headlights you can shoot out, crates and walls to
  play around.
- **Training arena**: practice offline against 1 to 7 bots on Easy, Medium or Hard.
- **Online play**: LAN lobby codes, or join a friend anywhere by their playit.gg address.
- Settings for music, sound effects, blood and fullscreen, saved per PC.

## Controls

| Key | Action |
|---|---|
| WASD | Move |
| Mouse | Aim |
| Left click (hold) | Fire |
| R | Reload |
| Space / Shift | Dash |
| Tab | Scoreboard |
| Esc | Menu (back to game, settings, quit = forfeit) |

## Play the game (Windows)

Download `GunGame.exe` (one file, nothing to install) and double-click it.
The first time you host, Windows asks to let the game through the firewall:
click **Allow** (tick Private networks).

1. **Profile**: set your name first. Host and Join ask for it if you haven't.
2. **Host Lobby**: starts a lobby and shows a 6-letter code.
3. **Join Lobby**: type the host's code (same Wi-Fi), or their playit.gg address
   like `word-word.gl.at.ply.gg:12345` (internet).
4. Everyone picks a character and locks in, then the host starts the match.

### Training mode

Main menu > **Training**. Choose the difficulty, how many bots (1, 2, 3, 5 or 7) and
the match length, then Start. No network is needed.

- **Easy**: slow to react, wobbly aim, short bursts.
- **Medium**: strafes, grabs heals and power-ups.
- **Hard**: fast reactions, leads its shots, dodges.

### Play online with friends

The host runs [playit.gg](https://playit.gg) (free) with a UDP tunnel to local port
**7777**, and friends join with the address it gives. Full steps:
[`Game/PLAY_ONLINE.md`](Game/PLAY_ONLINE.md).

## Run from source

1. Install [Godot 4.7](https://godotengine.org/download) (standard, not .NET).
2. Project Manager > **Import** > pick `Game/project.godot`.
3. Press **F5** to play.

To test multiplayer on one PC: Debug > Customize Run Instances > Enable Multiple
Instances > 2. Press F5, host in one window and join with the code in the other.

## Build the .exe

1. In Godot: Editor > **Manage Export Templates** > Download and Install (once).
2. Project > **Export** > Windows > **Export Project**. It writes `Build/GunGame.exe`
   with the game data embedded, so the one file is all you share.

From the command line (same result):

```
godot --headless --path Game --export-release "Windows" ../Build/GunGame.exe
```

The `Build` folder is ignored by git, so the big .exe never gets committed.

## Project layout

```
Design/            design notes (abilities, damage, game mode) and source art
Game/              the Godot project
  game/            gameplay: players, bullets, abilities, bots, HUD, tuning
  net/net.gd       networking: LAN codes and online addresses (port 7777)
  scenes/          screens: menu, join, lobby, character select, match, results
  data/            map walls, spawn points, prop layout
  assets/          characters, map, ability icons, fonts, music
  tests/           automatic tests (not exported)
  tools/           dev tools (not exported)
```

Key files:

- `Game/game/tuning.gd`: every gameplay number (HP, speed, damage, ammo, dash...).
- `Game/game/abilities.gd`: power-up timing and each ability's numbers.
- `Game/game/bot.gd`: training bots; `LEVELS` at the top tunes Easy/Medium/Hard.
- `Game/game/prefs.gd`: settings and the profile name (`user://settings.cfg`).
- More on what to tweak: [`Game/SETTINGS.md`](Game/SETTINGS.md).
  Developer notes: [`Game/README.md`](Game/README.md).

## Tests

Automatic checks run the game with a test role, for example:

```
godot --path Game -- --autotest=train0 --name=Tester
```

Roles include `train0..2` and `duel0..2` (bots), `trainui`, `heal`, and `abil`
(run with a second copy as `--autotest=client --join=localhost:7777`).

## Credits

Some ability icons come from game-icons.net (CC BY 3.0). Fonts are under the SIL
Open Font License. See [`Game/CREDITS.md`](Game/CREDITS.md).
