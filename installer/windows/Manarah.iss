#define MyAppName "Manarah"
#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#ifndef MyBuildDir
  #define MyBuildDir "..\\..\\dist\\windows\\Manarah"
#endif
#ifndef MyOutputDir
  #define MyOutputDir "..\\..\\dist\\windows"
#endif
#ifndef MyAppIcon
  #define MyAppIcon "..\\..\\windows\\runner\\resources\\app_icon.ico"
#endif

[Setup]
AppId={{C282250B-9412-4F84-BD98-A8E69D72A74A}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=Kerim
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir={#MyOutputDir}
OutputBaseFilename=ManarahSetup-{#MyAppVersion}
SetupIconFile={#MyAppIcon}
UninstallDisplayIcon={app}\Manarah.exe
Compression=lzma
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "{#MyBuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Manarah"; Filename: "{app}\Manarah.exe"
Name: "{autodesktop}\Manarah"; Filename: "{app}\Manarah.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Manarah.exe"; Description: "Launch Manarah"; Flags: nowait postinstall skipifsilent
