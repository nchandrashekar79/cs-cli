# cli

A PowerShell CLI tool (`cli`) to install pre-listed developer software in one go using the Windows Package Manager (**winget**).

## Prerequisites

- **Windows 10** (1809+) or **Windows 11**
- **winget** (Windows Package Manager) — included by default on recent Windows builds
- **Administrator privileges** — required for software installation

## Quick Start

```powershell
# Clone the repo, then run:
cli
```

Or double-click `cli.bat` to launch the interactive menu.

## Available Software

| # | Software                    | Shorthand    | Winget Package ID                      |
|---|-----------------------------|--------------|-----------------------------------------|
| 1 | Java 8 (Temurin JDK)        | `java8`      | `EclipseAdoptium.Temurin.8.JDK`        |
| 2 | Java 11 (Temurin JDK)       | `java11`     | `EclipseAdoptium.Temurin.11.JDK`       |
| 3 | Java 17 (Temurin JDK)       | `java17`     | `EclipseAdoptium.Temurin.17.JDK`       |
| 4 | Java 21 (Temurin JDK)       | `java21`     | `EclipseAdoptium.Temurin.21.JDK`       |
| 5 | Java 25 (Temurin JDK)       | `java25`     | `EclipseAdoptium.Temurin.25.JDK`       |
| 6 | Go                          | `go`         | `GoLang.Go`                            |
| 7 | Groovy 5                    | `groovy`     | `Apache.Groovy.5`                      |
| 8 | Node.js                     | `nodejs`     | `OpenJS.NodeJS`                        |
| 9 | Python 3.14                 | `python`     | `Python.Python.3.14`                   |
|10 | 7-Zip                       | `7zip`       | `7zip.7zip`                            |
|11 | Bruno                       | `bruno`      | `Bruno.Bruno`                          |
|12 | cURL                        | `curl`       | `cURL.cURL`                            |
|13 | Git                         | `git`        | `Git.Git`                              |
|14 | IntelliJ IDEA Community     | `intellij`   | `JetBrains.IntelliJIDEA.Community`     |
|15 | Notepad++                   | `notepadpp`  | `Notepad++.Notepad++`                  |
|16 | Visual Studio Code          | `vscode`     | `Microsoft.VisualStudioCode`           |

## Usage

### Interactive Menu

Simply run the command without any arguments:

```powershell
cli
```

You'll see a numbered menu. Enter comma-separated numbers (e.g. `1,2,4`) or type `all` to install everything.

### Subcommands

The CLI uses a subcommand interface under the `tool` command:

#### `cli tool list`

Show the software installation catalog:

```powershell
cli tool list
```

#### `cli tool install`

Install software — interactive menu, specific packages, or all:

```powershell
# Interactive menu (same as plain 'cli')
cli tool install

# Install everything without prompts
cli tool install --all

# Install specific software by shorthand name
cli tool install java17,notepadpp

# Fully automated silent install (no colored output, no prompts)
cli tool install --all --silent

# Silent install of specific packages
cli tool install --silent java11,notepadpp
```

#### `cli tool uninstall`

Uninstall software — specific packages or all:

```powershell
# Uninstall a single package by shorthand
cli tool uninstall nodejs

# Uninstall multiple packages
cli tool uninstall java17,notepadpp

# Uninstall everything
cli tool uninstall --all

# Fully automated silent uninstall
cli tool uninstall --all --silent

# Silent uninstall of specific packages
cli tool uninstall --silent java11,notepadpp
```

### Using the Batch Wrapper

The `.bat` wrapper handles PowerShell's execution policy automatically:

```cmd
cli.bat tool list
cli.bat tool install --all
```

## Execution Policy

If you see an execution policy error, you can bypass it per session:

```powershell
powershell -ExecutionPolicy Bypass -File .\cli.ps1 tool list
```

Or use the included `cli.bat` which handles this automatically.

## Extending the Catalog

To add more software, edit `cli.ps1` and add a new entry to the `$SoftwareCatalog` array:

```powershell
[PSCustomObject]@{
    Name        = "Your Software"
    Shorthand   = "yoursoft"
    PackageId   = "Publisher.PackageName"
    Description = "Brief description"
}
```

## Windows Installer

You can build a standalone `.exe` installer for cli using **Inno Setup**.

### Prerequisites

```cmd
winget install "Inno Setup"
```

Or download from [jrsoftware.org](https://jrsoftware.org/isdl.php).

### Build

```powershell
# From the installer directory:
cd installer
.\build-installer.ps1
```

Or with automatic dependency install:

```powershell
.\build-installer.ps1 -AutoInstall
```

The compiled installer (`cli-1.0.0-setup.exe`) will be created in the `installer\` folder. Run it to:

- Install cli to `%ProgramFiles%\cli`
- Add cli to the system **PATH** (so `cli` is available everywhere)
- Register an **uninstaller** in Add/Remove Programs
- Show usage after installation (optional)

### Install for All Users

Run the `.exe` as Administrator (it will prompt automatically). After installation, open a **new** terminal and run:

```cmd
cli tool list
```

> **Note:** Changes to PATH take effect in new terminal sessions only.

## Notes

- Multiple Java versions can be installed side-by-side without conflicts
- Already-installed packages are detected and skipped by winget
- Admin elevation happens automatically when you run without admin rights 