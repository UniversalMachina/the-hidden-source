# V6 image-to-image replacement prompt

Tool: built-in image generation, transparent background requested.

Image1: `assets/references/rgsdev-character-prototype/run-guide.png`, exact motion/edit target derived from the CC0 rgsdev run.

Image2: `assets/art/v5/run/frame_00.png`, original heroine appearance only; its pose must not influence output motion.

## Request

Identity-preserve plus precise image-to-image character replacement. Replace each of image1's eight black/white prototype figures with complete hand-drawn-style heroine from image2, preserving image1's exact pose geometry and registration. Trace/redraw supplied motion rather than inventing a cycle. Same2:1canvas2048×1024,4columns×2rows512pxcells. Eight complete figures in original order. Headcenter, neck, torso tilt, hip, elbow, hand, knee, ankle and foot remain in source-cell positions. Preserve near/far limbs, overlaps, compression and extended flight at top/bottom-right. Do not genericize poses; retain unusual source hand heights/positions and extended strides. Common planted ground y426; flight feet keep originalheight. Curls may extend behind/above head without moving face/head center. Clothing conforms to guide limbs, not relocated joints. Source grayhand/foot shading indicates far limbs; preserve depthidentity.

Heroine appearance: original stylized adult Black woman, warm brown face/skin, large simple right-facing expressive eye, large dark rounded cloud curls behind, plain muted emerald tunic, short muted crimson cape/one small gold clasp, charcoal leggings/dark ankleboots. Same face/headscale/costume/flatpalette across all eight in one sheet. Broad organic ink contours/minimal celshadow, no noise or intricate detail. Wholefigures naturally drawn, no cutout puppetparts/segmentedtubes/jointcircles. Remove original prototype outlines/whitefill and blue background; genuine transparentalpha elsewhere. No scenery/floor/shadow/text/labels/grid/blur/afterimages. Keep figure placement asguide, no silhouette recentering. No frame omissions/duplicates/newgait, full figures entirely within sourcecell. Primary acceptance precise correspondence to image1motion/root/feet with image2appearance.

## Actual output and choice

One1774×887RGBA output, preserved intact as`source/replacement_candidate.png`. No corrective redraw, limb transforms or palette remapping performed. The tool followed the recognizable eight pose relationships, but boots extended stance soles about5–6px below the guide at final256cellscale. Independent comparison led to one shared atlasY−5registration correction. All eight original poses and100ms exposures are retained; pose correspondence is documented as approximate, especially flight clearance. Grayfar-hand shading is retained as a knownP2 appearance issue rather than risking a new whole-sheet palette redraw.
