# Love Loves architecture

Godot 4.5.1 stable, GDScript, Compatibility renderer. Native offline Windows x64. Logical viewport 1280×720, stretch canvas_items, resizable window and fullscreen. Target 60 FPS; measurements required before claiming performance.

`scenes/main.tscn` loads `scripts/main.gd`: screen lifecycle, world construction, progression and transitions. `scripts/player.gd` owns CharacterBody2D physics and combat; feet are local origin. `scripts/enemy.gd` owns two forgiving enemy behaviors. `scripts/moving_platform.gd` owns deterministic AnimatableBody2D platforms. `data/levels.gd` contains explicitly placed authored level data. `scripts/presentation.gd` renders layered artwork and effects. `scripts/audio.gd` owns original generated PCM music and effects. UI is built with Godot Controls and keyboard/controller focus.

Player API: signals `attack_requested(origin:Vector2, direction:float)`, `damaged`, `landed`, `effect_requested(kind:String, position:Vector2)`. Fields `enabled`, `facing`, `health`, `checkpoint`; method `take_hit(from_x:float)` and `respawn()`. Position is feet. Collision 28×66 centered (0,-33). Player tracks input actions move_left/right, jump, dash, attack. Main owns pickups and E interactions, level transitions and persistent progress. No combat around sacred imagery.

Save is a versioned ConfigFile under `user://progress.cfg`, with bounded level, collected IDs and checkpoint coordinates. Settings separate from progression. New game clears progress, settings persist. Quit saves; transitions save; checkpoints and pickups save. Input is configured at runtime in one place. Controller mapping A jump, X attack, B/RB dash, Y interact, Start pause.

Tests use real Godot headless runtime for parse, physics and progression state; native rendered captures inspect actual presentation. Separate independent reviewer inspects sources, evidence and package. Export embeds resources in PCK alongside executable; recipient needs no development dependencies. Tool downloads remain outside release.
