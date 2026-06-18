<#
.SYNOPSIS
    CLI tool to install developer software (Java 11, 17, 21, Notepad++) using winget.
.DESCRIPTION
    Provides an interactive menu and command-line parameters to install pre-listed
    developer tools via the Windows Package Manager (winget). Requires admin rights.
.PARAMETER List
    Show available software catalog and exit.
.PARAMETER InstallAll
    Install all software without interactive prompting.
.PARAMETER Install
    Comma-separated list of shorthand names to install (e.g. "java11,java17,notepadpp").
.PARAMETER Silent
    Suppress all prompts and colored outputs (for automation scenarios).
.EXAMPLE
    .\cs-cli.ps1
    Run the interactive menu.
.EXAMPLE
    .\cs-cli.ps1 -List
    Display the software catalog.
.EXAMPLE
    .\cs-cli.ps1 -InstallAll
    Install everything without prompts.
.EXAMPLE
    .\cs-cli.ps1 -Install "java17,notepadpp"
    Install only Java 17 and Notepad++.
.EXAMPLE
    .\cs-cli.ps1 -InstallAll -Silent
    Fully automated silent install of all software.
#>

[CmdletBinding()]
param(
    [switch]$List,
    [switch]$InstallAll,
    [string]$Install,
    [switch]$Silent
)

# ============================================================
# Software Catalog
# ============================================================
$SoftwareCatalog = @(
    [PSCustomObject]@{
        Name        = "Java 11 (Temurin JDK)"
        Shorthand   = "java11"
        PackageId   = "EclipseAdoptium.Temurin.11.JDK"
        Description = "OpenJDK 11 (LTS) - Eclipse Temurin"
    }
    [PSCustomObject]@{
        Name        = "Java 17 (Temurin JDK)"
        Shorthand   = "java17"
        PackageId   = "EclipseAdoptium.Temurin.17.JDK"
        Description = "OpenJDK 17 (LTS) - Eclipse Temurin"
    }
    [PSCustomObject]@{
        Name        = "Java 21 (Temurin JDK)"
        Shorthand   = "java21"
        PackageId   = "EclipseAdoptium.Temurin.21.JDK"
        Description = "OpenJDK 21 (LTS) - Eclipse Temurin"
    }
    [PSCustomObject]@{
        Name        = "Notepad++"
        Shorthand   = "notepadpp"
        PackageId   = "Notepad++.Notepad++"
        Description = "Text and source code editor for Windows"
    }
)

# ============================================================
# Helper Functions
# ============================================================

function Write-Color {
    param(
        [string]$Message,
        [string]$ForegroundColor = "White"
    )
    if (-not $Silent) {
        Write-Host $Message -ForegroundColor $ForegroundColor
    }
}

function Test-Admin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal] $identity
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-Winget {
    return [bool](Get-Command winget -ErrorAction SilentlyContinue)
}

function Show-Catalog {
    Write-Color "`n============================================" "Cyan"
    Write-Color "        Software Installation Catalog" "Cyan"
    Write-Color "============================================`n" "Cyan"

    for ($i = 0; $i -lt $SoftwareCatalog.Count; $i++) {
        $item = $SoftwareCatalog[$i]
        Write-Color "  [$($i + 1)] $($item.Name)" "Yellow"
        Write-Color "       Shorthand : $($item.Shorthand)" "Gray"
        Write-Color "       Package   : $($item.PackageId)" "Gray"
        Write-Color "       $($item.Description)" "DarkGray"
        Write-Host ""
    }
}

function Get-SelectedSoftware {
    param([string[]]$ShorthandNames)
    $result = @()
    foreach ($name in $ShorthandNames) {
        $trimmed = $name.Trim().ToLower()
        $match = $SoftwareCatalog | Where-Object { $_.Shorthand -eq $trimmed }
        if ($match) {
            $result += $match
        } else {
            Write-Color "  [!] Unknown shorthand '$trimmed'. Skipping." "Yellow"
        }
    }
    return $result
}

function Install-Software {
    param([array]$Items)

    if ($Items.Count -eq 0) {
        Write-Color "`n  Nothing to install." "Yellow"
        return
    }

    $results = @()

    foreach ($item in $Items) {
        Write-Color "`n  -----------------------------------------" "DarkGray"
        Write-Color "  Installing: $($item.Name)..." "Cyan"
        Write-Color "  Winget ID : $($item.PackageId)" "Gray"
        Write-Color "  -----------------------------------------" "DarkGray"

        $proc = Start-Process -FilePath "winget" -ArgumentList @(
            "install",
            "--exact",
            "--silent",
            "--accept-package-agreements",
            $item.PackageId
        ) -NoNewWindow -Wait -PassThru

        $status = "Unknown"
        $color = "Gray"

        switch ($proc.ExitCode) {
            0 {
                $status = "Installed successfully"
                $color = "Green"
            }
            1 {
                $status = "Already installed or declined"
                $color = "Yellow"
            }
            default {
                $status = "Failed (exit code: $($proc.ExitCode))"
                $color = "Red"
            }
        }

        Write-Color "  [$($item.Shorthand)] $status" $color
        $results += [PSCustomObject]@{
            Name   = $item.Name
            Status = $status
        }
    }

    # Summary Report
    Write-Color "`n============================================" "Cyan"
    Write-Color "           Installation Summary" "Cyan"
    Write-Color "============================================`n" "Cyan"

    $successCount = 0
    $skippedCount = 0
    $failCount = 0

    foreach ($r in $results) {
        if ($r.Status -eq "Installed successfully") {
            Write-Color "  [OK]   $($r.Name)" "Green"
            $successCount++
        } elseif ($r.Status -eq "Already installed or declined") {
            Write-Color "  [SKIP] $($r.Name)" "Yellow"
            $skippedCount++
        } else {
            Write-Color "  [FAIL] $($r.Name) - $($r.Status)" "Red"
            $failCount++
        }
    }

    Write-Color "`n  Summary: $successCount installed, $skippedCount skipped, $failCount failed`n" "White"
}

function Show-MenuAndInstall {
    Show-Catalog

    Write-Color "  Enter numbers to install (comma-separated, e.g. '1,2,4')" "White"
    Write-Color "  or type 'all' to install everything, or 'q' to quit." "White"
    Write-Host -NoNewline "  > "
    $input = Read-Host

    if ($input -eq 'q') {
        Write-Color "  Exiting." "Gray"
        return
    }

    $selected = @()

    if ($input -eq 'all') {
        $selected = $SoftwareCatalog
    } else {
        $indices = $input -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }
        foreach ($idx in $indices) {
            $num = 0
            if ([int]::TryParse($idx, [ref]$num)) {
                if ($num -ge 1 -and $num -le $SoftwareCatalog.Count) {
                    $selected += $SoftwareCatalog[$num - 1]
                } else {
                    Write-Color "  [!] Invalid number '$idx'. Skipping." "Yellow"
                }
            } else {
                Write-Color "  [!] Invalid input '$idx'. Skipping." "Yellow"
            }
        }
    }

    if ($selected.Count -eq 0) {
        Write-Color "  No valid selections. Exiting." "Yellow"
        return
    }

    Install-Software -Items $selected
}

# ============================================================
# Main Execution
# ============================================================

# --- Admin check ---
if (-not (Test-Admin)) {
    if ($Silent) {
        Write-Host "ERROR: Admin rights required. Run this script as Administrator." -ForegroundColor Red
        exit 1
    }
    Write-Color "`n  [i] This script requires Administrator privileges." "Yellow"
    Write-Color "  [i] Restarting with elevated permissions...`n" "Yellow"

    $scriptPath = $MyInvocation.MyCommand.Path
    $arguments = "-NoExit -File `"$scriptPath`""
    if ($List)    { $arguments += " -List" }
    if ($InstallAll) { $arguments += " -InstallAll" }
    if ($Install)  { $arguments += " -Install `"$Install`"" }
    if ($Silent)   { $arguments += " -Silent" }

    Start-Process -FilePath "powershell.exe" -ArgumentList $arguments -Verb RunAs
    exit 0
}

# --- Winget check ---
if (-not (Test-Winget)) {
    Write-Host "ERROR: winget is not installed or not found in PATH." -ForegroundColor Red
    Write-Host "Please install the App Installer from the Microsoft Store:" -ForegroundColor Yellow
    Write-Host "https://www.microsoft.com/p/app-installer/9nblggh4nns1" -ForegroundColor Yellow
    exit 1
}

# --- Route based on parameters ---
if ($List) {
    Show-Catalog
    exit 0
}

if ($InstallAll) {
    Install-Software -Items $SoftwareCatalog
    exit 0
}

if ($Install) {
    $shorthandList = $Install -split ',' | ForEach-Object { $_.Trim() }
    $items = Get-SelectedSoftware -ShorthandNames $shorthandList
    if ($items.Count -eq 0) {
        Write-Color "  No valid software matched. Use -List to see available options." "Yellow"
        exit 1
    }
    Install-Software -Items $items
    exit 0
}

# --- Default: interactive menu ---
Show-MenuAndInstall
