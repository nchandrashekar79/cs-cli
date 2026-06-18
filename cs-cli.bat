@echo off
REM ============================================================
REM  cs-cli.bat — Launcher for cs-cli.ps1 PowerShell script
REM  Handles execution policy bypass for convenience.
REM ============================================================
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cs-cli.ps1" %*
