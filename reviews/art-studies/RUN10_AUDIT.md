# Reference-guided environment and palette audit — V9

Independent reviewer: `/root/reviewer`. Scope: replace the user-rejected washed-out V8 environment with a composition informed by the supplied reference, retaining the existing three whole-body drawings. This is not a request for a new complete gait. No visible native game launch or audio playback is permitted.

## Status

**PASS for the bounded reference-guided preview and technical continuity checks; user acceptance remains pending.** RUN09's technical continuity checks remain evidence for that earlier clip; its visual direction was explicitly rejected by the user. No user acceptance is inferred for V9.

## Reference and acceptance criteria

Viewed the actual supplied concept board at `assets/art/v8/source/user_reference.png`. Its sunset scene combines deep plum/indigo tree silhouettes and shadows, a crimson sky, and concentrated orange sunlight. Warm light has a focal area rather than covering all layers with uniformly bright orange. The heroine has navy, brick red, ochre and ivory clothing against dark hair and warm brown skin.

- Maintain that light/dark hierarchy, cooler dark silhouettes and focused warm light.
- Give foreground terrain, middle vegetation and distant sky distinct values and depth; avoid an orange wash across all layers.
- Keep the heroine readable at actual preview scale across the proposed scrolling scene, especially the dark hair and navy costume over dark vegetation.
- Preserve the three accepted pose shapes and alpha while applying one documented shared color mapping.
- Keep complete transparent character cutouts without white matte or obvious edge halos, and place contact feet at the visible terrain surface.
- Inspect static composition before rendering. Any later media check must independently confirm uninterrupted 12 Hz pose playback, no white resets and no audio; 60 fps container timing is not 60 authored drawings per second.
- State the limits: a three-pose motion study, externally rendered preview and unverified native visual feel. Visual suitability for review is not user approval.

## Initial heroine inspection

Viewed the remapped first pose and read `assets/art/v9/palette.json`. The navy/brick/ochre/ivory mapping is substantially closer to the reference swatches than the previous bright cobalt/vermilion/yellow. The broad silhouette, costume motifs and face remain visually consistent. Independently checked all three RGBA drawings against V8: every alpha pixel is identical, every opaque RGB pixel exactly follows the documented shared mapping, and each pose retains seven opaque colors. There are no per-pose palette adjustments or geometric changes. Actual background contrast remains pending the composite.

## Static composition gate

Inspected the completed `build/v9-parallax/preview.jpg`, all three poses, and independently generated stills at 2, 4 and 7.98 seconds from the actual renderer. Diagnostic contact sheet: `build/v9-parallax/reviewer-static-sequence.jpg`. These are still-image composition checks, not a native window recording.

The large orange sun is now a concentrated bright area inside a crimson sky. Deep indigo/plum trees and foliage frame the scene; successive mountain and vegetation layers have separate values. The terrain keeps dark rock masses with a thin warm walking edge. This is substantially closer to the actual reference sunset panel than the rejected orange-haze scene. Painterly environment edges and graphic dark masses also fit the reference better. The heroine remains the deliberately flatter seven-color drawing approved for this limited study, not a recreation of the reference's fully painted character shading.

All three complete poses remain visible. Face, ivory costume bands, ochre sash and red skirt provide useful readable accents against the darker environment. No white rectangle or conspicuous white edge halo is visible. Contact feet align with the warm terrain top at the 620 px baseline. Ground texture transparent margin is handled by the layout's source-row offset rather than placing the entire image rectangle at the feet.

**Nonblocking P2 observation:** the dark hair silhouette merges locally with the darkest nearby vegetation. The face and costume remain readable in the sampled scroll positions. This should remain visible in the final user preview; it is not evidence of user acceptance or polished gameplay readability across a whole level.

**Gate decision: suitable to render the bounded preview for user review.** No blocking static composition defect was found. The three-pose third-to-first reset remains an acknowledged incomplete-gait limitation. The next gate is the actual closed media's uninterrupted timing, preserved cutouts and absence of audio.

## Independent final media checks

Independently decoded the closed `build/v9-parallax/heroine-parallax.mp4`: 7,128,356 bytes, H.264, 1280 × 720, 480 frames at 60 fps, eight seconds. Stream inspection finds one video stream and no audio stream.

Compared every decoded frame's opaque heroine region to all three actual remapped RGBA drawings at the documented display scale/pivot. All 480 frames match the expected `(frame_index // 5) % 3` pose: **160 frames per drawing, zero cadence mismatches**. Each source drawing holds five output frames, giving uninterrupted 12 Hz drawing exposure. Maximum expected opaque-pixel mean RGB error is 4.64/255, consistent with scaling/video compression. Maximum near-white area is 0.00413% of a video frame; there are no blank white resets or white character matte rectangles. The complete posed figure remains present throughout the decoded sequence.

The GIF contains 96 frames totaling 8,000 ms, with 80/90/80 ms exposure groups. Its centisecond timing approximates individual 12 Hz holds; the MP4 has exact five-tick exposures.

Independently ran the focused Godot 4.5.1 test with `--headless --audio-driver Dummy --fixed-fps 60 --script res://tests/prototypes/warm_run_prototype_test.gd -- --scene=res://scenes/prototypes/reference_palette_prototype.tscn`: **11 checks passed, zero failures**. This verifies the actual isolated V9 scene's three poses/layers, zero reset interval, pose clock, pivot/baseline, draw order, transparent cells and lack of rig/audio nodes. It does not verify native rendered appearance or human play feel; no visible game window was launched.

## Final scoped verdict

The new scene is suitable to show the user as an external reference-guided parallax preview. It corrects the rejected composition's uniformly bright orange wash through deeper plum/indigo values and focused warm illumination, and retains the documented character palette/geometry and continuous three-pose timing. The prior V8 environment remains user-rejected.

Residual limits are unchanged: the three drawings are an incomplete gait with a visible third-to-first reset; dark hair can locally merge with dark foliage; the scrolling scenery is a preview segment rather than a seamless authored level; and the user has not yet accepted this revision. No full-game or polished-animation approval is claimed.
