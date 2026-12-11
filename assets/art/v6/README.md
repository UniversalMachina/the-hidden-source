# Reference-based whole-frame replacement

This revision replaces the character in an inspected existing run cycle instead of inventing a new gait. All eight indexed pose slots and their original100ms exposures are retained; the drawn anatomy follows the reference approximately. The replacement is generated in a hand-drawn visual style as complete figures; no cutout rig, skeletal motion, body-part transforms, pose omissions or interpolated drawings are used.

## Motion source

**rgsdev — Character Prototype Animated**, CC0-1.0.

- [OpenGameArt source](https://opengameart.org/content/character-prototype-animated)
- [Author page](https://rgsdev.itch.io/character-prototype-animated-cc0)
- Local evidence: `assets/references/rgsdev-character-prototype/License.txt`, `reference.json`, `gif_timing.json`, original GIF, original ordered run PNGs and guide.

Independent inspection confirmed eight original GIF frames at100ms each, an800ms cycle, with the PNGs matching GIF order. The guide applies the same source crop(160,170,360,380),2×scale and(56,46)offset to every frame in512pxcells. Its ground reference is y426. The guide is2048×1024,4×2cells. This is a traceable pose/timing reference, not proof of high-frame-rate or premium animation quality.

## Replacement and registration

The built-in image-generation tool received the guide as motion/edit target and `assets/art/v5/run/frame_00.png` as appearance-only reference. It generated one1774×887RGBA sheet. That is the same2:1aspect but0.8662109375of requested guide dimensions. The raw candidate is preserved at`source/replacement_candidate.png`.

Preparation makes one isotropic global resize from1774×887to1024×512. After before/after comparison, root/reviewer approved one shared vertical translation of−5output pixels to account for the redraw's thicker boot soles. The entire atlas moves together; there is no per-frame alignment, silhouette centering, bottom pinning or joint manipulation.

Final contract in`animations.json`:

- `run_sheet.png`:1024×512RGBA,4columns×2rows,256pxcells.
- Frame order0,1,2,3,4,5,6,7; durations100ms each; fps10.
- Feet/root pivot128,213; display scale1; stride200worldpixels.
- Individual active frames:`run/frame_00.png`…`frame_07.png`.

## Evidence

- `run/reference_comparison_before.jpg` and`reference_comparison_after.jpg`: all eight direct source/replacement pairs, labeled before/after shared correction.
- `run/reference_overlay_before.jpg` and`reference_overlay_after.jpg`: original guide strokes in cyan over the replacement, for correspondence inspection only.
- `run/candidate_loop_100ms.gif`: uncorrected candidate loop.
- `run/loop_100ms.gif` and`loop_enlarged_100ms.gif`: final silent loops at256/512px, all eight exact100ms exposures.
- `run/comparison_metrics.json` and`normalization.json`: measured sizes, shared transforms, alpha bounds, palette samples and sole positions.
- `tools/art/prepare_reference_v6.py`: deterministic whole-atlas preparation and evidence generation.

The loop GIFs are sprite previews, not gameplay footage. Silent external animation mockups are in `build/reference-run-preview/`: `reference-comparison.mp4` places source and replacement side by side; `hand-drawn-run.mp4` shows the replacement on layered coast scenery. Both are eight-second60fps videos, retaining the source's10drawings/sec. The separate playable scene is `scenes/prototypes/reference_run_prototype.tscn`. No visible native game capture is claimed. Demo speed250px/sec and stride200px are chosen presentation settings; the source GIF provides in-place poses and timing, not world travel.

## Findings and limits

The replacement visibly inherits the guide's specific low-hand poses1/5, alternating limb relationships and two extended flight poses3/7. Correspondence is **approximate**, not pixel-exact. After the shared correction, planted-boot alpha bounds end at213–214; flight bounds at192/190. Flight clearance is a few pixels greater than the template. No cell clips the figure.

The guide's gray far-hand shading was carried into the redraw and reads somewhat like gloves; this is a retained P2 appearance issue, not concealed as exact character fidelity. Upper-skin median samples across eight frames vary withinR161–169/G99–103/B65–68, rather than the previous two-source half-cycle jump; this numeric evidence alone does not certify absence of all visible flicker. The original guide itself has only eight100ms drawings and is not a guarantee of smoothness.

Independent review is complete in `reviews/art-studies/RUN06_AUDIT.md`:24 focused native checks passed, and both sides of all480 decoded comparison-video frames match the intended pose index with zero phase mismatches. The demonstration is ready for user review. This verifies delivered timing and source correspondence, not final artistic approval or perfect foot planting. Earlier revision approvals do not carry forward.

## Provenance

The motion reference is explicitly CC0 as verified in the downloaded source license. Replacement artwork is original built-in generation using that permitted motion source and the project's original heroine design, under applicable OpenAI service terms without an exclusive-copyright assertion. The heroine is fictional/stylized, with no accurate real-person likeness claim. Prompt is recorded in`PROMPTS.md`. The art agent launched no visible desktop app or audio.
