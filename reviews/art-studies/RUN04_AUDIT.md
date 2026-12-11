# Running proof-of-concept audit — version 0.4

Independent reviewer: `/root/reviewer`. Scope: the user's rejected 0.3 running appearance and a new single-illustration cutout-rig prototype. This is not a whole-game release review. No visible desktop game launch or audio playback is authorized; static art, silent previews and headless checks are permitted. A numerical pass does not establish appealing motion.

## Baseline verdict

**FAIL: the 0.3 atlas does not satisfy the requested stable-color, smooth, expressive running.** Earlier 0.3 checks established improved landmark alignment, displacement-driven playback and valid export contracts. They did not eliminate changing illustration colors or anatomy, and did not validate rendered human feel. The user's reported flicker/jitter and lack of squash/stretch remain actionable defects.

Inspected `assets/art/v3/run/contact_sheet.jpg`, individual `run_0.png` through `run_7.png`, `anchors.json`, and `scripts/holiday/player.gd`.

| ID | Severity | Actual evidence | Required correction |
|---|---|---|---|
| R04-01 | P1 visual | The two generated half cycles have visibly different face, tunic and cape colors. Independent opaque-pixel measurements below reproduce the brightness jump. | Use one illustrated material source and fixed colors across the cycle. No phase-dependent redraw, tint or resampling-scale changes that recreate flicker. |
| R04-02 | P1 visual | Eight separately drawn poses still change hair contour, head/face proportions, sleeve and limb shapes. Previous eye-x range fell from 12.61 to 3.76 source pixels, but positional alignment cannot remove these shape substitutions. | Preserve the same head, torso and limb artwork; intentional deformation and rotation must be smooth and anatomically connected. |
| R04-03 | P2 visual | The contact sheet's passing/flight arrangements do not clearly establish opposite near/far leg identity. Some poses read as repetitions with shifted arms rather than a convincing alternating stride. | Demonstrate two distinguishable stance/swing halves with consistent near/far layering and continuous leg trajectories. |
| R04-04 | P2 visual | `player.gd` selects an integer atlas frame from `_run_phase`; `_configure_sprite` applies a constant uniform display scale. There is no purposeful runtime squash/stretch, and the still poses do not establish a clear compression/extension rhythm. | Add restrained, phase-coherent impact compression and extension with stable contact ground and smooth transitions. Do not merely scale the entire rigid silhouette up and down. |

## Color measurement

RGBA PNGs were read directly with Pillow/NumPy. Face selection: alpha >245, y<65, red>90, red>1.3×green, green>1.25×blue. Tunic selection: alpha>245, 65<y<130, green>1.08×red, green>1.04×blue. These are repeatable material-color proxies, not exact anatomical segmentations or calibrated perceptual scores.

| Frame | Face median RGB | Tunic median RGB |
|---|---|---|
| 0 | 160, 94, 60 | 46, 64, 56 |
| 1 | 160, 94, 60 | 45.5, 63, 55 |
| 2 | 158, 93, 59 | 44, 62, 53 |
| 3 | 159, 93, 59 | 46, 63, 55 |
| 4 | 170, 109, 73 | 58, 73, 65 |
| 5 | 168.5, 109, 73 | 59, 74, 66 |
| 6 | 169, 109, 74 | 57, 72, 64 |
| 7 | 168, 109, 74 | 58, 72, 64 |

The jump aligns with the source-image change at frame 3→4 and reverses at 7→0. It is not explained by ordinary whole-body travel or cape extent. Sampling composition can affect exact medians, but the direction and magnitude are consistent across both materials and visible in the contact sheet.

## New rig acceptance

1. **Style and identity:** preserve the simple v2-inspired silhouette, curls, plain muted tunic, cape and boots. No new ornamental detail. Head/torso scale and palette stay consistent across the full cycle and idle/run transition.
2. **Coherent gait:** a clear opposite-foot half cycle, readable contact/down/passing/flight rhythm, attached joints and consistent near/far occlusion. Feet must not pass through the body or exchange identity unexpectedly.
3. **Ground contact:** stance feet follow an intentional ground trajectory; flight lifts both feet. Evaluate a translating preview as well as an in-place loop, because an in-place pose alone cannot establish ground-relative foot sliding.
4. **Expressive deformation:** show visible but restrained compression after contact and extension into flight, with purposeful torso bob and lean. Keep the head recognizable and avoid rubber limbs, detached boots, collapsing joints or arbitrary whole-body size pulses.
5. **Secondary motion:** cape and hair follow body acceleration with a smooth phase lag; they must not independently jitter or open seams at their attachment points.
6. **Continuity:** wrap-around positions and velocities are continuous; no palette jumps, abrupt sprite-part changes, or first/last-frame pause. Deterministic continuous transforms should be sampled densely enough to reveal discontinuities rather than hidden by a sparse contact sheet.
7. **Actual visual inspection:** inspect a complete ordered contact sheet and silent sequences at gameplay scale and enlarged scale. Review normal speed, slower motion, cycle boundary, startup/stop and reversal. Record remaining visual defects even when invariants pass.
8. **Technical checks:** verify finite deterministic poses, cycle periodicity, fixed source textures/colors, clipping bounds, hierarchy/joint attachments, actual scene use of the rig and intended cadence. These complement visual review; they cannot certify pleasing animation or native high-refresh rendering.

**New rig verdict: PENDING.** Assets and a standalone scene are in production. No 0.4 visual approval is granted by this baseline review.

## Cutout source precheck

Inspected `assets/art/v4/parts/contact_sheet.jpg` and `anchors.json`. One source supplies all pieces; the simple material colors and restrained detail fit the requested direction. This supports production of a prototype, not acceptance of its animation.

Assembly risks to inspect in the finished sequence:

- Torso and collar are nearly frontal while the head is side-profile. Their width/orientation must produce a coherent profile silhouette.
- The head already includes a full hair mass. An additional hair piece must not double its silhouette or expose an attachment seam.
- The forearm illustration ends in a relaxed/open hand, although its endpoint is named `fist`. Pose it deliberately rather than allowing it to flap or treating it as a closed fist.
- Separate shin and boot pieces have intentional overlapping cuff imagery. Check for doubled cuff outlines and gaps throughout ankle articulation.
- Shared parts eliminate independently generated half-cycle palette changes only if runtime drawing uses stable texture/tint and consistent transforms. Actual rig output remains to be inspected.

## First assembled rig pass

Inspected the 60-frame `assets/art/v4/run_sheet.png`, eight-pose contact sheet, `rig_poses.json`, `tools/art/build_run_rig.py`, `tools/art/render_run_preview.py`, and offline parallax preview stills 160/360. The latter are Pillow-composited previews, **not captured Godot gameplay**.

The assembled character keeps one stable face and material palette, with a recognizable simple silhouette. The torso is narrowed appropriately and no duplicate separate hair piece is used. The near/far limbs now follow explicit opposite trajectories rather than separately generated anatomical guesses. Body movement and small head deformation are intentional and repeatable. This is a concrete improvement over 0.3, but not yet final visual acceptance.

Independent execution of the actual rig generator's functions found:

- `render(0)` and `render(1)` are pixel-identical, establishing an exact periodic endpoint.
- Hip x is constant; hip y traverses 7.971 source pixels. Squash parameter ranges −0.044982 to +0.044982 across the sampled cycle.
- Analytic stance-foot horizontal velocity is −240 source pixels/cycle for both legs, with numerical derivative error below 0.000001px/cycle.
- Source textures are reused without phase-specific recoloring. These checks establish construction properties, not perceived smoothness.

New findings sent to the implementers:

| ID | Severity | Evidence | Acceptance |
|---|---|---|---|
| R04-05 | P2 visual | In the first assembled contact sheet, several rear ankles show an angular, separated-looking cuff/notch. The source shin includes a cuff while the independently rotated boot includes another cuff. | Remove duplicated visible cuff imagery or improve overlap, then inspect the complete ankle rotation range enlarged. No detached-looking boot or double cuff. |
| R04-06 | P1 prototype motion | The offline preview scales the 256px source cell to 230px but advances phase by world displacement/240. A stance foot therefore travels only 230/256 of the required ground-relative distance: at 300px/s, approximately 30.47px/s of slide remains. | Use `world_stride = source_stride × display_scale` consistently in preview and actual scene, then measure planted-foot residual relative to ground. |
| R04-07 | P2 transition | Initial preview switches directly between unrelated idle and run poses at a 14px/s threshold. Continuous run-rig transforms do not automatically make this state boundary continuous. | Inspect and improve start/stop transition poses or blending. A stable running loop alone is insufficient for a smooth stop/start demonstration. |

**Current assembled-rig verdict: HOLD pending corrections and the standalone scene checks.** Color/identity construction improves materially; ankle articulation, scale-aware contact and transition continuity require follow-up. Native display smoothness and user preference remain unverified.

## Correction follow-up in progress

Re-read the updated Python generator and inspected its rebuilt contact sheet. The shin is now cropped before the duplicated cuff and its endpoint adjusted; the boot owns the cuff. This addresses R04-05's duplicated imagery, although the visibly articulated ankle should still be checked in motion. The preview now uses source scale 1.0 with stride 240, removing R04-06's cruise-scale mismatch. The preview blends rig amplitude with smoothstep(speed/180) instead of swapping a single idle bitmap, addressing the mechanism behind R04-07; final sequence/engine parity are pending.

Two further observations:

- **R04-08, P2 idle pose:** inspected actual `idle.png`. At strength zero, hip y150 and ankle y213.6 leave only about64px between joints for91px combined leg length, producing a conspicuous deep knee bend. Arms remain held forward. The result reads as a ski squat rather than relaxed idle; raise/extend the idle body and relax the arms through the same transition blend.
- **R04-09, P2 slow-contact limitation:** scaling foot-path amplitude while leaving phase stride unchanged shortens stance-foot travel below180px/s. Perfect planting is therefore not established during low-speed acceleration/deceleration. Evaluate visually and distinguish this limitation from the corrected full-speed scale error.

## Final prototype verification

**Verdict: PASS for presenting this isolated running proof of concept to the user for review. This is not approval of final game animation or native rendered play feel.**

Inspected the final rebuilt contact sheet and ready pose, decoded ordered frames from the final `build/run-prototype/run-parallax.mp4`, and read the actual continuous drawing path in `scripts/prototypes/run_prototype.gd`. The final MP4 is H.264, 1280×720, 60fps, 720 decoded frames, 12 seconds, with one video stream and no audio stream. Inspection samples include startup, stopping, opposite-facing restart, and a full ordered cruise cycle. Diagnostic sheet: `build/run-prototype/reviewer_sequence.jpg`. This is inspection of decoded sequence frames, not an interactive native gameplay viewing session.

The final preview no longer changes face/color illustrations between gait halves. The source uses one fixed set of cutouts, explicit alternating leg trajectories, purposeful body compression/extension and delayed cape motion. The complete cycle is periodic. Narrowed torso and omitted extra hair avoid the earlier assembly risks. The corrected idle uses hip130+20×strength and strength-dependent arm bend; it reads as a lightly crouched ready stance, substantially improved over the first deep squat. No further idle revision is required for this prototype.

Read and independently ran `tests/prototypes/run_prototype_test.gd` using official Godot4.5.1 with `--headless --audio-driver Dummy --fixed-fps 60`. **25 checks passed; zero failures.** Preserved output: `reviews/art-studies/RUN04_PROTOTYPE_TEST_LOG.txt`.

Evidence includes actual scene construction and asset loading, continuous Godot joint positions matching all60 Python reference poses (maximum error0.00001526px), periodic body/foot positions, named anatomical affine anchors, unit-scale cruise foot planting in both facing directions, continuous start/stop pose strength, actual input override/reset, interpolated camera/root consistency, and parallax ordering/seams. The actual native `_draw_hero` path uses continuously transformed cutout pieces and IK; the atlas is a reference artifact rather than the runtime animation source.

### Findings disposition

| Finding | Final status within POC scope |
|---|---|
| R04-01 palette flicker | Corrected by one fixed illustrated source and stable material drawing. |
| R04-02 independently redrawn shape jitter | Corrected structurally: shared head/torso/limbs with intentional continuous deformation. Native raster/filtering quality remains unverified. |
| R04-03 ambiguous regenerated gait halves | Replaced by explicit opposite-leg paths and consistent draw order. Similar limb colors still reduce visual distinction. |
| R04-04 absent squash/stretch | Corrected with phase-related torso compression/extension, bob and restrained head deformation. Degree of appeal remains a user judgment. |
| R04-05 duplicated cuff | Duplicate shin cuff removed. Ankle and knee articulation still have a mechanical cutout appearance, a residual P2 polish limitation. |
| R04-06 cruise scale mismatch | Corrected: display scale1.0, stride240; independent headless contact check passes. |
| R04-07 hard idle/run switch | Corrected with continuous strength blending in both preview and native scene. |
| R04-08 deep idle squat | Corrected to an acceptable lightly crouched ready stance. |
| R04-09 low-speed planting | Remains P2: amplitude blending can introduce foot slip while accelerating/decelerating. Do not claim perfect planting at all speeds. |

No remaining P1 blocker was found for **showing this prototype**, after the corrections above. Remaining P2 limitations are disclosed rather than hidden behind passing checks. No visible desktop launch, audio playback, full-game integration, full-game regression suite or native high-refresh validation was performed for this scope. The external MP4 and GIFs must be labeled previews, not recordings of the Godot game. User acceptance of the animation direction remains pending.
