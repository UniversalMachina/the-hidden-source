# Whole-body drawn run cycle

V4's cutout rig was rejected by the user. This revision uses generated **hand-drawn-style whole-body poses**, not rigged parts or procedural anatomy. The source contains12 distinct complete drawings in one4×3sheet. The active loop selects11 drawings, explicitly omitting source frame2 because its premature near-arm-forward pose introduced an extra arm pump.

## Active files

- `run_sheet.png`:1024×768RGBA atlas;4columns×3rows;256×256cells.
- `animations.json`: selected source order`[0,1,3,4,5,6,7,8,9,10,11]`,16.5fps, stride210worldpixels, feet/root pivot128,224, display scale1.
- `run/frame_00.png`…`frame_11.png`: normalized original drawings, including omitted2for provenance/review.
- `run/loop_11.gif` and `loop_11_enlarged.gif`: silent selected-order sprite previews at256/512px. GIF timing is rounded by its format; runtime metadata is authoritative.
- `run/source_12_review.gif`: original12order for comparison, not active playback.
- `run/contact_sheet.jpg`: actual drawings, frame labels and nominal contact line.
- `run/normalization.json`: source rectangles, common scale/offset, alpha bounds and clearances.

The separate playable scene is `scenes/prototypes/drawn_run_prototype.tscn`. The silent external parallax animation mockup is `build/drawn-run-preview/hand-drawn-run.mp4`, with `hand-drawn-closeup.gif` alongside it. These previews are not gameplay recordings. The MP4 runs for eight seconds at60 output frames/sec while displaying16.5 complete drawings/sec; no generated in-betweens or rig deformation are used. Whole-character placement offsets the baseline by5px to meet the platform texture's visible top edge, preserving every drawing's authored flight clearance.

## Processing

The original source is1448×1086RGBA, exactly4×3cells of362×362pixels. `tools/art/prepare_drawn_v5.py` crops the fixed grid, applies the same requested0.55scale to every full cell (199px after integer rounding), and places every scaled cell at exactly(13,31) in a256pxoutput cell. The shared approximate source root(209,350) maps to(128,224). No changing silhouette centering, per-frame size fitting, bottom pinning, warping, recoloring, tweening, cutout rotation or joint simulation is used. Drawn body/cape/hair changes and flight clearance remain in the artwork.

All12 source alpha silhouettes stay within their original cells and normalized output cells. Nominal foot clearances are1,2,2,3,22,29,2,2,2,2,21,6pixels in source order; frame2is omitted from playback. This preserves drawn flight phases instead of forcing every boot onto the floor.

## Rejected local correction

The built-in edit tool corrected frame2's arm direction but changed the tunic shape/belt and palette. Its median green moved45/59/52→56/67/62RGB and skin161/93/60→165/101/70. That would reintroduce a color/shape pop, so the edit was rejected. Before, raw edited output, and resized edited comparison remain under`source/`; none is active. The original single-sheet pixels supply every active pose.

## Provenance and review

Original built-in image generation referencing the project's own v2concept. This is an AI-generated hand-drawn visual style, not a claim of human hand animation. No third-party game sprites, copied character designs or real-person likeness assertion. Generated output is provided under applicable OpenAI terms without exclusive-copyright assertion. Full production/edit requests and selection notes are in`PROMPTS.md`.

Independent review is recorded in `reviews/art-studies/RUN05_AUDIT.md`: the drawn direction is ready to show as a focused prototype, with uneven half-cycle timing and imperfect foot planting still open. The separate scene passes21 focused checks, which establish playback behavior rather than artistic approval. Native rendered feel and user acceptance remain unverified. V3/V4 approvals do not carry forward. No visible desktop application or audio was launched.
