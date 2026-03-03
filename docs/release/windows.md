# Windows Native Install

## Prerequisites

- Flutter with Windows desktop enabled
- Visual Studio Build Tools 2022 with C++ desktop tooling
- The ATL/MFC component: `Microsoft.VisualStudio.Component.VC.ATLMFC`
- Inno Setup 6

## Fast preflight

```powershell
.\tool\check_windows_prereqs.ps1
```

If the script reports that `atlbase.h` is missing, open the Visual Studio Installer, modify your Build Tools installation, and add the ATL/MFC C++ component.

## Build the native app and installer

```powershell
.\tool\build_windows_installer.ps1
```

Outputs:

- unpackaged native app folder: `dist/windows/Manarah`
- installer EXE: `dist/windows/ManarahSetup-x.y.z.exe`

## Install and validate

1. Run the generated installer.
2. Launch `Manarah` from Start Menu or Desktop.
3. Validate startup, Quran audio, local reminders, and uninstall flow.

## If Inno Setup is missing

Install it first, then rerun:

```powershell
winget install JRSoftware.InnoSetup
```
