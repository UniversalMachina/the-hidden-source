# Reference heroine: three-drawing animation study

The user's latest reference replaces the previous character direction: compact Black heroine, high natural hair puff, gold band/earrings, ivory diagonal wrap, cobalt cloth, vermilion skirt and gold sash. The planned fantasy world emphasizes saturated Gabonese-inspired landscapes and subtle Christian themes. This deliverable is limited to three character images and a silent animation test; it does not implement the larger world/story or claim historical costume authenticity.

## Files

- `source/user_reference.png`: user-supplied board, copied unchanged.
- `source/run_three_raw.png`: first built-in image-generation output, preserved unchanged.
- `source/run_three_cleanup_generated.png`: built-in flat-color edit, preserved unchanged. Both generated sources still contain some mottling.
- `three_pose_flat.png`: fixed seven-color cleanup of the edited strip.
- `frames/frame_01.png`, `frame_02.png`, `frame_03.png`: three white-background727px images, registered by whole-drawing horizontal waist position. Vertical bob is retained; no body-part rig, optical flow or interpolation.
- `source/PROMPTS.md`: complete generation/edit prompts. Built-in tool used; no API/CLI fallback.
- `animations.json`: palette, crop/registration details, timing and status.
- `build/three-pose-v8/three-pose-12fps.mp4`: silent6second preview, exact12drawings/sec in a60fps container.
- `build/three-pose-v8/three-pose-12fps.gif`: inline preview with80/90/80ms frame durations because GIF timestamps are centiseconds.

## Timing and limits

These are three neighboring run drawings: contact, compression and rising/passing. They cover only250ms. The preview inserts a500ms white break between repetitions so the reset is not disguised as a complete run cycle. A continuous gait requires more poses and a reviewed final-to-first transition. No game window or audio was launched, and no existing native scene was changed.

Following the user's agreed fixed-palette workflow, `tools/art/prepare_three_pose_v8.py` assigns generated pixels to a shared palette in Lab color space. Hair/ink share one dark color; skin, cobalt, vermilion, gold, ivory and white each have one exact fill. This removes shaded/mottled interior colors deterministically. It cannot fix changing motif geometry, anatomy or pose spacing. Source art is preserved for comparison. Preview resizing adds edge antialiasing; lossless source drawings contain exactly seven colors.

Reproduce with `python tools/art/prepare_three_pose_v8.py`. Independent review is recorded in `reviews/RUN08_AUDIT.md`. This is a visual/timing study, not finished run animation or captured gameplay.
