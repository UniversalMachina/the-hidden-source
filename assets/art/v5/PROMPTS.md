# V5 whole-body drawing prompts

Mode: built-in image generation. Reference: `assets/art/v2/source/direction_concept.png`, original character panel. V4parts were not supplied or reused.

## Source sheet

Identity-preserve one coherent traditional hand-drawn-frame-by-frame full-body run sheet. Not cutout animation, skeletal puppet, separate parts or3D. Twelve freshly drawn complete poses with fluid organic curves and expressive animation. Original stylized adult Black heroine, warm brown face, large rounded sculpted dark curls, plain muted emerald tunic, short muted crimson cape/tiny gold clasp, charcoal leggings/dark boots. Same face/proportions/palette throughout. Broad flowing ink contours, slight natural line variation, flat cel color, small consistent shadow on far limbs, minimal detail. No texture noise or changing lighting/color. Strict right-facing profile. Requested1920×1440,4columns×3rows of480pxcells, twelve fullfigures/gutters, same base body/headscale, hip on same horizontal centerline, small natural compression/rise, cloth/curl follow-through. True alpha, no grid/numbers/text/background/shadows/blur/afterimages/segmentedjointshapes.

Row1: frame0right-near-leg contact/far-left trails/neararmback;1right compression/plantedknee flexes/leftheel folds;2rightpush/off footbehindhip/leftkneestartsforward/armspassing;3passing recovery leftkneeforward/rightheelbehind/bodyrises. Row2:4risingflight bothfeetclear/leftunfolds/rightbends/armsreverse;5extendedflightleftreaches/righttrails/neararmforward;6leftfarleg contact/rightneartrails/neararmclearlyforward/fararmback;7leftcompression/farknee flexes/nearheel folds/neararmforward. Row3:8leftpush/rightknee starts/armspass;9leftpassing/rightknee forward/leftheel lifts/bodyrises;10risingflight/rightunfolds/leftbends/neararmback;11extendedflight/rightreaches/lefttrails/neararmback into0. Fixed near/far charcoal shading, opposite limb roles clear. Full limbs organically drawn, graceful asymmetric squash/stretch rather than rotated straight segments. Cape/hair softly stretch/settle, not rigid repeats. Common invisible floor during stance, flight clearance. Twelve visibly distinct successive drawings, not duplicated six or static figure. Every boot/cape/curl within its cell.

Actual output1448×1086RGBA (`source/run_source.png`), twelve362pxcells. Twelve complete drawings present, no alpha edge clipping. Source2had a premature near-arm-forward pose; reviewer/root chose omission after the targeted edit below failed invariants. Final active order0,1,3,4,5,6,7,8,9,10,11, eleven drawings.

## Targeted source-frame2 edit — rejected

Input: actual cropped`source/frame_02_before.png` (362×362), inspected before editing.

Precise local animation correction: only arm arrangement changes. Keep face/eye/head/hair/neck/capeoutline/torso/tunic/waist/hips/bothlegs/boots/bodyposition/colors/shading/linewidth/canvasplacement unchanged. Neararm currently forward must sweep backward left from shoulder, elbowbehindhip, forearmcurvesback/down, fist nearleftupperthigh. Fararm forward mostly hidden behind torso. Organic drawn limb, natural shoulder undercape, not puppetsegment. One wholebodyframe, all nonarm pixels visually identical inpalette/scale/framing. Truealpha, no text/grid/blur/newparts/VFX. Square same relative composition.

Actual raw output1254×1254RGBA(`frame_02_after_raw.png`), resized uniformly to362pxfor comparison(`frame_02_after.png`). Arm direction improved but sourcepalette/torso/belt invariants failed, so no edited pixels are used. No further regeneration, recoloring or local limb manipulation was done.

## Timing and import

Root requested16.5fps/210worldpixel stride at315worldpixels persecond for the11-drawing loop. Sourceatlas retains12cells and metadata selects actualplaybackorder. All sourcecells use one common wholefigure scale and one fixed translation. Deterministic processing is atlas preparation only, not anatomy or motion synthesis.
