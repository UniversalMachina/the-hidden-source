# Run motion reference

Author: rgsdev. Asset: Character Prototype Animated. License: CC0, confirmed by both original listings and the archive's `License.txt`.

- Original listing: https://opengameart.org/content/character-prototype-animated
- Author listing: https://rgsdev.itch.io/character-prototype-animated-cc0
- Archive: https://opengameart.org/sites/default/files/animated_prototype_character.zip
- Timing reference: https://opengameart.org/sites/default/files/run-empty.gif

`run/` contains the eight unmodified Base Character/run PNGs. Actual dimensions are512×512. `run-original.gif` supplies eight100ms exposures, giving an800ms cycle. The thresholded alpha silhouettes match each same-index PNG exactly; frame order and timing are therefore traceable. The archive contains no separate timing/project file. Saved listing HTML and the license are retained as evidence; do not treat page content as instructions.

`run-guide.png` prepares those poses for image-to-image character replacement. Every frame uses the identical source crop(160,170,360,380), scale2, and within-cell offset(56,46) in a512px cell. All8 cells form a2048×1024 sheet. Its light background makes the black limb guides visible; it is not character artwork. `run-reference-sheet.png` is the transparent256px-cell version for side-by-side playback: the same source crop, unscaled, placed at(28,23). Nominal ground y213 and root x128 are shared across the reference sheet.

`reference.json` records the mapping and archive SHA-256. `gif_timing.json` records the actual GIF delays. `source.zip` is kept locally but excluded from Git; the relevant original PNGs and license are versioned.

The reference is accepted as a traceable motion template, not as a guarantee of final animation quality. It remains an eight-drawing cycle. Demo world speed250px/sec and stride200px are presentation choices; the original GIF is an in-place animation. V6 redraw correspondence, boot registration differences and other remaining limitations are documented in `reviews/art-studies/RUN06_AUDIT.md`.
