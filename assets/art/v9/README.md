# V9: reference-matched sunset parallax

## Latest character proposal

The user found this setting much better but asked for a character rendering style that fits it. Current proposal: `style-study/smaller-simple-dress-scene.png`, with inspection crop `smaller-simple-dress-closeup.png`. It has reduced scene occupancy, no cheek marks, a more graphic reference-guided face, painted hair/fabric, and plain navy/red clothing with a thin ivory hem. Its precise scale and details are generated, not pixel-certified transformations. This is a **single-pose illustration**, not the character currently animated in the linked video.

The requested A/B comparison is retained at `style-study/side-by-side.png` (restrained hand-drawn versus fully painted) and `full-scene-comparison.png`. C's cuter/younger-face experiment is also retained, but the user corrected that direction. Separate prompt records preserve every edit, using the built-in tool. RUN11 documents the style and edge review.

The old three-pose cutouts received an independent compositing fix: stray white/ivory edge pixels removed, motif white normalized to ivory, legitimate eye white preserved, and transparent RGB filled from nearby paint to avoid filtering halos. Original RGB source art is retained. Alpha now differs from the old extraction; earlier pixel-identical-alpha statements describe the pre-cleanup palette step only.

The user rejected the V8 orange/gold scene as washed out and visually inconsistent with the reference. This revision follows the board's bottom-center landscape: deep plum/indigo forest and terrain, layered crimson atmosphere, and a concentrated orange sun. It uses broader graphic painted forms and restrained warm highlights. Three separate built-in generated plates provide real parallax; this is not a global color filter applied to the old scenery.

## View

- `build/v9-parallax/heroine-parallax.mp4`: silent8second,1280×720,60fps external animation mockup.
- `build/v9-parallax/preview.jpg`: static composition.
- `build/v9-parallax/heroine-parallax.gif`: smaller inline preview with approximate GIF timing.
- `scenes/prototypes/reference_palette_prototype.tscn`: isolated native automatic demonstration, tested headlessly. The full game's artwork is unchanged.

The existing three whole-body drawings run continuously at12drawings/sec. There are no white reset frames, rigs or synthesized in-betweens. Their250ms repetition is still an incomplete gait with a visible reset; this task revises art/color/compositing, not the missing run poses.

## Art and provenance

`source/user_reference.png` preserves the latest user-supplied board. `environment/far.png`, `middle.png`, `ground.png` are untouched outputs from the built-in image-generation tool. All three generations used that board directly as a reference. Their full prompts are in `environment/PROMPTS.md`. Far is opaque1672×941RGB; middle1774×887RGBA and ground2172×724RGBA preserve generated transparency. `environment/layout.json` records aspect-preserving display geometry and ground contact row528.

`palette.json` records sampled reference swatches and the exact clothing remap: navy#2E355C, brick#9C2626, ochre#CD732B, ivory#F0C697. The character's existing skin, hair/outline and eye white remain unchanged. `frames/` contains three flat-color727px white-background drawings; `rgba/` contains matching transparent copies. No image geometry or alpha changed during the recolor. Source V8 artwork is preserved.

## Reproduction and review

```powershell
python tools/art/prepare_palette_v9.py
python tools/art/render_v8_parallax.py --art assets/art/v9 --out build/v9-parallax --preview-only
python tools/art/render_v8_parallax.py --art assets/art/v9 --out build/v9-parallax
```

The renderer's shared default still supports the V8 comparison. Independent static review checked multiple travel positions before video rendering; its report is `reviews/art-studies/RUN10_AUDIT.md`. Dark hair can merge locally with dark foliage; the face, ivory bands and ochre sash remain readable. User acceptance is still pending. No visible game/editor window or audio playback was used.
