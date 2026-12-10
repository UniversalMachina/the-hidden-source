# Menu / HUD / end screen / drop-through review (10 December 2026)

Independent read-only review of the menu, HUD, objective, drop-through and ending changes. Everything ran headless with `--audio-driver Dummy`. No window was opened and no audio played. Probe scripts are in the session scratchpad (`menureview/*.gd`).

Existing tests all pass: `game_flow_test` 39/0, `platformer_controller_test` 48/0, `level_routes_test` 100/0 (174 s of routes). The tests do not cover the two P1 problems below.

## P1: broken or confusing for the player

**P1-1. Every full-screen UI root has size 0×0, so most of the UI draws off-screen or not at all.**
`hud.gd:27`, `main_menu.gd:29`, `pause_menu.gd:19` and `ending.gd:31` call `set_anchors_preset(PRESET_FULL_RECT)` in `_ready()`, after the node is already in the tree. With `keep_offsets=false`, Godot keeps the current 0×0 rect. The probe printed anchors `[0,0,1,1]` with offsets `[0,0,-1280,-720]` and `size=(0,0)` for the HUD, main menu and pause menu. The size stays 0 after a root resize. A control given the same preset *before* `add_child`, or `set_anchors_and_offsets_preset` after it, measured 1280×720.
- HUD: the controls bar is drawn at `y = size.y - 22 = -22`, so it is invisible. This is the feature the user asked for. The objective pill, hint and title card are centred on x=0, so about half of each is cut off. All fades (`draw_rect(Rect2(0,size))`) draw nothing: level transitions, respawn fades and the start fade.
- Main menu: the panel sits at the top left (probe: x=0, y=150) instead of centred. The title is centred on x=0, so half is off-screen. The dark overlay is missing, and the drifting background draws one tile at most.
- Pause menu: no shade, and the panel sits at (0,0).
- End screen: the overlay is invisible. The closing lines are drawn at `y = size.y*0.47 = 0` (above the screen) and x<0. "The End" and its buttons sit at the top left over the still-running level.
- Fix: use `set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)` in those four `_ready()`s. Add a game_flow check that `hud.size == get_viewport().get_visible_rect().size`, and the same for the menus. I applied the fix inside the probe only: the main panel lands at (424,279) 432×311, below the 64 px title (baseline 150, tagline 194). Chapters lands at y 217–652, Controls at 252–617, the end screen is 566 px tall and fits in 720, and the controls bar is 720 px wide (634 with pad labels). Nothing overlaps.

**P1-2. Controllers cannot activate or cancel anything in any menu.**
In Godot 4.5 the built-in `ui_accept` is only Enter / KP Enter / Space, and `ui_cancel` is only Esc. The probe printed both InputMaps. `InputSetup.ensure()` does not add pad buttons. The probe confirmed that the d-pad moves focus, but pad A on "Chapters" did nothing (Enter worked), and pad B on a sub-page did nothing.
- A controller player cannot start a journey, cannot use the pause menu (only Start resumes) and is stuck on the end screen. Pad A skips the closing lines through `jump`, but cannot press a button.
- Fix: in `InputSetup.ensure()`, add `JOY_BUTTON_A` to `ui_accept` and `JOY_BUTTON_B` to `ui_cancel`. Also make `pause_menu` treat `ui_cancel` like `back()`/resume. Today only the `pause` action is handled (`game.gd:222`), so pad B on a pause sub-page goes nowhere. Because pad B is also `dash`, consume `ui_cancel` only while a menu is open.

## P2

- **P2-1. Chapter select silently overwrites the saved journey.** `game.gd:96-98` sets `save.abilities = abilities_before(index)` and `load_level` overwrites `save.level/checkpoint`, with no confirmation. "New journey" asks first, but this path does not. Stats also carry over: `play_time`, `respawns` and `husks_freed` are never reset for a chapter run. Fix: use the same "press again to confirm" step when `in_progress`, or run chapters as a separate session that does not touch the save.
- **P2-2. The end-screen buttons are live while invisible.** `ending.gd:63-65`: `_show_screen()` focuses "Begin a new journey" when `modulate.a` is 0. Pressing Space/Enter twice quickly skips the lines and immediately starts a new journey without showing the stats. Fix: grab focus, or ignore accept, until the fade reaches 1 (for example 0.3 s after `lines_time()`).
- **P2-3. The analog `move_down` deadzone is 0.25** (`input_setup.gd:46`; the probe showed stick y=0.3 counts as pressed). Running diagonally on a one-way ledge and pressing A drops her instead of jumping (`heroine.gd:204`). Slight downward drift in the air also triggers the fast fall (`heroine.gd:219`). Fix: give `move_down` a deadzone of about 0.6, or require `down` to dominate the horizontal axis.
- **P2-4. Menus still accept input during the 0.45 s fade.** After Continue, Quit, or another chapter can still be pressed: `_transition` replaces `_after_fade` and the menu stays visible and focused. The fade is also invisible in the menu, because `hud.visible=false` (`game.gd:83`) and the HUD sits *below* `main_menu`/`ending` in `_ui_layer`. Leaving the menu or the end screen therefore snaps. Fix: release focus or set `main_menu.process_mode=DISABLED` at `_leave_menu`, and draw the fade on its own top-most `ColorRect`. Pause → Restart/Main menu also unpauses 0.45 s before the cut (`game.gd:59-64`), so the player can still move or die during the fade. Keep the tree paused until the fade completes.

## P3

- The HUD runs with `PROCESS_MODE_ALWAYS`, so hint and title timers keep running while paused and hints expire behind the pause menu (`hud.gd:58-60`).
- Stats: `husks_freed` counts again after pause → Restart. Per LEVEL_FORMAT.md:28 the level rebuilds and the husks return, so the count can exceed the number of husks. "Returns to a checkpoint" also counts thorn returns to safe ground (`heroine.gd:406`).
- Drop-through: a jump buffered in the air while holding down drops her through the ledge she lands on (`heroine.gd:204`). Down+jump while straddling a one-way edge and solid ground consumes the jump without dropping (`_start_drop` clears `buffers.jump`). No current level has one-way ledges touching solid tops (probe), and the routes pass. Dropping from the L3 moving slab worked, and the mask came back after the drop and after `fall_out()` + respawn.
- `heroine.gd:269,297,472` hard-code layer `3`. Derive it from `PhysicsLayers.ONE_WAY` (for example `collision_mask |= / &= ~PhysicsLayers.ONE_WAY`).
- The comments say "drawn over any art" (`thorn_gate.gd:90`, `thorn_husk.gd:31`), but a parent's `_draw` renders *under* its child animator. The gate pips at `rect.end.y-150` would be hidden by an installed `prop_gate`. Use a child node with a higher z_index or `show_behind_parent` on the animator.
- The L5 gate objective says "thorn husks" although the guardians are elder and husk kinds. The gate prompt is otherwise correct in all 5 levels (probed positions: hint zones, 300 px before each gate, near the goal, the "N left" count, and "Walk into the stone arch / Reach the sacred rock").
- The bundled Nunito has no ← → ↑ ↓ glyphs (`has_char(0x2190)=false`). The bar's "↓ + Space" and "A D / ← →" rely on the OS fallback (`allow_system_fallback=true`), which works on Windows but is fragile. Consider "Down + Space".
- `show_page(name)`/`_page(name)` shadow `Node.name` (warnings). The title string is duplicated in `main_menu.gd:93` vs `game.gd:6`. `game.gd:207` is a convoluted ternary. Ending/menu cleanup is duplicated in `_leave_menu` and `load_level`.
- New-journey confirm: "Start over? Press again to confirm" stays armed after focus moves away. Reset it on `focus_exited`.

## Docs vs code

- README.md:34 says "After the ending, pressing jump starts a new journey". That is outdated: jump now only skips the lines, and the buttons choose.
- README.md:33 says "Launching again resumes there". Launch now shows the main menu with Continue. The saved fields also omit stats and show_controls.
- README.md:76 says `ui/` holds "HUD, pause menu, ending and credits". It also holds the main menu, settings panel and menu kit.
- ASSET_SLOTS.md:49 says "Volumes come from the pause menu". The main menu also sets them.
- ASSET_SLOTS.md:38 gives the logo a width limit only. A logo taller than about 220 px reaches the menu panel (the logo is drawn from `150 - h*0.6`). State a maximum height.
- LEVEL_FORMAT.md:23 (hint priority, 760 px) matches `level.gd:34,179-195`.

## Verified OK

- Keyboard focus: first focus is set on every page (New journey when there is no save, the first chapter, the Music slider, Back on Controls, Resume). Down-arrow reaches Back/Quit. Esc goes back from main-menu and pause sub-pages, and Esc on the pause main page resumes.
- Continue is hidden when nothing is in progress and labelled with the level title.
- Fullscreen is guarded for headless. Settings save on every change.
- Pause is ignored during the exit walk and the finale.
- `play_time` counts only while `playing` and unpaused. Stats reset on a new journey.
- No Space/jump leak into gameplay: buttons fire on release, and the paused heroine never sees `just_pressed`.
- `using_pad` switches on pad button / axis > 0.5 and on key or mouse.
