# The Hidden Source

A small game of water and stone. This five-level 2D action-platformer is inspired by Gabon: the waters of the world are drying up, and a young heroine with gifts of water climbs to the sacred rock that hides their source.

![The five levels (temporary art)](assets/art/temp/env/previews/all_levels.jpg)

## Install (Windows)

**[Download the installer](https://github.com/UniversalMachina/the-hidden-source/releases/latest/download/HiddenSource-Setup.exe)** (about 30 MB) and run it.
- It installs for your user only, with no administrator rights needed.
- It adds Start Menu and Desktop shortcuts.
- To remove it: Settings → Apps → The Hidden Source → Uninstall.

Windows may show "Windows protected your PC" because the installer isn't code-signed. Click **More info → Run anyway**.

If you'd rather not install, the [portable zip](https://github.com/UniversalMachina/the-hidden-source/releases/latest/download/HiddenSource-Windows.zip) works too: unzip it and run `HiddenSource.exe`.

The game starts fullscreen and muted. Press F11 (or Alt+Enter) for a window, and turn on music and effects in Settings. All releases are on the [releases page](https://github.com/UniversalMachina/the-hidden-source/releases).

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move | A / D or the arrow keys | Left stick / d-pad |
| Jump (hold for height) | Space, Z, W or Up | A |
| Drop through a thin ledge | S or Down + Jump | Down + A |
| Fall faster | Hold S or Down in the air | Hold down |
| Water sword (level 1 on) | J or X | X |
| Water dash (level 2 on) | K, Shift or C | B / RB |
| Water leap (level 3 on) | L or V | Y / LB |
| Menu | Esc or P | Start |
| Fullscreen on/off | F11 or Alt+Enter | (Settings) |

The controls bar at the bottom of the screen always shows the moves you have so far.

## Status

The game is complete and playable from start to finish. The art and audio are **temporary**: the heroine is a recoloured CC0 timing atlas, the scenery is generated, and there is no sound yet. All 101 final assets are listed in [`assets/game/ASSET_CHECKLIST.md`](assets/game/ASSET_CHECKLIST.md). The brief for generating them is [`docs/platformer/ASSET_GENERATION_HANDOFF.md`](docs/platformer/ASSET_GENERATION_HANDOFF.md). Each file has a fixed slot and is picked up with no code changes.

## For developers

- **Engine:** Godot 4.5.1 (GL Compatibility). The main scene is `scenes/game.tscn`.
- **Code and levels:** see [`docs/platformer/README.md`](docs/platformer/README.md) for structure, controls and tests, and [`docs/platformer/LEVEL_FORMAT.md`](docs/platformer/LEVEL_FORMAT.md) for level data.
- **Building the installer:** [`docs/platformer/RELEASING.md`](docs/platformer/RELEASING.md).
- **Adding the final art:** [`assets/game/README.md`](assets/game/README.md). Every asset folder has a `TODO.md` naming the files it needs.
- **Handoff notes for coding agents:** [`AGENTS.md`](AGENTS.md).
- **Earlier work in this repository:** the holiday game "Love Loves" (`scripts/holiday/`, `scenes/holiday/`, [`docs/holiday/README.md`](docs/holiday/README.md)) and the run-cycle and art studies (`scripts/prototypes/`, `assets/art/v2` to `v10`, [`docs/art-studies/HISTORY.md`](docs/art-studies/HISTORY.md)). Neither is part of the shipped game.

```text
scenes/game.tscn        the game's main scene
scripts/platformer/     game code: game.gd, actors/, world/, systems/, ui/, fx/
data/levels/            one data file per level
assets/game/            final art and audio go here (see TODO.md in each folder)
assets/art/temp/        temporary art used until then
docs/platformer/        game docs, art brief, release steps
tests/                  headless tests (tests/routes/ holds a route per level)
tools/                  scenery painter, asset checklist, installer builder
reviews/platformer/     independent audits of the game
```
