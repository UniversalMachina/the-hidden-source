# The Hidden Source: handoff for the next agent

A finished five-level 2D action-platformer in Godot 4.5.1 (GDScript, GL Compatibility, 1280×720). It is Gabonese-inspired: the waters of the world are drying up, and a heroine climbs to the sacred rock that hides their source. The game is complete and playable with temporary art. **What remains is the final art and audio: 101 files, all required.**

- Repo: https://github.com/UniversalMachina/the-hidden-source (public). The installer is attached to each GitHub release.
- Main scene: `scenes/game.tscn`. Read `docs/platformer/README.md` first: screens, rules, controls, code map and tests.

## Where things are

| Path | What |
|---|---|
| `scripts/platformer/`, `scenes/game.tscn` | The game: `game.gd` (flow, save, pause, ending), `world/`, `actors/`, `systems/`, `ui/`, `fx/` |
| `data/levels/` | One data file per level (`docs/platformer/LEVEL_FORMAT.md`); `tests/routes/` holds a route per level |
| `assets/game/` | **Final assets go here.** Each folder has a `TODO.md`; start with `assets/game/README.md` |
| `assets/art/temp/` | Temporary art the game uses until final files arrive: generated scenery per theme in `env/<theme>/` and the stand-in heroine in `heroine_timing/` |
| `docs/platformer/` | Game docs, the art brief (`ASSET_GENERATION_HANDOFF.md`), level format, release steps |
| `tests/` | Headless tests for the game (holiday and prototype tests live in `tests/holiday/` and `tests/prototypes/`) |
| `tools/art/paint_environments.py` | Paints the temporary scenery (deterministic; `python tools/art/paint_environments.py [theme ...]`) |
| `tools/assets/asset_checklist.gd` | Regenerates the asset checklist, manifest and folder `TODO.md` files |
| `tools/installer/build_installer.ps1` | Builds the Windows installer and zip (`docs/platformer/RELEASING.md`) |
| `reviews/platformer/` | Independent audits of the game and the responses to them (`FULL_GAME_AUDIT_RESPONSE.md` tracks every finding) |
| `scripts/holiday/`, `scenes/holiday/`, `docs/holiday/` | The earlier holiday game, "Love Loves" (kept, not shipped) |
| `scripts/prototypes/`, `scenes/prototypes/`, `assets/art/v2`..`v10`, `docs/art-studies/` | Run-cycle and character-style studies; their history is in `docs/art-studies/HISTORY.md` |

## Rules

- **Never launch a visible game or editor window, and never play audio.** The user runs the game themselves. Use `--headless --audio-driver Dummy` for engine work. Silent video or image previews are fine; don't open a media player.
- **The game starts muted and fullscreen.** Music and effects default to 0 because the user plays at work. F11 or Alt+Enter switches fullscreen.
- **Every level must look like a different place**, following the user's world board (`assets/references/world-board/reference-board.webp`):
  - L1 is the sunlit green jungle.
  - L2 uses the original painted crimson sunset (the V9 plates), with its distant waterfall painted dry. On 11 December 2026 the user asked for this art to be kept, on level 2.
  - L3 is violet dusk with stone giants.
  - L4 is a thorn gorge.
  - L5 is the moonlit sacred rock.
- **Heroine design:** a plain navy wrap and red dress, no face marks and no fabric patterns (the user's direction; the board's character sheet is superseded unless the user says otherwise).
- **Animation:** 12 drawings per second with exposure-based clips. Movement runs on 60 Hz physics with interpolation and is independent of the drawings. Water effects stay separate from the heroine. No AI-generated in-between frames.
- Run the tests after changes. Don't equate passing tests with visual approval; say what was and wasn't seen.

## Tests (from the project root)

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --editor --path . --import
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_controller_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/level_routes_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_animation_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/platformer_presentation_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/asset_slots_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/game_flow_test.gd
```

Run the import after adding a `class_name`, a PNG or an audio file. The "Parse JSON / Invalid contract" errors printed by `asset_slots_test` are intentional: it feeds a broken contract on purpose.

## Next work

1. **Final assets.** Follow `docs/platformer/ASSET_GENERATION_HANDOFF.md`. Drop the files into `assets/game/`, then rerun `tools/assets/asset_checklist.gd` and the tests. Done means 101 of 101 installed, the tests pass and the user approves.
2. **Release.** Bump the version, then build and publish as described in `docs/platformer/RELEASING.md`.
