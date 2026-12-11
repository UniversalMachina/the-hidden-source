# Final assets for The Hidden Source: start here

This folder holds the finished art and audio. There are **101 files to make, and every one is required.** The game already runs without them: until a file is here, the game uses a temporary stand-in.

- **What goes where:** each subfolder has a `TODO.md` listing exactly which files belong in it, with their sizes, and ticks off the ones that are done. Empty folders are waiting for art.
- **Everything on one page:** [`ASSET_CHECKLIST.md`](ASSET_CHECKLIST.md) has a progress table by folder, then every file in priority order (P0 to P3). [`asset_manifest.json`](asset_manifest.json) is the same list as data.
- **Brief for the art agent:** [`docs/platformer/ASSET_GENERATION_HANDOFF.md`](../../docs/platformer/ASSET_GENERATION_HANDOFF.md) covers the story, style, each environment, delivery and how to check the work.
- **Formats and fallbacks:** [`ASSET_SLOTS.md`](ASSET_SLOTS.md) explains animation contracts, pivots, layer sizes and tiling.
- **Credits:** add a line to [`credits.txt`](credits.txt) for every file you add. It is shown on the end screen.

After adding files, regenerate the lists and import the files (from the project root):

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tools/assets/asset_checklist.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --editor --path . --import
```
