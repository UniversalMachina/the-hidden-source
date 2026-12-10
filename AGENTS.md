# Love Loves: next-agent handoff

## Follow-up implementation

Newest character direction: the user accepts the V9 setting as much better, but rejected the flat vector-like heroine's style. They authorized a textured/painted character matching the environment, requested no face marks, then clarified that the face should match their drawn reference rather than merely look younger. Latest single-pose proposal is `assets/art/v9/style-study/smaller-simple-dress-scene.png`: smaller on screen, graphic eyes/brows, plain navy wrap/red dress with a thin ivory hem and no geometric fabric patterns. Face reference is `style-study/cute-face-reference.png`; text overrides its cheek marks. A/B comparison and C younger-face trial remain historical. The current12Hz parallax VIDEO still uses the older three flat drawings; do not present it as animation of this new painted design. White/ivory edge contamination has been repaired separately in those existing cutouts; review RUN11. Next animation work must use the selected new design rather than silently reverting to C or the old patterned outfit.

Latest user correction: V8's uniformly orange/gold environment was rejected as washed out and unlike the supplied reference. V9 (`assets/art/v9/`, `build/v9-parallax/heroine-parallax.mp4`, `scenes/reference_palette_prototype.tscn`) uses reference-guided graphic painted scenery with deep plum/indigo shadows, crimson sky and focused orange sun. Hero clothing is remapped exactly to the board's sampled navy/brick/ochre/ivory swatches while preserving flat fills, geometry, skin/hair and alpha. Review RUN10 and V9 README. Keep continuous12Hz three-pose playback/no white pauses; the incomplete gait still needs more drawings later. Do not treat the previous warm-only technical pass as visual approval.

Latest V8 follow-up: vibrant red/orange/yellow parallax environment now in `assets/art/v8/environment/`; primary preview `build/v8-parallax/heroine-parallax.mp4`, isolated native demo `scenes/warm_run_prototype.tscn`. The user disliked the white reset pauses, so all V8 preview files now repeat the three drawings continuously at12Hz with no blank interval. Transparent character copies are in `assets/art/v8/rgba/`; original flat RGB art is preserved. Three poses still form an incomplete gait. See V8 README and RUN09 audit; do not reintroduce white pauses or interpolation. Keep no-audio/no-visible-launch constraints.

Latest steering supersedes V7: the user rejected interpolation and the old character, chose12drawings/sec and flat fills, then supplied a new heroine reference. V8 is the three-image motion study in `assets/art/v8/`; see its README and `reviews/RUN08_AUDIT.md`. Match the compact Black heroine/high puff/gold band/ivory wrap/cobalt/vermilion/gold silhouette. The new broader world direction is vibrant Gabonese-inspired landscapes and subtle Christian themes. Keep exact flat character colors; avoid marbling, texture and gradients. No rig or neural interpolation. The requested three poses are only250ms, not a completed run cycle. Do not silently extend this milestone into a whole-game redesign. No audio or visible desktop launch remains in force.

V7 outcome: corrected warm-brown hands and white-background sources passed independent art/extraction review. `scenes/white_run_prototype.tscn` uses the eight cleaned drawings. A 60fps interpolation experiment with four additional generated bridge poses is in `assets/art/v7/interpolated/v7_bridged/`; it preserves the800ms cycle and all original keys, but remains **experimental review only** because of hand thinning, leg ghosting, abrupt backswing and slight bridge-color pulses. Do not set its status to `approved_visual_review` or silently select it in the native scene. Silent external mockups: `build/interpolated-run-preview/interpolation-comparison.mp4` and `interpolated-parallax.mp4`; clean fallback: `build/white-run-preview/clean-parallax.mp4`. See `reviews/RUN07_AUDIT.md` and `assets/art/v7/README.md`. Continue from these artifacts rather than repeating blanket model trials.

Latest user direction: add frame interpolation to smooth the reference-based cycle and generate on a pure white background to remove blue/grey hand contamination. This explicitly authorizes synthesized in-between frames and supersedes the previous prohibition on interpolation/geometry warping for this purpose. Keep the rejected skeletal/cutout rig approach excluded. Preserve the eight cleaned key poses and800ms loop, compare stepped versus interpolated output, and check synthesized limbs/occlusion/seam rather than claiming that interpolation guarantees quality. Correct authored hand colors explicitly; white backdrop alone does not fix a grey hand. Remove the white background cleanly for runtime alpha and inspect edges against the dark scenery. V7 is the current work area; retain V6 as the comparison baseline.

The user has now authorized a reference-based character replacement. V6 uses the actual8-pose rgsdev CC0 run sequence and its published100ms-per-pose timing; source evidence is in `assets/references/rgsdev-character-prototype/`. Preserve every pose and its timing rather than inventing or dropping gait frames. Use `assets/art/v6/`, `scenes/reference_run_prototype.tscn`, and `reviews/RUN06_AUDIT.md` for the latest study. The source is10 drawings/sec; do not imply that preserving it creates high-frame-rate animation. Appearance correspondence is approximate, with a single shared boot registration offset. World travel speed is a chosen demo setting, not supplied by the reference.

The user explicitly rejected the v4 cutout rig: it looks like a stiff puppet, and they want a hand-drawn effect. Do not continue the skeletal/cutout rig approach or treat its technical test passes as art approval. The direction uses illustrated full-body animation frames with expressive poses, drawn squash/stretch and flowing hair/cape. No rotating separate body parts or procedural bone animation. Frame interpolation is now authorized as described above; reject visible ghosting or anatomy failures rather than using simple crossfades as a substitute. Preserve stable colors and identity across the drawn sequence. V4 files remain historical rejected references; the full game still uses prior assets.

## Current user request (10 December 2026)

The user finds the 0.3 run animation unsmooth and jittery. Previous automated passes do **not** override this feedback. Generate different character artwork and get one convincing run cycle working before expanding the game. Deliver a small, silent proof of concept of the girl running through a stylized environment with layered 2.5D parallax. Keep the artwork simple and expressive: strong silhouettes, restrained shading, atmospheric depth inspired by Hollow Knight, with original characters and scenery. Avoid detailed decoration, title screens, labels and UI clutter.

This file is the requested handoff. No replacement artwork or new proof-of-concept video was produced in the handoff turn. The next agent should implement and test the work below, not just write another plan.

## Working rules

- Do not play audio or launch a visible desktop game/editor. This user restriction remains in effect until explicitly lifted. Use `--headless --audio-driver Dummy` for engine checks. A requested silent video/GIF artifact is allowed; do not open a media player or autoplay audio.
- Prioritize the run cycle and a short demonstration. Do not redesign all levels, add features, or repackage the entire game before the animation looks convincing.
- Use the available image-generation skill/tool for new raster art; preserve prompts, source outputs and provenance. Use original designs. Preserve previous assets and the 0.2/0.3 packages for comparison.
- The user has requested multiple agents and independent auditing. Assign art/animation and technical review to separate agents when useful; agree on file ownership before parallel edits. See AGENT_RESPONSIBILITIES.md for existing roles.
- Keep progress messages and the final response brief. Link the silent demonstration and honest test results. Do not equate code checks, landmark metrics or a successful export with visual approval.
- Avoid broad physics/level changes. Keep movement responsiveness and the clean, directly playable presentation.

## Starting point and known weaknesses

- Workspace: `D:\AnniveseryGame`; Godot 4.5.1; baseline commit `d5f968c`.
- Player: `scripts/player.gd`; active run contract: `assets/art/v3/animations.json`; other animations inherit `assets/art/v2/animations.json`.
- Current run atlas: `assets/art/v3/run_sheet.png`, eight 192px cells in a 4x2 grid, display scale 0.51, pivot [96,176], stride 200px/cycle. Run frame selection uses distance travelled, not the JSON fps value. Do not assume changing fps will fix it.
- V3 was assembled from two generated half-cycles. Passing/flight limb identity is ambiguous; anatomy, silhouette and pose spacing may vary despite improved landmark alignment. Treat this as a likely contributor, not a proven sole cause.
- Existing previews: `assets/art/v3/run/run_enlarged.gif`, `run_gameplay_scale.gif`, `idle_run_transition.gif`. Compare at actual gameplay size as well as enlarged.
- Physics interpolation is enabled. Camera updates and moving-platform visuals were adjusted in 0.3. Interpolation smooths transforms; it does not create in-between sprite poses. Investigate sprite cadence, render/physics timing and camera-relative motion separately.
- `scripts/presentation.gd` already draws background and midground with camera-dependent factors 0.08 and 0.24, plus a small foreground offset. Improve and demonstrate these layers rather than claiming parallax is entirely absent. Inspect camera-relative drawing for mismatched interpolated positions.
- Prior reports: `reviews/RUN_ANIMATION_AUDIT.md`, `QA_REPORT.md`. Previous checks passed, but native visual feel was unverified and the user now reports jitter.

## Focused implementation

1. Reproduce the visible problem in a short controlled comparison using the current atlas. Separate pose popping from sprite-origin drift, foot sliding, uneven timing and background/camera stutter.
2. Generate a coherent hand-drawn character/run sequence under `assets/art/v5/`. Establish consistent proportions, outfit, viewing angle and line weight. Draw clear contact, down, passing and flight poses for both legs. Prefer a coherent full cycle over splicing unrelated sheets. Use enough well-spaced individually drawn in-betweens (for example 12-16 frames); more frames alone are not proof of smoothness. The user has rejected rigged cutouts.
3. Align a stable body/root reference while retaining natural vertical bob, grounded contact and airborne clearance. Do not pin every foot to the ground or normalize each changing silhouette independently. Keep near/far limbs readable; remove anatomy morphing and abrupt cape/hair jumps. Verify the final-to-first seam.
4. Match ground travel to authored stride and contact timing. Check slow acceleration, cruise, braking, reversal and idle/run transitions. Avoid phase resets or a frozen/sliding frame at the transition. Preserve compatibility with existing jump/attack states.
5. Make a small reusable proof-of-concept scene: flat readable terrain, the girl running, distant sky/landscape, a middle layer and sparse foreground. Distant layers move slower than near layers with restrained contrast and seamless wrapping. Keep the character unobscured. Show sustained running, then a stop/turn/restart to expose transition problems. No gameplay titles or decorative HUD.
6. Produce an 8-15 second silent clip at a stable frame rate, preferably 60fps MP4 plus a small GIF preview. Include actual-size and close-up run evidence. Use an offscreen rendering/capture method that respects the no-visible-launch rule. If the clip is composited outside Godot, label it **animation mockup**, not gameplay footage, and separately verify the engine contract. If engine rendering cannot be captured under these restrictions, report that limitation instead of silently opening a window or presenting mockup evidence as runtime proof.

## Validation and acceptance

- Independently watch several loops at normal speed, at gameplay scale, and frame by frame. Review first/last seam, consistent anatomy, stable root, natural bob, alternating limb identity, foot contact/sliding, cadence and cape/hair continuity. Record concrete defects; do not approve on metrics alone.
- Compare old/new against the same background and motion. Check parallax at steady camera movement and reversal, including repeat seams and camera/player relative jitter. Where supported, compare 30/60/120 render timing with fixed physics timing; report the actual conditions tested.
- Run focused animation/presentation tests after changes. Add checks only for actual regressions or new contracts; update version-specific assertions and export filters if selecting v4. Run gameplay/integration tests if shared movement/state logic changes. Do not blindly repeat unrelated full-game tests for an asset-only prototype.
- Existing silent test commands, from project root:

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --editor --path . --import
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/animation_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/presentation_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/gameplay_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/integration_test.gd
```

- Deliver: new artwork/animation source and metadata, playable prototype scene, silent clip/preview, and a short independent review distinguishing observed visual quality from automated checks and remaining uncertainty. The first milestone is a convincing run/parallax proof of concept, not a finished gift release.
