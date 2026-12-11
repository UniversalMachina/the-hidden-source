# Reference-based character replacement audit — version 0.6

Independent reviewer: `/root/reviewer`. Scope: inspect the source running motion before replacement artwork, then verify that the heroine replacement inherits the actual reference poses and timing evidence. V4's cutout rig was rejected; V5's illustrated sequence did not resolve the user's jitter concern. Neither is an approved movement baseline for this task.

## Status

**PENDING reference download and independent baseline inspection.** No inherited-motion or timing approval is granted.

Expected source: [rgsdev Character Prototype Animated on OpenGameArt](https://opengameart.org/content/character-prototype-animated). Initial web-tool fetch was unavailable; source/license claims must be checked against downloaded page and bundle evidence before being recorded as verified.

## Audit criteria

- Inspect original run frames and any source animation/project files before new art is created. Record dimensions, frame names/order, anchors and near/far limb progression.
- Verify timing separately. Numbered PNG files establish neither frame duration nor an authoritative playback speed. If timing is selected by the team, label it selected rather than inherited or proven.
- Preserve a direct frame-to-frame correspondence between the reference and replacement. Compare head/torso/root, knees, ankles and hand landmarks across the ordered cycle, including contact and flight phases.
- Character replacement must preserve the actual motion relationships. A newly generated sheet that merely resembles the reference's layout is insufficient.
- Compare fixed registration and proportions rather than aligning every frame independently until discrepancies disappear. Any permitted whole-character scaling/translation must be documented and applied consistently.
- Inspect both source and replacement sequences at the same timing and display scale, including the loop seam. Check for extra limb swaps, head jitter, palette/shape pops, lost flight height and changed foot trajectories.
- Keep technical checks separate from visual acceptance. Native visible desktop launch and audio playback remain prohibited; external silent previews must be identified as such.

The report will distinguish verified inherited properties, chosen conventions, remaining mismatches and unverified visual/native behavior.

## Reference baseline inspected before replacement

Inspected the actual `run-original.gif` and enlarged ordered reference contact sheet, then decoded the GIF independently with Pillow. It contains **8 frames, each100ms, for an800ms cycle (10drawings/s)** on a512×512canvas. This timing is verified in the downloaded source GIF; it is not inferred from filenames or selected by the team. GIF SHA256: `bb3a5247783b8fdd83b91e35d3c9e86583c1468587c9593a2ace30b49ba89f14`.

Saved `oga-page.html` identifies the asset license asCC0 and links the exact `run-empty.gif` preview used. The initial web tool could not open the page, but the downloaded page evidence was independently inspected. Source page: [Character Prototype Animated](https://opengameart.org/content/character-prototype-animated). The larger PNG bundle had not finished downloading at this precheck, so equivalence between its frame order and the GIF was not yet established.

The visible ordered reference has coherent alternating limb recovery, purposeful head/body bob and lean, and two extended flight drawings at indices3 and7. It is a simple mannequin with sparse limbs, so replacement clothing/hair can obscure joint relationships; those must be checked explicitly afterward. **Suitable as a traceable pose/timing template. This is not evidence that10drawings/s will satisfy the user's desired smoothness.**

Independent alpha bounding boxes, in the original512px canvas:

| Frame | Alpha bounds (left,top,right,bottom) |
|---|---|
| 0 | 215,209,326,360 |
| 1 | 237,214,305,360 |
| 2 | 222,208,308,360 |
| 3 | 192,200,332,342 |
| 4 | 207,208,333,360 |
| 5 | 233,214,305,360 |
| 6 | 217,207,301,360 |
| 7 | 187,200,335,341 |

The flight bottoms are18/19source pixels above the shared360px contact baseline. Preserve this motion; do not individually pin every output drawing to the floor. The reference head also shifts horizontally with the pose—constant head coordinates are not the acceptance criterion. The replacement must follow the **same** relative shift under one documented registration.

**Reference gate: PASS to attempt a faithful8pose replacement at the verified100ms timing. Replacement fidelity remains PENDING.** Art and lead were notified before replacement generation.

## Downloaded PNG/GIF correspondence

After the ZIP completed, independently verified its CRC with Python `zipfile.testzip()` (no bad member) and SHA256 `238b01454ab665e15edd790582f44871100e47cdb35c2e360019b24f389268a6`. Extracted `run/run_00.png` through `run_07.png` are byte-identical to the archive's `Base Character/run (1).png` through `run (8).png`.

Compared every PNG's alpha mask against all eight decoded GIF frames at alpha>128. Each PNG matches its same-index GIF silhouette exactly (intersection-over-union1.0), and that index is its best match. The PNG pose order and the timing-bearing GIF therefore correspond directly. No project/animation timing file was found in the ZIP; timing evidence remains the original published GIF, not the PNG archive.

Inspected `run-guide.png` and `reference.json`. Every source PNG uses the same crop(160,170,360,380), scale2 and within-cell offset(56,46) into512px guide cells. This preserves one common registration; source ground360 maps to guide ground426. There is no per-pose centering. The included `License.txt` also explicitly identifies CC0.

## First replacement correspondence pass

Inspected actual `assets/art/v6/source/replacement_candidate.png` (1774×887), all eight paired drawings in `run/reference_comparison.jpg`, cyan source-stroke overlays in `run/reference_overlay.jpg`, and `comparison_metrics.json`. The candidate has the same2:1 sheet aspect ratio as the2048×1024guide. Comparison uses one global candidate-to-guide scale; no per-pose alignment hides deviations.

The replacement visibly follows the indexed reference poses: lowered hands at1/5, corresponding arm-depth changes, torso lean, recovered/crossed knee configurations, and extended flights at3/7. All eight phases remain present and in order. The overlay provides actual joint/limb correspondence evidence; this is substantially stronger than generating a new unrelated cycle with the same number of cells.

It is nevertheless **not an exact kinematic copy**. Thick illustrated limbs/boots, different joint shapes and clothing introduce positional differences. Independent alpha>128 sole-bound measurements in raw candidate cells:

| Frame | Candidate bottom | Globally scaled reference bottom | Difference |
|---|---:|---:|---:|
| 0 | 378 | 369.01 | +8.99 |
| 1 | 377 | 369.01 | +7.99 |
| 2 | 377 | 369.01 | +7.99 |
| 3 | 341 | 337.82 | +3.18 |
| 4 | 378 | 369.01 | +8.99 |
| 5 | 379 | 369.01 | +9.99 |
| 6 | 378 | 369.01 | +8.99 |
| 7 | 336 | 336.09 | −0.09 |

These silhouette bounds compare boot extents against triangular reference feet; they are not exact ankle-joint measurements. A common approximately−9raw-pixel/−5output-pixel vertical correction can align stance soles, but then the flights retain additional clearance relative to the reference. A shared correction is acceptable for ground registration if documented; independent per-pose reshaping would break the stated method.

### Replacement findings

- **R06-01, P2 fidelity limitation:** actual pose relationships are inherited, but precise illustrated joint/foot trajectories differ. Do not advertise identical motion or guaranteed smoothness. Preserve and show the source comparison.
- **R06-02, P2 character coloring:** gray far hands inherited the mannequin's depth cue too literally and read as glove-like gray skin. Their switching corresponds to the far limb rather than random palette flicker, but the result is not polished character coloring.
- **R06-03, timing limitation:** the verified source rate is10drawings/s. Faithful replacement retains that cadence; it cannot honestly be described as newly high-frame animation.

**Correspondence gate: PASS to construct the same-timing replacement preview, with these limitations.** Final timed comparison/playback verification remains pending. This gate is based on actual indexed pose/overlay inspection, not appearance alone.

## Final asset registration and playback verification

Inspected the actual final `run_sheet.png` metadata and labeled `reference_comparison_after.jpg`. All eight drawings use one global1774→1024sheet resize followed by a shared y−5output-pixel translation. This is a common boot-ground registration adjustment, not per-pose fitting. Final stance bottoms are213–214against the213pivot; flight bottoms192/190preserve the acknowledged extra clearance. No source pose is omitted or retimed.

Independently ran `tests/prototypes/reference_run_prototype_test.gd` with official Godot4.5.1, `--headless --audio-driver Dummy --fixed-fps 60`. **24 checks passed, zero failures.** Actual console log: `reviews/art-studies/RUN06_PROTOTYPE_TEST_LOG.txt`.

Checks cover actual asset loading, all original pose IDs0–7, eight exact100ms exposures,800ms loop boundaries, complete exposure sampling at30/60/120Hz, the actual fixed-step simulation's pose order, one whole-cell native draw, common camera/hero interpolation samples, manual input/stop/reset and parallax. The scene does not load cutout parts or historical v4/v5character art. A parked contact pose is a preview convention, not a newly completed idle animation.

**Inherited versus selected parameters:** the original GIF establishes pose order and100ms exposure durations. It is an in-place animation and does not establish world travel speed or stride length. The demo's250px/s travel and200px per800ms cycle are team-selected presentation settings. Do not call them authored/proven reference travel, and do not infer exact ground-relative planting from the passing timing tests.

Closed final media verification remains pending. These technical results do not override the visual limitations recorded above.

## Final media and scoped verdict

Inspected final `build/reference-run-preview/comparison.jpg` and scene `preview.jpg`. The comparison presents the actual source next to the replacement; scene contact is aligned with the drawn terrain stripe. Previously inspected all eight ordered pairs and overlays remain unchanged apart from the documented common registration.

Independently decoded both completed MP4s:

| File | Bytes | Dimensions | Decoded frames | Rate / duration | Streams |
|---|---:|---|---:|---|---|
| `reference-comparison.mp4` | 895146 | 960×480 | 480 | 60fps / 8s | H.264 video only |
| `hand-drawn-run.mp4` | 4418316 | 1280×720 | 480 | 60fps / 8s | H.264 video only |

For the comparison video, independently classified both source and replacement regions in **all480decoded frames** against the eight distinct decoded pose templates. Both sides matched the expected `(output_frame // 6) % 8` sequence with **zero phase mismatches**. Each pose appears60output frames across the ten cycles, in exact six-frame/100ms holds. Also independently checked the renderer's frame-index expression against this integer exposure schedule for all480frames: zero discrepancies. This verifies actual delivered comparison synchronization rather than relying only on metadata or a unit test.

**Scoped verdict: PASS as a reference-based character replacement demonstration.** The replacement follows all eight actual reference pose relationships and retains verified source exposure timing. It is not another freely composed sequence or a hidden cutout-rig substitute. The completed comparison makes the inherited motion inspectable.

This is not a claim of final animation polish, exact joint trajectory identity, or user acceptance. Remaining P2 limitations are the gray far-hand coloring, approximate illustrated pose/flight geometry and unverified ground-relative planting. The source cadence is still10drawings/s; a60fps container does not create60drawings/s or prove smooth high-refresh rendering. Demo250px/s/200px travel remains a selected presentation convention. No completed idle/start/stop animation set, visible native rendering, audio playback, whole-game integration or full release approval was included.

The final videos are external silent animation previews, not captured Godot gameplay. No further blocker was found to delivering this honest reference/replacement comparison for the user's judgment.
