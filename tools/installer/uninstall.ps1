# Removes The Hidden Source installed by install.ps1: the game folder, both shortcuts and the
# Settings > Apps entry. Saved progress (%APPDATA%\Godot\app_userdata\The Hidden Source) is kept.
$ErrorActionPreference = "SilentlyContinue"
$name = "The Hidden Source"
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path

Add-Type -AssemblyName System.Windows.Forms
$answer = [System.Windows.Forms.MessageBox]::Show("Remove $name from this computer?`nYour saved progress is kept.", $name, "YesNo", "Question")
if ($answer -ne "Yes") { exit 0 }

Get-Process -Name "HiddenSource" | Where-Object { $_.Path -and $_.Path.StartsWith($folder, [StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force
Remove-Item -Force (Join-Path ([Environment]::GetFolderPath("Programs")) "$name.lnk")
Remove-Item -Force (Join-Path ([Environment]::GetFolderPath("Desktop")) "$name.lnk")
Remove-Item -Force -Recurse "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\TheHiddenSource"
Remove-Item -Force (Join-Path $folder "HiddenSource.exe")
# The script cannot delete itself while running: remove the folder once this process exits.
Start-Process -WindowStyle Hidden cmd.exe -ArgumentList "/c ping -n 3 127.0.0.1 >nul & rmdir /s /q `"$folder`""
[void][System.Windows.Forms.MessageBox]::Show("$name has been removed.", $name)
