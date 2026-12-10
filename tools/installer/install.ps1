# Installs The Hidden Source for the current user (no administrator rights needed).
# Run by HiddenSource-Setup.exe (built by build_installer.ps1) from the folder it unpacks to.
#   - copies the game to %LOCALAPPDATA%\Programs\The Hidden Source
#   - adds Start Menu and Desktop shortcuts
#   - registers an uninstaller under Settings > Apps (per user)
# -Destination and -NoShortcuts exist for testing the copy without touching the real install.
param(
    [string]$Destination = (Join-Path $env:LOCALAPPDATA "Programs\The Hidden Source"),
    [switch]$NoShortcuts,
    [switch]$Quiet
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$name = "The Hidden Source"
$version = "1.0.0"

function Show-Message([string]$text, [string]$icon = "Information") {
    if ($Quiet) { Write-Output $text; return }
    Add-Type -AssemblyName System.Windows.Forms
    [void][System.Windows.Forms.MessageBox]::Show($text, $name, "OK", $icon)
}

try {
    # Close a running copy first, or the exe cannot be replaced.
    Get-Process -Name "HiddenSource" -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and $_.Path.StartsWith($Destination, [StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object { $_.CloseMainWindow() | Out-Null; Start-Sleep -Milliseconds 800; if (-not $_.HasExited) { $_.Kill() } }

    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    Copy-Item -Force (Join-Path $here "HiddenSource.exe") (Join-Path $Destination "HiddenSource.exe")
    Copy-Item -Force (Join-Path $here "uninstall.ps1") (Join-Path $Destination "uninstall.ps1")
    $exe = Join-Path $Destination "HiddenSource.exe"

    if (-not $NoShortcuts) {
        $shell = New-Object -ComObject WScript.Shell
        $places = @(
            (Join-Path ([Environment]::GetFolderPath("Programs")) "$name.lnk"),
            (Join-Path ([Environment]::GetFolderPath("Desktop")) "$name.lnk")
        )
        foreach ($path in $places) {
            $link = $shell.CreateShortcut($path)
            $link.TargetPath = $exe
            $link.WorkingDirectory = $Destination
            $link.IconLocation = "$exe,0"
            $link.Description = "A small game of water and stone."
            $link.Save()
        }

        $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\TheHiddenSource"
        New-Item -Force -Path $key | Out-Null
        $uninstall = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$Destination\uninstall.ps1`""
        $values = @{
            DisplayName = $name; DisplayVersion = $version; Publisher = "The Hidden Source";
            DisplayIcon = "$exe,0"; InstallLocation = $Destination; UninstallString = $uninstall;
            NoModify = 1; NoRepair = 1
        }
        foreach ($entry in $values.GetEnumerator()) {
            $type = if ($entry.Value -is [int]) { "DWord" } else { "String" }
            New-ItemProperty -Force -Path $key -Name $entry.Key -Value $entry.Value -PropertyType $type | Out-Null
        }
        $size = [int]((Get-Item $exe).Length / 1KB)
        New-ItemProperty -Force -Path $key -Name EstimatedSize -Value $size -PropertyType DWord | Out-Null
    }

    Show-Message "$name is installed.`n`nStart it from the Start Menu or the Desktop shortcut.`nTo remove it: Settings > Apps > $name > Uninstall."
    exit 0
} catch {
    Show-Message "$name could not be installed:`n$($_.Exception.Message)" "Error"
    exit 1
}
