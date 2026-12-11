# V7: white artwork and interpolation experiment

The eight corrected source drawings passed independent review: both hands are painted warm brown, the generation backdrop is white, and extracted edges were checked against a dark background. The apparent blue/gray hands were partly authored fill color, so changing the backdrop alone was insufficient. `source/white_source.png` is the untouched built-in image-generation output; `source/white_clean.png` is the normalized white sheet. Prompts and preparation details are retained under `source/`.

Interpolation is implemented and demonstrated, but remains experimental. RIFE4.25/4.26 and FILM without added drawings produced doubled arms. Four generated whole-body bridge drawings repair those crossings; RIFE4.25 then creates36additional samples for a48-frame,800ms loop. Eight original keys and four bridge anchors remain pixel-exact. Residual hand thinning, leg ghosting, abrupt arm motion and slight bridge-color pulses prevent production approval. No skeletal rig or body-part animation is used.

## View the results

- `build/interpolated-run-preview/interpolation-comparison.mp4`: clean10fps drawings beside the experimental60fps result, same phase and loop duration.
- `build/interpolated-run-preview/interpolated-parallax.mp4`: experimental result in the moving layered environment.
- `build/white-run-preview/clean-parallax.mp4`: corrected source drawings without neural interpolation.

All clips are silent,8seconds,60fps. These are external animation mockups, not captured gameplay. No visible game/editor or audio playback was launched.

`scenes/prototypes/white_run_prototype.tscn` is the isolated native study and defaults to the approved clean artwork. A/D or arrows control motion; R restores the automatic run. Its optional I comparison toggle is enabled only for an approved interpolation contract, so the current experimental candidate is deliberately unavailable there. The full game's artwork is unchanged.

## Reproduce and check

```powershell
python tools/art/prepare_white_v7.py
python tools/art/interpolate_run_v7.py --source assets/art/v7/clean/animations.json --anchors assets/art/v7/bridges/anchors.json --output assets/art/v7/interpolated/v7_bridged
python tools/art/render_interpolated_preview.py --smooth assets/art/v7/interpolated/v7_bridged --out build/interpolated-run-preview
python tools/art/render_interpolated_preview.py
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/prototypes/white_run_prototype_test.gd
```

Model acquisition URLs, hashes and licenses are recorded under `interpolated/dependencies/`. Large downloaded tooling is locally cached and ignored by Git/Godot; the interpolation script requires those recorded dependencies. Regeneration produces a pending-review candidate, not automatic approval. See `interpolated/ASSESSMENT.md` and `reviews/art-studies/RUN07_AUDIT.md` for the limitations and independent evidence.

Native timing checks pass12/12; inherited V6 motion/control checks pass24/24. Passing these does not certify polished animation. Additional careful drawn intermediates and palette matching are needed before selecting the60fps result for gameplay.
