# Separately generated heroine and genuine layered still

`heroine.png` is the untouched built-in image-generation output:1402×1122RGBA with real transparent pixels. `PROMPT.md` records its reference and generation instructions. This is one independent whole-body pose matching the latest painted, bare-cheek, plain-dress design; it is not an animation sheet.

`tools/art/compose_heroine_still_v10.py` assembles the existing V9 far/forest/ground PNGs and overlays this separate heroine with standard alpha composition. It does not generate or repaint a complete scene. The heroine is uniformly scaled to180px solid-body height with feet at baseline620 in a1280×720canvas. A thresholded alpha bound excludes faint peripheral dust from scale/contact measurement; the original PNG is unchanged.

Outputs in `output/layered-heroine/`: `heroine-composed.png`, `background-only.png`, `heroine-overlay.png`, and `composition.json`. The report records input hashes, scale and placement. The script asserts every pixel outside the hero overlay remains identical to the assembled background. No animation/audio/native window was used.

This supersedes the previous fully generated scene mockup as evidence of actual asset layering. Earlier design scenes remain useful visual references, not independent sprite assets.
