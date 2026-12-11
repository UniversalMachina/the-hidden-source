# M2 independent technical review

Reviewer `/root/reviewer`, role F. Date 2026-12-10, round 1.

## Actual inspection and execution

Read `scripts/holiday/player.gd`, `scripts/holiday/enemy.gd`, `scripts/holiday/moving_platform.gd`, `tests/holiday/gameplay_test.gd`, `reviews/holiday/GAMEPLAY_LEVEL_AUDIT.md`. Independently ran:

```powershell
& 'D:\AnniveseryGame\tools\godot\Godot_v4.5.1-stable_win64_console.exe' --headless --path 'D:\AnniveseryGame' --script res://tests/holiday/gameplay_test.gd
```

Observed Godot 4.5.1 stable official runtime: **27 checks passed, 0 failed, process exit 0**. The reviewer reran the actual engine rather than relying on the author's reported results. This test sends Godot Input action events and advances real physics. It is not a keyboard-device test or human playthrough.

Validated feet-aligned collision; acceleration to 350px/s; stopping; held jump height 146.26px versus early-release 58.32px; aerial second jump and third rejection; ledge coyote time; landing input buffer; dash speed and single airborne charge; attack signal/cooldown; knockback and damage immunity; fall/last-health recovery; disabled-player input; ground enemy patrol/defeat/fade; moving-platform carrying; 200px horizontal gap; 105px rise across a 110px gap.

## Findings and verdict

| ID | Severity | Evidence | Correction / acceptance |
|---|---|---|---|
| M2-01 | P2 coverage limitation | Tests call attack signal and direct enemy damage independently; main pickup, attack hit detection, level exits and save/load are outside this test. | Run integrated main-scene tests for actual interaction and persistence. Do not label the entire M2 gate complete until pickup/checkpoint integration passes. |
| M2-02 | P2 coverage limitation | `Input.action_press` exercises movement action handling, not actual physical keyboard/controller event mapping. No controller device was exercised. | Verify mapped keyboard events and controller focus/mappings in integrated tests; actual controller hardware remains unverified unless connected and tested. |
| M2-03 | P2 animation limitation | Ten named animation states exist; several are one pose, run has four frames and no animation playback has yet been reviewed. | Inspect native motion capture and effect timing for jump/landing/dash/attack. Static artwork is insufficient to claim animation quality. |

No P0/P1 defect found in the inspected standalone movement/combat components. **PASS for standalone core engineering and coastal-geometry capability. M2 integration remains pending** for collectibles, persistent checkpoints and real input mapping. No claim of player enjoyment, 60 FPS at1080p, controller hardware support or release readiness.

Required independent relationship: gameplay engineer audited level designer's actual coastal data in GAMEPLAY_LEVEL_AUDIT.md; reviewer F has independently checked gameplay engineer's implementation here. The level designer's reciprocal movement review is still separately required.

## Integration follow-up — revised direct-entry build

Independently read and reran `tests/holiday/integration_test.gd` with `--headless --audio-driver Dummy`: **24 checks passed, zero failures, exit0**, with no visible window or sound. QA writes use dedicated `qa_integration_*` filenames rather than recipient saves. Verified direct platformer entry, silent defaults and no running music stream, minimal HUD node count, new-game reset, actual overlap pickup/idempotency, pickup persistence, checkpoint activation/fall restore, exit requirement, Continue restore, attack resolution, pause/resume, scripted coast-to-finale transition, replay, malformed/out-of-range save recovery, repeated atomic Windows save replacement and settings persistence. The transition test seeds collectible state; it is not a full playthrough.

Wrote and independently ran `reviews/holiday/reviewer_regression.gd`, also headless with Dummy audio: **7 checks passed, zero failures, exit0**. This verifies physical-key D event mapping (synthetic event, not hardware), body-centered moth contact, cinematic walk/victory state across physics ticks, finished flag actually saved to disk, finished-save relaunch, and credits replay clearing completion on disk. The first reviewer-run assertion mistakenly inspected a button after its UI had been freed; the test retained the prior existence boolean and then passed. No product code was changed for that test correction.

**Updated verdict: PASS for M2 core and coastal integration.** Existing P1 contact-center, cinematic-state and completed-save replay findings are resolved and independently verified. The level-designer reciprocal movement review is recorded in M2_LEVEL_DESIGN_REVIEW.md. Actual controller hardware, human enjoyment, first-time duration, rendered v2 animation and release packaging remain unverified. M3 is a separate open gate.
