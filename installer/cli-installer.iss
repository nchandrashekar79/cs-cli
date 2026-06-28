; ============================================================
;  cli-installer.iss — Inno Setup script for cli
;  Build: iscc cli-installer.iss
;  Prerequisite: Install Inno Setup via winget:
;    winget install "Inno Setup"
; ============================================================

#define MyAppName "cli"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "cli"
#define MyAppURL "https://github.com/example/cli"
#define MyAppExeName "cli.bat"

[Setup]
AppId={{B8F2C4A1-3D5E-4F7A-9C1B-2D3E4F5A6B7C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
LicenseFile=..\README.md
OutputDir=.
OutputBaseFilename=cli-{#MyAppVersion}-setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
; Require Windows 10 (1809) or later — winget requires it
MinVersion=10.0.17763

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
; Main script files
Source: "..\cli.ps1";     DestDir: "{app}";     Flags: ignoreversion
Source: "..\cli.bat";     DestDir: "{app}";     Flags: ignoreversion
Source: "..\README.md";     DestDir: "{app}";     Flags: ignoreversion isreadme

[Icons]
Name: "{group}\cli (PowerShell)"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall cli";    Filename: "{uninstallexe}"

[Registry]
; Add installation directory to system PATH
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"; \
    ValueType: expandsz; ValueName: "PATH"; \
    ValueData: "{olddata};{app}"; \
    Check: NeedsAddPath(ExpandConstant('{app}'))

[Run]
; Open a terminal after install showing usage
Filename: "powershell.exe"; \
    Parameters: "-NoExit -Command ""Write-Host 'cli installed!' -ForegroundColor Green; Write-Host ''; & '{app}\cli.ps1' --help"""; \
    Flags: postinstall nowait skipifsilent; \
    Description: "Show cli usage"

[UninstallRun]
Filename: "powershell.exe"; \
    Parameters: "-Command ""Write-Host 'cli has been removed from your system.' -ForegroundColor Yellow"""; \
    Flags: runhidden

[Code]

function NeedsAddPath(Param: string): boolean;
var
  OrigPath: string;
begin
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE,
    'SYSTEM\CurrentControlSet\Control\Session Manager\Environment',
    'PATH', OrigPath)
  then begin
    Result := True;
    exit;
  end;
  // Check if the path is already there
  Result := Pos(UpperCase(Param), UpperCase(OrigPath)) = 0;
end;

[CustomMessages]
; English only for now
english.InstallSound = Install software using winget
