@echo off
REM ============================================================
REM  cscli.bat — Launcher for cscli.ps1 PowerShell script
REM  Handles execution policy bypass for convenience.
REM ============================================================
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cscli.ps1" %*
