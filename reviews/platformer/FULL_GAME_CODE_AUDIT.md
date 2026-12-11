# Full-game code audit: The Hidden Source (platformer)

Reviewer: independent technical review (read-only), 10 December 2026, about 11:30-11:45.
Scope: `scripts/platformer/**`, `data/levels/catalog.gd`, `scenes/game.tscn`, `project.godot`, `export_presets.cfg` preset.1, `assets/game/ASSET_SLOTS.md`, `docs/platformer/LEVEL_FORMAT.md` and the platformer tests. Levels 4 and 5 and their routes were being edited by other agents, so they were not reviewed. Several in-scope files (`asset_library.gd`, `level.gd`, `terrain.gd`, `thorn_hazard.gd`, `water_pool.gd`, `sprout.gd`, `moving_platform.gd`, `game.gd`, `pause_menu.gd`, `ASSET_SLOTS.md`) also changed during the review. Line numbers come from a re-read at about 11:40 and may drift.

Goal: "a finished game with clean code that just needs the assets put in." The code is in good shape. It has small, well-separated systems, data-driven levels, a single asset gateway and meaningful tests. Two crash paths break asset drop-in, and a few state holes remain.

## Test results (headless, `--audio-driver Dummy`, no window)

| Test | Result |
|---|---|
| platformer_controller_test | 38 checks, 0 failures |
| platformer_animation_test | 23 checks, 0 failures |
| platformer_presentation_test | 9 checks, 0 failures |
| game_flow_test | 20 checks, 0 failures |
| asset_slots_test | 18 checks, 0 failures |
| level_routes_test `--level=1/2/3` | 20/20/20 checks, 0 failures each |
| level_routes_test (all five) | 100 checks, 0 failures. Levels 4 and 5 were mid-edit by another agent, and the level 5 route was only 6.6 s long, so treat that result as provisional. |

There were no `SCRIPT ERROR` or `ERROR` lines. Every run ends with `WARNING: N RIDs of type "CanvasItem" were leaked` and `ObjectDB instances leaked`. N equals the number of levels the test built, and `--verbose` names the instance as `ColorRect` (see P3-1). The tests are deterministic, using scripted input and a fixed 60 Hz step, and they assert real behaviour such as tick-exact hit windows, gap reach and save round trips.

## P1: breaks play or asset drop-in

**P1-1. A bad heroine contract crashes the game on boot, with no fallback to the temporary atlas.**
- Evidence: `heroine.gd:115-118` uses `animator = AssetLibrary.make_animator("heroine")` and then `animator.name = ...` with no null check. `make_animator` returns null whenever `load_contract` fails (`asset_library.gd:45-53`). `contract_path` (`asset_library.gd:32-39`) falls back to `TEMP_HEROINE` only when the final JSON is absent, not when it is broken.
- Scenario: the artist drops `assets/game/heroine/animations.json` with any of these problems:
  - a relative `"atlas": "atlas.png"`;
  - a path typo;
  - a JSON syntax error;
  - a PNG that Godot has not imported yet.

  In each case, every level fails in `_ready` with "Invalid assignment on null".
- Fix: in `make_animator("heroine")`, retry with `TEMP_HEROINE` on failure and `push_warning` the reason. Optionally resolve a relative `atlas` against the contract's folder in `drawing_animator.gd:153`.

**P1-2. A broken FX contract crashes on the first effect.**
- Evidence: `water_fx.gd:27-31` caches `has_final(slot)`, which only checks that the file exists. `water_fx.gd:41-42` then runs `animator := AssetLibrary.make_animator(slot)` and `animator.position = at`.
- Scenario: the same causes as P1-1, in any `fx/*` folder, crash on the first jump.
- Fix: cache the result of `make_animator(...) != null`, or null-check and fall through to the placeholder. Husk, gate, checkpoint, spring and goal already handle null correctly.

## P2: wrong behaviour in edge cases or misleading docs

**P2-1. Buffered actions fire during hurt stun and during the finale.**
- Evidence: `heroine.gd:177` computes `controllable`, but the action block at `:188-196` only checks `dash_remaining <= 0 and free`. Neither `take_damage` (`:342`) nor `play_cinematic` (`:441`) clears `buffers`.
- Scenario 1: the player presses jump or attack, and a husk hits her in the next tick or so. The swing or jump starts during the 0.25 s stun, and the jump overrides the knockback.
- Scenario 2: the player presses jump just before landing at the source. She jumps during the "restore" cinematic.
- Fix: wrap the action block in `if controllable:` and clear `buffers` in `take_damage`, `_begin_respawn` and `play_cinematic`.

**P2-2. Walking back to an earlier checkpoint moves the respawn point and the save backwards, and refills health every time.**
- Evidence: `level.gd:184` re-triggers whenever `heroine.checkpoint != stone.global_position`. It then calls `heal_full()` and `checkpoint_reached.emit(stone.index)` (`:187-190`), and `game.gd` saves that.
- Scenario 1: she lights checkpoint 3, steps back past checkpoint 2, and the save now says 2.
- Scenario 2: shuttling between two checkpoints gives unlimited heals.
- Fix: track `highest_checkpoint` and only accept `stone.index > highest`. Or keep the heal but stop saving backwards.

**P2-3. Pause → Restart or New game during the exit walk or finale races the level's own completion.**
- Evidence: pause is allowed whenever `game.state == "playing"` (`game.gd:143`), and that state stays "playing" while `level.finishing` is true.
- Scenario: during the 5.2 s restore, the player pauses and picks Restart. `story_finished` fires inside the 0.45 s fade, so `_on_story_finished` resets the save and creates the ending overlay. The queued restart then calls `load_level(4, …)`, which:
  - re-saves level 5;
  - sets `state = "playing"`;
  - leaves the ending overlay drawn over gameplay. The `ending` node is never freed.
- Fix: block pause while `level.finishing`. In `_on_level_finished` and `_on_story_finished`, ignore the call if `state == "transition"`. Make `load_level` free any `ending`.

**P2-4. Dropped-in music plays once and stops.**
- Evidence: `audio_director.gd:51-53` never sets looping, and Godot 4 imports OGG and MP3 with `loop=false` by default. `ASSET_SLOTS.md` promises "one loop per level theme". As a side effect, any later volume change restarts the finished track (`:62-65`).
- Fix: set `stream.loop = true` (Ogg/MP3) or `loop_mode` (WAV) in `play_music`, or tell artists to enable Loop in the import dock.

**P2-5. The "no code changes, next run" promise depends on import, and this is undocumented.**
- Evidence: `texture_or_null`, the atlas load and `audio_stream` all use `ResourceLoader.exists`, which is false for a PNG or OGG that has not been imported. The JSON contracts load through `FileAccess` and do not need import.
- Scenario: the artist copies files in and runs a headless or exported build. Placeholders stay, and the heroine crashes (P1-1).
- Fix: add "open the project in the editor once (or run `--import`) after adding files" to `ASSET_SLOTS.md`.

**P2-6. Tests never validate an installed final heroine.**
- Evidence: `platformer_animation_test.gd:9,28` hard-codes the temporary contract path.
- Scenario: a final contract missing `attack` or `gameplay.active_frames` passes every test, but in game `attack_duration` becomes 0 and the sword never hits (`heroine.gd:133-138`).
- Fix: check `AssetLibrary.contract_path("heroine")` in the test. Add a runtime check for the required clips and fall back to the temporary atlas, as in P1-1.

**P2-7. The save loader aborts on mistyped values.**
- Evidence: a probe confirmed that `bool(String)` raises "Nonexistent 'bool' constructor" at `save_data.gd:31/34`.
- Scenario: a hand-edited or third-party-written `fullscreen="true"` aborts `load_file` partway, and the remaining settings are silently left at defaults. A corrupt file that fails to parse falls back to defaults correctly, and level and checkpoint indices are clamped against the catalog (`game.gd` `load_level`), so catalog changes are safe.
- Fix: use `bool(int(...))` or `str(v) == "true"` guards, or type-check with `typeof`.

**P2-8. Death and respawn behaviour is undocumented.**
- Current behaviour:
  - Enemies are not reset on death or respawn. Killed husks stay dead, live ones keep their position, and gates stay open.
  - "Restart from checkpoint" and relaunching reload the level. All husks revive and all gates close, even behind a checkpoint that is past the gate. That cannot soft-lock, because gates block only the forward path.
- This is reasonable for a gentle game, but `docs/platformer/README.md` should state it so level designers don't assume Hollow Knight-style resets.

**P2-9. Asset assumptions are tied to placeholder dimensions.**
- Husk and elder hurtboxes are fixed in `thorn_husk.gd:11-17` (46×52, 96×112), whatever the art size.
- Heroine FX anchor offsets (-36, -40) and `SWORD_CENTER` assume the 72 px body.
- Parallax art is force-scaled to 1366×768, 1536×768 and 1600×800 (`asset_library.gd:64-71`).
- Terrain `top.png` must have its walkable edge on row 36 (`:90`).

All of these are documented except the enemy and FX coupling. A heroine with a different cell size, pivot or `display_scale` does work, because the animator reads all three from the contract (`drawing_animator.gd:148-159`). Add one line to `ASSET_SLOTS.md`: "set `display_scale` so the figure is about 72 px tall; enemy art should fill 46×52 or 96×112 at its pivot."

## P3: cleanliness

1. **Leak.** `parallax_backdrop.gd:34-40` creates `base := ColorRect.new()` for every layer but adds it only for "far". The middle and near rects are orphaned, which produces the leak warning in every test run. Create the rect only inside `if info.name == "far"`.
2. **Dead code:**
   - `AudioDirector.SFX_IDS` is unused; use it to `push_warning` on unknown ids.
   - `InputSetup.KEYS["ui_accept"]` is always skipped.
   - The `ending.finished` and `gate.opened` signals and the `heroine.died` and `sword_struck` signals have no listeners.
   - `gate.is_blocking()` and `pool.surface_y()` are unused.
   - `level.gd:29` `SOUND_KINDS` lists `spring` and `checkpoint`, which never come through `_on_fx`.
3. **Inconsistent `died`.** `fall_out()` (`heroine.gd:380-385`) can bring health to 0 but never emits `died`, while the other two damage paths do.
4. **Hazard fade timing.** The respawn fade (`game.gd` `_process`) and the vanish threshold (`heroine.gd:479`) divide by `RESPAWN_DELAY` even for the 0.30 s thorn return, so the fade starts 33% dark and the hurt drawing never shows.
5. **Inconsistent goal-kind default.** `level.gd:201/207` treats anything other than `"exit"` as the finale, while `level_goal.gd` draws anything other than `"source"` as an exit. An exit on the last catalog level reloads the same level forever (`game.gd` `_on_level_finished` clamps). Validate `kind` in `level_routes_test` and assert that the last level's goal is `source`.
6. **Exit walk direction.** The exit walk always goes right (`level.gd:210`, `{"axis": 1.0}`). Use `signf(goal.x - hero.x)`.
7. **Duplication:**
   - The font load is copied three times (`hud.gd:23`, `pause_menu.gd`, `ending.gd:237-238`). Add `AssetLibrary.font()` and make `assets/fonts` a slot.
   - `VIEW := Vector2(1280,720)` appears in both `level.gd:22` and `parallax_backdrop.gd:10`.
   - The spring hints (`ability_spring.gd:5-9`) repeat `InputSetup.CONTROLS_TEXT` and are keyboard-only, so gamepad players see "X / J".
8. **Hard-coded credits.** The credits in `ending.gd:217-225` name the temporary rgsdev drawings. They must be edited when final art lands; move them to a data file next to the slots.
9. **Magic numbers.** These should be named constants: knockback `Vector2(away*240, -300)` (`heroine.gd:359`), camera follow rates `10/6/3/260` (`level.gd:274-277`), trigger column heights `600` (checkpoint, spring and exit), and `1.5`/`2.4` phase timings.
10. **Integer division warning.** `thorn_husk.gd:88` `int(stats.health) / 2` raises the editor's INTEGER_DIVISION warning. Use `/ 2.0` or `floori`.
11. **Fragile pause-menu layout.** `pause_menu.gd` sets `panel.position = (-220,-250)` before `add_child`, and centring only works because offsets are computed while the panel is outside the tree. Use `PRESET_CENTER` with `grow_*`, or a `CenterContainer`.
12. **Unused contract fields.** The contract's `facing`, the `takeoff`, `land` and `sword_recovery` events, and `atlas_sha256` are ignored, which is fine. Note in the schema that they are optional and informational.
13. **Stale handoff doc.** `AGENTS.md` still points to `scenes/source_level.tscn`, which no longer exists. `tests/record_platformer_trace.gd:3` and `tools/art/render_source_level_preview.py:9` reference the old `level_props.gd`.
14. **Project identity.** `project.godot` still has `config/name="Love Loves — A Holiday Night"` and the Gerly description. The save therefore lands in the old game's `app_userdata` folder, and the OS title and taskbar briefly show the old name. Rename before release, because renaming moves the save folder.

## Export (preset.1, not run)

The include filter covers everything loaded by path outside the dependency graph:
- `scripts/platformer/*`, so `class_name` globals load;
- `data/levels/*`;
- `assets/game/*`, including JSON contracts read with `FileAccess`;
- `assets/art/temp/heroine_timing/*` (JSON and atlas);
- `assets/art/v9/environment/*.png`, which matches the far, middle and ground paths at `asset_library.gd:64,67,91`;
- `assets/fonts/*`.

`tests/*`, `reviews/*`, `build/*` and `tools/*` are excluded, and Godot exports the config icon raw. Two minor notes:
- `assets/game/ASSET_SLOTS.md` and the temporary README ship inside the pack. Add `*.md` to the exclude filter.
- `tools/export/templates/*` must exist for the custom templates.

## Test-quality notes

- `asset_slots_test.gd:85` injects `_texture` by hand, so "the thorn strip draws a texture supplied in its slot" never exercises `AssetLibrary.prop_texture`. The test is tautological.
- `asset_slots_test` writes into `res://assets/game/`. An aborted run leaves a fake `fx/hit` contract that the game will then load. Prefer a temporary override root.
- `game_flow_test` "nothing moves while paused" measures an idle heroine. Give her `scripted_input` axis 1 before pausing.
- Missing regression tests: P2-1 (buffer during stun or cinematic), P2-2 (checkpoint regression), P2-3 (pause during finale) and a broken-contract fallback test for P1.
