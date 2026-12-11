# Full game audit 2: The Hidden Source (11 December 2026)

This is an independent, read-only audit. All checks ran headless with `--audio-driver Dummy`; no window was opened and no audio played. Probes live in the session scratchpad, not in the repo. The flow probes ran on a `git archive HEAD` snapshot, because the live `menu_kit.gd` was mid-edit at the time and `main_menu.gd`/`pause_menu.gd` briefly failed to compile. `scenes/game.tscn` loads again in the live tree. This audit leaves out the issues the other agent is already fixing: free thorn hits, weak hurt feedback, the level 1 plates, fullscreen default, menu restyle, asset TODOs and the docs move.

## Test baseline (live tree, before the menu edits)

| Test | Result |
|---|---|
| platformer_controller | 49/0 |
| level_routes | 100/0 |
| platformer_animation | 23/0 |
| platformer_presentation | 9/0 |
| asset_slots | 29/0 |
| game_flow | 45/0 |

- No WARNING or ERROR lines appeared apart from the intentional ones in asset_slots: the bad fx/hit JSON and the heroine contract missing `attack`.
- No "ObjectDB instances leaked" at exit.
- The old holiday tests all passed at HEAD: animation 23, presentation 10, gameplay 31, integration 27. They only exercise the old `main.tscn` game. Since they are now being moved to `tests/holiday/`, re-run them after the move. A grep of the moved files found no stale `res://scripts|scenes/*.gd|tscn` paths.

## P1: player-facing bugs

1. **Controller B closes the pause menu and fires a water dash on the same press.**
   - Where: `game.gd:257`. B is both `ui_cancel` and `dash`. Resume happens on the B *press*, so the next physics tick sees `dash` held while `_prev_held` (frozen during pause) says it was not, and buffers a dash.
   - Probe (level 3, has dash): Start opens the pause menu, then B. Result: unpaused, `is_dashing()` true, she moved 206 px. This can throw her into water, thorns or a husk.
   - A on the Resume button does not cause this, because buttons fire on release (rise 0.07 px).
   - Fix: back out or resume on release, i.e. `event.is_action_released("ui_cancel")` in that branch. Alternatively, have `_resume()` call a new `heroine.ignore_held_buttons()` that sets `_prev_held` from the current `Input` state and skips `is_action_just_pressed` for one tick.

## P2: should fix

2. **Three hint zones sit over the gap, not over the run-up**, so the instruction only appears mid-air or after falling. Share of each zone where she can stand:
   - L5 "Jump, then Dash across the water": `level_05:68`, x 1420–1720, 5%. That span is all water from 1400 to 1720.
   - L5 "Jump, then Leap near the top": `level_05:70`, x 2340–2480, 22% (only the 14 px lips). This is the thorn shaft.
   - L4 "Jump, then Leap near the top": `level_04:105`, x 6860–7000, 22%. Also the thorn shaft.
   - The same hints in L1, L2 and L3 correctly cover the approach (100%).
   - Fix: L5 → `1200..1400` and `2160..2340`; L4 → `6700..6860`. Consider a `level_routes_test` check that each hint zone is at least 50% standable ground.
3. **No pause when the window loses focus.** There is no `NOTIFICATION_APPLICATION_FOCUS_OUT` handling anywhere in `scripts/platformer`. The user plays at work: after an alt-tab, husks keep patrolling and contact-damage her.
   - Fix: in `game._notification`, on focus out with `state == "playing"`, not paused and not `level.finishing`, set `get_tree().paused = true` and call `pause_menu.open(save)`.
4. **The HUD freezes while paused.**
   - Where: `hud.gd:66-72`. It returns before `queue_redraw()`, so toggling "Show controls on screen" in the pause menu, or switching between pad and keyboard labels, does not show until the player resumes.
   - Fix: call `queue_redraw()` before the paused early-return. Only the timers should stop.

## P3: polish, consistency, code health

5. **The end screen vanishes before the fade.**
   - "Begin a new journey" calls `_leave_menu`, and `game.gd:123-125` frees the ending at once. Probe: `ending == null` at fade 0.03. The frozen finale and the HUD (drops, controls bar) pop into view for about 0.45 s.
   - Fix: drop the early `queue_free` from `_leave_menu`; `load_level()` and `open_main_menu()` already free it.
   - Also set `hud.visible = false` in `_on_story_finished`. Today the HUD stays visible behind the 0.94-alpha end overlay.
6. **The "Returns to a checkpoint" stat is mislabelled.**
   - Where: `ending.gd:102`, docs README "End screen". `respawned` also fires on every thorn return to safe ground (`game.gd:170`).
   - Fix: count only checkpoint returns (connect `died` plus water and pit falls), or rename the stat to "Returns" / "Times rescued".
7. **The L5 objective "Reach the sacred rock and kneel" (`level.gd:193`) names an action that has no button.** Kneeling happens automatically on arrival. Suggest "Reach the sacred rock".
8. **A husk can freeze in place.**
   - Where: `thorn_husk.gd:112/125/134`. `direction = signf(dx)` becomes 0 when dx is exactly 0, for example with her directly above on the L5 escape ledges. The husk then lunges nowhere and patrols at speed 0 until it sees her again.
   - Fix: `if dx != 0.0: direction = signf(dx)`.
9. **The level format doc does not match the code or the levels.**
   - `LEVEL_FORMAT.md:46` says the elder's wind-up drops "once it is wounded". The code (`thorn_husk.gd:96`) waits until half health (3 of 6 HP), and the doc never mentions the poise rule (every other hit is absorbed).
   - L4 checkpoint 2 (x 3660) sits past gate 1 (x 3520) whose guards stand before it. That breaks the doc's own rule "never behind a gate whose guards stand before it". It is harmless for movement, but after a Restart or Continue those two husks respawn behind the closed gate, and the `husks_freed` count for the visit (`_level_husks_freed`, reset in `load_level`) can never include them.
   - Fix: reword the rule, or bank husks freed into the save at each checkpoint.
10. **Dead code:**
    - `heroine.sword_struck` (`heroine.gd:16`, emitted at 357) is never connected.
    - `settings_panel.first_control()` is unused.
    - `game.show_titles` and `start_level_override` (`game.gd:11-12`) are set by no caller or test. Either remove them or use them in `game_flow_test`.
11. **Duplicated UI helpers** belong in MenuKit during the restyle:
    - `_centered()` (hud, main_menu, ending)
    - `_first_button()` vs `_first_focus()` (pause_menu, main_menu)
    - `_page()` (both menus)
12. **Repo and export hygiene:**
    - `project.godot` still starts with `; Love Loves — A Holiday Night` and uses the holiday icon `assets/art/v2/icon.png`.
    - The "Windows — The Hidden Source" preset sets no icon and has `application/modify_resources=false`, so the exe shows the Godot icon.
    - `.git` holds 2033 loose objects, no packs and 7 `tmp_obj_*` garbage files: run `git gc`.
    - `output/` (4 MB of art-study stills) is still tracked.

## Verified OK (no action)

- **Thorn returns:** every thorn strip and pit in L1, L4 and L5 returns her to grounded, thorn-free ground 55–105 px before the hazard.
- **Fast fall onto one-way surfaces:** no tunnelling onto any one-way ledge or moving slab, including the L3 lift at six phases and the L4 L-slab at three.
- **Lift:** riding the L3 lift from the ledge lip carries her cleanly.
- **Layout:**
  - No respawn point is within reach of a husk lunge.
  - No husk hurtbox reaches through a closed gate.
  - Gate collision extends 3000 px up.
  - The floor is continuous, or has water, under every gap, so nothing falls out of bounds without the kill line.
  - Abilities cannot be skipped, because springs are 600 px trigger columns.
- **Camera:** clamping keeps her head on screen at the highest jump plus leap in L1–L5.
- **Game flow:** pausing is blocked during fades, the exit walk and the finale. Saves survive bad types per field.
