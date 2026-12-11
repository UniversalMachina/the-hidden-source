# Controller and motion references

Researched 10 December 2026. No third-party code was copied or downloaded. `scripts/platformer/actors/heroine.gd` is original and implements the common techniques these sources document. Check each project's current page before reusing any of its code.

## Controller code (MIT, pattern references only)

| Project | Licence | Notes |
|---|---|---|
| [Coding Quests platformer controller](https://store.godotengine.org/asset/codingquests/platformer-controller/) | MIT code, CC0 Kenney art | Single script: coyote time, jump buffer, double jump, air dash, wall jump. Its listing says it was tested on 4.7.2; the script needs Godot 4.0+. |
| [Parametric 2D Platformer Player Controller](https://www.godotengine.org/asset-library/asset/edit/16483) (Bryce-Dixon) | MIT | Data-driven; coyote time and input buffering. Asset-library entry targets Godot 4.4. |
| [PlatformerController2D](https://godotengine.org/asset-library/asset/edit/4323) (Ev01) | MIT | Jump height/time parameterisation, coyote, buffer. |
| [Ultimate Platformer Controller 2D](https://godotengine.org/asset-library/asset/edit/15021) (Noah-Erz) | MIT | Coyote, buffer, dash, wall mechanics. |
| [Coyote Jump](https://godotengine.org/asset-library/asset/3992) | MIT | Only coyote time and jump buffer (description in Spanish). |

Techniques used here: separate rise and fall gravity, jump cut on release (variable height), apex hang while held, 0.10 s coyote, 0.12 s buffer, separate turn acceleration, a single air dash per airtime that recharges on landing, and a fixed-impulse vertical ability. All are in seconds and px/s, not frames.

## Physics interpolation guidance

- [Godot 4.5 physics interpolation quick start](https://docs.godotengine.org/en/4.5/tutorials/physics/interpolation/physics_interpolation_quick_start_guide.html): move things on the physics tick and call `reset_physics_interpolation()` after teleports.
- [Advanced physics interpolation](https://docs.godotengine.org/de/4.x/tutorials/physics/interpolation/advanced_physics_interpolation.html): this covers camera nodes. Forum reports such as [Camera jitter with physics interpolation](https://forum.godotengine.org/t/camera-jitter-with-physics-interpolation/112186) recommend physics-process cameras. Some users report jitter with Parallax2D, so this project avoids Parallax2D. Each layer is set on the physics tick as a linear function of the camera position, and the engine then interpolates the camera and the layers consistently.

## Motion references (licensed, local)

| Reference | Licence | Use |
|---|---|---|
| rgsdev, *Character Prototype Animated*: idle 4, run 8, jump 8, attack 13, hit 3, roll 7, slide 5 drawings (`assets/references/rgsdev-character-prototype/`) | CC0 1.0 (archive `License.txt` and both listings) | Recoloured as the **temporary** timing atlas `assets/art/temp/heroine_timing/`. Its run is a complete eight-drawing cycle with contact frames 0/4 and flight frames 3/7. Its jump drawings are front-facing and its attack is a punch, so they show timing and readability only, not the final poses. |

The final heroine must be drawn as coherent whole-body drawings that match the approved design. Do not use AI interpolation to fill missing poses: earlier attempts (V7) produced distorted limbs.
