# Continuous three-pose parallax audit — version 0.9

Independent reviewer: `/root/reviewer`. Scope: present the existing V8 heroine continuously on a vibrant red/orange/yellow platform scene with layered parallax. The user objected to white cycling gaps. No new full run cycle is required by this task; the existing three-pose gait remains incomplete and must be described accurately.

## Acceptance criteria

- No white reset frames, white background flashes or retained white character matte.
- All three existing character poses remain visible and complete; no intermittent disappearance, clipping or unexpected pose replacement.
- Twelve authored drawings per second, with the repeated three-pose order retained. A60fps video container is not60drawings/s.
- Vibrant warm environment and visibly distinct depth-layer motion, with readable heroine/terrain contrast.
- Contact placement follows the visible platform top; purposeful pose vertical differences are retained rather than flattening every frame to a floor.
- No audio stream or visible native desktop launch. External rendered previews must not be called captured game footage.
- Inspect actual completed media and layer assets, then separate numerical/media checks from visual findings.

**Final status: technical continuity checks PASS; visual direction REJECTED by the user. Superseded for art direction by the V9 reference-guided composition review in RUN10_AUDIT.md.**

## Character transparency precheck

Inspected the new `assets/art/v8/rgba/frame_01.png` through `frame_03.png` and independently compared their pixels with the existing RGB drawings. All nonwhite source pixels remain fully opaque. Every retained opaque RGB value is unchanged. All four outer borders of each RGBA image are fully transparent.

Enclosed white regions remain present at the eye locations; small enclosed motif whites also remain. This avoids the error of making eye whites transparent while removing the background. The original character shapes and colors have not been redrawn for this scene. Actual warm-background edge/halo inspection remains pending the completed composite.

## Environment source inspection

Viewed actual `assets/art/v8/environment/far.png`, `middle.png` and `ground.png`. The opaque distant scene has a large warm sun, orange haze and layered landforms; the transparent middle layer supplies red/orange trees and vegetation; the platform has a bright yellow grass top over red rock. These colors satisfy the earlier broad warm-color description, but the user subsequently rejected the result as washed out and inconsistent with the supplied reference. The uniform warm haze lacks the reference’s deep indigo/plum shadows and focused warm light.

The heroine's dark puff/outline and cobalt costume offer useful contrast against these warm colors. The terrain asset has a substantial transparent margin above its visible surface, so its image-rectangle origin cannot be treated as the walking baseline. Final composite and distinct layer movement remain to be verified.

## Final composite and continuity inspection

Inspected actual `build/v8-parallax/preview.jpg`, all three pose stills, and decoded video samples at0,2,4and7.98seconds. The heroine remains fully visible and readable against the vibrant scene. No white rectangle/matte or obvious white edge halo is visible. The retained white eye detail reads correctly. Contact feet meet the yellow grass surface; the raised-knee pose remains intact rather than being vertically flattened.

The timeline shows the sun/distant scene moving slowly, trees moving faster and terrain scrolling fastest. Read the actual renderer and native scene: rates are0.06/0.25/1.0at250world-pixels/s, corresponding to15/62.5/250screen-pixels/s. The source ground's visible row264 is offset to the620px walking baseline. This is a visual/parallax study using mirrored repeating scenery, not a fully authored level.

## Independent checks

Ran `tests/prototypes/warm_run_prototype_test.gd` in official Godot4.5.1 with `--headless --audio-driver Dummy --fixed-fps 60`: **11 checks passed, zero failures**. Checks cover only the three existing poses/three layers, no audio/HUD/rig nodes, zero reset interval,12Hz pose order, fixed pivot/baseline, transparent character cells, draw order and distinct layer rates. No visible native window was launched; the external preview is not a native gameplay recording.

Independently decoded `build/v8-parallax/heroine-parallax.mp4`:12,299,221bytes,1280×720,H.264,480frames,60fps,8seconds, one video stream and no audio. Compared the heroine's opaque pixels in **all480decoded frames** against the three expected RGBA poses: **zero pose-order mismatches**,160frames per pose. Each drawing holds exactly five video frames, giving12drawings/s continuously with no inserted blank/reset frame. Maximum mean opaque-pixel RGB error against the expected drawing was6.05/255, consistent with display resizing/video compression rather than an absent or substituted character.

Maximum near-white area in any full video frame was0.00749%, consistent with small eye/highlight regions—not a white frame or matte rectangle. Visual inspection and the all-frame character comparison jointly support continuous heroine presence; a background-only color test alone would not establish that.

The parallax GIF has96frames totaling8000ms, using80/90/80ms exposure groups. As with prior GIFs, its individual timing is approximate at centisecond resolution; the MP4 provides exact12Hz presentation.

## Scoped verdict

**Technical PASS; visual direction rejected by the user.** White cycling gaps and the character’s white matte are removed; the heroine, distinct depth motion and platform contact are present throughout the video. Original three-pose artwork is retained without rigging or interpolation. These checks do not approve the washed-out warm composition. A new reference-guided composition requires an independent static art review before rendering.

The repeating third-to-first pose reset remains visible because this is still the existing incomplete three-pose gait. That is an acknowledged scope limitation, not a new requirement to author a complete run cycle. The8second scrolling movie/GIF is a presentation segment, not a promise of a seamless scenery loop or complete game integration. The user has explicitly rejected this environment’s appearance. Native rendered play feel remains unverified.

## Standalone continuity follow-up

Independently decoded the updated standalone `build/three-pose-v8/three-pose-12fps.mp4` using templates composited on its actual dark plum background. All 480 frames match the expected pose order: 160 frames per drawing, zero cadence mismatches. Decoded samples 0, 5 and 10 visibly show three different complete drawings; the previous white reset interval is absent. This technical fix does not reverse the user’s rejection of the separate orange environment.
