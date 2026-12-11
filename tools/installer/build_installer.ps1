# Builds the Windows release of The Hidden Source:
#   build/release/HiddenSource-Setup.exe   one-file installer (Windows' built-in IExpress, no extra tools)
#   build/release/HiddenSource-Windows.zip portable copy (unzip and run HiddenSource.exe)
# Steps: export the game headless, then package it. Run from the project root:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\installer\build_installer.ps1
# -SkipExport packages an existing build/release/game/HiddenSource.exe.
param([switch]$SkipExport)
$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$release = Join-Path $root "build\release"
$game = Join-Path $release "game"
$stage = Join-Path $release "stage"
New-Item -ItemType Directory -Force -Path $game, $stage | Out-Null

if (-not $SkipExport) {
    $godot = Join-Path $root "tools\godot\Godot_v4.5.1-stable_win64_console.exe"
    # Godot prints warnings on stderr; Windows PowerShell would treat them as errors under "Stop".
    $ErrorActionPreference = "Continue"
    & $godot --headless --audio-driver Dummy --path $root --export-release "Windows $([char]0x2014) The Hidden Source" (Join-Path $game "HiddenSource.exe") 2>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = "Stop"
    if ($LASTEXITCODE -ne 0) { throw "Godot export failed ($LASTEXITCODE)" }
}
$exe = Join-Path $game "HiddenSource.exe"
if (-not (Test-Path $exe)) { throw "No exported game at $exe" }

# Stage the files the installer carries.
Copy-Item -Force $exe, (Join-Path $PSScriptRoot "install.cmd"), (Join-Path $PSScriptRoot "install.ps1"), (Join-Path $PSScriptRoot "uninstall.ps1") $stage

# IExpress self-extracting package: unpack to a temp folder, run install.cmd, clean up.
$setup = Join-Path $release "HiddenSource-Setup.exe"
$sed = Join-Path $release "installer.sed"
$files = "HiddenSource.exe", "install.cmd", "install.ps1", "uninstall.ps1"
$fileLines = for ($i = 0; $i -lt $files.Count; $i++) { "FILE$i=`"$($files[$i])`"" }
$listLines = for ($i = 0; $i -lt $files.Count; $i++) { "%FILE$i%=" }
@"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=1
HideExtractAnimation=0
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=%PostInstallCmd%
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=Install The Hidden Source on this computer?
DisplayLicense=
FinishMessage=
TargetName=$setup
FriendlyName=The Hidden Source Setup
AppLaunched=cmd /c install.cmd
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
$($fileLines -join "`r`n")
[SourceFiles]
SourceFiles0=$stage\
[SourceFiles0]
$($listLines -join "`r`n")
"@ | Set-Content -Encoding ASCII $sed

if (Test-Path $setup) { Remove-Item -Force $setup }
$iexpress = Join-Path $env:WINDIR "System32\iexpress.exe"
Start-Process -FilePath $iexpress -ArgumentList "/N", "/Q", $sed -Wait -NoNewWindow
if (-not (Test-Path $setup)) { throw "IExpress did not produce $setup" }

# Portable zip.
$zip = Join-Path $release "HiddenSource-Windows.zip"
if (Test-Path $zip) { Remove-Item -Force $zip }
Compress-Archive -Path $exe -DestinationPath $zip

Get-Item $setup, $zip | Select-Object Name, @{n = "MB"; e = { [math]::Round($_.Length / 1MB, 1) } } | Format-Table -AutoSize
