# Releasing The Hidden Source (Windows)

## Build

From the project root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\installer\build_installer.ps1
```

This does two things:

1. **Exports the game headless** with the preset "Windows — The Hidden Source" into `build/release/game/HiddenSource.exe`. The game data is embedded, so it is a single file.
2. **Packages it:**

   | File | What it is |
   |---|---|
   | `build/release/HiddenSource-Setup.exe` | One-file installer, built with Windows' own IExpress (no extra tools). It unpacks to a temporary folder and runs `tools/installer/install.ps1`. |
   | `build/release/HiddenSource-Windows.zip` | Portable copy: unzip and run `HiddenSource.exe`. |

`install.ps1` installs for the current user only, with no administrator rights:

| What | Where |
|---|---|
| The game | `%LOCALAPPDATA%\Programs\The Hidden Source` |
| Shortcuts | Start Menu and Desktop |
| Uninstaller | Settings → Apps → The Hidden Source → Uninstall (`uninstall.ps1`) |

Uninstalling keeps saved progress, which lives in `%APPDATA%\Godot\app_userdata\The Hidden Source`.

## Check before publishing

1. **Run the headless tests:** `docs/platformer/README.md` lists them.
2. **Boot-check the exe:**

   ```powershell
   build\release\game\HiddenSource.exe --headless --audio-driver Dummy --quit-after 300
   ```

   It should print no errors.
3. **Check the installer's contents without installing:**

   ```powershell
   build\release\HiddenSource-Setup.exe /Q /T:<empty folder> /C
   ```

   This only extracts the files. Its `HiddenSource.exe` should have the same hash as the exported one.

## Publish

Upload both files to a GitHub release. The README links to them through `releases/latest/download/<file>`, so every new release updates those links:

```powershell
gh release create v1.1.1 build\release\HiddenSource-Setup.exe build\release\HiddenSource-Windows.zip --title "The Hidden Source 1.1.1" --notes-file <notes>
```

For each release, bump the version in three places:
- `config/version` in `project.godot` (shown on the main menu);
- `application/file_version` and `product_version` in `export_presets.cfg` (preset.1);
- `$version` in `tools/installer/install.ps1`.

**Known limit:** neither file is code-signed. Windows SmartScreen shows "Windows protected your PC"; players click **More info → Run anyway**. Signing needs a code-signing certificate.
