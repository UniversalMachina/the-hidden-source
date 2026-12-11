# Building Love Loves

Engine pinned to official Godot 4.5.1 stable (`f62fdbde1`), Windows x64 GDScript build. Downloaded editor and export templates matched the official SHA-512 list. Editor lives in `tools/godot`; templates in `tools/export/templates`. These development dependencies are intentionally excluded from Git and the release.

From this directory in PowerShell:

```powershell
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --editor --path . --import
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/holiday/gameplay_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/holiday/integration_test.gd
& .\tools\godot\Godot_v4.5.1-stable_win64_console.exe --headless --path . --export-release 'Windows Desktop' 'build/LoveLoves/LoveLoves.exe'
```

For another machine, download the matching editor and export templates from [Godot's official release](https://github.com/godotengine/godot-builds/releases/tag/4.5.1-stable), verify checksums, and either recreate these paths or adjust `custom_template` entries in `export_presets.cfg`. Python/Pillow is only used by asset preparation tools, not by the game.

Release recipients extract the complete ZIP and launch LoveLoves.exe. Keep LoveLoves.pck next to the executable. The game runs offline; it does not require the editor, Python, Node, an account, or a server. See docs/holiday/QA_REPORT.md for actual validation and remaining limitations; a successful export alone does not establish final quality.

The current package is a development review build. User instruction during this session prohibits desktop launches and audio playback. All post-redesign runtime checks therefore use `--headless --audio-driver Dummy`; rendered v2 quality and physical input feel are deferred. A fresh installation also starts with music/effects volume zero. To check the packaged executable silently, run it with `--headless --audio-driver Dummy --log-file <absolute-log-path> -- --smoke`. That diagnostic mode suppresses progression writes before initial scene construction.

`tests/holiday/integration_test.gd` uses separate `qa_integration_*` save filenames. `tests/holiday/coast_playthrough.gd` documents the original short route and is superseded for full-game coverage by the expanded-level traversal tests. A test that teleports to interactions is explicitly an integration test, not a user playthrough.

For the 0.3 running refinement, also run `tests/holiday/animation_test.gd` and `tests/holiday/presentation_test.gd` with the same silent headless flags. The Windows export explicitly includes the v2/v3 JSON animation contracts; `reviews/holiday/exported_animation_contract_test.gd` can be run against the packaged executable to verify the contract and actual atlas. Run `python tools/package.py --version 0.3` after copying current review reports/licenses into the release folder. Earlier 0.2 ZIPs are retained separately.
