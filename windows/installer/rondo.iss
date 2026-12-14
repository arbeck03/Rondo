; Inno Setup script for the Rondo Windows installer (Inno Setup 6.3 or newer).
;
; CI compiles it with:
;   ISCC /DMyAppVersion=1.2.0 /DAppSourceDir=<build> /DAppOutputDir=<out> rondo.iss
; With no /D arguments it packs build\windows\x64\runner\Release.

#define MyAppName "Rondo"
#define MyAppPublisher "arbeck03"
#define MyAppURL "https://github.com/arbeck03/Rondo"
#define MyAppExeName "rondo.exe"
; Must match SetCurrentProcessExplicitAppUserModelID in windows/runner/main.cpp:
; the media flyout finds the app's name and icon through the shortcut that
; carries it. Never change it (it resets taskbar pins).
#define MyAppUserModelID "org.arbeck03.rondo"

#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif
; VersionInfoVersion takes only x.y.z[.w], so a pre-release suffix is cut off
; there; AppVersion keeps the full string.
#define NumericVersion MyAppVersion
#if Pos("-", NumericVersion) > 0
  #define NumericVersion Copy(NumericVersion, 1, Pos("-", NumericVersion) - 1)
#endif

#ifndef AppSourceDir
  #define AppSourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef AppOutputDir
  #define AppOutputDir "..\..\build\windows\installer"
#endif

[Setup]
; Constant across versions, so installs upgrade in place.
AppId={{6F0B8C9E-2D47-4C1B-9A63-0E5D7B8A41F2}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
VersionInfoVersion={#NumericVersion}

DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
LicenseFile=..\..\LICENSE

; Per-user by default: no UAC prompt for an unsigned installer. A
; machine-wide install can still be picked in the dialog.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

OutputDir={#AppOutputDir}
OutputBaseFilename=Rondo-Setup-x64
SetupIconFile=..\runner\resources\app_icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
; Rondo may be running in the tray during an upgrade.
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#AppSourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; AppUserModelID: "{#MyAppUserModelID}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon; AppUserModelID: "{#MyAppUserModelID}"

[Registry]
; Launch at login writes this value; take it away with the app.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "Rondo"; Flags: uninsdeletevalue dontcreatekey

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
