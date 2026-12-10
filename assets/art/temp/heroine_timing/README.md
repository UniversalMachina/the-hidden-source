# TEMPORARY heroine timing atlas

**This is not heroine artwork.** It is a recoloured stand-in (navy fill and ivory line) made from the CC0 rgsdev *Character Prototype Animated* drawings. With it, the controller, 12-drawings-per-second exposures, pivots and animation events can be built and tested before the approved heroine drawings exist.

- Source: `assets/references/rgsdev-character-prototype/source.zip`. Licence: CC0 1.0 (see that folder's `License.txt` and README).
- Generator: `python tools/art/prepare_temp_heroine.py`. Every drawing uses the same crop `(96,96,416,416)`, so all 320 px cells share pivot `[160,264]`.
- Contract: `animations.json` uses schema `heroine_animation_contract/1`. When the final drawings arrive, keep the clip names, events and `gameplay` block. Change only `atlas`, `cell_size`, `pivot`, `display_scale`, the cells and, if agreed, the exposures.
- Transparent texels carry the line colour, never white, so filtering cannot create white fringes. `tests/platformer_animation_test.gd` checks this.

Known limits: the jump and leap drawings are front-facing, the attack is a punch, there is no hilt, and the restore pose is a crouch. These drawings show timing only, not intended poses.
