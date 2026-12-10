# Deterministic cutout rig artwork

The user rejected color flicker/jitter in independently generated animation poses. This revision supplies **one shared set of illustrated body parts** for deterministic rig animation. No independent run poses were generated. Runtime articulation, IK, compositing, parallax proof of concept and temporal review belong to the integration lead.

## Built-in generation prompt

Reference: `assets/art/v2/source/direction_concept.png`, character design only.

Use case: identity-preserve. Create a production cutout character rig parts atlas, NOT animation poses and NOT complete characters. Same original simple stylized adult Black heroine in the reference's left panel: warm brown skin, large expressive eyes, large sculpted dark curly hair, plain muted emerald tunic and muted crimson cape. Clean hand-drawn dark ink outlines, very simple flat solid fills, no texture, no gradients, no light variation, no shadows, no realistic details. Locked palette across all pieces: warm brown skin#B97952, dark hair#25212B, muted green tunic#31594D, muted crimson cape#A94D58, charcoal trousers/boots#34333E, outline#171C26, gold clasp#D6AF6A, ivory eye#F4E9CD. Transparent alpha. Requested1536×1536, exactly3columns×3rows of512px cells, one complete separate body part per cell with generous gutters. No text, labels, grid, border, background, floor, cast shadows, full figures or duplicate parts.

Top row: head-only facing right with expressive face/eye, dark curly hair mass behind and short neck stub, no torso/limbs/cape; torso-only from neck opening to hip, simple plain green tapered tunic/flared hem, no head/arms/legs/cape/trim; cape-only muted crimson silhouette with narrow upper-right shoulder attachment and wide trailing lower-left end.

Middle row: bare upper arm only vertical down, rounded shoulder above/elbow below, no forearm/hand; forearm with small closed fist below, elbow attachment above, no upper arm; upper thigh only in charcoal trousers vertical down, rounded hip above/knee below, no shin/foot.

Bottom row: lower leg with boot, vertical down, knee above/ankle below/toe right, no thigh; extra trailing dark curl tuft with upper-right attachment and lower-left flow, no face/head/body; small crimson scarf collar with one gold circular clasp, isolated, no body/cape.

Compatible scale, identical line weight and palette; rounded joint ends overlap in puppet rig; simple flexible shapes for deterministic rotation; no independent frame variation. Sheet will be separated into nine transparent sprites.

## Actual output and inspection

- `source/hero_cutout_source.png`:1254×1254RGBA, alpha range0–255. Original output retained intact.
- All nine requested pieces are present in3×3cells with no source-cell alpha boundary clipping.
- Actual artwork contains mild internal shading despite the flat-fill request. Reusing the exact same pixels in every pose prevents the earlier cyclic redraw/palette changes; no claim that the output obeyed every requested RGB value exactly.
- No copied game character/assets, stock art or photographic likeness. Built-in original generation under applicable OpenAI service terms; no exclusive-copyright assertion.

## Cutout preparation

`source/extract_parts.py` crops to measured alpha bounds and writes `parts/anchors.json` with source rectangles, actual dimensions and approximate manually inspected attachment landmarks. It does not repaint or regenerate shapes. `parts/contact_sheet.jpg` was visually inspected after extraction.

For deterministic foot placement, the original `shin_with_boot.png` is retained and also split into overlapping `shin.png` and `boot.png`. The source crops overlap49px at the cuff/ankle region, allowing the boot to remain flat while the knee/shin articulate. Boot ankle anchor local(51,34); shin knee(61,30), ankle(51,271). The rig owner can tune anatomical anchors once against the actual assembled character.

## Files

| Part | Dimensions | Key local attachment |
|---|---:|---|
| head.png |333×383|neck231,301|
| torso.png |216×331|neck108,15; shoulder144,47; hip106,292|
| cape.png |339×374|attachment304,25|
| upper_arm.png |126×330|shoulder67,25; elbow37,304|
| forearm.png |92×329|elbow46,27; wrist43,249; fist42,295|
| thigh.png |164×344|hip84,32; knee74,313|
| shin.png |106×286|knee61,30; ankle51,271|
| boot.png |163×127|ankle51,34; heel18,118; toe146,110|
| hair.png |304×335|attachment253,34|
| collar.png |317×112|clasp169,59|
| shin_with_boot.png |163×364|reference/alternative only|

Status: source and cutouts generated, alpha checked and visually inspected. Independent assembled-rig/motion approval pending. No desktop application or audio was launched by the art agent.
