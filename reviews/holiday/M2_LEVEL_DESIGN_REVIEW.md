# M2 movement fit — independent level designer review

Reviewer: `/root/creative`, role D. Date: 10 December 2026. Round 1.

This is an independent review of role B's movement implementation. I authored the coastal layout, so this report does not self-approve that layout; role B's separate `GAMEPLAY_LEVEL_AUDIT.md` covers it.

## Evidence inspected and executed
Read actual `scripts/holiday/player.gd`, `scripts/holiday/enemy.gd`, `scripts/holiday/moving_platform.gd`, `data/levels.gd` and `tests/holiday/gameplay_test.gd`. Inspected the retained runtime log and gameplay engineer's coordinate audit. Independently reran:

```powershell
& 'D:\AnniveseryGame\tools\godot\Godot_v4.5.1-stable_win64_console.exe' --headless --path 'D:\AnniveseryGame' --script res://tests/holiday/gameplay_test.gd
```

Observed Godot 4.5.1 stable, process exit 0, **27 checks passed, 0 failures**. These are real physics/input-action tests. They are not a human playthrough, real controller test or integrated rendered game review.

## Findings and acceptance
| ID | Severity / status | Actual evidence | Correction and acceptance |
|---|---|---|---|
| D-M2-01 | Passed | Independent run measured full jump rise 146.26px and short jump rise 58.32px. Coastal terraces rise 85–105px; the runtime test lands on a 105px rise across a 110px gap. | Movement fits intended introductory terraces with useful vertical margin. Preserve these constants or rerun reachability when changing them. |
| D-M2-02 | Passed | Actual player crosses a 200px same-height gap using one held jump. Coast's three ground gaps are 160, 180 and 200px; double jump and dash remain available. | Mandatory coast traversal does not demand maximum double-jump/dash execution. Integrated camera must show takeoff and landing. |
| D-M2-03 | Passed | Acceleration reaches 350px/s; braking stops within ten physics frames. Coyote input works after leaving a ledge; buffered input fires after landing; second aerial jump works and third is rejected. | Controls provide appropriate forgiveness for the planned audience. Subjective responsiveness still requires actual play. |
| D-M2-04 | Passed | Dash advances over 95px in eight physics frames; second airborne dash is rejected. Source restores dash on landing. Attack emits immediately and cooldown rejects spam. | One simple attack and one air dash fit the level vocabulary. No additional combat mechanic is needed. |
| D-M2-05 | Passed | Source applies 1.35s invulnerability; independent test rejects repeated damage, observes expiry and restores checkpoint/full health immediately after a fall or lethal hit. | Recovery is fast enough for small channels and optional upper paths. Main must assign safe checkpoints and preserve collected items. |
| D-M2-06 | Passed | Independent test confirms moving platform carries player; source uses collision-layer 1 AnimatableBody2D with physics synchronization and current render rect. | Suitable foundation for forest crossings after M3; authored endpoints and waiting positions require separate route review. |
| D-M2-07 | P2 integration check | Existing tests emit attack and inspect enemy defeat separately. Main pickup/contact/attack-range logic, checkpoint assignment, saves and exits are not exercised by this harness. | Integration tests must verify stars at body height, nearby attack defeat, no distant hits, real checkpoint activation, fall retention and exit threshold. Do not call those systems passed from this report. |
| D-M2-08 | P2 pacing risk | At 350px/s, the 8,200px coast has a 23.4s unobstructed run baseline; collecting and exploration add unknown duration. | Measure a complete unassisted first-time playthrough. Increase meaningful route/exploration content if the requested 10–20 minute whole-game duration is not met. No duration claim yet. |
| D-M2-09 | P2 presentation check | Tests run headless and use Input.action_press rather than keyboard/controller hardware. Art animation, camera visibility, audio, terrain appearance and user enjoyment were not observed. | M3 requires rendered screenshot/recording review and interaction evidence. Controller mapping needs device-level verification or explicit limitation. |

## Verdict
**PASS for M2 player movement and recovery fit to the coastal vertical slice.** No P0/P1 movement blocker found in the inspected scripts or independently repeated physics checks. Main integration, visual quality and pacing remain unapproved. This pass supports finishing the coastal slice; it does not permit skipping M3 or claim a completed gift release.
