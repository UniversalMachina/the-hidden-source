# Platformer M1 audit: The Dry Falls

Date: 10 December 2026. Independent technical and gameplay review. I did not change any implementation file.

**Scope:** `scripts/platformer/*.gd`, `data/source_level.gd`, `scenes/source_level.tscn`, the temporary contract and atlas in `assets/art/temp/heroine_timing/` (with `tools/art/prepare_temp_heroine.py`), and the platformer tests and autopilot. The code was read at about 10:55–11:07. The implementer kept editing during the review.

**Two fixes landed during the review and are included here:**
- The thorn gate is now `Rect2(4760, -400, 46, 730)`. My first probe ran against the old 190 px gate: a leap from the cliff top put the feet at about y=26, which is above the old gate top (y=140). The current gate is a full-height wall, and the probe confirmed she cannot cross it (stopped at x 4746).
- Spring and checkpoint triggers are now 600 px tall columns. Jumping or leaping over a spring can no longer skip an ability.

**What I ran (headless only, `--headless --audio-driver Dummy`; no window, no audio):**
- `tests/platformer_controller_test.gd`: 37 checks, 0 failures. The autopilot route finished in 22.5 s.
- `tests/platformer_animation_test.gd`: 23 checks, 0 failures. Cadence: 156 drawing changes in 15 s; the busiest second had 13.
- `tests/platformer_presentation_test.gd`: 9 checks, 0 failures. Largest camera step 14.5 px per tick.
- Scratch probes, since deleted (`tests/review_tmp_*.gd`), covering: leaping over the gate, interpolation of the camera's canvas transform, chained attacks, jumps buffered during an attack, dashing into a wall, attacking in the air then landing, jump + leap stacking, falling into a pit while dashing, and hurt knockback.
- Preview video: `build/source-level-preview/level-preview.mp4`, `closeup-run.mp4` and `contact-sheet.jpg` appeared only at the end of the review. I did not inspect them because the review was stopped. The preview is an external mockup built from `trace.json`, not engine pixels.

---

## P0: blocks the milestone

None found in the current snapshot. The leap over the gate, which would have let the player skip the encounter, was P0-adjacent and is now fixed (see above).

## P1: should fix now

### P1-1. A chained sword swing hits with no impact drawing and no `sword_impact` event
- **Where:** `heroine.gd:177-178` and `:266-270` start the swing. `heroine.gd:393` calls `animator.play(state)`. `drawing_animator.gd:98-99` ignores `play()` for the clip that is already showing unless `restart=true`.
- **Evidence (probe):** attack at tick 0, then attack again at tick 16, 20 or 24, all after the cancel frame:
  - `attack_time` resets to 0 and the gameplay hit window reopens 5 ticks later.
  - The animator never restarts. On every active tick of the second swing it shows frame 4, the recovery drawing.
  - `sword_impact` fires only once, so there is no slash effect for the second hit.
  - Example for a second press at tick 16: active on ticks 21-30 while the displayed frame is `attack f4` throughout.
- **Why it matters:** it breaks the core milestone contract that the hit window is aligned with the impact drawing and comes from the same data. The existing test covers a single swing only, so it passes.
- **Fix:** call `animator.play("attack", true)` from `_start_attack()`, or have `_animate` restart when it sees `_attack_entered`. Add a test for a chained swing.

### P1-2. Attack presses are dropped, including on the cancel-frame tick itself (off-by-one)
- **Where:** `heroine.gd:174-177`. `can_cancel_attack` is evaluated before `_update_attack` advances `attack_time`, and there is no attack buffer.
- **Evidence:** a second press on tick 14 or 15 does nothing. On tick 15 the cancel drawing (frame 3) is already on screen, but the check reads `attack_time` = 0.233 < 0.25.
- **Why it matters:** players mash the button. A swing that silently does not happen reads as unresponsive.
- **Fix:** add a short attack buffer (about 0.1 s), as already done for jump. Alternatively, compare against `attack_time + delta`.

### P1-3. A jump pressed early in a swing is lost
- **Where:** `heroine.gd:185`. `JUMP_BUFFER` (0.12 s) is shorter than `attack_cancel_time` (0.25 s).
- **Evidence:** a jump pressed on tick 2 of a ground swing never happens. Presses on ticks 9-15 jump on tick 16, as designed, but at tap height if the button was released (the jump-cut rule).
- **Fix:** either:
  - hold the jump buffer while `attacking and not can_cancel_attack`, or
  - let jump cancel from the impact frame onward.

  Decide deliberately and test it.

### P1-4. The movement-independence claim overstates what the test proves
- **Where:** `tests/platformer_animation_test.gd:197-212`.
- **What the test does:** it sets `drawing_rate = 24` after `_ready()`, which has already derived the attack timeline at 12 Hz. It then stops at tick 600, explicitly before the sword section.
- **What the game actually does:** gameplay does depend on exposure data:
  - attack duration, the 0.35× planted-swing speed (`heroine.gd:220`), and the cancel gate on jump, dash and leap all come from attack exposures;
  - `land_remaining` comes from the land clip.

  That dependence is intended for hit timing, but the label "movement and collision are identical at 12 and 24 drawings/s" is broader than what was tested.
- **Fix:** relabel the check, for example "locomotion (non-attack) is independent of drawing cadence". Add a separate test showing that the attack timeline re-derives from the contract when exposures change. Moving the attack to frame 4 in a fixture would show the hit window move with it.

## P2: later

**`heroine.gd`**
- Landing in the middle of an air attack: speed drops from 300 to about 105 px/s within about 6 ticks, and the grounded attack drawing stays up (probe: `attack/300/A` then `attack/105/G`). Consider keeping air momentum for an attack that started in the air.
- State priority: `run` outranks `land` (`:387-390`), so the land drawing appears only when landing while stopped. The run phase always restarts at frame 0 on re-entry (`drawing_animator.gd:103`). That is acceptable but undocumented.
- Jump + leap stacking puts the feet at y≈-118 above the cliff (330). The head reaches -190, within 10 px of the camera's top limit (-200). The leap alone reaches about 312 px. Clamp the stacking or raise the camera limits.
- A ground dash does not set `air_dash_used` (`:251`). Dashing off a ledge and then air dashing after the 0.5 s cooldown gives two dashes in one airtime. I found this by reading only; it is likely harmless now but affects future gap sizing.
- An air dash into a wall hovers at a fixed y for the full 0.2 s (probe). Ending the dash on wall contact is a cleaner choice.
- `held` uses `enabled`, not `controllable` (`:170`), so apex hang still applies during hurt stun. Trivial.
- Input taps shorter than one physics tick (`:143`) cannot be verified headlessly.

**`drawing_animator.gd`**
- Distance mode (`:127-134`) samples on the 12 Hz grid and may skip indices above 300 px/s. Skipped frames drop their events: a `footstep` on frame 0 or 4 is missed at 450 px/s.
- A looping clip with one drawing never re-fires its frame-0 event (`:150`, `_show` with `changed=false`).
- Contract schema limits for final art:
  - one shared `cell_size` and `pivot` for every clip;
  - no per-frame offset or pivot override;
  - `atlas_sha256` is never checked at load;
  - no schema-version check;
  - `vframes` is inferred by rounding the texture height.

  Add a per-frame `offset` field and a runtime hash or version warning before the final art arrives.
- Changing `drawing_rate` after load does not re-derive the owner's attack timeline. Only tests do this today; document it or emit a signal.

**`thorn_husk.gd`**
- `can_damage()` includes `recover` (`:46`), which the header describes as the husk resting open to a counterattack. Contact still hurts in that state. The sword's spacing window (37-106 px between centres) makes this fair, but a contact-safe recover would read better.
- The husk only turns towards the heroine when it notices her (`:78-79`). It has no collision with terrain and relies on its authored span, so it cannot adapt to new layouts.
- Dead husks stay in group `sword_target` (they are only hidden).
- Knockback on the heroine is mild: about 35 px measured.

**Level, tests and assets**
- Any checkpoint change restores full health (`source_level.gd:171-176`). Walking back to an earlier stone heals, and earlier stones stay lit.
- Foreground leaves (z 40) draw over the heroine (z 10). With the camera at its lower limit, the leaf band starts at about screen y 562, which is the heroine's feet line. Nothing checks for occlusion.
- Test-label overclaims:
  - "busiest second ≤15" allows 15, not 12;
  - the pivot test skips the run flight frames by assumption;
  - the white-texel check only looks for RGB > 0.96 (the ivory line colour is by design; the import also uses `fix_alpha_border`).
- Missing test coverage:
  - chained or buffered attacks;
  - a jump during an attack;
  - ground dash then air dash;
  - leap + jump height ceiling;
  - checkpoint backtracking.
- Licensing is preserved: CC0 notice, `License.txt`, source zip, and a "TEMPORARY" label in both contract and code. Water effects are separate from the heroine (`water_fx.gd`).

---

## Verified by headless runs (mine)
- All three suites pass: 37/23/9 checks, 0 failures.
- Route: abilities are introduced in order, both husks die, the gate opens before restoration, and there are no falls.
- Exposure model:
  - idle changes drawing every 15 ticks;
  - the run shows 12 drawings/s at 300 px/s and 6 at 150 px/s;
  - the run never exceeds 12/s;
  - the first drawing of a clip gets full exposure;
  - a single swing's hit window opens on the same tick as the impact drawing.
- Camera interpolation: `root.get_canvas_transform()` changes within physics ticks in proportion to the interpolation fraction (207 of 232 multi-frame ticks). The camera side of the parallax reasoning holds. Layer positions match −factor × camera travel to 0.0002 px on the physics tick.
- Gameplay checks:
  - the gate cannot be crossed, even with jump + leap;
  - a dash into a wall stops cleanly;
  - a pit fall during a dash respawns correctly;
  - P1-1, P1-2 and P1-3 reproduce as described.

## Verified by reading only
- The flip mirrors about the pivot (`drawing_animator.gd:177`).
- Interpolation is reset for the heroine, camera, backdrop holders and leaves on respawn (`heroine.gd:342`, `source_level.gd:229-239`).
- The level runs after the actors (priority 10).
- The source only completes once the gate is open.
- Every pit has a water trigger plus a kill height (`kill_y`).
- I found no soft-lock with the current gate, columns and the 140/130 px return steps.

## Not verifiable under the no-window rule
- Rendered smoothness of canvas-item interpolation for the heroine and parallax layers. The interpolation runs in the RenderingServer and cannot be observed from script.
- Feel at 120/144 Hz and on real input devices, including taps shorter than a tick.
- Visual quality and readability: the foreground occlusion, the 12 Hz stand-in drawings, and the preview video, which I did not inspect.
