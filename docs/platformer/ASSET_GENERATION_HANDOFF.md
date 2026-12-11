# Asset generation handoff: The Hidden Source

This brief is for the agent that makes the final assets. The game is code-complete. It runs end to end on temporary art, and every final file has a fixed slot it is picked up from with no code changes. **All 101 assets are required:** the game ships only when every row of the checklist is ☑.

## The three files to work from

| File | Use it for |
|---|---|
| `assets/game/ASSET_CHECKLIST.md` | The to-do list: one row per file, with the exact path, size and notes, and ☐/☑. |
| `assets/game/asset_manifest.json` | The same list as JSON (`assets[]`: `path`, `id`, `what`, `spec`, `notes`, `section`, `installed`). Loop over it. |
| `docs/platformer/ART_ASSET_REQUESTS.md` | Art direction per ID: drawings, timing, pivots and contract fields. |

`assets/game/ASSET_SLOTS.md` covers formats, the `animations.json` contract schema and fallbacks.

To regenerate the checklist and manifest after adding files, run this from the project root:

```
./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tools/assets/asset_checklist.gd
```

## The world and the story

A small Gabonese-inspired action-platformer with subtle Christian themes. The waters of the world are drying up. A sacred rock hides their source, and a young heroine with gifts of water climbs to it and restores it. Gentle, hopeful and reverent, never grim. Use original designs only: no recreations of existing games, characters or logos.

## Style

- **World board:** `assets/references/world-board/reference-board.webp`, supplied by the user. It shows the rendering target: graphic painted shapes, strong silhouettes, saturated light, soft depth. The board's three scenes set the moods of levels 1, 2 and 5.
- **Board palette:** navy `#2D355B`, red `#9B2524`, ochre `#CC742B`, ivory `#EEC698`, teal `#3E7184`, dark `#3B252A`.
- **Heroine:** follow `docs/platformer/ART_ASSET_REQUESTS.md` → "Shared rules". She is a small Black girl with a high natural hair puff and a gold band, a navy top, a plain red skirt with a thin ivory hem, and gold accents. She is painted, not flat vector.
  - The user's written direction still stands: **no face or cheek marks** and **no intricate cloth patterns**.
  - The board's character sheet shows patterned cloth and cheek marks. Treat those as superseded unless the user says otherwise.
- **Animation:** 12 drawings per second, whole-body drawings only. No rigs, cutout limbs or AI-generated in-betweens. Every drawing of a clip shows the same character at the same scale, facing right.
- **Water** (sword, dash, leap, splashes, the source) is luminous turquoise to white, and drawn as separate effect assets, never baked into the heroine.
- **Transparency:** PNG RGBA with clean antialiased edges and no white fringe. Check every sprite over `#30212F` and `#1E1426`.

## The five environments

Each theme has its own set: `env/<theme>/far.png`, `middle.png`, `near.png`, `fg_1..4.png` and `terrain/<theme>/top.png`, `face.png`, `ledge.png`. The generated temporary sets in `assets/art/temp/env/<theme>/` are the **layout guide**: match their image sizes, horizon heights, where the silhouettes stand, and the transparent areas. Previews of each level: `assets/art/temp/env/previews/` (`all_levels.jpg`).

| Theme | Level | Paint |
|---|---|---|
| `forest` | 1 Edge of the Forest | The original painted sunset forest: crimson sky, big orange sun, plum and indigo forest, tall spreading trees with hanging vines, ferns. The user likes this look best: the temporary far and middle layers ARE the original plates (`assets/art/v9/environment/`). Repaint at full size in the same style rather than redesigning. |
| `falls` | 2 The Dry Falls | Bleached midday heat on the savanna: pale gold sky, small white sun, ochre mesas, dark acacias. A cliff whose waterfall has dried up: notched lip, bleached streak, cracked basin. |
| `stone` | 3 Stone Giants | Violet dusk. Seated stone colossi far off; huge carved serene heads with closed eyes, mossy and cracked; broken pillars. |
| `hollow` | 4 The Thorn Hollow | A dark gorge choked by thorn vines, with glowing pink and violet fungi and mist behind the play area. Keep platform tops soft (moss), never thorny: thorns are the hazard. |
| `source` | 5 The Sacred Rock | Moonlit night. The great split rock with its serene face, the last thin glowing fall beside it, teal glowing plants, an old arch. |

**Rules for every theme:**
- **Tiling:** layers tile seamlessly left to right. Check that column 0 matches the last column. `face.png` also tiles top to bottom.
- **Keep the play band quiet:** screen rows ~300–560 are where the heroine runs. Keep them low-contrast, and keep bright or red shapes out of them: red reads as the heroine's dress and the hazard colour.
- **Near layer:** `near.png` draws behind the platforms. Its silhouettes rise just above the ground line from a plain dark base, with no lit top edge (it would look like a ledge across pits).
- **Theme colours:** the lip, rim and water colours per theme are in `AssetLibrary.THEME_COLOURS` (`scripts/platformer/systems/asset_library.gd`). Paint terrain that fits them, or update them to suit the final art.

## Groups and order

1. **P0:**
   - The heroine: one contract with every clip. The temporary stand-in is the CC0 atlas.
   - Six water effects: slash, hit, dash, leap, splash, shimmer.
2. **P1:**
   - Thorn husk and elder enemies.
   - Animated props: checkpoint, spring, gate, exit arch, the source.
   - Static props: thorns, water surface, sprout, and the others in the checklist.
   - All five scenery sets.
3. **P2:**
   - UI: health drops, ability icons, logo, title background, and the app icon (`ui/app_icon.png`; then run `python tools/art/make_icon.py`).
   - Fonts: a body font and a title font, licensed for redistribution. Add the licence to `assets/game/credits.txt`.
4. **P3:**
   - Six music loops: title plus one per theme. The moods are in the checklist.
   - 18 short, soft sound effects.

## Delivery rules

- **Exact paths:** save each file at the exact path in the checklist, under `assets/game/`. The game uses it on the next run.
- **Provenance:** beside each asset, keep a `PROMPT.md` (or `PROVENANCE.md`) with the prompts, model or tool, seed and date. Keep the unedited generated outputs next to any cleaned copies.
- **Licensing:** no copyrighted or trademarked material. Licensed fonts and audio must allow redistribution in a free game. Credit them in `assets/game/credits.txt`.

## Checking your work

- **Import:** run `./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --editor --path . --import`. Audio and fonts need this before the game sees them.
- **Checklist:** regenerate it (command above) and confirm the row turned ☑. A broken contract shows ⚠ with the reason.
- **Tests:** `tests/asset_slots_test.gd`, `tests/platformer_animation_test.gd`, `tests/platformer_presentation_test.gd`, `tests/level_routes_test.gd` (same command form, `--script tests/<name>.gd`).
- **Restrictions:** do not open a game window and do not play audio. The user tests the game themselves. Tell them what to look at.
- **Finished means:**
  - The checklist shows **101 of 101 installed**.
  - The tests pass.
  - The user has seen each environment and the heroine's run in the game and approved them.
