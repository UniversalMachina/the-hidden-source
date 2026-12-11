# Environments review: temporary per-theme scenery (10 December 2026)

Independent, read-only review of `tools/art/paint_environments.py` output (`assets/art/temp/env/`) and the engine side
(`asset_library.gd`, `parallax_backdrop.gd`, `terrain.gd`, `water_pool.gd`, `level.gd`, `main_menu.gd`, export preset.1).
Evidence: I viewed the previews and raw layers, measured seams with numpy (column 0 against column w-1, premultiplied),
composited the temporary heroine cell 0 at 0.56 scale with each theme's light onto every preview (scratch only),
and ran a headless probe of `parallax_backdrop.gd` at all four camera corners of every level. No window, no audio.
The previews are mockups: they draw no lip or rim lines and use the forest water colours for every theme.

**Overall:** the five places are clearly different and follow the board: sunlit jungle with waterfall and arch,
crimson savanna sunset with acacias, moonlit stone heads and glowing plants. The story arc reads from forest
to night. No clear colour can show at runtime. The problems below are readability, seams, and the Dry Falls identity.

## P1 (a player will notice)
1. **Hollow: safe ground looks like a hazard.** For `kind == "thorn"`, `top.png` draws thorny vines (`#4A1640`)
   above the walkable edge on every hollow platform. The real thorn hazards (`thorn_hazard.gd`) are also dark
   purple spikes (`#2A1626`). The near layer adds more thorn arcs at ground height (screen 430-540).
   In The Thorn Hollow, safe ground and hazards look the same.
   Fix: in `terrain_textures()`, use the stone or moss tufts for hollow, or keep the vines below `edge + 6`.
   Also keep the near-layer arcs under screen 500 (or lighter and hazier), so only hazards have spikes and orange tips.
2. **False floor across pits (forest, stone).** `near.png` has an opaque band with a lit rim at row 540-542
   (forest, `#5D913C`) and row 550 (stone, `#A86D64`, the stone lip colour). That rim draws at screen 520-530,
   10-20 px above the ground's own lip, and it is visible across every chasm. Because it scrolls at 0.55,
   it looks like a second ledge sliding over the pit.
   Fix: drop the rim highlight on the near band, or move the band top below 545, so pits read as empty down to the water.
3. **Forest far layer seam, always on screen.** Rows 0-560 differ between column 0 and column 1599:
   mean RGB jump 5.8 against 0.5 for neighbouring interior columns. A cloud is cut at the edge.
   The seam sits at screen x = 320 - 0.06·camera_x, which keeps it inside the view for the whole of Level 1
   (x 335 → 19). It shows as a vertical line through the sky.
   Fix: make the sky gradient/noise and cloud placement wrap with x (wrap the clouds, or blend the last 64 columns into the first).

## P2 (noticeable or harms the story or readability)
4. **Hollow far seam:** thorn branches break at the far tile edge (18 rows, screen 260-450). The seam is on
   screen for most of Level 4 (same x formula). Wrap the bezier branches modulo 1600.
5. **Hollow is too dark to read the platforms.** Heroine band (screen 300-540) mean luminance is 0.024.
   Raised blocks and ledge bodies against the background measure about 1.2:1; only the pink lip line separates them.
   Fix: raise the far/middle values in the band (lighter plum haze behind the play band), or use a lighter `face_light` for hollow.
6. **"The Dry Falls" has no readable dry fall.** The only cue is a faint pale stripe on the middle-layer mesa
   (x 1120-1190). The `basin` ellipse is almost invisible, and the preview camera shows none of it.
   Paint a clear dry cascade: a notched lip at the top, a bleached streak, a cracked basin with a thin trickle,
   and repeat it at least twice per 1600 px tile.
7. **Falls acacia crowns sit at head height.** The crowns (screen 300-380) are the same dark value as the
   heroine and the husks; in the composite, the heroine on the ledge merges with a crown.
   Fix: put the crowns at screen y ≤ 280, or lighten them toward the sky (more atmospheric).
8. **Stone giants are see-through.** The seated giants in the middle layer have partial alpha:
   the far hills' rim lines run visibly through their bodies, and a pale bar floats inside each torso (preview y ≈ 420).
   Make the silhouettes opaque (haze through colour, not alpha) and remove the stray bar.
   Stone ledge body against the background is about 1.9:1; a darker `ledge` colour would help.
9. **Forest red flowers sit in the heroine band.** The near-layer flowers are saturated (screen 380-480).
   They are the same red as the heroine's dress and close to the hazard orange. Desaturate them, or keep them below 470.

## P3 (minor or latent)
10. Smaller seams: falls middle (acacia and grass cut, screen 365-550); source middle (bank, screen 540-554, visible in chasms).
    Source far (2.4 against 0.4, faint, also drifts behind the menu).
    `top.png` tufts or rubble cut at the edge (falls rows 27-28, stone 34-37). `terrain.gd` butts tiles every 512 px,
    and the last partial tile starts at a random `src_x`, so a cut can show on any block.
    Ledge undersides step at every 512 px tile (falls, stone, hollow).
    Faces repeat every 256 px with a faint horizontal line: `periodic_noise(256, 768)[256:512]` does not repeat
    vertically (1.5 against 0.2). Use `periodic_noise(256, 256, ...)`.
11. `raise_layer` repeats the last row 220 times. This leaves vertical streaks in the near band (forest is the
    clearest) that show through chasms. Fill those rows with the band's mean colour instead.
12. Forest `middle.png` row 0 is partly opaque (601 of 1600 columns; the canopy is cut at the top). The single
    centre-column sample in `_edge_colours` therefore adds a flat green fill across the whole width.
    It is never on screen in L1 (the middle top stays ≤ -24 px), but it would show if L1's bounds top rose
    above about -370. Fix: fade the canopy out by row 0, and in `_edge_colours`, require an opaque edge across
    the whole row (minimum alpha), not one pixel.
13. Spiky ledge undersides (the forest branch teeth, the jagged rock in the other themes) echo the hazard shape. Consider rounding them.
14. Stale text: `assets/game/ASSET_SLOTS.md` lines 3 and 37 still say "V9 plates".
    `tests/record_platformer_trace.gd:59` writes a constant `"tint"`, which is harmless.
    Previews hard-code forest water `(14,59,74)`/`(31,143,152)` and draw no lip, rim or heroine;
    read them from `THEME_COLOURS` and draw the lip so the previews match the game.
15. Source: the bright waterfall (luminance 0.98, about 30 px wide) in the middle layer is the brightest thing
    in the play band and may compete with the source prop. Acceptable as a story hint.

## Water
In-game water uses `THEME_COLOURS` against each theme's chasm fill (the bottom row of the near layer).
The surface band contrast is 2.8:1 (hollow) to 5.6:1 (source) and the ripple line is 10.7:1 or more,
so water reads in every theme. The deep fill against the chasm and face colours is only 1.0-1.3:1,
so the surface band is what carries it.

## Runtime correctness
- **Probe:** headless at the four camera-centre corners per level.
  - The far top is always ≤ -148 px.
  - Bottoms are always ≥ 760.
  - Horizontal tile coverage spans the view in every case.
  - Middle and near tops come on screen in L3, L4 and L5 (L3: middle 125, near 442; L4: 27 and 197; L5: 88 and 351).
    Row 0 is fully transparent in those themes, so no edge or clear colour shows.
  - The camera never goes below the reference (lift ≤ -20; all bounds end at 760). Foreground starts at screen ≥ 622.
- **Export:** preset.1 includes `assets/art/temp/env/*` (the PNGs are loaded by path, so this is needed; their
  imports are lossless with no mipmaps) and excludes `assets/art/temp/env/previews/*`. Correct.
- **Leftovers:** grep found no `THEME_TINTS`, `style.tint` or `layer.modulate` in scripts, tests or tools.
  The only "v9" hits are old prototypes and tools, plus the docs in item 14.

## Tests (headless, Dummy audio)
- `tests/asset_slots_test.gd`: ASSET_SLOTS_RESULT 29 checks, 0 failures (exit 0). The warnings are expected fallback cases.
- `tests/platformer_presentation_test.gd`: PLATFORMER_PRESENTATION_RESULT 9 checks, 0 failures (exit 0).
- These tests check placement and motion, not how the scenery looks. The visual findings above come from
  viewing still mockups and measuring the images, not from engine footage.
