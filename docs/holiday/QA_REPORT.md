# Independent QA report — development build 0.3

Date: 10 December 2026. Independent reviewer: `/root/reviewer`, technical role F and separate visual/gameplay role G passes. Implementation owners and reciprocal reviews are recorded in docs/holiday/AGENT_RESPONSIBILITIES.md. This report is evidence of a **development review build**, not finished-gift approval.

## Version 0.3 running refinement

Independent current review: `reviews/art-studies/RUN_ANIMATION_AUDIT.md`. The simpler v2 look is preserved. The run-only v3 atlas uses anatomical anchors and deliberate flight clearance. Independent pixel measurement reduced horizontal eye-landmark range from 12.610 to 3.760 source pixels (approximately 6.43 to 1.92 logical pixels), about 70%. This is a measured asset correction, not a claim of native perceived smoothness.

Independent final source runs passed: 23 animation, 10 presentation, 31 gameplay and 27 integration checks, plus all three actual-input routes (36 stars, three lanterns, zero respawns; 297.17 simulated seconds). Playback now follows surface displacement, preserves stride through brief attacks, avoids stationary cycling, responds correctly at low analog input and resumes gait on moving landings. Interpolation configuration, camera order, respawn resets and moving-terrain transform attachment are tested.

The exported 0.3 EXE/PCK independently passed 23 animation and 10 focused asset-contract checks: both JSONs, selected v3 atlas, 4×2 grid, 192px cells, pivot, v2 idle/attack restoration and valid frame IDs. Packaged presentation also passed all 10 checks after correcting an external test-helper path; no production code changed for that harness correction. New ZIP integrity will be audited separately. See the run audit for exact runtime hashes and logs named `RUN03_*`.

RUN-01 alignment defect is resolved. **Residual P2:** passing/flight limb identity remains imperfect. Native high-refresh appearance, planted-foot feel, actual play enjoyment and final gift quality remain unverified. Silent GIFs are sprite previews, not gameplay recordings. No native window or audio was used.

Final 0.3 packaged traversal also independently passed via the external actual-input route harness: all three chapters,36stars, three lanterns, finale, zero respawns,297.17simulated seconds, exit0. Log: `reviews/holiday/RUN03_PACKAGE_ROUTE_LOG.txt`. This specifically validates the 0.3 EXE/PCK after the interpolation changes; it does not establish human play feel or first-time duration.

## Retained 0.2 full-game baseline

The evidence below records the earlier full-game/packaging milestone. The 0.3 source regression results above supersede its source-check counts; older package/ZIP hashes remain historical.

## Verdict

**PASS for inspected core systems, three-level integration and headless Windows package construction. Full gift release: NOT APPROVED.** The user rejected the first art/UI direction. V2 replaces it with simpler original silhouettes and a minimal interface. After that correction, the user prohibited visible game launches and audio playback during the workday. All subsequent execution was headless with Dummy audio; no revised native gameplay screenshots, audible review or human playthrough were fabricated. M3 rendered quality and M5 full polish remain open; the lead explicitly continued provisional content production while those checks are deferred.

The original reference board and personal photographs were absent. Direct reference fidelity and character likeness are unverified. The original 10–20 minute target remains unmeasured.

## Executed and inspected evidence

| Evidence | Actual result | Limits |
|---|---|---|
| Official editor `--version` | Godot 4.5.1 stable official `f62fdbde1`; independently executed | Root reports editor/templates matched official SHA-512; reviewer verified running version |
| `tests/holiday/gameplay_test.gd` | Independent latest rerun: 31 checks, 0 failures, exit 0 | Includes moving-platform underside passage and landing regression; real physics and synthetic Input actions |
| `tests/holiday/integration_test.gd` | Independent latest rerun: 27 checks, 0 failures, exit 0 across 3 levels | Uses teleported overlap and seeded stars for transitions; not traversal |
| `reviews/holiday/reviewer_regression.gd` | Independent 7 checks, 0 failures, exit 0 | Synthetic physical-key event, contact/cinematic/save/replay regressions |
| `reviews/holiday/M2_LEVEL_DESIGN_REVIEW.md` | Level designer independently reran original 27 core checks and audited movement fit | Reciprocal movement review; does not self-approve authored level |
| `reviews/holiday/GAMEPLAY_LEVEL_AUDIT.md` | Gameplay engineer independently inspected initial coastal layout and checked gap/rise capability | Expanded routes require separate traversal evidence |
| `reviews/holiday/COAST_PLAYTHROUGH_LOG.txt` | Earlier 8,200px coast input-driven route:32.4 seconds,7 stars,7 gifts, 0 respawns, exit reached | Superseded short route; not timing evidence for expanded 22k/24k/23k maps |
| `tests/holiday/all_levels_playthrough.gd` | Independently passed source and final packaged EXE: all three levels, all 12 stars each, three chapel lanterns, exits and finale; zero respawns | Real Input traversal after normal spawn; no teleports; not a human playtest |
| Native Windows `build/LoveLoves/LoveLoves.exe --headless --audio-driver Dummy -- --smoke` | Independently launched from package folder; exit 0; 3 levels, pause/resume, finale and credits constructed | No GUI renderer, hardware controller or clean-machine graphics test |
| `reviews/holiday/PACKAGE_RUNTIME_LOG.txt` |3 levels loaded with 52/49/47 platforms and 27/22/21 pickups; SMOKE_PASS; no logged engine error | Construction is not complete gameplay |
| PE/version/icon inspection | x64 machine 0x8664; product name and version 0.2.0.0; embedded original star icon extracted | Executable is unsigned; icon visual is small/inset |
| Packaged executable with external integration harness | Independently ran the exported EXE/PCK with `--headless --audio-driver Dummy --script D:/AnniveseryGame/tests/integration_test.gd`: 27 checks passed, exit 0 | Stronger than release-stripped assert smoke; actual packaged resources, still teleported interaction testing |
| Packaged executable with external reviewer harness | Independently ran exported EXE/PCK against reviewer_regression.gd: 7 checks passed, exit 0 | Includes finished-save relaunch/replay; logs in reviews/holiday/FINAL_PACKAGE_REGRESSION_LOG.txt |
| V2 art | Viewed concept,24-pose heroine sheet,12-prop sheet, coast/forest/chapel/garden and transparent coast midground | Static asset approval only; no revised rendered scene approval |

QA file writes use dedicated filenames. Diagnostic flags are now processed before startup saving, so packaged smoke/capture modes skip progression writes. No recipient progress was intentionally replaced by these tests.

## Required behavior coverage

| Requirement | Status and evidence |
|---|---|
| Launch / new game | Headless source and packaged launch pass; direct play and reset pass |
| Run / variable jump / double jump / dash | Runtime pass; held jump 146.26px, short 58.32px, coyote/buffer/air-dash limits verified |
| Combat / damage / enemies | Attack resolution, cooldown, immunity, puff patrol/defeat and moth body-center contact pass |
| Collection / checkpoints / fall recovery | Actual overlap, idempotency, saved pickup, checkpoint and retention pass |
| Moving platform | Runtime carrying and collision-aligned position pass |
| Level transitions / final lantern logic | Three scripted integration transitions and independent actual-input expanded traversal pass, including all stars, exits and three chapel lanterns |
| Pause / settings | Pause freeze/resume, silent defaults and settings persistence pass; native slider layout/focus not visually verified |
| Keyboard | Action tests and synthetic physical D event pass; no revised human keyboard playthrough |
| Xbox-compatible controller | Mappings present in source; physical hardware and controller menu focus unverified |
| Window/fullscreen/resolution | Implemented; real display switching and readability unverified under no-window restriction |
| Save/load | Continue, corrupted/out-of-range fallback, repeated Windows atomic replacement, finished-save relaunch and replay pass |
| Ending / credits / exit | Headless construction and cinematic animation-state persistence pass; replay fixed and tested; native ending typography/composition unverified |
| Relaunch packaged application | Final refreshed EXE/PCK passes independent actual-input routes, 27 integration checks and reviewer regressions; Windows ZIP independently extracted and unpacked EXE headless relaunch passed |
|60 FPS at 1920×1080 | Unverified; headless timing cannot establish rendering performance |
| Audible music/effects | Original files and mute control implemented; no listening claim |
| Complete first-time 10–20 minute experience | Unverified; automated route speed is not a first-time human duration |

## Findings and remaining acceptance

| ID | Severity / status | Evidence | Required correction or acceptance |
|---|---|---|---|
| QA-GATE-01 | P1 final-release gate, open | No native rendered v2 playthrough after user rejected v1; only assets/headless checks exist | When user permits, inspect actual all-level motion/composition, interface, finale and 1080p frame pacing; correct and re-review defects |
| QA-01 | P2 pacing/design risk | Expanded level data frequently repeats 110px terrace sequences; coast adds only 4 stars after its first 8,200px | Human playtest route variation and length; trim empty travel or add meaningful variation rather than claiming duration from map length |
| QA-02 | P2 input evidence gap | Physical controller and native fullscreen/resize not tested | Test actual device/display behavior or retain limitation |
| QA-03 | P2 visual evidence gap | Earlier finale overflow was changed in source but no revised rendered capture exists; fiancé flip/scale changed similarly | Verify complete dedication, no clipped text, matched adult scale and mutual facing in actual rendering |
| QA-04 | P2 reference limitation | No original board/photos supplied | Do not claim likeness or direct fidelity |
| QA-05 | P2 metadata resolved | Hero source dimensions originally misstated | Art owner corrected manifest; independently reread actual 1254×1254 v1 source metadata |
| QA-06 | P1 resolved | Cinematic idle override, moth-origin collision and post-completion replay defects | Owner corrected; independent 7-check regression verifies all 3 fixes |

| QA-07 | P1 resolved | Moving-platform underside obstructed initial forest route | Owner fixed one-way collision; independent 31 core checks and complete actual-input routes pass |
| QA-08 | P2 resolved | Upper routes could bypass checkpoint activation | Owner changed activation to a narrow vertical column; independent final package integration and route now reach last checkpoint in every chapter |

No unresolved P0 or independently demonstrated P1 core-code defect remains in this review. This does not override the open P1 final-quality gate.

## Visual quality rubric

Scores apply only to the explicitly named inspected evidence. “Unverified” is deliberately not an invented numerical score. The brief's minimum 8/10 across all categories has **not** been established.

| Category | Score / status | Concrete evidence |
|---|---|---|
| Fidelity to supplied reference | Unverified | Original board absent; v2 concept follows later written direction |
| Character consistency |8/10 static assets only |24 poses retain loose curls, cape, plain tunic, complexion and boots; common run scale and normalized feet |
| Animation quality | Unverified |8 run frames exist; motion, foot sliding and transitions have not been rendered for review |
| Environmental beauty |8/10 static assets only | Four cohesive blue/teal tropical scenes with clear distinct coast, waterfall forest, chapel and flowering arch |
| Lighting and atmosphere |8/10 static assets only | Restrained warm windows/lanterns against layered dark silhouettes; real parallax/seams unverified |
| Gameplay readability | Unverified in revised runtime | Clear asset edges and sparse HUD source; no integrated v2 capture |
| Interface quality | Unverified in revised runtime | Direct play and minimal indicators verified headlessly; actual typography/resize not viewed |
| Movement responsiveness | Unverified subjectively | Objective physics, buffer/coyote, short/long jumps and recovery tests pass; human feel untested |
| Gameplay enjoyment | Unverified | No revised human playthrough |
| Cultural specificity and respect |7/10 documented direction | Verified Gabon geography and clear fictional boundaries; scenes remain broad tropical fantasy rather than verified local architecture/fashion |
| Christian thematic integration |8/10 static/source only | Intact chapel cross/stained glass, peaceful doves, final combat-free garden and attributed 1 Corinthians 13:13 |
| Emotional impact | Unverified | Dedication is supplied-name/general commitment copy; final sequence has not been experienced in rendered play |
| Overall production polish | Unverified; development status | Outstanding rendered, hardware, pacing and full-playthrough gates prevent gift-quality approval |

See reviews/holiday/M1_DESIGN_REVIEW.md, M2_TECHNICAL_REVIEW.md, V2_DIRECTION_REVIEW.md and M3_INITIAL_CAPTURE_FINDINGS.md for review history. Initial v1 screenshots are rejected historical evidence and must not be presented as the current build.

Final expanded-route/package evidence: `reviews/holiday/M4_M6_DEVELOPMENT_AUDIT.md`. Actual-input simulation took 96.65s coast, 101.62s forest and 98.17s chapel (297.17s including transitions), with all 36 stars and no respawns. This approximately five-minute knowledgeable automated route does not establish the original 10–20 minute first-time experience. Final checkpoint indices are 7/6/6, confirming the upper-route activation correction.

Archive evidence: `reviews/holiday/ARCHIVE_AUDIT.md`. Both Windows and source ZIPs passed independent CRC/member checks. Unpacked EXE/PCK hashes match the tested runtime; unpacked headless relaunch passed with exit 0. A documentation-only final packaging pass adds that audit while preserving runtime hashes. No native rendered v2 screenshot or audio verification is implied.
