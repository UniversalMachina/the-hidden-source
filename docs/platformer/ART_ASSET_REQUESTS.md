# Prioritized asset requests: The Hidden Source

**Every asset is required.** The brief for the generation agent is `docs/platformer/ASSET_GENERATION_HANDOFF.md`. **What is still missing:** see the generated checklist `assets/game/ASSET_CHECKLIST.md` (one row per file, ☐/☑; regenerate with `./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tools/assets/asset_checklist.gd`).

For the art-generation agent, against the five-level game in `scenes/game.tscn` (updated 10 December 2026). Everything currently in game is **temporary** (see the bottom table).

- Replace assets one ID at a time, dropping each into its slot under `assets/game/`. `assets/game/ASSET_SLOTS.md` gives the exact folder for each ID. The game picks it up with no code change.
- An animated asset is an atlas plus an `animations.json` contract. The contract gives cell size, pivot and display scale, so a cell size other than the one suggested below works if the contract says so.
- Keep the clip names; the game asks for clips by name.

## Shared rules

- **Visual target:** `output/heroine-final-scene.png` (approved composition). Use `assets/art/v9/style-study/smaller-simple-dress-scene.png` for the character design and `assets/art/v9/style-study/cute-face-reference.png` for the face drawing style. Text overrides the reference: no cheek or face marks.
- **Heroine:** small Black girl, natural hair in a high puff with a gold band, navy top, plain red skirt with a thin ivory hem, gold accents, wraps on wrists and ankles, sandals. No intricate patterns. Painted rendering (textured hair, controlled light and shadow, warm rim light) that belongs in the plum, indigo and crimson scenery.
- **Palette anchors** (`assets/art/v9/palette.json`): navy `#2E355C`, brick/red `#9C2626`, ochre/gold `#CD732B`, ivory `#F0C697`, outline/shadow `#211A25`, skin `#97502F`. Water: `#7FF0E2` (body), `#E8FFFB` (foam), `#1F8F98` (mid), `#0E3B4A` (deep).
- **Whole-body drawings only.** No rigs, cutout limbs or AI in-betweens. Every drawing in a clip must be the same character at the same scale, with the same proportions, outfit and line weight.
- **Timing:** 12 drawings/s. One *exposure* = 1/12 s = 83 ms. Gameplay runs at 60 Hz independently.
- **Transparency:** PNG RGBA with straight alpha and a soft but clean antialiased edge. Fill transparent texels' RGB from the nearest paint (no white or black matte), so there is no white fringe under linear filtering. No stray pixel islands outside the silhouette. Test over `#30212F` and `#1E1426`.
- **Delivery:** a master at 2× cell size plus the delivered cell-size atlas, a contract JSON, and a prompt/provenance note in the asset folder (generated outputs preserved unedited beside any cleaned copies).
- **Facing:** draw everything facing **right**. The game mirrors about the pivot.

### Heroine cell and pivot (all HER-* clips)

| Property | Value |
|---|---|
| Cell | **384 × 384 px** (master 768 × 768) |
| Pivot | **(192, 352)**: the ground contact point under the pelvis/body centre. It is identical in every cell. |
| Display scale | 0.36. Standing height (sole to top of hair puff) ≈ **290 px** in the cell, ≈104 px on screen. |
| Collision (for reference) | 28 × 72 world px = 78 × 200 cell px, centred on pivot x, bottom on the pivot row |
| Atlas | 8 columns, row-major, no padding; cells referenced by index in the contract |
| Pelvis x | within ±4 px of pivot x in every drawing except dash/hurt (natural lean allowed, but do not slide the root) |
| Ground contact | Grounded drawings: the lowest sole pixel on row 352 (±2). Airborne drawings: as posed. |

The water sword's blade and all water are **separate effect sheets** (FX-*). In attack drawings the heroine holds a small gold **hilt** only. Record the hilt hand position for each attack drawing as `hand_anchor` [x, y] in cell pixels, so the slash attaches correctly.

## P0 — heroine core (replaces `assets/art/temp/heroine_timing/`)

| ID | Purpose | Drawings and order | Exposures (×83 ms) | Loop | Events |
|---|---|---|---|---|---|
| HER-IDLE | standing | 0 settle, 1 inhale, 2 hold, 3 exhale; hair and skirt sway subtly | 3,3,3,3 (1.0 s) | loop | — |
| HER-RUN | ground run, distance-driven: **200 world px per 8 drawings** (cruise 300 px/s = exactly 12 drawings/s) | 0 contact R (heel strike, R foot forward), 1 down R (weight, knee bent, lowest head), 2 passing R (L leg swinging past), 3 flight R (both feet up, highest head), 4 contact L, 5 down L, 6 passing L, 7 flight L. Arms counter-swing; near and far limbs clearly distinct; head bob 6–10 cell px. | 1 each (0.667 s cycle) | loop, seamless 7→0 | footstep @0, @4 |
| HER-JUMP | rising after takeoff (the jump is instant, so there is no crouch) | 0 takeoff stretch (push foot leaving ground), 1 rise (knees tucking, skirt and hair trailing down) | 2, then hold | one-shot, holds last | takeoff @0 |
| HER-FALL | descending | 0 apex/fall (legs reaching, skirt and hair lifted), 1 variant (2-drawing flutter) | 2,2 | loop | — |
| HER-LAND | landing settle; run or jump interrupts it | 0 impact squash (knees bent), 1 recover | 1,1 | one-shot | land @0 |
| HER-ATTACK | water-sword slash, ground and air | 0 **anticipation** (hilt drawn back high, torso coiled), 1 **impact** (arm swept forward, hips through), 2 follow-through, 3 recovery A, 4 recovery B | 1,1,1,1,1 (417 ms) | one-shot | sword_impact @1, sword_recovery @3. Hit window = drawings 1–2 (83–250 ms); cancel from drawing 3. |
| HER-DASH | 0.20 s horizontal water dash | 0 burst (strong forward lean, arms back), 1 streamlined hold, 2 optional exit | 1,2(,1) | one-shot | dash_burst @0 |
| HER-LEAP | upward water burst (≈310 px) | 0 launch (fully stretched upward, arms up), 1 rising (gathering knees) | 2, then hold | one-shot | leap_burst @0 |
| HER-HURT | knockback; also covers the 0.45 s respawn dissolve | 0 recoil, 1 flinch, 2 recover | 1,1,1 | one-shot | — |
| HER-RESTORE | ending at the sacred rock | 0 kneel with hand on rock, 1 kneel with face raised (hold) | 2, then hold | one-shot | restore_touch @0 |

Acceptance for P0: run `tests/platformer_animation_test.gd` against the new contract (pivot row, white-fringe, cadence and event checks). Then a person must watch several run loops at gameplay scale and frame by frame. Metrics do not approve art.

## P0 — water effects (separate from the heroine)

All at 12 drawings/s, facing right, normal blend with soft alpha (no additive white). Colours as above.

| ID | Purpose | Cell / pivot | Drawings, exposures | Loop | Notes |
|---|---|---|---|---|---|
| FX-SLASH | sword arc at `sword_impact` | 256×192, pivot (40, 96) = hilt contact | 0 forming, 1 full crescent, 2 thinning, 3 scattering droplets; 1 each | one-shot | Must visibly cover the hit box: 78×56 world px centred 44 px ahead and 38 px up from the feet. |
| FX-HIT | impact splash on an enemy | 128×128, pivot centre | 3 drawings ×1 | one-shot | — |
| FX-DASH | trail behind the dash | 256×128, pivot (224, 64) at body centre, trail extends left | 0 burst, 1 streaks, 2 dissolve; 1,1,1 | one-shot | Spawned at dash_burst; must not hide the heroine. |
| FX-LEAP | geyser under the feet | 128×256, pivot (64, 240) at feet | 0 jet, 1 column, 2 collapse, 3 droplets; 1 each | one-shot | Spawned at leap_burst. |
| FX-SPLASH-S | jump, land and footstep droplets | 128×64, pivot (64, 60) | 3 drawings ×1 | one-shot | Footsteps can use a smaller variant. |
| FX-SHIMMER | respawn, checkpoint and spring pickup ring | 192×192, pivot centre | 4 drawings ×1 | one-shot | — |

## P1 — enemies: thorn husk and the elder

A drought-hardened thorn mound with an ochre eye slit. Plum-black with a brick rim light. Readable at 52 px tall.

Cell **192×192**, pivot **(96, 176)** feet, facing right, display scale 0.32. Hurtbox 46×52 world px.

| Clip | Drawings | Exposures | Loop | Notes |
|---|---|---|---|---|
| HSK-PATROL | 4 (shuffle) | 2 each (70 px/s) | loop | — |
| HSK-WINDUP | 3: crouch, deeper crouch with glowing eye, coiled | 2,2,1 (0.42 s; the game uses 0.45 s) | one-shot | The key telegraph; must read clearly. |
| HSK-LUNGE | 2: spring, extended | 2,2 (0.32 s) | one-shot | — |
| HSK-RECOVER | 2: open/vulnerable, settle | 4,4 (0.65 s) | one-shot | — |
| HSK-STAGGER | 2: hit flinch | 2,2 | one-shot | — |
| HSK-DEATH | 4: crack, crumble, collapse, dry husk fading | 1 each | one-shot | Optional: a tiny water sprout in the last drawing (redemption, subtle). |

**ELD-\* — the elder husk** (level 5 guardian, slot `enemies/elder/`). Same clip names as the husk. Body 96×112 world px: an ancient, towering thorn mound with bark-like plates and a deep ochre eye. Cell 384×384, pivot (192, 360), display scale ≈0.33. Its wind-up is 0.7 s, or 0.5 s once wounded, so give HSK-WINDUP-style drawings with exposures 3,3,2 and redraw a faster variant only if desired; the game holds the last drawing for the remainder. Its lunge is 0.45 s and it has 6 HP.

## P1 — props

| ID | Purpose | Size / pivot | States / drawings |
|---|---|---|---|
| PRP-CHECKPOINT | carved standing stone with a water-light | 96×160, pivot (48,152) | dormant (1); activation (4 ×1); lit loop (4 ×2) |
| PRP-SPRING | ability spring (water stone basin) | 128×128, pivot (64,120) | dormant bubbling loop (4 ×2); taken (1, dim) |
| PRP-GATE | thorn barrier, 46×190 world px solid | 96×256, pivot (48,248) | solid (1); dissolve 5 ×1 one-shot (0.42 s, game allows 0.6 s) |
| PRP-SOURCE | the sacred split rock hiding the source | ≈1024×800 master, display ≈400×320 world, pivot bottom centre | dry (1); restoration 8 drawings over 2.4 s (3 exposures each: water seeps, runs down the crack, pool fills, glow); flowing loop 4 ×2 |
| PRP-POOL | water surface for chasms (`props/water_surface.png`) | ≈256×64 seamless strip, drawn 32 px tall along the pool top | static PNG, tileable horizontally; the game scrolls it at 18 px/s |
| PRP-EXIT | stone arch at the end of levels 1–4 (slot `props/exit/`) | ≈320×360, pivot bottom centre | idle loop (water light in the keystone, 4 ×3) |
| PRP-PLATFORM | moving one-way slab (drawn per `moving` rect, typically 140–200×26) | uses the TER-LEDGE strip `terrain/<theme>/ledge.png` | static; optional underside drips |
| PRP-THORNS | thorn strip hazard (`props/thorns.png`), 24 px tall, any length | 128×48 seamless strip, top row of spikes at row 0 | static; must read as dangerous at a glance against every theme |
| PRP-SPROUT | sprouts that rise where husks fell, after the restoration (`props/sprout.png`) | 64×96, pivot bottom centre | one static PNG; the game grows it in over 1.5 s |

## P1 — scenery (layers, scroll rates, tiling)

Scroll factor *f*: on-screen motion = −f × camera motion. The values are in `scripts/platformer/systems/asset_library.gd`. **One set per theme**, following the world board (`assets/references/world-board/reference-board.webp`):

| Theme | Level | Place and light |
|---|---|---|
| `forest` | L1 | Sunlit jungle, a distant waterfall, mossy stone arches, red flowers |
| `falls` | L2 | Crimson sunset with the waterfall run dry: keep the original painted V9 look (`assets/art/v9/environment/`) |
| `stone` | L3 | Violet dusk, seated stone colossi and carved serene heads |
| `hollow` | L4 | A dark gorge choked with thorn vines, glowing fungi, little sky |
| `source` | L5 | Moonlit night, the split sacred rock with its great face, the last thin glowing fall |

Save them as `env/<theme>/far.png`, `middle.png`, `near.png` and `fg_1..4.png`, plus `terrain/<theme>/top.png`, `face.png` and `ledge.png`. Until then each theme uses its generated temporary set in `assets/art/temp/env/<theme>/`, painted by `tools/art/paint_environments.py`. Use those files as the layout guide for horizon height and silhouette placement. Previews of every level are in `assets/art/temp/env/previews/`.

| ID | Layer | Display size (world px) | f (x, y) | Tiling | Description |
|---|---|---|---|---|---|
| ENV-FAR | sky, sun or moon, distant ridges | 1600×960 (master 3200×1920), opaque; top edge at screen y −200, ground line near image y 740 | 0.06, 0.04 | **seamless horizontally** | The theme's sky and most distant landmarks |
| ENV-MID | the theme's set pieces | 1600×800, transparent above them; top at screen y −60, ground near image y 600 | 0.28, 0.14 | seamless horizontally | Trees, ruins, stone faces, thorn vines; keep the area behind the heroine's band low-contrast |
| ENV-NEAR | a dark band of close shapes | 1600×800, transparent above, opaque at the bottom; top at screen y −20 | 0.55, 0.35 | seamless horizontally | Ferns, grass, boulders or thorns rising just above the ground line, behind the platforms |
| ENV-FG | foreground foliage silhouettes | 3–4 separate sprites ≈600×300, transparent | 1.25, 1.10 | placed, not tiled | Near-black plum leaves at the screen bottom. Must stay out of screen rows 380–620, where the heroine runs. |
| TER-TOP | platform top band | 512×96 at native size, row 36 = walkable edge (tufts above it), fading out at the bottom over the face | 1.0 | seamless horizontally | The theme's ground: moss, red earth, carved stone, thorny soil, moonlit rock |
| TER-FACE | deep rock face fill | 256×256 at native size | 1.0 | seamless both ways | Dark strata matching the top band; cliffs reach 270 px high |
| TER-LEDGE | one-way ledge and moving slabs (`terrain/<theme>/ledge.png`) | one seamless horizontal strip, top row = walkable edge; drawn at slab height + 10 px | 1.0 | seamless horizontally | Must read differently from solid rock (the temp version uses a tapered underside) |

## P2 — UI

| ID | Purpose | Size |
|---|---|---|
| UI-DROP | health drop, full and empty (`ui/drop_full.png`, `ui/drop_empty.png`) | 32×32, pivot centre |

## Current temporary assets (to be replaced)

| In game now | Status | Replace with |
|---|---|---|
| `assets/art/temp/heroine_timing/` (recoloured CC0 rgsdev stick figure) | TEMPORARY timing only | HER-* |
| Procedural `_draw` shapes in `actors/thorn_husk.gd`, `world/*.gd` (checkpoint, spring, gate, exit/source, thorns, sprout, pools, moving slabs), `fx/water_fx.gd`, `ui/hud.gd` | TEMPORARY placeholders | HSK-*, ELD-*, PRP-*, FX-*, UI-* |
| `assets/art/temp/env/<theme>/*` (generated by `tools/art/paint_environments.py`) | used as the temporary scenery for every theme | ENV-*, TER-* |
| Foreground: drawn frond silhouettes (`world/foliage_placeholder.gd`) | TEMPORARY | ENV-FG |

## P3 — audio (required; every slot is silent until filled)

Music: one seamless loop per theme in `audio/music/<theme>.ogg` (forest, falls, stone, hollow, source), plus `audio/music/title.ogg` for the main menu. The mood for each is in the checklist. Effects in `audio/sfx/<id>.ogg`: jump, land, footstep, slash, hit, dash, leap, hurt, respawn, spring, checkpoint, gate_open, enemy_windup, enemy_defeated, level_exit, restore, ui_move, ui_accept. Keep effects short and soft; footsteps fire twice per run cycle.
