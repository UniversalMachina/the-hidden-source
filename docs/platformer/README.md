# The Hidden Source (working title)

A small 2D action-platformer in a Gabonese-inspired world. A sacred rock hides the source of the world's waters. The heroine crosses five places, receives three gifts of water (the sword, the dash and the leap), opens the thorn gates, and at the rock gives the gifts back to restore the source. Love, faith, sacrifice and redemption are carried by the places and actions, never stated.

`scenes/game.tscn` is the project's main scene. The older holiday game (`scenes/holiday/main.tscn`) is untouched.

| # | Level | Theme | New idea | Encounter |
|---|---|---|---|---|
| 1 | Edge of the Forest | forest | run, jump heights, one-way branches, **sword** spring, first thorns | lone husk, then a gate held by two |
| 2 | The Dry Falls | falls | **dash** spring, dash chasms | gate held by two husks |
| 3 | Stone Giants | stone | **leap** spring, jump→leap walls, lift and ferry platforms | gate held by three husks |
| 4 | The Thorn Hollow | hollow | everything combined over thorns and moving platforms | two gate arenas |
| 5 | The Sacred Rock | source | ascent, rest, finale | the elder husk; then the restoration and ending |

## Screens

- **Main menu**: Continue (when a journey is in progress), New journey, Chapters, Settings, Controls and Quit.
  - Chapters starts any of the five levels with the gifts found before it.
  - Settings covers music and effects volume (both start at 0, muted), fullscreen (on by default; F11 or Alt+Enter also switches it) and whether the controls bar shows.
- **In play**:
  - Health drops at the top left. A lost drop bursts red and the row shakes; losing the last one shows "Out of water" before she returns to the standing stone.
  - The current objective at the top. It appears near a closed gate, near the exit, and at authored hint spots.
  - A controls bar along the bottom that lists only the controls she can use, and switches to controller labels when a controller is used.
  - Gate guardians carry a small orange marker, and each gate shows one light per guardian still standing.
- **Pause** (Esc / Start): resume, restart from checkpoint, settings, controls, main menu, quit.
- **End screen**: after three closing lines (jump skips them), it shows "The End", journey time, husks freed, returns to a checkpoint and the credits. You can then begin a new journey or return to the main menu.

## Play rules

- Three drops of health. Touching a checkpoint refills them and saves.
- Water or a fall costs one drop and returns her to the last checkpoint. Thorns cost one drop every time (even while she blinks after a hit) and return her to recent safe ground.
- Losing every drop respawns her at the checkpoint with full health after 0.45 s. There are no lives and no game over.
- Progress (level, checkpoint, abilities, journey stats) and settings are saved to `user://hidden_source_progress.cfg`. Continue on the main menu resumes from there.
- Chapters asks for confirmation if a journey is in progress, because starting a chapter replaces it.

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move | A/D, ←/→ | left stick, d-pad |
| Jump (hold for height) | Space, Z, W, ↑ | A |
| Drop through a thin ledge | S or ↓ + Jump | down + A |
| Fall faster | hold S or ↓ in the air | hold down |
| Water sword | X, J | X |
| Water dash | C, Shift, K | B, RB |
| Water leap | V, L | Y, LB |
| Pause | Esc, P | Start |
| Fullscreen on/off | F11, Alt+Enter | (Settings) |

Going up and down: the jump (hold for height), the **water leap** (a burst straight up, found in level 3), **dropping through** thin ledges and moving stones, and **falling faster** by holding down.

## Running it

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64.exe --path .
```

To make a standalone Windows build, use the "Windows — The Hidden Source" export preset (`build/HiddenSource/HiddenSource.exe`):

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --path . --export-release "Windows — The Hidden Source"
```

## Code map

| Path | Role |
|---|---|
| `scripts/platformer/game.gd` | Root: level loading, save and resume, transitions, pause, ending |
| `scripts/platformer/world/level.gd` | Builds one level from data; triggers, camera, finale |
| `scripts/platformer/actors/heroine.gd` | Controller: run, variable jump, coyote, buffers, sword timeline, dash, leap, damage, respawn |
| `scripts/platformer/actors/drawing_animator.gd` | 12 Hz exposure player; distance-driven run; events |
| `scripts/platformer/actors/thorn_husk.gd` | Husk and elder variants: patrol → wind-up → lunge → recover |
| `scripts/platformer/actors/moving_platform.gd` | One-way moving slabs |
| `scripts/platformer/world/*.gd` | Terrain, parallax, water, thorns, checkpoints, springs, gates, exit/source, sprouts |
| `scripts/platformer/fx/water_fx.gd` | Water effects, kept separate from the heroine |
| `scripts/platformer/systems/` | `AssetLibrary` (slots and fallbacks), `SaveData`, `InputSetup`, `AudioDirector` |
| `scripts/platformer/ui/` | Main menu, pause menu, shared settings panel and menu style (`menu_kit.gd`), HUD (objective, controls bar), end screen |
| `data/levels/` | One data file per level, plus `catalog.gd` (see `LEVEL_FORMAT.md`) |

## Putting in assets

Drop files into `assets/game/` following `assets/game/ASSET_SLOTS.md`. No code changes are needed: each empty slot falls back to temporary art. `ART_ASSET_REQUESTS.md` is the prioritized list with sizes, pivots, drawings and timing. After adding animated art, run the animation and asset-slot tests below, then watch it in game. Tests do not approve art.

## Timing model

- Fixed 60 Hz physics with interpolation. The camera and parallax update on the physics tick after the heroine.
- Drawings change only on whole 1/12 s exposures, counted from clip entry. The run is distance-driven: 200 px per 8 drawings, so 300 px/s is exactly 12 drawings/s.
- The sword's hit window and cancel point come from the animation contract. The hit lands on the tick the impact drawing appears.
- Changing the drawing rate does not change run, jump, dash or leap movement; a test verifies this.

## Tests (headless, silent)

Run each from the project root:

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_controller_test.gd
```
```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_animation_test.gd
```
```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_presentation_test.gd
```
```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/game_flow_test.gd
```
```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/asset_slots_test.gd
```
```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/level_routes_test.gd
```

The controller, animation and presentation tests use a fixed arena (`tests/fixtures/test_arena.gd`), so level edits don't break them. `level_routes_test.gd` plays a scripted route through every level (`-- --level=N` runs one).

The preview video in `build/source-level-preview/` is a **trace-driven mockup**. Its motion comes from the headless engine, but Python draws the pixels, because Godot's renderer can't run under the no-window rule. It is not engine footage.

See also `CONTROLLER_REFERENCES.md` (sources and licences) and `reviews/` (independent audits).
