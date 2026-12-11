# Character style and white-edge correction audit

## Scope and prior-review correction

The user says the V9 setting is much better, but the heroine has a different visual style and visible white edge spots. This review covers the corrected cutouts and a single-pose style trial. It does not request more run poses or a full gait. No visible native launch or audio is permitted.

**Targeted cutout cleanup PASS for rerender; both single-pose style comparisons are suitable for user review. Updated cleaned media passed the narrow independent check below.** RUN10's no-blank-frame and no-matte-rectangle findings remain valid for its historical video. They did not establish absence of tiny white edge islands. Its broad visual inspection missed this reported defect. Its exact-alpha and seven-color facts describe the old assets and are not acceptance requirements for the cleanup.

## Independently reproduced defect

Viewed all three actual V9 RGBA cutouts over dark plum, including enlarged costume/limb crops. White pixels form small discontinuous flecks on the outer contours and beside ivory costume motifs. These are visible at close range and can produce bright speckling when downsampled.

Using four-connected pure-white opaque components, the three poses contain 136, 117 and 118 components respectively. The legitimate largest eye components contain 440, 411 and 430 pixels; total opaque pure-white pixels are 683, 594 and 600. Counts with eight-connectivity differ, so the connectivity convention must accompany numerical comparisons. Diagnostic: `build/style-edge-review/before-white-islands.jpg`.

## Acceptance criteria

- Preserve the legitimate eye shape and pupil boundary; do not remove all white indiscriminately.
- Recolor unwanted motif white to the established ivory where it belongs to solid fabric detail; remove exterior contamination through transparency only where appropriate.
- Inspect before/after dark-background closeups, not just a global near-white pixel percentage. Check hair, fingers, sandals, sash edges and geometric motifs.
- Check transparent-edge RGB handling and actual scaled compositing for bright fringes; numeric alpha validity alone does not prove clean displayed edges.
- Keep original files and document alpha/palette corrections. Do not describe the corrected final cutout as alpha-identical to V8 if contour cleanup changes alpha.
- Judge the single-pose style trial against the actual reference and the improved setting: coherent dark colored outlines, controlled light/shadow, readable silhouette and appropriate detail level. Do not approve style merely because a palette count passes.
- Preserve the existing limited motion-study scope. A static style trial is not a newly verified animation cycle, and user acceptance remains pending.

## Initial cleanup review â€” not final

Viewed `build/edge-cleanup-proof/eye_motif_edges.png` and `before_after_navy.jpg`. The chest motifs now have a more consistent ivory fill, and the eye shapes visually remain intact. However, pale contour pinpricks remain conspicuous around hair, jaw, hands, skirt and feet in all three drawings. Some contamination was already ivory/nonwhite, so a pure-white-only rule cannot resolve the reported edge defect.

**Initial edge gate: FAIL for final rerender.** Recommended targeted removal of tiny disconnected exterior fragments and correction of exterior fringe pixels, retaining legitimate ivory costume bands/cheek marks. Require a change-mask proof and dark-background closeups. This is a correction of the user-reported contamination, not authorization to simplify the whole silhouette or redesign poses.

## Revised targeted cleanup — passes the edge gate

Re-inspected the overwritten final `eye_motif_edges.png`, `before_after_navy.jpg` and `changes_red_removed_yellow_recolored.png`. The conspicuous dotted pale fringe is removed around hair, jaw, hands, skirt and sandals. The chest motifs read as coherent ivory. Eyes, cheek marks, shoulder wrap, wrist bands, ankle wraps and gold ornaments remain visually intact. The change mask concentrates removals on narrow exterior contamination and recoloring on the chest motifs, rather than reshaping the whole drawing.

Independently compared actual final RGBA assets against the saved pre-cleanup V9 cutouts:

| Check | Pose 1 | Pose 2 | Pose 3 |
|---|---:|---:|---:|
| Eye-white pixels, exact old eye mask preserved | 440 | 411 | 430 |
| Alpha pixels changed, all removals | 634 | 578 | 632 |
| Retained opaque pixels with RGB changes | 242 | 183 | 169 |
| Pure-white opaque pixels outside the eye | 0 | 0 | 0 |
| Pure-white RGB pixels beneath transparent alpha | 0 | 0 | 0 |

All previously opaque ivory components larger than 16 pixels are pixel-exact, including alpha. This is supporting evidence for preservation of the larger legitimate bands/marks; closeup inspection remains necessary for the smaller details. Read the cleanup implementation: tiny ivory color components at the silhouette boundary are removed, remaining motif white is filled with ivory, and transparent RGB is padded from nearby nonwhite paint. These are deliberate alpha/RGB corrections, so the prior alpha-identical-to-V8 claim is historical only.

**Revised edge gate: PASS for rerender.** No obvious remaining bright pinprick outline is visible in the inspected dark-background proofs. This does not assert that every possible filter, scale or future pose has been validated.

## Single-pose style comparison

Viewed actual `assets/art/v9/style-study/side-by-side.png` and `full-scene-comparison.png`, comparing them with the supplied reference. Both preserve the recognizable heroine identity: natural puff and gold band, ivory shoulder wrap, navy bodice/drape, patterned brick skirt and gold accents.

**A — restrained hand-drawn:** softer colored outlines and broad controlled shading integrate better than the previous uniformly flat cutout. The large hair masses and simpler cloth treatment stay readable, but remain noticeably flatter than the painted foliage.

**B — painted reference style:** textured hair volume, warm rim light, face modeling and fabric shading fit the reference and improved setting more closely. The brighter warm edge also separates the dark hair from foliage. This is the reviewer's stronger static style match, not a user selection. Its added texture has not been tested across animation frames and must not be claimed temporally stable.

Both are acceptable labeled single-pose style options to present to the user. They are generated scene edits with minor pose/background differences, not pixel-identical controlled relights or extracted production animation sprites. The same crop/display scale assists comparison but does not make the content identical. Do not animate this one-pose trial or treat it as proof of a finished run cycle.

## Latest requested revision C — bare cheeks and cuter painted face

The user then requested removal of facial marks, a cuter face informed by a new closeup, and texture matching the environment. Viewed `cute-face-reference.png`, `painted-cute-closeup.png` and `painted-cute-scene.png` in `assets/art/v9/style-study/`.

**C passes the static request check:** the visible cheek marks are removed; larger round eyes, softer brows and a small gentle mouth create the requested cuter expression. Textured hair, shaded cloth and warm rim light fit the painted environment. The familiar puff/gold band, navy/brick/ivory costume and running silhouette remain recognizable. The stance foot meets the platform, and the full scene preserves the improved setting's color hierarchy.

C is the current single-pose proposal for the latest request. A/B remain useful earlier style comparisons. C is a generated scene illustration, not an extracted transparent production sprite or verified animated sequence. The edge-cleaned three-pose video, if delivered alongside it, still shows the older flat face/style and must be labeled accordingly; it does not animate C or implement C's bare-cheek face across the three old poses.

## Narrow final cleaned-video check

The rebuilt older-style V9 video is 7,065,336 bytes, H.264, 1280 × 720, 60 fps and eight seconds with one video stream and no audio stream. Independently sampled 14 frames covering early pose boundaries, intermediate times and the last two frames. Every sample matches the expected cleaned cutout and five-tick pose cadence; no mismatch was found. Viewed decoded crops of all three drawings: the earlier bright dotted fringe is no longer conspicuous, eye whites and ivory motifs remain visible, and no white matte is present. Diagnostic crops preserve aspect ratio in `build/edge-cleanup-proof/final-video-crops.jpg`.

This narrow recheck supplements the prior full continuity audit without claiming a fresh independent all-480-frame pass. The implementation agent reports its separate full decoded validation and 11 passing headless checks. The rebuilt video intentionally remains the edge-cleaned older flat design, including its cheek marks; it is distinct from the latest painted bare-cheek C still. No visible game launch or audio playback occurred.

## Latest revision D — smaller scale, graphic face and simple hem

The user corrected the interpretation of C: the face should use the supplied reference's drawing style rather than merely look younger, the on-screen heroine should be smaller, and dress patterns should be removed in favor of an ivory hem. Viewed actual `smaller-simple-dress-scene.png` and `smaller-simple-dress-closeup.png` in the style-study folder.

**D passes the scoped static request check.** The heroine is visibly smaller in the same overall scene composition; no exact percentage reduction is established. The face has bare cheeks, more clearly defined angular brows and a graphic dark upper-eye contour, making it closer to the supplied drawing language than C's rounder doll-like treatment. The navy bodice and red skirt are plain, with a narrow warm ivory hem and no geometric dress motifs. Painted hair volume, cloth folds and warm edge light remain consistent with the environment. The feet still meet the platform and the full figure remains readable.

**Costume difference to disclose:** the earlier ivory diagonal shoulder trim is also absent. This is an additional simplification beyond removing dress motifs, but does not block this proposal given the user's requested outfit simplification. It should not be described as an otherwise identical costume.

D supersedes C as the current single-pose proposal. This remains a generated scene illustration, not a measured sprite rescale, animation update or verified texture-stable run cycle. Earlier A/B/C images and the older cleaned flat-design clip are separate historical comparisons. No further media or native-game check was requested for this static revision.
