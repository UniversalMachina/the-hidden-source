# Independent archive audit

Reviewer `/root/reviewer`, 10 December 2026. **PASS for development archive integrity and headless unpacked launch. This is not finished-gift or native rendered-quality approval.**

Independently opened both ZIPs with Python zipfile and verified every member's CRC:

- `build/LoveLoves-Windows-0.2.zip`: 12 entries, 44,222,569 bytes, no CRC failure in this initial packaging pass.
- `build/LoveLoves-Source-0.2.zip`: 294 entries, 32,752,490 bytes, no CRC failure in this initial packaging pass.

Windows ZIP contains EXE/PCK, current QA/checklist, READ-ME-FIRST, Godot/font/original-asset notices and clearly identified concept/sprite-preview images. The source ZIP contains project.godot, main scene, source/assets/reviews and excludes editor/export-template binaries and .godot cache. These are useful distribution contents; the included concept and run-cycle preview are not gameplay screenshots.

Validated extraction targets stayed beneath `D:\AnniveseryGame\build\qa-unpacked`, then extracted the Windows ZIP. Runtime hashes match the independently tested package exactly:

EXE SHA-256: `8E24FA790D6E740BACF9E70222A8BBA5BB96ADCAA0C7D0FFA45C15EC9B939F25`

PCK SHA-256: `AB60B5617D8D3826ECCFA9E71B3E063367E2025E6015B37081BAE056727A9006`

Launched the **unpacked EXE** from its own folder with `--headless --audio-driver Dummy -- --smoke`. Observed exit 0, all three levels loading and explicit smoke success for construction, pause/resume, finale and credits. Log: `reviews/holiday/ARCHIVE_RELAUNCH_LOG.txt`. No visible window or audio was used. The runtime needs EXE and adjacent PCK; the recipient does not need the external audit harnesses or development tools.

The lead will add this report and refreshed checklist to a final packaging pass. Those documentation-only additions change ZIP size/hash; the final archive must retain the exact EXE/PCK hashes above and pass a final CRC/member check. The native rendered v2, human pacing, controller hardware, audible quality and 1080p performance gates remain open exactly as described in docs/holiday/QA_REPORT.md.
