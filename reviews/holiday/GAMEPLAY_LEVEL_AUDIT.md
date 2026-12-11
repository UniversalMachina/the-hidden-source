# Gameplay engineer audit of coastal level data

Reviewer role B, 10 December 2026. This is an independent review of role D's `data/levels.gd`, not self-approval of movement implementation. Movement requires separate F and D review. Evidence: inspected actual coast coordinates and ran `tests/holiday/gameplay_test.gd` in official Godot 4.5.1 stable. Runtime output retained in `reviews/holiday/GAMEPLAY_RUNTIME_LOG.txt`.

## Scope and verdict

**PASS for coastal geometry and basic progression placement.** No P0/P1 geometry defect found. This is not approval of integrated pickup handling, presentation, full gameplay duration, controllers or the final game, which were not available in this test. The test arena uses the actual player/moving-platform/enemy scripts with direct Godot Input action events and real physics; it is not a human playthrough.

| Finding | Severity | Evidence | Correction / acceptance |
|---|---|---|---|
| Required ground gaps fit measured jump ability | Passed check | Coast ground gaps are 160px (1080–1240), 180px (3500–3680), 200px (4890–5090). Runtime test crossed 200px using one held jump, without double jump or dash. | Preserve readable landing surfaces and do not enlarge mandatory gaps without retest. |
| Upper routes are reachable without precise edge tricks | Passed check | Consecutive authored rises are 85–105px with 90–120px horizontal gaps. Runtime test reached a 105px rise across a 110px gap. Full held first-jump rise measured 146.26px; double jump remains available. | Integrated camera and art must not hide landings. |
| Eight stars support six-star exit policy | Passed check | Eight entries, required_stars=6. Every star is 45–50px above an authored platform, within its horizontal footprint. Two stars are on the ground path; upper tiers offer the remainder. | Main pickup collection should compare to the player body center, not only the feet. Final exit requires an integrated test. |
| Enemy patrols stay on safe ground and clear checkpoints | Passed check | Puff extents 2090–2270, 3975–4165, 5590–5810, 6630–6830 all remain within ground. Checkpoints at2510 and6320 are clear of patrols. | Keep collision/contact semantics consistent with puff feet origin. |
| Target duration remains unverified | P2 risk | 8200px length at350px/s is about23.4 seconds of unobstructed running; detours add play time, but map length alone cannot establish10–20 minutes across the final game. | Record a complete first-time playthrough once all content exists; tune meaningful exploration and route density if short. Do not claim a measured duration yet. |
| Keyboard-only tutorial copy needs controller-aware presentation | P2 | Coast messages name A/D, Space, J and Shift. Project design promises controller support. | UI can transform prompts for active controller or show complete controller help. Verify actual hardware separately. |

## Movement evidence available for independent review

29 runtime checks passed, 0 failed after the scripted-animation regression addition. Coverage: feet collider, acceleration/braking, full and short jump (146.26px and58.32px), double-jump/triple rejection, coyote time, prelanding buffer, dash speed/air recharge rule, immediate attack/cooldown, damage knockback/invulnerability, checkpoint restoration after fall and health loss, disabled input, disabled run/victory animation overrides, puff patrol/defeat, moving-platform riding, maximum coastal gap and raised-platform reach.

This evidence does not cover artwork animation quality, actual keyboard/controller device mapping, main save/load, main collection and exit logic, camera composition, audible audio, or user enjoyment. Those remain assigned to integration and independent technical/visual reviews.

## Integrated coastal route — subsequent evidence

`tests/holiday/coast_playthrough.gd` instantiates the actual main scene, sets `capture_mode=true` **before** adding it to the scene tree, then starts a fresh in-memory game. Therefore `_ready`, checkpoints and pickups cannot overwrite the user's progression. The harness drives real Godot movement/jump/attack actions and dispatches the exit interaction through `Input.parse_input_event`; it never assigns the player's position after normal spawn.

Executed headlessly with `--audio-driver Dummy`, respecting the user's later requirement for no visible launches or audio playback. Latest retained verbose output: `reviews/holiday/COAST_PLAYTHROUGH_LOG.txt`.

Observed result: **PASS**, seven stars, seven gifts, second checkpoint reached, zero respawns, full health throughout recorded waypoints, and actual exit transition into the finale. Automated route time was32.4 simulation seconds (32.457 wall seconds). This is a predetermined optimal route, not a first-time human play duration or evidence of enjoyment.

An integration inspection found that36px-thick elevated platforms100px above ground left64px clearance for the66px player collider, causing possible two-pixel side snags on the lower route. The lead changed elevated platforms to one-way collision. The complete route above passed after that change. No claim is made that all underside cases have been independently device-tested.

The first harness run showed ObjectDB/resource cleanup warnings at shutdown. Explicitly freeing the instantiated game and advancing three frames before quitting removed them on the verbose rerun; no game-code resource change was required. The second run had no cleanup warning/error.

**Updated integration verdict:** PASS for this authored coast route, natural star/gift collection, checkpoint activation, combat-assisted traversal and exit progression. Save persistence, controller hardware, visual animation quality, frame-rate target and first-time play duration remain separate checks. New minimal presentation and regenerated art still require visual review; this input test does not approve them.

## V2 animation integration regression

The player now loads `assets/art/v2/hero_sheet.png`:1152×768, six columns by four rows of192px cells. Run uses eight authored poses at14fps at full speed, with gently eased cadence during acceleration/deceleration. Attack uses three poses at15fps within its existing0.22s presentation window. Feet pivot96,176, scale0.51 and sprite offset(0,-40.8) are unchanged. No body squashing, physics retuning or artificial pose interpolation was added. Disabled run/victory presentation overrides still work.

Visually inspected the actual v2 contact sheet for row mapping and consistency; this is a static inspection, not approval of animation in motion. Reimported through headless Godot and reran the29 core checks with the v2 texture loaded:29 passed,0 failures, no runtime errors. Current `GAMEPLAY_RUNTIME_LOG.txt` contains that run. Enemy loading prefers v2 props and temporarily falls back to the original assets while the v2 prop handoff is incomplete; final visual acceptance must ensure no mixed styles remain.

## Expanded three-level audit — latest evidence

This section supersedes the earlier coastal-only geometry and test counts. Read the actual expanded `data/levels.gd`: coast22,000px, forest24,000px and chapel23,000px, each with12 restoration stars and10 required. Wrote `tests/holiday/all_levels_playthrough.gd` to traverse every static raised platform in horizontal route order, cross every ground gap, attack using input pulses, collect stars naturally, light the chapel lanterns with dispatched E actions and use each real exit. The harness does not assign position, collected IDs, health or checkpoint after normal spawn. It sets capture mode before `_ready`, so it cannot write player progression. `tests/holiday/coast_playthrough.gd` now invokes the same current harness for just the expanded coast rather than preserving outdated six-star assumptions.

Executed with official Godot4.5.1, `--headless --audio-driver Dummy --fixed-fps60` (argument syntax: `--fixed-fps 60`). Fixed FPS disables wall-clock synchronization while preserving60Hz simulation steps. No visible desktop launch, sound playback, recording or rendered-performance claim.

| Chapter | Actual upper platforms landed on | Stars naturally collected | Simulation time | Respawns | Exit |
|---|---:|---:|---:|---:|---|
| Coast |38|12/12|96.65s|0|E advanced to forest|
| Forest |35|12/12|101.62s|0|E advanced to chapel|
| Chapel |34|12/12|98.17s|0|All3 lanterns lit with E; E advanced to finale|

Total route297.17 simulation seconds,7.59 wall seconds under the deliberately accelerated test runner. This is an authored optimal route and **not a first-time human play duration**. The10–20 minute experience target remains unverified. It would be inaccurate to call the7.59s wall time game duration or performance at1080p.

### Focused attempts and corrections

1. Attempt1 traversed all expanded coast geometry and collected12 stars with no respawns, but the harness sent E while Gerly was still descending from the final terrace. Corrected the harness to wait for real ground contact within exit range. No game-code change was needed. Original log retained in `ALL_LEVELS_PLAYTHROUGH_ATTEMPT1.txt`.
2. Attempt2 passed the entire coast and transition. The forest route then struck the underside of a moving ledge above the4800–5000 gap and fell. Inspection confirmed moving ledges were solid while static raised ledges were one-way. This was a real collision inconsistency. Original log retained in `ALL_LEVELS_PLAYTHROUGH_ATTEMPT2.txt`.
3. Changed only moving-platform collider behavior to one-way with8px margin, matching static raised ledges. Added actual-physics regressions for jumping upward through a moving platform and then landing on its top. The third full route passed all three chapters as tabulated above. Current `ALL_LEVELS_PLAYTHROUGH_LOG.txt` has the complete successful run. `GAMEPLAY_RUNTIME_LOG.txt` now records **31 checks passed,0 failures** including the new regressions.

| Finding | Severity/status | Evidence | Correction and acceptance |
|---|---|---|---|
| Moving ledges could unexpectedly block the jump used to cross a forgiving ground gap | P1 corrected; independent verification required | Attempt2 failed in forest segment2; solid mover collider contrasted with static one-way ledges. | One-way collider implemented. Third full route and two new regressions pass. Reviewer F/D must independently rerun; Windows export must include the fix. |
| All authored static upper platforms and stars are reachable with actual input | Passed route check |107 raised platforms landed on,36 stars naturally collected, every chapter exited, three chapel lanterns lit. | Preserve results when changing movement constants or level geometry. |
| Raised route can bypass ground checkpoints | P2 | Optimal forest run ended with checkpoint index4 (x15300) despite reaching x23900; later ground lanterns lie below the upper route. | Consider a wider vertical checkpoint activation region or position a lantern on the common route; verify intended recovery distance with a human playthrough. Current data is playable, but an upper-route fall near the end can require substantial retraversal. |
| Mechanical variety and pacing still need human review | P2 | Many raised groups use successive100–110px rises and200px ground gaps. The complete optimal route is approximately4m57s; moving platforms are optional. | Evaluate enjoyment and10–20min first-play pacing when visible testing is allowed. Do not inflate a duration claim from map length or this scripted route. |

**Verdict: PASS for input-driven reachability and actual progression through all three authored chapters.** This is role B's independent audit of role D's level data. The mover correction is my implementation and is explicitly not self-approved for final release; it needs independent revalidation. Visual cohesion, smoothness as perceived in motion, controller hardware,1080p frame rate and first-time enjoyment remain outside the silent headless evidence.
