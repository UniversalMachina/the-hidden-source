# Asset manifest

## V7 experimental run study and bridge drawings

The V7 study keeps eight reference-derived full-body keys at 100ms exposures in the original 800ms cycle. The generated opaque white source at `assets/art/v7/source/white_source.png` is retained; white background removal produces runtime alpha in `assets/art/v7/clean/`. These are generated hand-drawn-style whole poses, not a skeletal or cutout rig. The V7 study is separate from the historical full-game v3 override documented below.

Four new whole-body bridge drawings at 250, 350, 650 and 750ms repair duplicate-arm artifacts in failed interpolation. Independent review status is **experimental_anchor_review_passed**: suitable for experimental interpolation, with final synthesized motion review pending. The original eight clean keys remain unchanged. High backswing occurs somewhat early at 250/650ms, and slightly brighter green tunics may cause a color pulse; this approval does not establish a polished final loop.

| File | Dimensions / format | Use / provenance |
|---|---|---|
| assets/art/v7/source/bridge_edit_targets.png | 1024×1024 RGB | Four failed RIFE 4.25 midpoints, composited on white, used as edit targets |
| assets/art/v7/source/bridge_key_guides.png | 1536×1536 RGB | Original before/after keys for direct motion and appearance guidance |
| assets/art/v7/source/bridge_candidate_white.png | 1254×1254 RGB | Retained built-in image edit output; four complete drawn-style poses |
| assets/art/v7/source/bridge_candidate_alpha.png | 1254×1254 RGBA | White-matted source with protected ivory eyes and edge decontamination |
| assets/art/v7/bridges/frame_250.png, frame_350.png, frame_650.png, frame_750.png | 256×256 RGBA each | Single common resize only; no per-pose warping, limb transforms or recentering; pivot (128,213) |
| assets/art/v7/bridges/anchors.json | JSON | Four timed experimental anchors; original 800ms timing preserved |
| assets/art/v7/bridges/endpoint_bridge_endpoint.jpg | 768×1136 RGB | Before/bridge/after correspondence proof under common registration |
| assets/art/v7/bridges/candidate_anchor_loop.gif | 256×256 GIF | Silent held-drawing diagnostic, not synthesized interpolation |

Prompts, source mapping, processing and known limitations are recorded in `assets/art/v7/bridges/PROMPTS.md`, `input_map.json` and `preparation.json`. Built-in generated/edit imagery is subject to applicable OpenAI terms. Motion provenance remains the CC0 rgsdev source documented below; no other third-party visual assets were introduced by this bridge work. No likeness claim is made.

## Historical full-game run override: v3

The user requested a focused smooth-running audit while retaining the simpler v2 style. `assets/art/v3/animations.json` inherits the full v2 definition and overrides only `run`; all scenery and other states remain v2. Independent asset review passed for integration, with P2 passing/flight limb ambiguity and native-motion polish still unverified. See `reviews/art-studies/RUN_ANIMATION_AUDIT.md` and `assets/art/v3/README.md`.

| File | Dimensions / format | Use | Provenance / acceptance |
|---|---|---|---|
| assets/art/v3/run_sheet.png | 768×384RGBA;4×2cells192px | Runtime run-only replacement | Selected original generation, anatomical normalization; independent integration pass |
| assets/art/v3/run/run_0.png…run_7.png | 192×192RGBA each | Individual selected poses | Same source; no output-cell clipping |
| assets/art/v3/source/run_candidate_01.png | 1774×887RGBA | Original eight-pose source | Top4selected; full cycle rejected due repeated second half |
| assets/art/v3/source/run_candidate_02.png | 1774×887RGBA | Targeted edit source | Rejected; not runtime art |
| assets/art/v3/source/opposite_half_03.png | 1254×1254RGBA | Opposite-half source | Four poses selected; limited remaining phase ambiguity documented |
| assets/art/v3/run/contact_sheet.jpg | 1024×840RGB | Actual poses plus v2idle/run comparison | Inspection artifact, not gameplay screenshot |
| assets/art/v3/run/run_gameplay_scale.gif | 98×98;8frames | Silent approximately0.51scale preview | Actual normalized frames; no game launched |
| assets/art/v3/run/run_enlarged.gif | 384×384;8frames | Enlarged silent preview | Actual normalized frames |
| assets/art/v3/run/idle_run_transition.gif | 192×192 | Idle/run scale/posture comparison | v2idle and selected v3run frames |
| assets/art/v3/run/anchors.json / metrics.json | JSON | Source geometry and measured alignment | Reproducible via tools/art/run_refinement.py |
| assets/art/v3/animations.json | JSON | Inherited runtime contract | Run texture/grid/pivot/rate/distance cadence only |

Run source/production provenance: original built-in image generation using the project's own v2 art; applicable OpenAI service terms, no exclusive-copyright assertion or third-party game asset use. Prompts and candidate decisions are in `assets/art/v3/PROMPTS.md`. The v2 scene/character direction below remains current for the rest of the game.

## Current revision: v2 graphic platformer art

The user rejected the detailed painterly v1 direction and requested cleaner, more stylized art with Hollow Knight-like atmosphere. The new concept uses original human character designs and tropical environments, not copied characters or assets. Root visually approved `assets/art/v2/source/direction_concept.png` as provisional direction. All production replacements are siblings under `assets/art/v2/`; v1 files below are retained historical artwork, **not approved for the current direction**.

| v2 file | Dimensions | Intended usage | Provenance / status |
|---|---:|---|---|
| source/direction_concept.png | 1536×1024 RGB | Hero/environment art direction only | Original built-in generation, lead concept approval; no likeness claim |
| source/hero_source.png | 1536×1024 RGBA | Source24-pose atlas | Built-in generation referencing approved concept |
| hero_sheet.png | 1152×768 RGBA | Runtime6×4 atlas,192px cells | Normalized source with common scale; feet96,176; static inspection done, independent review pending |
| characters/gerly/*.png | 192×192 each; atlas1152×768 | Individual24 normalized poses | Same original source; alpha source edge warnings0 |
| animations.json | JSON | Frame indices, rates and pivot | Authored metadata; eight run phases, three attack phases |
| backgrounds/coast.png | 1672×941 RGB | Far sky/ocean layer | Original generation, concept style reference; no foreground collision scenery baked in |
| backgrounds/coast_midground.png | 1774×887 RGBA | Separate community/palms shoreline | Original generation, genuine transparent upper field |
| backgrounds/forest.png | 1672×941 RGB | Layered rainforest/waterfall distance scenery | Original generation from v2 concept; static inspection complete, independent integration review pending |
| backgrounds/chapel.png | 1672×941 RGB | Fictional tropical chapel; intact stained glass, cross and Christmas star | Original generation from v2 concept; background only, never a combat object |
| backgrounds/garden.png | 1672×941 RGB | Reunion garden with flowering arch, lanterns and two peaceful perched doves | Original generation from v2 concept; characters/stage remain separate |
| source/props_source.png | 1536×1024 RGBA | Source12-prop atlas | Original generation referencing v2 concept |
| props/platform_coast.png | 256×128 RGBA | Dark rooted stone platform | Normalized; top contact at0, aspect preserved |
| props/platform_forest.png | 256×128 RGBA | Dark rooted log module | Normalized; foliage above flat physical edge deliberately trimmed |
| props/platform_chapel.png | 256×128 RGBA | Dark garden stone module | Normalized; foliage above flat physical edge deliberately trimmed |
| props/lantern.png | 160×224 RGBA | Simple hanging checkpoint lantern | Normalized original prop |
| props/star.png | 96×96 RGBA | Four-point ivory star | Normalized original prop |
| props/chocolate.png | 96×96 RGBA | Chocolate collectible | Normalized original prop |
| props/flower.png | 96×96 RGBA | Crimson hibiscus collectible | Normalized original prop |
| props/enemy_moth.png | 192×144 RGBA | Original small winged creature | Normalized original prop; no copied game character |
| props/enemy_puff.png | 160×160 RGBA | Original leaf creature | Normalized original prop |
| props/fiance.png | 160×256 RGBA | Fictional stylized fiancé avatar | Normalized; flip horizontally to face left; no likeness claim |
| props/palm.png | 320×480 RGBA | Independent foreground silhouette | Normalized original prop |
| props/fern.png | 320×240 RGBA | Independent foreground silhouette | Normalized original prop |
| icon.png / icon.ico | 256px PNG; ICO16–256px | Application mark | Original generated v2 star, image format conversion |
| characters/gerly/run_preview.gif | 384×384,8frames,71ms/frame | Silent actual sprite-cycle preview | Normalized run frames, preview only; not gameplay footage |

All v2 filenames above are relative to `assets/art/v2/`. Sources and production files use the same licensing basis stated below: generated original output under applicable OpenAI terms; no exclusive-copyright assertion. `assets/art/v2/inventory.json` enumerates each PNG. `tools/art/v2_prompts.md` records prompts; `normalize_sheet.py` and `prepare_props_v2.py` record processing. Three platform top-edge warnings are intentional contact-edge trimming; other prop silhouettes have no crop-edge warning. Eight run images exist but smoothness is not certified by still images. User currently disallows GUI/audio tests; runtime animation quality remains unverified.

Independent static v2 review is recorded in `reviews/art-studies/V2_DIRECTION_REVIEW.md`. The lead permitted provisional remaining-background production after the v2 static pass. Rendered M3 remains explicitly deferred under the no-desktop constraint; this is not full gift-release approval. Remaining setting images have been generated and inspected as separate scenery; no v1 artwork is needed for their backgrounds. Doves are present as peaceful perched background detail in the garden; no separate animated dove sprite was produced.

## Historical v1 assets — superseded direction

Original art uses the built-in image-generation tool. Source images are retained in `assets/art/source/`; normalized production assets live in named subdirectories. No third-party game art is used. Generated output is provided for this project under the applicable OpenAI service terms; no assertion of exclusive copyright is made.

The visual reference board and personal photographs described in the brief were not attached. The heroine is a provisional fictional design, not a claimed likeness. Color accents reference the supplied direction; clothing is fictional and is not represented as an authentic Gabonese garment.

| File | Dimensions | Use | Provenance | Status |
|---|---:|---|---|---|
| assets/art/source/gerly_reference.png | 1536×1024 RGBA | Character design reference, three views | Built-in image generation, original prompt | Generated and locally inspected; independent review pending |
| assets/art/source/hero_source.png | 1254×1254 RGBA | Original 16-pose sheet, retained source | Built-in generation using original reference | Generated; visually inspected; alpha bounds checked |
| assets/art/hero_sheet.png | 768×768 RGBA | Runtime 4×4 player atlas, 192px cells | Normalized from hero source with Pillow, user-authorized processing | Ready for integration; runtime animation review pending |
| assets/art/characters/gerly/*.png | 192×192 each (atlas:768×768) | Sixteen individual normalized poses plus duplicate atlas | Same hero source | No source-edge warnings; contact sheet inspected |
| assets/art/backgrounds/coast.png | 1672×941 RGB | Non-colliding distant coast layer | Built-in original generation | Ready; independent in-game review pending |
| assets/art/source/props_source.png | 1536×1024 RGBA | Original twelve-prop atlas | Built-in generation, original reference for style | Generated and inspected |
| assets/art/props/platform_coast.png | 256×96 RGBA | Flat coastal platform module | Normalized original prop1 | Ready; flat top at0 |
| assets/art/props/platform_forest.png | 256×96 RGBA | Flat log/moss platform module | Normalized original prop2 | Ready; foliage approximately8px above contact top |
| assets/art/props/platform_chapel.png | 256×96 RGBA | Flat garden stone platform | Normalized original prop3 | Ready; flat top at0 |
| assets/art/props/lantern.png | 160×224 RGBA | Checkpoint lantern | Normalized original prop4 | Ready |
| assets/art/props/star.png | 96×96 RGBA | Star collectible and mark | Normalized original prop5 | Ready |
| assets/art/props/chocolate.png | 96×96 RGBA | Chocolate collectible | Normalized original prop6 | Ready |
| assets/art/props/flower.png | 96×96 RGBA | Flower collectible | Normalized original prop7 | Ready |
| assets/art/props/enemy_moth.png | 192×144 RGBA | Cute moth creature | Normalized original prop8 | Ready; pose animation supplied by runtime |
| assets/art/props/enemy_puff.png | 160×160 RGBA | Cute leaf creature | Normalized original prop9 | Ready; pose animation supplied by runtime |
| assets/art/props/fiance.png | 160×256 RGBA | Fictional fiancé avatar | Normalized original prop10 | Ready; likeness explicitly unverified |
| assets/art/props/palm.png | 320×480 RGBA | Independent near scenery | Normalized original prop11 | Ready |
| assets/art/props/fern.png | 320×240 RGBA | Independent foreground foliage | Normalized original prop12 | Ready |
| assets/art/icon.png / icon.ico | 256×256 PNG; ICO16–256px | Application mark | Original generated star, normalized/conversion | Ready |

## V6 motion reference

The reference-based run study uses rgsdev's **Character Prototype Animated**, published under CC0. Original listing: https://opengameart.org/content/character-prototype-animated ; author listing: https://rgsdev.itch.io/character-prototype-animated-cc0 . The archive license, saved listing evidence, original eight run PNGs, preview GIF, timing and common-crop mapping are retained in `assets/references/rgsdev-character-prototype/`. The author's preview exposes each frame for100ms (800ms cycle); the PNG alpha silhouettes match that GIF's order. V6 inherits this motion reference and timing, not third-party character appearance. Appearance replacement is generated with the built-in image tool and must be reviewed against the reference. CC0 removes a mandatory credit requirement, but author credit is retained here.

## Production import contract

### V9 reference palette, scenery and character style studies

`assets/art/v9/environment/{far,middle,ground}.png` are original built-in reference-guided outputs, respectively1672×941RGB,1774×887RGBA and2172×724RGBA. Palette/source/layout/prompt records are in V9. The exact seven-color heroine remap initially preserved V8alpha; subsequent authorized white/ivory fringe cleanup changes a documented small alpha mask while preserving eye whites and originalRGBsource files. See RUN11 for precise pixel counts and evidence.

`assets/art/v9/style-study/` retains generated single-scene character proposals A(restrained),B(painted),C(cuter bare-cheek),and D(`smaller-simple-dress-scene.png`,latest requested smaller/plain-dress/reference-face direction). Each is1672×941RGB, with unchanged original output saved and prompts retained. Comparisons/closeups are simple image layouts/crops. These scenes are not animation sprite sheets or proof of temporal paint consistency; the current three-pose video uses the older flat artwork.

### V8 reference heroine motion study

V8 warm-environment follow-up: `assets/art/v8/environment/far.png` (1672×941RGB), `middle.png` (1774×887RGBA) and `ground.png` (2172×724RGBA) are original built-in generated painterly scenery. Their prompts are in `environment/PROMPTS.md`; real alpha is retained for middle/ground. Sourceground contact row264 is recorded in `layout.json` to place the heroine against the visible grass surface. New `rgba/frame_01.png` through `frame_03.png` remove only backdrop white from original727px character drawings, retaining enclosed eye white. RUN09 reviews the actual continuous parallax preview. These assets belong to an isolated study, not a whole-game replacement.

`assets/art/v8/source/user_reference.png` is the user-supplied design board. `run_three_raw.png` and `run_three_cleanup_generated.png` in the same directory are untouched built-in image-generation outputs,2164×727RGB. `assets/art/v8/three_pose_flat.png` is their seven-color cleanup. Three727×727RGB white-background frames are in `assets/art/v8/frames/`, using whole-image horizontal waist registration. They are neighboring poses at12drawings/sec, not a full loop. Prompts, provenance, palette and limitations are in the V8 README/JSON/source prompt record; independent review is `reviews/art-studies/RUN08_AUDIT.md`. This study does not replace existing game artwork.

### V7 white-background and interpolation study

Built-in image generation edited the existing original character artwork on white. Motion-reference licensing remains the V6 CC0 record above. Prompt and untouched source provenance are in `assets/art/v7/source/PROMPTS.md` and `README.md`.

| Path | Dimensions | Purpose and status |
|---|---|---|
| assets/art/v7/source/white_source.png | 1774×887 RGB | Untouched generated eight-pose edit, warm-brown hands; art review passed |
| assets/art/v7/source/white_clean.png | 1774×887 RGB | Exact-white source normalization |
| assets/art/v7/clean/run_sheet.png | 1024×512 RGBA | Eight256px whole-body keys; extraction/color review passed; native study default |
| assets/art/v7/source/bridge_candidate_white.png | 1254×1254 RGB | Four generated whole-body in-betweens on white; experimental anchors |
| assets/art/v7/bridges/candidate_sheet.png | 512×512 RGBA | Four normalized bridge cells; see bridge preparation/manifest for actual individual frames |
| assets/art/v7/interpolated/v7_bridged/run_sheet.png | 2048×1536 RGBA |48samples:8keys+4bridges+36neural in-betweens over800ms; experimental comparison only, residual artifacts |

Interpolation dependency licenses/provenance are retained in `assets/art/v7/interpolated/dependencies/`. Downloaded weights are excluded from Git and Godot imports/exports. Other V7 neural trials are rejected diagnostic evidence, not production assets.

- Player: transparent 192×192 normalized frames; root pivot `(96, 176)` at the feet. Display sprite scale around 0.5.
- States: idle, run, jump, fall, land, double_jump, dash, attack, hurt, victory.
- Generated sheets must be inspected for content, consistent costume, full figures, alpha and clipping. Frames are cropped to individual silhouettes and aligned into fixed cells; animation review remains required.
- Backgrounds: independent painted scenery used only as non-colliding distance layers. Actual platforms, props and actors remain separate production assets.
- No source sheet is consumed directly without recorded frame geometry.

## Missing / in production

Forest, chapel and garden background production awaits M3 gate. UI is created by the integration lead with styled Godot Controls and original generated decorative art. Do not mark missing backgrounds complete until the corresponding files exist and have been inspected.

## Prompt records

Prompt set is in `tools/art/prompts.md`. Processing scripts: `normalize_sheet.py`, `prepare_props.py`. `assets/art/inventory.json` records individual PNG dimensions and color modes; `characters/gerly/frames.json` and `props/props.json` record crop geometry, normalization and source-edge checks. Contact sheets are inspection artifacts, never runtime sprite sources.

## Review status

M1 independent provisional design passed in `reviews/holiday/M1_DESIGN_REVIEW.md`. The reference sheet has genuine alpha even though its RGB preview appears dark. Art agent visually inspected source and normalized contact sheets. All16 player frame crops and12 prop crops have no alpha silhouette touching the source crop edge. Independent runtime/M3 acceptance is pending; no claim that animation quality or gift-release quality has passed yet.
