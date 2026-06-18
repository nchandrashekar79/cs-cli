# cs-cli

A PowerShell CLI tool to install pre-listed developer software in one go using the Windows Package Manager (**winget**).

## Prerequisites

- **Windows 10** (1809+) or **Windows 11**
- **winget** (Windows Package Manager) — included by default on recent Windows builds
- **Administrator privileges** — required for software installation

## Quick Start

```powershell
# Clone the repo, then run:
.\cs-cli.ps1
```

Or double-click `cs-cli.bat` to launch the interactive menu.

## Available Software

| # | Software                    | Shorthand    | Winget Package ID                   |
|---|-----------------------------|--------------|--------------------------------------|
| 1 | Java 11 (Temurin JDK)       | `java11`     | `EclipseAdoptium.Temurin.11.JDK`    |
| 2 | Java 17 (Temurin JDK)       | `java17`     | `EclipseAdoptium.Temurin.17.JDK`    |
| 3 | Java 21 (Temurin JDK)       | `java21`     | `EclipseAdoptium.Temurin.21.JDK`    |
| 4 | Notepad++                   | `notepadpp`  | `Notepad++.Notepad++`               |

## Usage

### Interactive Menu

Simply run the script without any parameters:

```powershell
.\cs-cli.ps1
```

You'll see a numbered menu. Enter comma-separated numbers (e.g. `1,2,4`) or type `all` to install everything.

### Command-Line Parameters

```powershell
# Show the software catalog
.\cs-cli.ps1 -List

# Install everything without prompts
.\cs-cli.ps1 -InstallAll

# Install specific software by shorthand name
.\cs-cli.ps1 -Install "java17,notepadpp"

# Fully automated silent install (no colored output, no prompts)
.\cs-cli.ps1 -InstallAll -Silent
```

### Using the Batch Wrapper

The `.bat` wrapper handles PowerShell's execution policy automatically:

```cmd
cs-cli.bat -InstallAll
```

## Execution Policy

If you see an execution policy error, you can bypass it per session:

```powershell
powershell -ExecutionPolicy Bypass -File .\cs-cli.ps1
```

Or use the included `cs-cli.bat` which handles this automatically.

## Extending the Catalog

To add more software, edit `cs-cli.ps1` and add a new entry to the `$SoftwareCatalog` array:

```powershell
[PSCustomObject]@{
    Name        = "Your Software"
    Shorthand   = "yoursoft"
    PackageId   = "Publisher.PackageName"
    Description = "Brief description"
}
```

## Notes

- Multiple Java versions can be installed side-by-side without conflicts
- Already-installed packages are detected and skipped by winget
- Admin elevation happens automatically when you run without admin rights 