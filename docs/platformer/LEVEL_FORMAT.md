# Level format

Each level is `data/levels/level_NN_name.gd`, a `RefCounted` script with `static func layout() -> Dictionary`. `data/levels/catalog.gd` lists them in play order. Coordinates are world pixels with y pointing down. Every position is a **feet position** (bottom-centre of the heroine or enemy, or the base of a prop).

| Key | Type | Meaning |
|---|---|---|
| `id`, `title`, `subtitle` | String | The title card shows `title` and `subtitle` for 3 s on first entry |
| `theme` | `forest` / `falls` / `stone` / `hollow` / `source` | Picks the parallax, terrain and music slots (`assets/game/env/<theme>/…`) |
| `music` | String | Music slot id (`assets/game/audio/music/<id>.ogg`) |
| `bounds` | Rect2 | Camera limits; must be at least 1280×720 |
| `kill_y` | float | Falling below this returns her to the checkpoint. Keep it within ~120 px of `bounds.end.y` |
| `solids` | [Rect2] | Solid rock. Include boundary walls at both ends |
| `one_way` | [Rect2] | Ledges that can be jumped through from below (26 px thick works well) |
| `water` | [Rect2] | Chasm water: touching it costs 1 drop and returns her to the checkpoint |
| `thorns` | [Rect2] | Thorn strips: touching one costs 1 drop and returns her to recent safe ground |
| `moving` | [{`rect`, `path`: [Vector2 offsets], `period`}] | One-way slabs that loop `rect.position → +offsets… → back` in `period` seconds, easing at each stop |
| `checkpoints` | [Vector2] | Index 0 is the level spawn. Each acts as a 600 px tall trigger column, so it cannot be skipped |
| `springs` | [{`ability`: sword/dash/leap, `position`}] | Each grants its ability once; same trigger column |
| `enemies` | [{`position`, `min_x`, `max_x`, `kind`: husk/elder}] | The patrol span must be continuous flat ground |
| `gates` | [{`rect`, `guards`: [enemy indices]}] | Solid thorn wall that dissolves when its guards fall. Its top must reach `bounds.position.y` |
| `goal` | {`kind`: exit/source, `position`} | `exit` finishes the level; `source` plays the finale |
| `foreground` | [float] | x positions of near silhouettes (scroll factor 1.25) |
| `hints` | [{`from`, `to`, `text`}] | Objective text shown at the top while her x is between `from` and `to`. Name actions (Jump, Dash), not keys: the controls bar shows the keys. Automatic objectives take priority: "defeat the husks" within 760 px of a closed gate, and "walk into the arch / reach the rock" near the goal |

## Respawn rules (design with these in mind)

- Respawning, whether from water, a fall or losing every drop, does **not** revive defeated husks or close opened gates. Progress within a visit is kept.
- Restarting from the pause menu or relaunching the game rebuilds the level from its data, with the heroine at the last saved checkpoint. Husks that start before that checkpoint stay freed, and gates whose guards are all freed stay open. Husks freed before a checkpoint count toward the journey stats when she reaches it.
- Checkpoints only move forward. Touching an earlier one again does nothing.
- Thorns return her to safe ground she stood on about 0.25 s earlier. Moving slabs never count as safe ground.

## Physics budget (heroine, 60 Hz)

| Move | Reach |
|---|---|
| Run | 300 px/s; full speed in 0.12 s |
| Full jump | apex ≈150 px; ≈230 px across on flat ground at run speed. Tap ≈45 px |
| Fair jump design | gaps ≤ 200 px, step-ups ≤ 130 px |
| Water dash | 0.20 s at 950 px/s ≈190 px, flat, no gravity; one per airtime; 0.5 s cooldown |
| Jump + dash | ≈400 px across. Fair gaps ≤ 360 px |
| Water leap | ≈310 px straight up (one per airtime). Fair cliffs ≤ 280 px |
| Jump then leap at apex | ≈450 px. Fair ≤ 420 px |
| Coyote / buffer | 0.10 s / 0.12 s |
| Body | 28 × 72 px; the sword reaches ≈80 px ahead |

Enemies: a husk is 46×52 with 2 HP, notices at 230 px and winds up for 0.45 s before lunging. The elder is 96×112 with 6 HP, notices at 420 px, and its wind-up drops from 0.7 s to 0.5 s once it is down to half health. It shrugs off every other hit (it staggers on every second hit), so it cannot be stun-locked, and after a stagger it winds up again at once.

## Tests

Each level has a route in `tests/routes/level_NN.gd` (steps documented in `tests/route_autopilot.gd`). Run:

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/level_routes_test.gd -- --level=N
```

The test checks structure (grounded checkpoints, springs and goal; valid enemy spans; gate height) and then plays the route. The route must finish with no falls, thorns or respawns, open every gate, collect every spring and light every checkpoint.
