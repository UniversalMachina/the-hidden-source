# Full-game level audit: The Hidden Source, levels 1 to 5

Independent gameplay and level-design review, 10 December 2026. I did not build this game. All evidence comes from headless runs (`--headless --audio-driver Dummy --fixed-fps 60`). No window, media or audio was used. I did not edit any project file. The probe scripts are in `C:\Users\ericd\AppData\Local\Temp\claude\s\797465275714\scratchpad\levelaudit\`:

- `sweep.gd`: takeoff-window sweeps for every required jump.
- `special.gd`: gate skip, platform overlap, elder fight, height above the camera, and continuing from every checkpoint.

Each probe instantiates `scripts/platformer/world/level.gd` and drives only `heroine.scripted_input`.

Baseline: `tests/level_routes_test.gd` passes (100 checks, 0 failures, 172.9 s of game time). With `--fixed-fps 60` it takes about 7 s of wall time. Without the flag it runs in real time.

## Summary

| ID | Pri | Level | Finding |
|---|---|---|---|
| F1 | **P2** | L5 | Jump + leap clears the closed elder gate. The whole finale fight can be skipped, and the ending then has no sprouts |
| F2 | **P2** | L5 | The elder can be stun-locked: 6 hits in about 2 s, with no wind-up after the first hit |
| F3 | **P2** | L2 | The very first use of the dash is a 340 px water chasm with the tightest ability window in the game |
| F4 | P3 | L3 | Falling into the ferry pool sends her back to checkpoint 3, about 13 s plus a ferry wait. The lift shaft sends her back across the brow chasm |
| F5 | P3 | L3/L4/L5 | Jump + leap carries her whole body above the camera bounds for 0.5–0.9 s |
| F6 | P3 | L1–L5 | Small items: hint text, checkpoint notice ranges, the "wait" echo between the L5 subtitle and the ending, toe-riding platforms |

**No P1 was found.** The remaining route completes from every checkpoint of every level (16 of 16). No reachable pocket is inescapable, and no crush geometry exists.

## 1. Completability and soft-locks

- **Continuing from each checkpoint.** For every checkpoint k ≥ 1, I rebuilt the level at k with `abilities_before(i)` plus the springs placed before k (as `game.gd` restores them). I then played the rest of the route.
  - All 16 complete with no falls, thorns or respawns. Examples: L3 cp2 in 43.5 s, L4 cp2 in 33.1 s, L5 cp3 in 10.6 s.
  - L4 cp2 (3660) is behind gate 1. On resume that gate is closed and its guards are alive. Husk 2's lunge is clamped at x 3470 and its hurtbox ends at 3493, short of the gate at 3520. Resuming there is safe.
- **Pockets.**
  - Every gap between solids is water, a thorn pit filling its whole floor (checked with body/inset geometry), or below `kill_y`.
  - Pockets with walls on both sides all have exits: the L3 basin (leap 260 out to the left, or jump + leap out to the right), the L3 ferry landing (leap up the 240 px shoulders), and the L4 ledge between the slabs (both slabs dock there).
  - Thorns return her to ground she stood on within the last 0.25 s; moving platforms are excluded from that history. In 20 forced thorn hits the return point was always on the dock ledge.
- **Moving platforms.**
  - She stood with her body overlapping the 4 px overlap strip of the L4 L-slab (x 5004), of the L3 lift at both ends (x 3552 and 3706), and of the slab-1 dock (3790), for a full period each.
  - She was never pushed sideways, trapped or hurt. At 3552 she "toe-rides" the lift up to −400 and back, and at 5004 the L-slab lifts her 40 px. Both are harmless.
  - Nothing solid sits above the top stops of the lift or the L-slab, and slab 1 travels with a fixed 250 px of headroom. No crush is possible.
- **Out of bounds.** She cannot reach the top of any boundary rock or roof. She can, however, rise above the camera; see F5.

## 2. Sequence breaks

- **F1 (P2), L5 gate, Rect2(4350, −680, 46, 380).**
  - From the guardian floor (−300), jump + leap reaches feet y −747 with the gate still closed. The takeoff window is 165 px (T 4170..4335).
  - From escape ledge 2 (y −420) she reaches −867.
  - Live-enemy probe: run → ledge 1 → jump + dash to ledge 2 → jump + leap at 4120. She passed x 4400 with the gate closed and both guards alive, took 0 damage, and the only event was `restored`.
  - The finale sprouts only appear for defeated enemies, so this path shows none. A player who has learned "jump + leap up walls" in L3 and L4 will naturally try it here.
  - She can also land on top of the gate at −680, which is entirely above the view.
  - `thorn_gate.gd` says gates are "tall enough that nothing can leap over it". The LEVEL_FORMAT rule ("top must reach bounds.position.y") does not guarantee this.
  - **Fix:** gate `Rect2(4350, -1100, 46, 800)`. That is 233 px above the highest reach, and the structure test still passes because −1100 ≤ −680. Optionally also apply the bounds fix in F5. Update the doc rule to "gate top ≥ 150 px above (highest standable y within 450 px − 460)".
- The other gates are safe, measured as reach versus gate top: L1 320/−400, L2 210/−400, L3 −167/−1000, L4 gate 1 140/−400, L4 gate 2 −127/−400. No gate can be passed underneath; every bottom is flush with the ground.
- **L4 slab 1** (530 px of thorns under the roof) cannot be bypassed. Jump + dash, and jump + dash + leap bonking off the roof, both found no window.
- **Known and accepted:** the L4 L-slab bypass with jump + leap + dash has a 165 px window (T 4395..4560).
- **Springs** use 600 px trigger columns over solid ground, so none can be skipped. `abilities_before()` also re-grants by level index.

## 3. Difficulty, fairness, blind jumps, checkpoints

**Takeoff windows.** In these sweeps the takeoff must be grounded; coyote time, which adds about 30 px, is not counted. Jump is held for 0.6 s and right is held throughout. The tightest are:

| Obstacle | Window | Failure cost |
|---|---|---|
| L4 thorn pit 1000–1180 (jump) | 60 px / 200 ms | thorns: return to safe ground (cheap) |
| L1 stream 4520–4690 (jump) | 70 px / 233 ms | 1 drop, back to cp2 at 4000 |
| L2 chasms 1980–2320 and 3220–3560 (jump + dash) | 70 px / 233 ms with route timing; 95 px when dashing at the apex | 1 drop, back to cp1 or cp2 |
| L3 brow chasm 3000–3340 (jump + dash) | 70 px; leap + dash 50 px | 1 drop, back to cp2 |
| L1 stream 3000–3160, L2 water 900–1060 | 80 px | 1 drop |
| L4 and L5 jump + dash under roofs and over water | 90 px, or 115 px at the apex | 1 drop, nearby checkpoint |

Leaps and jump + leaps are generous at 205–325 px. The L3 basin wall gives 325 px and is a good place to teach.

**Blind jumps:** none. With the camera steady (80 px look-ahead, 150 px lift, clamped to bounds), the landing point of every swept jump is on screen at mid-window. The L3 lift top and ferry far shore start off-screen, but she rides to them.

**Checkpoint segments** on the route, in seconds:

| Level | Segments |
|---|---|
| L1 | 8.7 / 5.8 / 2.8 / 7.2 |
| L2 | 5.5 / 1.5 / 6.5 / 9.0 |
| L3 | 3.5 / 6.8 / 12.5 / **22.5** / 7.0 |
| L4 | 9.6 / 6.4 / **19.1** / 5.6 / 4.4 / 8.1 |
| L5 | 4.9 / 3.3 / 1.5 / 10.7 |

The long L4 segment only risks thorns, which return her to safe ground, so it is fine.

**F4 (P3), L3.**
- Missing the ferry drops her into the pool (5900–6700) and sends her back to cp3 (3780, −400). From there she must leap the crown, descend 4 shoulders and wait up to 10 s for the ferry again. This happens even though the husk on the face stays dead.
- The lift shaft (3560–3700) sends her back to cp2. She must redo the 233 ms brow jump + dash and then wait up to 9 s for the lift.
- **Fix:** add checkpoints `Vector2(5640, 300)` on the ferry landing and `Vector2(3450, 200)` on the lift ledge (inserted in x order).

**Enemies.**
- No husk patrols next to thorns or a drop. Every span ends at least 60 px from an edge. Knockback moves her only about 26 px.
- Nothing can lunge at her from off-screen: notice range is 230 px (420 px for the elder), against 560–720 px of visible ground.
- Several checkpoints sit inside a husk's notice range, so the husk winds up as soon as she respawns. Lunges are clamped to the patrol span, so none of these can hit her:

| Checkpoint | Distance to husk span start | Clamped lunge stops at |
|---|---|---|
| L1 cp3 (4850) | 150 px | 5000 |
| L3 cp4 (6820) | 140 px | 6960 |
| L4 cp3 (5060) | 200 px | 5260 |
| L4 cp5 (7540) | 220 px | 7760 |

  Cosmetic only (P3). Optionally move these checkpoints 60–100 px left.
- **F2 (P2), L5 elder.**
  - Any hit staggers it for 0.22 s, then it rests for 0.95 s. Each further hit restarts that cycle.
  - Probes: the autopilot killed it 2.2 s after the first hit with 0 wind-ups and 0 damage taken. Simple attack mashing killed it in 2.1 s after the first hit, with 0 wind-ups and 1 hit taken while closing in.
  - The finale enemy is therefore easier than an L4 gate trio. The 1350 px arena and the escape ledges are good: the elder sees her there (dy 120 < 160), but its hurtbox top at −412 never reaches her feet at −420.
  - **Fix (code, `thorn_husk.gd`):** give the elder poise, for example staggering only on every second hit, or going from stagger straight to wind-up once wounded.

## 4. Teaching

- **Sword:** L1 stone (safe), then a lone husk on open ground. **Leap:** L3 spring with 380 px of safe ground before a 215 px window. **Jump + leap:** taught in the safe L3 basin. **Roof blocks a leap:** shown first at the L3 brow. **Moving platforms:** the L3 lift, then the ferry. **Thorns:** first on flat ground in L1. All good.
- **F3 (P2), L2.**
  - The dash spring (1700) is 280 px from the first 340 px water chasm. The player's first dash must be a jump + dash with a 70–95 px window.
  - The hint (`InputSetup.ABILITY_HINTS`) gives only keys and never says the dash works in mid-air. A ground dash off the edge always fails, because coyote time runs out during the 0.2 s dash.
  - **Fix:** make the first chasm 300 px. Change water to `Rect2(1980, 680, 300, 420)` and the far-side solid to `Rect2(2280, GROUND, 940, 500)`, keeping chasm 2 at 340 as the test. Add "(also in mid-air)" to the dash hint.
- Nothing required is untaught. The L4 L-slab (ride across, then up) is new but sits in the "combine everything" level.

## 5. Story beats

The subtitles run as follows:

1. "The forest remembers water."
2. "Where the river used to sing."
3. "They have waited a long time."
4. "Hold on to what you were given."
5. "Beneath the stone, it waits."

Then the finale: three gifts leave her for the source, sprouts grow where husks fell, and the ending lines play ("The water had never left / … someone willing to give it back / … the forest wakes").

The arc reads as intended. Sacrifice and redemption are shown through action, and L4's "hold on" sets up L5's giving back. The theme stays subtle. Two P3 notes:

- (a) The L5 subtitle almost repeats ending line 2. Consider an image-led line such as "The stone is cracked; listen." so the ending keeps its reveal.
- (b) There are at most 2 sprouts, and none after F1. "The forest wakes" would land better with a few fixed sprout points on the summit as well as the defeated husks. This is a code change in `level.gd` `_update_finish`.

## 6. Other P3 notes

- **F5.** Jump + leap puts her whole body above the camera bounds: L3 crown for 0.90 s (feet at −1107, bounds top −900), L4 pillar for 0.53 s (−467 against −400), L5 for 0.53–0.87 s. Fix by raising the bounds tops and keeping the bottom:
  - L3: `bounds Rect2(-260, -1260, 8260, 2020)`.
  - L4: `TOP := -560.0` with bounds height `760 - TOP`. The gates follow TOP automatically.
  - L5: `TOP := -1000.0` with bounds height `760 - TOP`, which also fixes F1 because the gate uses TOP.
  - Check that the parallax sky covers the taller views.
- Toe-riding: standing 6–8 px over the lift or the L-slab carries her. This is harmless and can stay.

## What this audit does not establish

- These are scripted inputs, not human play.
- Windows assume a grounded takeoff and a fixed input strategy.
- Feel, readability of the telegraphs and the visuals were not judged, because rendering is not possible under the no-window rule.
