# Love Loves — A Holiday Night

An original offline Windows platformer made for Gerly. The active **v2** art direction, with a refined **v3 run cycle**, uses simplified hand-drawn characters, dark tropical silhouettes and restrained lantern light. It starts directly in the level with a small health/star display. Music and effects default to zero; enable them in Pause → Settings when wanted.

## Play

Extract the complete Windows ZIP, then open `LoveLoves.exe`. Keep `LoveLoves.pck` beside it. No editor, account, server, Python or Node installation is required.

| Action | Keyboard | Xbox-compatible mapping |
|---|---|---|
| Run | A/D or Left/Right | Left stick / D-pad |
| Jump / double jump | Space (hold for height) | A |
| Dash | Shift or K | B / RB |
| Magic | J or X | X |
| Lantern / exit | E | Y |
| Pause / settings | Esc | Start |
| Fullscreen | F11 | Pause settings |

Find the required stars and continue at the lantern exit. Optional flowers and chocolates are gifts to discover. Falling returns you to your latest lit checkpoint without taking collected items. The final garden has a dedication and replay/credits controls.

## Running refinement — 0.3

This update corrects sprite alignment and makes stride cadence follow distance travelled. Running turns with actual momentum; moving landings resume the run cycle without a frozen pose. Timed attack animations keep their own speed. Camera, player and moving platforms now share physics interpolation, with resets on respawn. No movement speeds, jump strength or level routes were retuned.

The new atlas preserves the simple silhouette style. The run-cycle GIF is a silent sprite preview, not a native gameplay recording. See `reviews/art-studies/RUN_ANIMATION_AUDIT.md` for measured corrections and remaining limits.

## Build status and evidence

This is a **development review build**, not an approved finished gift. The first visual direction was rejected and replaced by v2. Original v1 screenshots remain in development history as rejected evidence; they do not show the current build.

At the user's request, development testing after the redesign is strictly headless and silent. Native rendered v2 appearance, animated play feel, physical controller behavior, full first-time duration, and final 1080p performance are not yet verified. The original 10–20 minute play-time target is a goal, not a measured result. The supplied visual board and photographs were absent, so no likeness or reference-fidelity claim is made.

Read `docs/holiday/QA_REPORT.md` and `docs/holiday/RELEASE_CHECKLIST.md` for the independent evidence and open gates. Test scripts distinguish actual input-driven physics from teleported integration checks. QA saves use dedicated filenames and do not replace recipient progress.

## Source and artwork

- `scenes/` and `scripts/`: modular Godot project, gameplay, presentation, menus and persistence.
- `data/levels.gd`: authored routes and collectible placements.
- `assets/art/v2/`: original generated base sprites, separate scenery layers, props and icon.
- `assets/art/v3/`: dedicated run atlas, body-alignment metadata, original generation sources and silent animation previews.
- `assets/art/v2/source/`: preserved concept and generation sources.
- `assets/audio/`: original deterministic instrumental loops and effects; muted by default.
- `tools/art/`: prompts, normalization and asset provenance.
- `reviews/` and `tests/`: independent review reports and runtime checks.
- `LICENSES/`: Godot and font attribution/licenses.

Build instructions are in `docs/holiday/BUILD_INSTRUCTIONS.md`. Cultural sources and explicit fantasy boundaries are in `docs/holiday/CULTURAL_REFERENCES.md`. No personal relationship anecdotes, real-world likenesses or cultural traditions were invented.
