@echo off
REM ============================================================
REM  cli.bat — Launcher for cli.ps1 PowerShell script
REM  Handles execution policy bypass for convenience.
REM ============================================================
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cli.ps1" %*
