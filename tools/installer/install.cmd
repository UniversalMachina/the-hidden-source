@echo off
rem Entry point that HiddenSource-Setup.exe runs after unpacking (IExpress runs .cmd files directly).
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0install.ps1"
