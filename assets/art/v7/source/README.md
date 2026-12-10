# White-source correction

The user explicitly requested white-background generation and correction of the blue/gray hand appearance. The built-in image-generation tool edited the existing V6sheet on an **opaque white backdrop**, with explicit repainting of gray far-hand fills into warm brown skin. White generation alone was not treated as a solution to the painted gray fills.

## User-facing white images

- `white_source.png`: untouched generated1774×887RGB sheet. Its backdrop is visually white, with actual pixel values mostly253–255rather than uniformly255.
- `white_clean.png`: exact-white composite of the carefully cleaned character artwork, same1774×887size.

These opaque white images are retained as visible artifacts. **White is removed from the runtime PNGs** in`../clean/`.

## Geometry and timing

The edit preserves all eight V6source pose relationships and source order. Raw image dimensions are unchanged. Measured silhouette overlap with V6is0.967–0.982; centroid drift is at most0.59px horizontally/1.08px vertically in the1774pxsource, and bounding-edge differences are at most2px. This supports reusing the same single global1774→1024resize and sharedY−5alignment; no per-pose centering or anatomy transforms were performed.

Clean source contract:`../clean/animations.json`,1024×512RGBAatlas,4×2cells of256px, pivot128,213, all8frames,100ms each,800ms cycle. These are the cleaned original drawings, **not interpolated frames**. Interpolation is performed separately by the gameplay/integration owner.

## White cleanup

`tools/art/prepare_white_v7.py` removes the connected near-white backdrop and enclosed white negative space while protecting ivory eye-white components using the existing V6alpha/eye evidence. It preserves all8eye components and removes1enclosed background component. A narrow boundary matte is estimated against white; boundary RGB is decontaminated to avoid white halos on dark scenery. The script does not recolor character interiors, rig, re-pose, or synthesize motion.

Evidence:`cleanup_report.json`, `../clean/dark_background_check.jpg`, `../clean/contact_sheet.jpg`, and `../clean/normalization.json`. The independent reviewer approved the white source and matting; final interpolated animation requires its separate temporal review.

## Hand-color correction evidence

Sampled actual source-interior median RGB changed:

| Far hand | V6 | V7 opaque source |
|---|---|---|
| Frame0 |98,84,78|156,100,73|
| Frame6 |90,77,71|149,95,69|
| Frame7 |100,87,79|147,93,66|

Full sample coordinates and values:`../clean/hand_color_report.json`. This is an actual warm-brown fill correction, not merely an alpha or backdrop change.

## Provenance

Built-in image editing of the project's V6original heroine artwork. The motion ultimately derives from the CC0rgsdev Character Prototype Animated reference documented under`assets/art/v6/` and`assets/references/rgsdev-character-prototype/`. Generated art is provided under applicable OpenAI terms without exclusive-copyright assertion. No real-person likeness claim. No desktop application or audio was launched by the art agent.
