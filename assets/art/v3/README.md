# Running animation refinement

This is a focused replacement of the run animation. All idle, jump, attack, dash, hurt and victory states inherit the v2 atlas through `animations.json`.

## Assets

- `run_sheet.png`:768×384RGBA,4columns×2rows,192px frames, root/feet pivot96,176, display scale0.51.
- `run/run_0.png` through `run_7.png`: individual normalized frames.
- `run/contact_sheet.jpg`: actual selected poses and v2 idle/run comparison.
- `run/anchors.json`: source crop, anatomical anchors, fixed source scale, placement, alpha bounds and foot clearance.
- `run/metrics.json`: measured v2/v3 landmarks and v2 idle baseline.
- `run/run_gameplay_scale.gif`:98×98silent loop, representing the approximately0.51display scale.
- `run/run_enlarged.gif`:384×384silent loop for inspection.
- `run/idle_run_transition.gif`: silent v2idle→v3run→v2idle comparison.

The GIFs are sprite previews, not gameplay recordings. No desktop game or audio was launched to create them.

## Correction

The previous normalization centered each full alpha silhouette and pinned its lowest pixel to y176. Changing cape and leg width therefore moved the body, and airborne poses were pushed down. The new workflow uses manually inspected waist-x and detected ivory-eye-y landmarks. Whole silhouettes are never centered, and flight feet remain13–16pixels above the nominal ground in their cells. Two source resolutions each use one fixed uniform scale; no per-pose squash or fit occurs. Lanczos reduction preserves small outlines.

The selected sequence uses frames0–3of`source/run_candidate_01.png` and all4frames of`source/opposite_half_03.png`. Full candidate01was rejected as an8phase cycle because its second row repeated limb roles. The targeted candidate02edit did not fix that sufficiently and is retained only as rejected source history. Candidate03improved visible near-arm layering in opposite contact/down phases. Some passing/flight leg identity remains visually ambiguous.

## Review

Independent reviewer `/root/reviewer` approved this asset correction for integration after inspecting the actual contact sheet, source comparison and PNGs. Its independently recomputed eye mask measured horizontal range12.610→3.760sourcepixels (6.431→1.917logical pixels), about70%less lateral drift. A slightly different tool threshold in `metrics.json` yields12.4→3.616sourcepixels; both measure the same improvement. Exact alpha bottoms are175,175,175,163,174,176,176,160, with no clipped cell edges. Natural vertical eye motion is roughly6sourcepixels or3logical pixels. The v2 idle comparison remains in the sheet: lower head position while running reflects the running posture, not whole-frame rescaling.

Remaining P2: native motion/contact polish and some passing/flight limb identity need temporal gameplay review. The review is an asset integration pass, not certification of a perfect gait or a finished gift release.

## Cadence

`stride_px_per_cycle=200` is the gameplay engineer's distance-driven playback calibration, preserving14fps at350worldpixels/second. It is not a claim that a physical stride length was measured from the generated artwork. Other state mappings and rates remain in the inherited v2 metadata.

## Provenance

Original built-in image generation using the project's own v2 reference. No third-party game artwork, stock sprites or copied character designs. Generated output is provided under applicable OpenAI service terms; no exclusive-copyright claim. Prompts are recorded in `PROMPTS.md`; deterministic processing is `tools/art/run_refinement.py`.
