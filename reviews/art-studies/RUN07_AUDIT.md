# White-source correction and interpolation audit — version 0.7

Independent reviewer: `/root/reviewer`. The user explicitly authorized frame interpolation and generation on white to correct blue/gray hands. This supersedes the earlier no-interpolation preference. It does not authorize reintroducing the rejected body-part rig. Scope is a corrected, reference-based running study with its original eight key poses and800ms cycle.

## Status and acceptance

**PENDING corrected artwork and interpolated sequence.** No approval from an increased frame count alone.

- Inspect the white-background source against v6 for actual hand-hue correction and pose/identity preservation. A white backdrop by itself cannot correct gray paint within an opaque hand.
- Inspect alpha extraction on the game's dark background, including hair, fingers, cape and boots. Check white fringes, missing interior highlights, holes and clipped outlines.
- Verify all eight corrected key drawings remain present at their original100ms boundaries in the800ms cycle. Distinguish preserved key-pose timing from synthesized intermediate poses.
- Inspect interpolated anatomy and silhouettes: no doubled arms/legs, ghost edges, shrinking fingers, melting faces, incorrect limb crossings or motion-direction reversals.
- Check the7→0 transition with the same rigor as the seven interior intervals. Merely repeating the first frame at the end is not a validated seamless cycle.
- Compare uninterpolated and interpolated corrected artwork at the same800ms duration and display scale. Do not confuse a faster loop or different registration with better interpolation.
- Keep template pose correspondence, source license/timing evidence and chosen world travel parameters explicit. No new whole-game, native-window or audio testing is included.

## Baseline hand-color diagnosis

Inspected actual `assets/art/v6/source/replacement_candidate.png`. Gray far hands are visible **inside the illustration**, not solely at transparency edges. Representative interior-pixel measurements are recorded in the next update. Their material color must change in the corrected drawing; changing the generation backdrop or alpha extraction alone is insufficient.

Independent median RGBA values from7×7interior patches in the actual1774×887source:

| Patch center (x,y) | Region | Median RGBA |
|---|---|---|
| 314,249 | Frame0 far hand | 99,85,78,252 |
| 179,268 | Frame0 near hand | 167,103,70,253 |
| 1495,207 | Frame3 far hand | 91,80,76,253 |
| 1668,630 | Frame7 far hand | 100,86,78,252 |

These sampled far-hand pixels are nearly opaque and have much less red-to-green separation than the warm near hand. Backdrop contamination can affect edges, but it does not explain this interior material difference. The correction must address both painted hue and extraction quality.

## First interpolation trial — rejected

Independently inspected `interpolated/v6_trial/contact_sheet.jpg` and `interpolated/scale_comparison.jpg`. These use the prior v6 artwork as a method trial, not the corrected white-source artwork.

**Visual FAIL despite preserved keyframes and48sample count.** Midpoint frame39 (source6→7) visibly has two rear-arm/hand paths at once. Frame45 (7→0) smears the hand/cape region; other interval midpoints show partial limbs and abrupt changes concentrated around the middle of an interval. Scale0.5/1/2 trials retain or worsen these failures. This is not accepted as a smooth result, and it must not be shipped merely because the technical frame contract passes. The corrected source must receive its own interpolation review; changing hand colors is not evidence that occlusion ambiguity has been solved.

## White-source correction inspected

Inspected actual `assets/art/v7/source/white_source.png`,1774×887RGB. All eight indexed reference pose configurations remain recognizable; no extra or rearranged phase is apparent. The near-white backdrop is an extraction input, not a transparent game asset yet.

Independently sampled the same interior patches used above:

| Region | Corrected median RGB |
|---|---|
| Frame0 far hand | 156,100,72 |
| Frame0 near hand | 209,139,101 |
| Frame3 far hand | 204,135,97 |
| Frame7 far hand | 149,94,66 |

The far-hand paint is now visibly warm brown, so the requested material correction occurred rather than relying on background removal. Some near-hand/skin colors also brightened; the correction is not pixel-identical recoloring of only the gray patches. Final silhouette/extraction checks remain pending.

**White-source color gate: PASS. Alpha edges and final interpolated motion: PENDING.**

## Extracted key-art verification

Inspected `source/clean_alpha_source.png`, `source/cleanup_report.json` and the actual `clean/dark_background_check.jpg`. The corrected artwork has warm brown hands and intact eye highlights; no obvious white outline/fringe is visible against the dark scene-like backdrop. This is an asset inspection, not native rendering.

Independently recomputed alpha>128silhouette comparisons against v6: intersection-over-union0.967136–0.981579 across all eight cells; maximum absolute centroid shifts0.5902raw pixels horizontally and1.0767vertically. These reproduce the art owner's reported geometry preservation without depending on that report alone.

The cleaned source has23,526semitransparent pixels and zero semitransparent pixels with allRGB channels>220. This supports the visual absence of a white-matte fringe; it does not by itself prove every edge is ideal. The three sampled far-hand interiors retain their corrected warmRGB values at alpha255. There is no backdrop-dependent hue trick.

**Corrected eight-key artwork/extraction: PASS.** The final interpolation remains a separate, unresolved visual gate.

## Corrected-source interpolation review

Independently inspected complete corrected-source contact sheets for `interpolated/v7_rife425` and `v7_rife426`, plus `interpolated/film_trial.jpg`.

**Both corrected RIFE candidates FAIL the visual gate.** At sample39, the6→7midpoint still contains two rear-arm/hand paths. Samples15 and45 also retain partial or ghost limbs and smeared transitions. Preserving the eight original drawings does not make these intermediate anatomies acceptable. The FILM alternative trial has more severe missing hands and blurred feet in the demonstrated2→3,6→7and7→0intervals and is likewise rejected.

Independent asset checks for both corrected RIFE candidates:

- Atlas2048×1536,48cells of256×256.
- All eight corrected keyframes are **pixel-identical RGBA** at output indices0,6,12,18,24,30,36,42.
- Metadata durations total799.9999999999995ms (floating-point representation of800ms), rather than incorrectly rounding each frame to16ms.
- Final synthesized samples43–47 explicitly interpolate source7→0at fractions1/6through5/6.

These structural checks pass while visual quality fails. The result is not a usable smooth-animation replacement merely because it meets the48sample/800ms contract. A correct in-between drawing or explicit occlusion guidance would be needed at the failed crossings; blanket resampling and the tested model/scale changes did not solve them.

**Current outcome:** hand color and alpha cleanup succeeded; acceptable interpolation has not been achieved. Rejected candidates may be shown as clearly labeled evidence/comparisons, but must not be silently promoted to final game assets or described as approved smooth motion.

## Drawn bridge-pose review

Inspected `source/bridge_candidate_white.png` and `bridges/endpoint_bridge_endpoint.jpg`, covering new anchors at250,350,650and750ms between source pairs2→3,3→4,6→7and7→0. Each bridge is a whole-body drawing; the original eight corrected keys remain untouched. Common1254→512sheet scaling is documented, with no independent per-pose warp.

All four bridges have coherent two-arm/two-leg anatomy and no residual duplicated rear hand. They are suitable **as experimental anchors for another interpolation trial**, not as evidence that the resulting motion is already good.

Risks retained for final sequence review:

- At250/650ms the rear arm is already close to the later high-backswing endpoint, so the first half of that motion may remain too abrupt.
- Bridge tunics are visibly somewhat brighter/greener than endpoints. Art measurements report approximately+5–8in the green channel; this may create a brief color pulse when the cycle passes through a bridge.
-750ms must be evaluated through both7→bridge and bridge→0; a clean bridge drawing alone does not validate the loop seam.

**Bridge gate: provisional PASS to test synthesized intervals.** Gameplay owner notified directly. Final interpolation acceptance remains pending inspection of actual output.

## Bridged candidate and actual comparison

Inspected `interpolated/v7_bridged/contact_sheet.jpg`, individual synthesized frames14/33/38/44/46 and the bridge/endpoint proof. The four drawn anchors materially improve the previously failed crossings: the obvious duplicated rear arms at39/45 are no longer present. However, ordinary interpolated intervals still thin or partially lose hand shapes and soften/ghost leg contours (notably around9/33); transitions13→14 and37→38 move the rear arm abruptly toward high backswing. The bridge tunic color difference remains a possible brief pulse.

**Disposition: suitable only as a clearly labeled experimental comparison. NOT approved as production or polished final animation.** Keep the native prototype on the clean eight-drawing default; do not set this candidate's status to `approved_visual_review`. Increased temporal sampling improves some transitions but does not erase the remaining anatomical/contour defects.

Independent array checks confirmed all eight corrected original keys remain pixel-identical at0,6,…42, and all four drawn bridges are pixel-identical at15/21/39/45. The remaining36samples are synthesized. The cycle remains800ms.

Read `scripts/prototypes/white_run_prototype.gd`, `tests/prototypes/white_run_prototype_test.gd` and `tools/art/render_interpolated_preview.py`. Independently ran the focused Godot4.5.1 harness with `--headless --audio-driver Dummy --fixed-fps 60`: **12 checks passed, zero failures**. Console log: `reviews/art-studies/RUN07_PROTOTYPE_TEST_LOG.txt`. This includes fractional800/48exposure indexing, exact original-key boundaries, long-loop stability and the guard that keeps unapproved interpolation unavailable in the native prototype. These are structural checks, not visual acceptance.

Independently decoded completed `build/interpolated-run-preview/interpolation-comparison.mp4`:2,147,844bytes,960×480,H.264,480frames,60fps,8seconds, video-only. Classified both sides of all480decoded frames against their respective8held-key/48sample templates: **zero phase mismatches** against `(n % 48)//6` and `n % 48`. This verifies actual same-duration comparison delivery rather than only trusting metadata. It does not certify the visual appeal of the synthesized poses.

Parallax-video completion/format verification remains pending. The clean hand-color/alpha correction is accepted independently of the experimental interpolation result.

## Final delivery check and outcome

Inspected the final caption, scene preview and a decoded contact-frame crop. The comparison explicitly says **"Interpolation test ·60fps"**; it does not claim final animation approval. Contact-foot placement meets the visible terrain stripe, and no obvious white halo appears in that dark-background scene sample.

Final closed-file metadata independently verified:

| File | Bytes | Size | Frames/rate/duration | Audio |
|---|---:|---|---|---|
| `build/interpolated-run-preview/interpolation-comparison.mp4` | 2145117 | 960×480 | 480/60fps/8s | None |
| `build/interpolated-run-preview/interpolated-parallax.mp4` | 5123525 | 1280×720 | 480/60fps/8s | None |

The comparison-only rerender changed its caption; character samples and timing stayed unchanged, so the prior exhaustive phase check was not unnecessarily repeated. Both final files contain only an H.264 video stream. All media are external animation previews, not native Godot recordings.

Confirmed `scenes/prototypes/white_run_prototype.tscn` does not configure a smooth-contract path. The native default remains the accepted clean eight-key artwork; the bridged candidate is not marked `approved_visual_review` and is not silently enabled.

**Final outcome:**

- **PASS:** warm-brown hand correction, alpha cleanup, original-key preservation and exact800ms comparison timing.
- **EXPERIMENT ONLY:** the48sample result improves the obvious doubled-arm failures using four additional drawn bridges, but still has partial hand/leg contours, abrupt motion in some intervals and slight bridge-color differences.
- **NOT APPROVED:** production/polished interpolation, native rendered feel, or whole-game integration. A satisfactory final smooth-animation result has not yet been established.

No visible desktop window or audio playback was used. User authorization to interpolate was honored; the audit does not restore the earlier no-interpolation restriction. It distinguishes a successful color fix and a materially improved experiment from a falsely certified final animation.
