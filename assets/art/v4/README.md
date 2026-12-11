# Run and parallax proof of concept

**User-rejected visual direction.** The user found this rigged animation unattractive and requested a hand-drawn effect. Retain this version as history only. Do not treat the independent technical checks as artistic acceptance; subsequent work belongs in v5 and uses whole-body drawn frames instead of cutout articulation.

This replaces independently redrawn run poses with one generated illustrated cutout kit and a continuous two-bone rig. The same source pixels are reused throughout: head, face, skin and clothing do not switch palettes halfway through the stride. The rig adds alternating contact/recovery poses, compression/extension, body bob and delayed cape motion.

- `source/hero_cutout_source.png`: original built-in image-generation output.
- `parts/`: isolated pieces and anatomical anchors; `PROMPTS.md` records generation provenance.
- `run_sheet.png`: 60 fixed-root samples, 10 columns by 6 rows of 256px cells.
- `idle.png`, `contact_sheet.jpg`, `animations.json`, `rig_poses.json`: neutral pose, pose review and playback contract.
- Generator: `tools/art/build_run_rig.py`. It reuses one fixed set of materials, never centers by changing silhouette bounds, and retains flight clearance. Only the boot owns its cuff.
- Silent preview generator: `tools/art/render_run_preview.py`.

The review artifacts are in `build/run-prototype/`: `run-parallax.mp4` (12 seconds, 60fps, no audio), `run-parallax.gif`, and `run-closeup.gif`. These are **external animation mockups**, not captured Godot gameplay. They use the actual new character art and existing game environment layers. GIFs use a shared palette; use the MP4 to assess full frame-rate motion.

The standalone Godot scene is `scenes/prototypes/run_prototype.tscn`. It draws the same cutout rig continuously instead of stepping through the atlas; the atlas remains a review/reference asset. It is separate from the full game. It demonstrates a run, stop, turn and restart with layered coast scenery. A/D or arrows take control; R restarts the automatic demonstration. Do not launch it visibly while the user's no-desktop-launch rule remains active.

The animation uses 240px per full stride at a 1:1 display scale so cruise stance movement matches ground travel. The preview blends pose amplitude with speed to avoid abrupt idle/run pose swaps. This blend is not a world-locked foot solver: some slip can remain during acceleration/deceleration. See `reviews/art-studies/RUN04_AUDIT.md` for the independent review and actual test scope. Neither the mockup nor silent engine checks establish native visual approval.

Previous v2/v3 assets and packaged game builds are retained. This focused prototype does not switch the full game's character or repackage the gift.
