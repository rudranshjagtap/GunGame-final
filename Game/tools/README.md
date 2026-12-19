# Asset tools

These scripts made the game's art, map data and sounds. Godot ignores this folder
(`.gdignore`), so it never goes into the .exe. You only need them to change the map,
the camera angle, the characters or the sounds.

Run the Blender ones with Blender's Python (`blender -b -P script.py -- args`, or
`python` with the `bpy` module). Paths at the top of each script point to where they
ran when they were made (`/tmp/...`); change them to your own folders first.

| Script | What it makes | Input |
|---|---|---|
| `hulls.py` | outline of every obstacle (hulls.json) | `Design/Alley Arena/alley_arena.blend` |
| `walls.py` | `data/alley_map.gd` (wall shapes, heights) | hulls.json |
| `blocky.py` | turns every wall shape in `data/alley_map.gd` into a box (run after `walls.py`) | `data/alley_map.gd` |
| `lights.py` | car headlight positions in `data/alley_map.gd` | the map .blend |
| `broken.py` | the wrecked cars and `alley_arena_cars.blend` | the map .blend |
| `tilt_map.py` | tilted map renders (bg, wrecks, prop masks) | `alley_arena_cars.blend` |
| `tilt_cut.py` | `assets/map/tilt/*` and `data/tilt_map.gd` | tilt_map.py output |
| `tilt_chars.py` | 16-direction walk frames per character | `Design/Characters/gungame_characters.blend` |
| `tilt_sheet.py` | `assets/chars/tilt/<name>.png` sheets | tilt_chars.py output |
| `topdown.py` | old top-down character sheets (no longer used) | characters .blend |
| `sfx.py` | every sound in `assets/sfx` (synthesised, no licences) | none |

Order for a new tilted map: `tilt_map.py` then `tilt_cut.py`.
Order for new characters: `tilt_chars.py` then `tilt_sheet.py`.
The camera angle (55 degrees, `PITCH`) must match in `tilt_map.py`, `tilt_chars.py` and `game/view.gd`.

## music.py
Makes the background music loop (`assets/music/theme.ogg`): `python music.py theme.wav`, then
`ffmpeg -i theme.wav -c:a libvorbis -q:a 4 theme.ogg`. Tempo, chords and length are at the top.

## layout_tool/
Drag-and-drop editor for the obstacles (`index.html`, open it with a local web server).
`render_layout.py` renders `bg.png`/`props.png` from `alley_arena_cars.blend`, `cut.py` cuts them
into `bg.jpg`, `sprites/` and `data.json`. `apply_layout.py` moves each obstacle group (meshes, caps,
lights, wrecked twin, headlight beams) in a .blend by the layout JSON the editor copies out.
Then re-run `hulls.py`, `walls.py`, `blocky.py`, `lights.py`, `tilt_map.py`, `tilt_cut.py`.
