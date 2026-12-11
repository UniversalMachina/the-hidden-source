# Love Loves architecture

Godot 4.5.1 stable, GDScript, Compatibility renderer. Native offline Windows x64. Logical viewport 1280×720, stretch canvas_items, resizable window and fullscreen. Target 60 FPS; measurements required before claiming performance.

`scenes/holiday/main.tscn` loads `scripts/holiday/main.gd`: screen lifecycle, world construction, progression and transitions. `scripts/holiday/player.gd` owns CharacterBody2D physics and combat; feet are local origin. `scripts/holiday/enemy.gd` owns two forgiving enemy behaviors. `scripts/holiday/moving_platform.gd` owns deterministic AnimatableBody2D platforms. `data/levels.gd` contains explicitly placed authored level data. `scripts/holiday/presentation.gd` renders layered artwork and effects. `scripts/holiday/audio.gd` owns original generated PCM music and effects. UI is built with Godot Controls and keyboard/controller focus.

Player API: signals `attack_requested(origin:Vector2, direction:float)`, `damaged`, `landed`, `effect_requested(kind:String, position:Vector2)`. Fields `enabled`, `facing`, `health`, `checkpoint`; method `take_hit(from_x:float)` and `respawn()`. Position is feet. Collision 28×66 centered (0,-33). Player tracks input actions move_left/right, jump, dash, attack. Main owns pickups and E interactions, level transitions and persistent progress. No combat around sacred imagery.

Save is a versioned ConfigFile under `user://progress.cfg`, with bounded level, collected IDs and checkpoint coordinates. Settings separate from progression. New game clears progress, settings persist. Quit saves; transitions save; checkpoints and pickups save. Input is configured at runtime in one place. Controller mapping A jump, X attack, B/RB dash, Y interact, Start pause.

Tests use real Godot headless runtime for parse, physics and progression state; native rendered captures inspect actual presentation. Separate independent reviewer inspects sources, evidence and package. Export embeds resources in PCK alongside executable; recipient needs no development dependencies. Tool downloads remain outside release.

## V2 implementation update

The latest user direction removes the title screen: startup resumes directly into gameplay. HUD is three small health marks and a star count, with brief contextual interaction text. Instructions and audio controls live in Pause. Music and effects default to zero and muted streams are not started. Active artwork is exclusively `assets/art/v2/`; prior art remains source history. Hero atlas is 6×4 cells with eight run frames and a common feet pivot. Elevated platforms are one-way to avoid underside snags. Cinematic movement uses an explicit animation override.

Three authored levels total 69,000 world pixels, each with 12 stars/10 required. The chapel has three final lantern interactions, and the ending credits provide replay. QA save paths are injectable and use dedicated filenames. Diagnostic flags suppress writes before initial startup. All post-redesign execution is headless with Dummy audio per the user instruction; native rendered v2 validation is deferred, not approved.

## Running refinement — 0.3

Physics interpolation is enabled for the player and other moving bodies. Main gameplay motion and the camera target update on physics ticks, in actor → main (priority 100) → camera (110) order. A moving platform owns its own `platform_visual.gd` child, so its artwork receives the same interpolated transform instead of being redrawn from a raw physics position by another node. The scenery painter reads the camera screen center. Spawning, respawning and scene changes reset interpolation; respawn also snaps the camera rather than sweeping back across the map.

This follows the [Godot 4.5 interpolation quick-start](https://docs.godotengine.org/en/4.5/tutorials/physics/interpolation/physics_interpolation_quick_start_guide.html) and [2D reset guidance](https://docs.godotengine.org/en/4.5/tutorials/physics/interpolation/2d_and_3d_physics_interpolation.html). Headless tests verify configuration, transform ownership, update ordering, reset notifications, camera approach and pause behavior. They cannot verify rendered high-refresh smoothness.
