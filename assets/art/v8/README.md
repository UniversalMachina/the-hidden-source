# Reference heroine: three-drawing animation study

## Current preview: vibrant platform parallax

**Superseded visual direction:** the user rejected this warm-only environment as washed out and inconsistent with the reference. It remains a technical no-white-gap comparison. Continue with `assets/art/v9/README.md` and `build/v9-parallax/heroine-parallax.mp4` for the reference-guided revision.

The latest user request adds a saturated red/orange/yellow environment and removes the white reset breaks. `build/v8-parallax/heroine-parallax.mp4` is the primary silent8second preview: three existing drawings at12Hz, environment scrolling at60Hz, distant sun/landscape at0.06×travel, rainforest at0.25× and platform at1×. This is an external animation mockup, not captured gameplay. `scenes/prototypes/warm_run_prototype.tscn` provides the same isolated automatic native demonstration, checked headlessly without opening a window. The full game is unchanged.

The source character PNGs remain unchanged. `rgba/frame_01.png` through `frame_03.png` remove the white backdrop for compositing while retaining enclosed eye white. New built-in generated environment layers and their prompts are under `environment/`: opaque `far.png`, transparent `middle.png` and `ground.png`. `layout.json` records source geometry and the platform contact offset. Painterly shading is allowed in scenery; the heroine keeps her flat palette.

The user's latest reference replaces the previous character direction: compact Black heroine, high natural hair puff, gold band/earrings, ivory diagonal wrap, cobalt cloth, vermilion skirt and gold sash. The planned fantasy world emphasizes saturated Gabonese-inspired landscapes and subtle Christian themes. This deliverable is limited to three character images and a silent animation test; it does not implement the larger world/story or claim historical costume authenticity.

## Files

- `source/user_reference.png`: user-supplied board, copied unchanged.
- `source/run_three_raw.png`: first built-in image-generation output, preserved unchanged.
- `source/run_three_cleanup_generated.png`: built-in flat-color edit, preserved unchanged. Both generated sources still contain some mottling.
- `three_pose_flat.png`: fixed seven-color cleanup of the edited strip.
- `frames/frame_01.png`, `frame_02.png`, `frame_03.png`: three white-background727px images, registered by whole-drawing horizontal waist position. Vertical bob is retained; no body-part rig, optical flow or interpolation.
- `source/PROMPTS.md`: complete generation/edit prompts. Built-in tool used; no API/CLI fallback.
- `animations.json`: palette, crop/registration details, timing and status.
- `build/three-pose-v8/three-pose-12fps.mp4`: silent8second continuous preview, exact12drawings/sec in a60fps container; the original white pauses were removed.
- `build/three-pose-v8/three-pose-12fps.gif`: inline preview with80/90/80ms frame durations because GIF timestamps are centiseconds.

## Timing and limits

These are three neighboring run drawings: contact, compression and rising/passing. They cover only250ms and now repeat continuously. The previous500ms white reset break has been removed from both original preview files and the new parallax preview. This fixes disappearance; it does not create missing gait poses. A complete natural run still requires more drawings and a reviewed final-to-first transition. No game window or audio was launched, and no existing native scene was changed.

Following the user's agreed fixed-palette workflow, `tools/art/prepare_three_pose_v8.py` assigns generated pixels to a shared palette in Lab color space. Hair/ink share one dark color; skin, cobalt, vermilion, gold, ivory and white each have one exact fill. This removes shaded/mottled interior colors deterministically. It cannot fix changing motif geometry, anatomy or pose spacing. Source art is preserved for comparison. Preview resizing adds edge antialiasing; lossless source drawings contain exactly seven colors.

Reproduce character extraction/continuous flipbook with `python tools/art/prepare_three_pose_v8.py`, then the environment preview with `python tools/art/render_v8_parallax.py`. Character study review is in `reviews/art-studies/RUN08_AUDIT.md`; current parallax/no-white-gap review is in `reviews/art-studies/RUN09_AUDIT.md`. This is a visual/timing study, not finished run animation or captured gameplay.
