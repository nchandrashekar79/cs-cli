<#
.SYNOPSIS
    CLI tool to install developer software (Java 8–25, Go, Groovy, Node.js, Python, Git, 7-Zip, Bruno, cURL, IntelliJ, Notepad++, VS Code) using winget.
.DESCRIPTION
    Provides an interactive menu and command-line parameters to install pre-listed
    developer tools via the Windows Package Manager (winget). Requires admin rights.
    Uses a subcommand interface: cli tool list / cli tool install [--all] [--silent] [packages]
.PARAMETER Tool
    Must be "tool".
.PARAMETER Command
    Subcommand: "list" to show catalog, "install" to install software.
.PARAMETER All
    Install all software in the catalog (used with 'install' subcommand).
.PARAMETER Silent
    Suppress all prompts and colored outputs (used with 'install' subcommand).
.PARAMETER Packages
    Comma-separated list of shorthand names to install (e.g. "java11,java17,notepadpp").
.EXAMPLE
    .\cli.ps1
    Run the interactive menu (default when no arguments given).
.EXAMPLE
    .\cli.ps1 tool list
    Display the software catalog.
.EXAMPLE
    .\cli.ps1 tool install --all
    Install everything without prompts.
.EXAMPLE
    .\cli.ps1 tool install java17,notepadpp
    Install only Java 17 and Notepad++.
.EXAMPLE
    .\cli.ps1 tool install --all --silent
    Fully automated silent install of all software.
#>

[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [string]$Tool,

    [Parameter(Position=1)]
    [string]$Command,

    [Parameter(ValueFromRemainingArguments=$true)]
    [string[]]$Remaining,

    [switch]$All,
    [switch]$Silent
)

# ============================================================
# Software Catalog
# ============================================================
$SoftwareCatalog = @(
    # --- Java ---
    [PSCustomObject]@{
        Name        = "Java 8 (Temurin JDK)"
        Shorthand   = "java8"
        PackageId   = "EclipseAdoptium.Temurin.8.JDK"
        Description = "OpenJDK 8 (LTS) - Eclipse Temurin"
    }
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
        Name        = "Java 25 (Temurin JDK)"
        Shorthand   = "java25"
        PackageId   = "EclipseAdoptium.Temurin.25.JDK"
        Description = "OpenJDK 25 - Eclipse Temurin"
    }
    # --- Languages & Runtimes ---
    [PSCustomObject]@{
        Name        = "Go"
        Shorthand   = "go"
        PackageId   = "GoLang.Go"
        Description = "Go programming language"
    }
    [PSCustomObject]@{
        Name        = "Groovy 5"
        Shorthand   = "groovy"
        PackageId   = "Apache.Groovy.5"
        Description = "Apache Groovy 5 programming language"
    }
    [PSCustomObject]@{
        Name        = "Node.js"
        Shorthand   = "nodejs"
        PackageId   = "OpenJS.NodeJS"
        Description = "JavaScript runtime built on V8"
    }
    [PSCustomObject]@{
        Name        = "Python 3.14"
        Shorthand   = "python"
        PackageId   = "Python.Python.3.14"
        Description = "Python programming language"
    }
    # --- Tools & IDEs ---
    [PSCustomObject]@{
        Name        = "7-Zip"
        Shorthand   = "7zip"
        PackageId   = "7zip.7zip"
        Description = "File archiver with high compression ratio"
    }
    [PSCustomObject]@{
        Name        = "Bruno"
        Shorthand   = "bruno"
        PackageId   = "Bruno.Bruno"
        Description = "API client for developers"
    }
    [PSCustomObject]@{
        Name        = "cURL"
        Shorthand   = "curl"
        PackageId   = "cURL.cURL"
        Description = "Command line tool for transferring data with URLs"
    }
    [PSCustomObject]@{
        Name        = "Git"
        Shorthand   = "git"
        PackageId   = "Git.Git"
        Description = "Distributed version control system"
    }
    [PSCustomObject]@{
        Name        = "IntelliJ IDEA Community"
        Shorthand   = "intellij"
        PackageId   = "JetBrains.IntelliJIDEA.Community"
        Description = "Java/Kotlin IDE (Community Edition)"
    }
    [PSCustomObject]@{
        Name        = "Notepad++"
        Shorthand   = "notepadpp"
        PackageId   = "Notepad++.Notepad++"
        Description = "Text and source code editor for Windows"
    }
    [PSCustomObject]@{
        Name        = "Visual Studio Code"
        Shorthand   = "vscode"
        PackageId   = "Microsoft.VisualStudioCode"
        Description = "Lightweight source code editor"
    }
)

# ============================================================
# Script-scope variables (set by argument parser)
# ============================================================
$script:AllFlag = $false
$script:SilentFlag = $false
$script:ShowHelp = $false
$script:PackageArgs = @()
$script:InstalledPackages = @{}      # Populated by Update-InstalledPackages

# ============================================================
# Helper Functions
# ============================================================

function Show-Usage {
    $caption = @"

Usage: cli tool <command> [options]

Commands:
  list                           Show the software installation catalog
  install [options] [packages]   Install software
  uninstall [options] [packages] Remove installed software

Install / Uninstall options:
  --all                          Target all software in the catalog
  --silent                       Suppress prompts and colored output
  --help                         Show this help message

Examples:
  cli tool list
  cli tool install
  cli tool install --all
  cli tool install --all --silent
  cli tool install java17,notepadpp
  cli tool install --silent java17
  cli tool uninstall nodejs
  cli tool uninstall java17,notepadpp
  cli tool uninstall --all
  cli tool uninstall --all --silent

"@
    if (-not $script:SilentFlag) {
        Write-Host $caption -ForegroundColor Cyan
    }
}

function Write-Color {
    param(
        [string]$Message,
        [string]$ForegroundColor = "White"
    )
    if (-not $script:SilentFlag) {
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

function Update-InstalledPackages {
    # Only run winget list once per session
    if ($script:InstalledPackages.Count -gt 0) { return }

    $raw = winget list --accept-source-agreements --disable-interactivity 2>&1
    foreach ($line in $raw) {
        $trimmed = $line.Trim()
        if (-not $trimmed) { continue }
        $parts = $trimmed -split '\s{2,}'
        # Parts: [0]=Name, [1]=PackageId, [2]=Version, [3]=Available?, [4]=Source?
        if ($parts.Count -ge 2 -and $parts[1] -match '^[A-Za-z0-9]') {
            $script:InstalledPackages[$parts[1].ToLower()] = $true
        }
    }
}

function Show-Catalog {
    Update-InstalledPackages

    Write-Color "`n============================================" "Cyan"
    Write-Color "        Software Installation Catalog" "Cyan"
    Write-Color "============================================`n" "Cyan"

    for ($i = 0; $i -lt $SoftwareCatalog.Count; $i++) {
        $item = $SoftwareCatalog[$i]
        $installed = $script:InstalledPackages.ContainsKey($item.PackageId.ToLower())
        if ($installed) {
            Write-Host -NoNewline "  [$($i + 1)] $($item.Name) " -ForegroundColor Yellow
            Write-Host "[INSTALLED]" -ForegroundColor Green
        } else {
            Write-Color "  [$($i + 1)] $($item.Name)" "Yellow"
        }
        Write-Color "       Shorthand : $($item.Shorthand)  |  Package : $($item.PackageId)  |  $($item.Description)" "Gray"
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

function Uninstall-Software {
    param([array]$Items)

    if ($Items.Count -eq 0) {
        Write-Color "`n  Nothing to uninstall." "Yellow"
        return
    }

    $results = @()

    foreach ($item in $Items) {
        Write-Color "`n  -----------------------------------------" "DarkGray"
        Write-Color "  Uninstalling: $($item.Name)..." "Cyan"
        Write-Color "  Winget ID : $($item.PackageId)" "Gray"
        Write-Color "  -----------------------------------------" "DarkGray"

        $proc = Start-Process -FilePath "winget" -ArgumentList @(
            "uninstall",
            "--exact",
            "--silent",
            "--accept-source-agreements",
            $item.PackageId
        ) -NoNewWindow -Wait -PassThru

        $status = "Unknown"
        $color = "Gray"

        switch ($proc.ExitCode) {
            0 {
                $status = "Uninstalled successfully"
                $color = "Green"
            }
            1 {
                $status = "Not installed or already removed"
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
    Write-Color "           Uninstallation Summary" "Cyan"
    Write-Color "============================================`n" "Cyan"

    $successCount = 0
    $skippedCount = 0
    $failCount = 0

    foreach ($r in $results) {
        if ($r.Status -eq "Uninstalled successfully") {
            Write-Color "  [OK]   $($r.Name)" "Green"
            $successCount++
        } elseif ($r.Status -eq "Not installed or already removed") {
            Write-Color "  [SKIP] $($r.Name)" "Yellow"
            $skippedCount++
        } else {
            Write-Color "  [FAIL] $($r.Name) - $($r.Status)" "Red"
            $failCount++
        }
    }

    Write-Color "`n  Summary: $successCount uninstalled, $skippedCount skipped, $failCount failed`n" "White"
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

# --- Argument parser (handles both direct PowerShell and batch-file invocation) ---
# Collect remaining args from both invocation styles
$allExtraArgs = @()
if ($Remaining) { $allExtraArgs += $Remaining }
if ($args)      { $allExtraArgs += $args }

$i = 0
while ($i -lt $allExtraArgs.Count) {
    $arg = $allExtraArgs[$i]
    switch -Wildcard ($arg) {
        '--help'        { $script:ShowHelp = $true }
        '--all'         { $script:AllFlag = $true }
        '--silent'      { $script:SilentFlag = $true }
        default {
            $script:PackageArgs += $arg -split ','
        }
    }
    $i++
}

# Also handle switch params when invoked directly from PowerShell (not via -File)
if ($All)   { $script:AllFlag = $true }
if ($Silent) { $script:SilentFlag = $true }

# --- Help ---
if ($script:ShowHelp) {
    Show-Usage
    exit 0
}

# --- Admin check ---
if (-not (Test-Admin)) {
    if ($script:SilentFlag) {
        Write-Host "ERROR: Admin rights required. Run this script as Administrator." -ForegroundColor Red
        exit 1
    }
    Write-Color "`n  [i] This script requires Administrator privileges." "Yellow"
    Write-Color "  [i] Restarting with elevated permissions...`n" "Yellow"

    $scriptPath = $MyInvocation.MyCommand.Path

    # Reconstruct original arguments from bound parameters and remaining args
    $originalArgs = @()
    if ($Tool)      { $originalArgs += $Tool }
    if ($Command)   { $originalArgs += $Command }
    if ($All)       { $originalArgs += '--all' }
    if ($Silent)    { $originalArgs += '--silent' }
    if ($Remaining) { $originalArgs += $Remaining }
    if ($args)      { $originalArgs += $args }

    $quotedArgs = ($originalArgs | ForEach-Object {
        if ($_ -match '\s') { "`"$_`"" } else { $_ }
    }) -join ' '

    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoExit -File `"$scriptPath`" $quotedArgs" -Verb RunAs
    exit 0
}

# --- Winget check ---
if (-not (Test-Winget)) {
    Write-Host "ERROR: winget is not installed or not found in PATH." -ForegroundColor Red
    Write-Host "Please install the App Installer from the Microsoft Store:" -ForegroundColor Yellow
    Write-Host "https://www.microsoft.com/p/app-installer/9nblggh4nns1" -ForegroundColor Yellow
    exit 1
}

# --- Route based on subcommand ---

# No arguments at all → backward compatible interactive menu
if (-not $Tool -and $args.Count -eq 0 -and -not $Remaining) {
    Show-MenuAndInstall
    exit 0
}

# Validate: first argument must be 'tool'
if ($Tool -ne 'tool') {
    Show-Usage
    exit 1
}

switch ($Command) {
    'list' {
        Show-Catalog
        exit 0
    }
    'install' {
        if ($script:AllFlag) {
            Install-Software -Items $SoftwareCatalog
            exit 0
        }
        if ($script:PackageArgs.Count -gt 0) {
            $items = Get-SelectedSoftware -ShorthandNames $script:PackageArgs
            if ($items.Count -eq 0) {
                Write-Color "  No valid software matched. Use 'cli tool list' to see available options." "Yellow"
                exit 1
            }
            Install-Software -Items $items
            exit 0
        }
        # No --all and no package args → interactive menu
        Show-MenuAndInstall
        exit 0
    }
    'uninstall' {
        if ($script:AllFlag) {
            Uninstall-Software -Items $SoftwareCatalog
            exit 0
        }
        if ($script:PackageArgs.Count -gt 0) {
            $items = Get-SelectedSoftware -ShorthandNames $script:PackageArgs
            if ($items.Count -eq 0) {
                Write-Color "  No valid software matched. Use 'cli tool list' to see available options." "Yellow"
                exit 1
            }
            Uninstall-Software -Items $items
            exit 0
        }
        # No --all and no package args → show usage
        Write-Color "  Specify software to uninstall (e.g. 'cli tool uninstall nodejs') or use --all." "Yellow"
        Show-Usage
        exit 1
    }
    default {
        # No subcommand given with 'tool' → interactive menu (backward compatible)
        if (-not $Command) {
            Show-MenuAndInstall
            exit 0
        }
        Show-Usage
        exit 1
    }
}
