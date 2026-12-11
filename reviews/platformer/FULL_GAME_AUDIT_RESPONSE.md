# Response to the full-game audits (10 December 2026)

This covers `FULL_GAME_CODE_AUDIT.md` and `FULL_GAME_LEVEL_AUDIT.md`. Both were written by independent reviewers who did not build the code. Each finding below is marked as fixed or left as-is. Every fix was re-checked with the headless tests.

## Code audit

| Finding | Status |
|---|---|
| P1-1 A broken heroine contract crashes the game | Fixed. Contracts are validated: required clips plus `attack.gameplay.active_frames`. A bad final heroine falls back to the temporary atlas. A relative atlas path and a PNG that hasn't been imported yet both load. Tested in `asset_slots_test`. |
| P1-2 A broken effect contract crashes | Fixed. The effect falls back to its placeholder for the rest of the run. Tested. |
| P2-1 Buffered presses fire during hurt stun or the finale | Fixed. Actions need control, and buffers clear on damage, respawn and cinematic. Tested. |
| P2-2 Checkpoints move backwards and allow heal farming | Fixed. Checkpoints only move forward (`highest_checkpoint`). Tested. |
| P2-3 Pause or restart races the finale | Fixed. Pausing is blocked while a level is finishing, completion signals are ignored outside play, and `load_level` frees any ending. Tested. |
| P2-4 Music doesn't loop | Fixed. `AudioDirector` forces looping on Ogg, MP3 and WAV. |
| P2-5 Import step not documented | Fixed. Documented in `ASSET_SLOTS.md`. PNGs that haven't been imported now load from disk when running from the project folder. |
| P2-6 Final heroine never validated | Fixed. A runtime check, plus `asset_slots_test` checks whichever heroine contract is active. |
| P2-7 Save loader aborts on mistyped values | Fixed. Each field is type-checked and falls back on its own. |
| P2 Respawn rules undocumented | Fixed. `LEVEL_FORMAT.md` has a "Respawn rules" section. |
| P2 Hurtboxes tied to placeholder sizes | Kept by design. Gameplay sizes are gameplay data, not art size. `ART_ASSET_REQUESTS.md` states the world-pixel bodies the art must fit. |
| P3 Leak warning (orphaned ColorRects) | Fixed. |
| P3 Dead code (unused signals, functions and constants) | Removed or put to use. `SFX_IDS` now warns on unknown ids, and `ui_move`/`ui_accept` are wired to the pause menu. |
| P3 `fall_out` never emits `died` | Fixed. |
| P3 Hazard fade timing | Fixed. The fade and vanish use the actual respawn duration. |
| P3 Goal kind default / exit walk direction | Fixed. Goal kind is asserted, and the walk heads toward the arch and stops short of the camera edge. |
| P3 Duplicated fonts, keyboard-only hints, hard-coded credits | Fixed. Fonts come from `AssetLibrary.font()` (with a slot), hints show both keyboard and controller, and credits live in `assets/game/credits.txt`. |
| P3 Magic numbers, integer division, fragile pause layout | Fixed: knockback and camera constants named, float comparison, and the menu uses a `CenterContainer`. |
| P3 Project identity | Fixed. `config/name` is "The Hidden Source", so the save moves to that folder. |
| Export ships `.md` files | Fixed: `*.md` is excluded. |
| Test quality | The thorn slot test now uses the real slot path, the pause test holds input, and regression tests were added. |

## Level audit

| Finding | Status |
|---|---|
| P2 The level 5 elder gate can be cleared with jump + leap | Fixed for every level. Gate collision now extends 3000 px above the drawn wall. Level 5's bounds were also raised. |
| P2 The elder can be stun-locked | Fixed. The elder has poise 2 (it shrugs off every other hit) and counters with a wind-up after a stagger. Tested. |
| P2 The first dash chasm in level 2 is the tightest window | Fixed. The chasm is now 300 px (the second stays 340), and the dash hint says it works in mid-air. |
| P3 Level 3 checkpoint gaps | Fixed. Checkpoints added at the lift landing (3450, 200) and the ferry dock (5640, 300). |
| P3 The camera loses her during jump + leap | Fixed. Bounds tops raised: level 3 to -1260, level 4 to -560, level 5 to -1000. |
| P3 Level 5 subtitle echoes the ending | Changed to "Carry it home." |
| P3 Few sprouts in the finale | Fixed. Six fixed sprouts rise around the source, plus one wherever a husk fell. |
| Accepted | The level 4 L-slab bypass (jump + dash + leap) stays as a skilled shortcut. |

## Not verified

The game has not been played by a person, and no rendered engine pixels have been checked, because no windows are allowed. Feel, readability and the look of temporary art are unreviewed. `build/source-level-preview/` is a trace-driven mockup, not engine footage.

## Menu and HUD review (`MENU_HUD_REVIEW.md`), after the user's first play

| Finding | Status |
|---|---|
| P1 HUD, menus and end screen sized 0×0 (anchors set after entering the tree) | Fixed with `set_anchors_and_offsets_preset`. `game_flow_test` asserts each fills the screen. |
| P1 A controller couldn't confirm or go back in menus | Fixed. Controller A is added to `ui_accept` and B to `ui_cancel`, and B backs out of or resumes the pause menu (only while paused, since B is also dash). Tested. |
| P2 Chapter select silently replaced the journey | Fixed. It asks for a second press while a journey is in progress, and a chapter starts fresh stats. Tested. |
| P2 End-screen buttons were live while invisible | Fixed. They are disabled until the fade-in completes. Tested. |
| P2 Stick down threshold too low | Fixed. `move_down` deadzone is now 0.6. |
| P2 Menu input during fades; fade hidden under menus; early unpause | Fixed. GUI input is disabled during fades, the fade draws on its own top layer (50), and restart or main menu from pause stays paused until the cut. Tested. |
| P3 Hints count down while paused | Fixed. |
| P3 "Husks freed" counted again after a restart | Fixed. Counts commit only when a level is finished. |
| P3 Hard-coded layer number | Fixed (`PhysicsLayers.ONE_WAY_NUMBER`). |
| P3 Arrow glyphs missing from the bundled font | Fixed. Labels now say "Arrows", "Up" and "Down". |
| P3 Stale docs and marker comments | Fixed. |

## Environments review (`ENVIRONMENTS_REVIEW.md`), after the user asked for multiple environments

| Finding | Status |
|---|---|
| P1 Level 4 platform tops decorated with thorn vines that look like the hazards | Fixed. Level 4 platform tops now have soft moss and pale fungus caps, the ground and edge are lighter, and the near-layer thorns sit lower. |
| P1 Levels 1 and 3: the lit top of the near layer's bottom band looked like a ledge across pits | Fixed. The near layers now end in a plain dark band starting at screen ~555, below the ground line, with no lit edge. |
| P1 Level 1 sky seam (sun halo didn't wrap) | Fixed. The sun and moon halos use wrapped distance. |
| P2 Level 4 far thorn arcs broke at the tile edge | Fixed. The arcs are smooth periodic curves. |
| P2 Level 4 too dark | Fixed. The sky is lighter, with mist behind the play area and lighter rock. |
| P2 Level 2's dry fall was hard to see | Fixed. It now has a notched lip, a bleached streak, a cracked basin and dry stripes on the distant mesas. |
| P2 Level 2 acacia crowns at the heroine's head height | Fixed. The trees are taller (crowns at screen ~210-270) and a little lighter. |
| P2 Level 3 giants see-through, with a pale bar | Fixed. The giants are opaque with a solid core, and the stone ground is darker. |
| P2 Level 1 red flowers in the heroine's band | Fixed. The flowers are lower (screen 478-530) and desaturated. |
| P3 Face texture faint seam every 256 px | Fixed (2D periodic noise). |
| P3 Partly opaque top row on Level 1's middle layer | Fixed. The canopy fades out at the top, and edge fills now need the whole row to be opaque. |
| P3 Previews used Level 1 water and no edge lines | Fixed. |
| P3 Stale "V9" wording in `ASSET_SLOTS.md` | Fixed. |
| P3 Top-strip tufts cut every 512 px; ledge undersides step at tile edges | Open. `terrain.gd` crops the top strip at block-dependent offsets, so final art should keep its tufts away from the strip's ends. Minor. |

## Second full audit (`FULL_GAME_AUDIT_2.md`) and the user's second play, 11 December 2026

The user reported that the health drops didn't go down when they kept dying. Reproduction: water and falls lowered the drops correctly. Thorns touched again during the 1 s blink after a hit cost nothing, so repeated thorn deaths looked free.

| Finding | Status |
|---|---|
| User: health didn't go down | Fixed. Thorns always cost a drop. A lost drop bursts red and the row shakes, and losing the last drop shows "Out of water…". A controller test covers it. |
| User: bring back the original environment art | Done. Level 1 uses the original painted V9 sunset forest plates, cross-faded at the wrap with an eased sky above. Level 2 moved to bleached midday heat so the two stay distinct. |
| User: start fullscreen | Done. Fullscreen is the default; old saves start fullscreen once. F11 or Alt+Enter switches it anywhere. |
| User: cleaner, modern menus | Done. The title screen is left-aligned over a dark wash. Sub-pages are cards. Settings has switches and sliders that show their value. Controls is a table with key caps. A version is shown on the title screen. |
| User: asset folder clearly lists what's needed | Done. All 28 asset folders exist, each with a generated `TODO.md`. The checklist starts with a progress table by folder, and `assets/game/README.md` says where to start. |
| P1 Controller B closes the pause menu and dashes | Fixed. `heroine.ignore_menu_presses()` ignores buttons held from the menu until they are released, and new presses for two ticks. It also stops A on "Resume" making her jump. A game-flow test covers it and fails without the fix. |
| P2 Three hints over gaps (L4 leap, L5 dash, L5 leap) | Fixed (moved onto the run-up). The level test now checks that every hint zone is mostly floor. |
| P2 No pause on focus loss | Fixed. Alt-tab while playing opens the pause menu (tested). |
| P2 HUD didn't redraw while paused | Fixed. |
| P3 End screen removed at once on "Begin a new journey" | Fixed. It stays under the fade, and the HUD hides when the ending starts. |
| P3 "Returns to a checkpoint" counted thorn returns | The label now reads "Returns to safety", which is what it counts. |
| P3 "Reach the sacred rock and kneel" | Now "Reach the sacred rock". |
| P3 Husk could freeze with her straight above | Fixed. It keeps its heading when the horizontal distance is zero. |
| P3 LEVEL_FORMAT out of date; L4 checkpoint 2 past gate 1 | Fixed in code: reloading from a checkpoint keeps the husks before it freed and their gates open, and husks freed before a checkpoint count toward the journey stats when she reaches it (tested). The docs now describe this and the elder's half-health speed-up and stagger rule. |
| P3 Dead code | Removed `sword_struck`, `first_control()`, `show_titles` and `start_level_override`. |
| P3 Repeated menu helpers | Moved to `MenuKit.page()` and `MenuKit.first_focus()`. |
| P3 Holiday header and icon; Godot icon on the .exe | Fixed. There is a new temporary icon (`tools/art/make_icon.py` → `assets/icon/`), and the export preset now sets the .exe icon. The final icon is a new required asset (`ui/app_icon.png`), making 101. |
| P3 Loose git objects | `git gc` was run and the temp files removed. |
| Repo layout | Reorganised. Holiday code, scenes, tests and docs are under `*/holiday/`; the art-study prototypes are under `*/prototypes/` and `docs/art-studies/`; reviews are filed by area. `AGENTS.md` is a short current handoff, and its history moved to `docs/art-studies/HISTORY.md`. |

## The user's notes on 1.1.0, 11 December 2026

| Note | Status |
|---|---|
| Keep the jungle ("garden") for level 1 and move the original art to level 2 | Done. Level 1's scenery is byte-identical to 1.0.0's. Level 2 uses the original painted V9 sunset plates, with their distant waterfall recoloured to a dry streak, and V9-matched terrain, water and character light. |
| Menus: keep the previous centred position; lose the blue highlight, borders and drop shadows; cleaner and more modern | Done. The menus are centred again as plain type, with no boxes, borders or shadows. Items rest in soft ivory; the selected one turns white with a short ivory underline. Sub-pages and the pause menu sit on a dark veil. The switches and sliders are ivory, and the key caps have no borders. Measured headless: every page fits at 1280×720. Not seen rendered by the agent. |
