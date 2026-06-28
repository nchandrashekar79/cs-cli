<#
.SYNOPSIS
    Build the cli Windows installer using Inno Setup.
.DESCRIPTION
    This script checks for Inno Setup (iscc.exe), offers to install it via winget
    if missing, then compiles cli-installer.iss into a standalone .exe installer.
.EXAMPLE
    .\build-installer.ps1
    Build the installer interactively.
.EXAMPLE
    .\build-installer.ps1 -AutoInstall
    Automatically install Inno Setup if missing, then build.
#>

[CmdletBinding()]
param(
    [switch]$AutoInstall
)

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "        cli - Windows Installer Builder" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = $PSScriptRoot
$issFile = Join-Path $scriptDir "cli-installer.iss"
$projectRoot = Resolve-Path (Join-Path $scriptDir "..")

# -------------------------------------------------------
# Step 1: Check/find iscc.exe
# -------------------------------------------------------
$isccPath = $null

# Common install paths for Inno Setup
$searchPaths = @(
    "${env:ProgramFiles(x86)}\Inno Setup 6\iscc.exe"
    "${env:ProgramFiles(x86)}\Inno Setup 5\iscc.exe"
    "${env:ProgramFiles}\Inno Setup 6\iscc.exe"
    "${env:ProgramFiles}\Inno Setup 5\iscc.exe"
)

foreach ($path in $searchPaths) {
    if (Test-Path $path) {
        $isccPath = $path
        break
    }
}

# Also check PATH
if (-not $isccPath) {
    $isccPath = (Get-Command iscc.exe -ErrorAction SilentlyContinue).Source
}

if (-not $isccPath) {
    Write-Host "[!] Inno Setup Compiler (iscc.exe) not found." -ForegroundColor Yellow
    Write-Host ""

    if ($AutoInstall) {
        Write-Host "[i] Attempting to install Inno Setup via winget..." -ForegroundColor Cyan
        winget install "Inno Setup" --exact --silent --accept-package-agreements
        Write-Host ""

        # Re-check after install
        $isccPath = (Get-Command iscc.exe -ErrorAction SilentlyContinue).Source
        if (-not $isccPath) {
            foreach ($path in $searchPaths) {
                if (Test-Path $path) {
                    $isccPath = $path
                    break
                }
            }
        }

        if (-not $isccPath) {
            Write-Host "[!] Could not find iscc.exe after install." -ForegroundColor Red
            Write-Host "    Please install Inno Setup manually from:" -ForegroundColor Yellow
            Write-Host "    https://jrsoftware.org/isdl.php" -ForegroundColor Yellow
            exit 1
        }
    } else {
        Write-Host "  Install Inno Setup via winget:" -ForegroundColor White
        Write-Host "    winget install `"Inno Setup`"" -ForegroundColor Green
        Write-Host ""
        Write-Host "  Or download from: https://jrsoftware.org/isdl.php" -ForegroundColor White
        Write-Host ""
        $answer = Read-Host "  Install Inno Setup now? [Y/n]"
        if ($answer -eq '' -or $answer -match '^[Yy]') {
            Write-Host ""
            Write-Host "[i] Installing Inno Setup via winget..." -ForegroundColor Cyan
            winget install "Inno Setup" --exact --silent --accept-package-agreements
            Write-Host ""

            # Re-check
            $isccPath = (Get-Command iscc.exe -ErrorAction SilentlyContinue).Source
            if (-not $isccPath) {
                foreach ($path in $searchPaths) {
                    if (Test-Path $path) {
                        $isccPath = $path
                        break
                    }
                }
            }
            if (-not $isccPath) {
                Write-Host "[!] iscc.exe still not found. Install manually." -ForegroundColor Red
                exit 1
            }
        } else {
            Write-Host "[i] Aborted." -ForegroundColor Gray
            exit 0
        }
    }
}

Write-Host "[OK] Inno Setup Compiler found:" -ForegroundColor Green
Write-Host "     $isccPath" -ForegroundColor Gray
Write-Host ""

# -------------------------------------------------------
# Step 2: Verify project files exist
# -------------------------------------------------------
$requiredFiles = @(
    "cli.ps1"
    "cli.bat"
    "README.md"
)

$missingFiles = @()
foreach ($file in $requiredFiles) {
    $path = Join-Path $projectRoot $file
    if (-not (Test-Path $path)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host "[!] Missing required files:" -ForegroundColor Red
    foreach ($f in $missingFiles) {
        Write-Host "     $f" -ForegroundColor Red
    }
    exit 1
}

Write-Host "[OK] All project files present." -ForegroundColor Green
Write-Host ""

# -------------------------------------------------------
# Step 3: Build the installer
# -------------------------------------------------------
Write-Host "[i] Building installer..." -ForegroundColor Cyan
Write-Host "    Script  : $issFile" -ForegroundColor Gray
Write-Host "    Output  : $scriptDir" -ForegroundColor Gray
Write-Host ""

$output = & $isccPath $issFile 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "[!] Build failed (exit code: $LASTEXITCODE):" -ForegroundColor Red
    $output | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    exit 1
}

# Find the generated installer
$installer = Get-ChildItem -Path $scriptDir -Filter "cli-*-setup.exe" `
    | Sort-Object LastWriteTime -Descending `
    | Select-Object -First 1

if ($installer) {
    $sizeKB = [math]::Round($installer.Length / 1KB, 1)
    Write-Host ""
    Write-Host "[OK] Installer built successfully!" -ForegroundColor Green
    Write-Host "     File  : $($installer.FullName)" -ForegroundColor White
    Write-Host "     Size  : ${sizeKB} KB" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Run it to install cli:" -ForegroundColor White
    Write-Host "    $($installer.Name)" -ForegroundColor Green
} else {
    Write-Host "[OK] Build completed, but installer file not found." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "               Build Complete" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan