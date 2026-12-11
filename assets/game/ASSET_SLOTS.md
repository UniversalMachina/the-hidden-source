# Asset slots

Put finished assets here, at the paths below. The game picks them up on the next run with no code changes. Open the project in the Godot editor once after adding files, or run `--headless --editor --import`, so they are imported for builds. When run from the project folder, PNGs and JSON load even before import, but audio needs the import (`scripts/platformer/systems/asset_library.gd`). An empty slot falls back to temporary art: the CC0 timing atlas, the generated scenery in `assets/art/temp/env/` or a drawn placeholder. The IDs match `docs/platformer/ART_ASSET_REQUESTS.md`.

## Animated slots (folder holds `animations.json` and its atlas PNG)

The contract schema is `heroine_animation_contract/1`; the example is `assets/art/temp/heroine_timing/animations.json`. Fields: `atlas` (res:// path), `cell_size`, `columns`, `pivot`, `display_scale`, `drawing_rate` (12), and `clips` → {name: {`loop`, `frames`: [{`cell`, `exposures`}], `events`, optional `mode: "distance"` + `stride_px`, optional `gameplay`}}. Everything faces right. `atlas` may be a `res://` path or relative to the contract's folder. Fields such as `facing`, `atlas_sha256` and unused events are informational. A contract that fails to load, or lacks a required clip (heroine: idle, run, jump, fall, attack with `gameplay.active_frames`; enemies: patrol), is skipped with a warning and the stand-in is used.

| Slot | Folder | Clips the game asks for |
|---|---|---|
| heroine (HER-*) | `heroine/` | idle, run (distance, stride 200), jump, fall, land, attack (`gameplay.active_frames`, `cancel_frame`; events sword_impact, sword_recovery), dash (dash_burst), leap (leap_burst), hurt, restore (restore_touch) |
| enemy_husk (HSK-*) | `enemies/husk/` | patrol, windup, lunge, recover, stagger, death |
| enemy_elder | `enemies/elder/` | the same clips as husk; 96×112 world-px body |
| prop_checkpoint | `props/checkpoint/` | dormant, activate, lit |
| prop_spring | `props/spring/` | dormant, taken |
| prop_gate | `props/gate/` | solid, dissolve (pivot at the bottom centre of the gate rect) |
| prop_exit | `props/exit/` | idle |
| prop_source | `props/source/` | dry, restore, flowing |
| fx_slash, fx_hit, fx_dash, fx_leap, fx_splash, fx_shimmer | `fx/<name>/` | play (one-shot) |

## Static slots

| Slot | Path | Notes |
|---|---|---|
| Parallax far | `env/<theme>/far.png` | Displayed at 1600×960, scroll 0.06/0.04, opaque, seamless horizontally |
| Parallax middle | `env/<theme>/middle.png` | 1600×800, scroll 0.28/0.14; transparent above the set pieces |
| Parallax near | `env/<theme>/near.png` | 1600×800, scroll 0.55/0.35; a dark band just behind the platforms |

Parallax layers are shown at a fixed height (960, 800, 800). Their width follows the file's shape: a 1600×800 file shows 1600 wide, and a 3200×800 file shows 3200 wide and repeats half as often. Every layer must still tile seamlessly from its right edge to its left. A 2× master (3200×1600 for 1600×800) is scaled down.
| Foreground | `env/<theme>/fg_1.png` … `fg_4.png` | Near silhouettes, scroll 1.25; placed along each level's `foreground` list |
| Terrain top | `terrain/<theme>/top.png` | 512×96 at native size, seamless horizontally; row 36 = walkable edge |
| Terrain face | `terrain/<theme>/face.png` | 256×256 at native size, tiles in both directions |
| One-way ledge and moving slabs | `terrain/<theme>/ledge.png` | Seamless horizontal strip, scaled to the slab height + 10 px; top row = walkable edge |
| Thorn strip | `props/thorns.png` | Seamless horizontal strip, scaled to the strip height (24 px in the levels); spikes point up |
| Water surface | `props/water_surface.png` | Seamless strip drawn 32 px tall along the top of each pool and scrolled at 18 px/s; the depth stays a flat fill |
| Sprout | `props/sprout.png` | ≈64×96 world px, bottom-centre pivot; grows in over 1.5 s |
| Health drops | `ui/drop_full.png`, `ui/drop_empty.png` | 72×72 (shown at 36×36) |
| Ability icons | `ui/ability_sword.png`, `ui/ability_dash.png`, `ui/ability_leap.png` | 36×36, shown at 18 px in the controls bar |
| Title background | `ui/title_background.png` | 16:9 (1920×1080 suggested), stretched behind the main menu; until then the Sacred Rock scenery drifts |
| Logo | `ui/logo.png` | Transparent, up to 560 px wide on screen; replaces the drawn title text |

Themes are `forest`, `falls`, `stone`, `hollow` and `source`. Until a theme's files are installed, it uses its generated temporary set in `assets/art/temp/env/<theme>/` (same file names, painted by `tools/art/paint_environments.py`; previews in `assets/art/temp/env/previews/`). Lip, rim, water and character-light colours per theme are in `AssetLibrary.THEME_COLOURS`.

`assets/game/ASSET_CHECKLIST.md` lists every file still needed, generated from the code. To regenerate it: `./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --script tools/assets/asset_checklist.gd`.

## Audio slots (`.ogg`, `.wav` or `.mp3`)

- `audio/music/<theme>.ogg`: one loop per level theme, plus `audio/music/title.ogg` for the main menu.
- `audio/sfx/<id>.ogg`, where `<id>` is one of: jump, land, footstep, slash, hit, dash, leap, hurt, respawn, spring, checkpoint, gate_open, enemy_windup, enemy_defeated, level_exit, restore, ui_move, ui_accept.

Missing files are silent. Music and effects start muted (0) until turned up in Settings. Music always loops, whatever the import settings say. Volumes come from Settings (main menu or pause menu).

## Text and fonts

- `credits.txt`: the ending credits, one line per row. Update it when final art and audio arrive.
- `ui/font.ttf` (body) and `ui/title_font.ttf` (titles): required for the final game (licensed for redistribution, credited in `credits.txt`). Until then the bundled Nunito and Cormorant Garamond are used.
