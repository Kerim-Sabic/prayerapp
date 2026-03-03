# Manarah

Privacy-first Muslim prayer app built with Flutter for prayer, Quran, Qibla, reminders, and companion tools.

## Core experience

- adaptive 5-destination shell: `Today`, `Qibla`, `Quran`, `Companion`, `Settings`
- local prayer-time calculation with multiple methods, madhab selection, and high-latitude handling
- live phone Qibla compass with static-bearing fallback on unsupported targets
- page-based Quran journey with streaks, khatma pacing, search, and a sticky mini-player
- Companion hub with Adhkar, Tasbih, Khatma planning, and fasting basics
- local prayer reminders with per-prayer offsets and snooze actions
- staged location resolution with fresh-device, cached-device, and preset-city fallback modes

## Local run

```powershell
flutter pub get
flutter run
```

## Web on this Windows machine

Flutter currently detects `Edge`, not `Chrome`, on this machine.

Use the helper script:

```powershell
.\run-web.bat
```

Useful variants:

```powershell
.\run-web.bat -List
.\run-web.bat -Device edge
.\run-web.bat -Port 4200
.\run-web.bat -Release
```

## Verification

```powershell
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

## Native install and release

Windows native installer:
[docs/release/windows.md](c:/Users/kerim/prayerapp/docs/release/windows.md)

Android signed release:
[docs/release/android.md](c:/Users/kerim/prayerapp/docs/release/android.md)

iPhone Mac/Xcode handoff:
[docs/release/ios-mac-handoff.md](c:/Users/kerim/prayerapp/docs/release/ios-mac-handoff.md)

## Packaging scripts

Windows prerequisite check:

```powershell
.\tool\check_windows_prereqs.ps1
```

Windows installer build:

```powershell
.\tool\build_windows_installer.ps1
```

Android release build:

```powershell
.\tool\build_android_release.ps1
```

## Current platform notes

- Windows native notifications stay enabled, but native builds require the Visual Studio ATL/MFC component because `flutter_local_notifications_windows` depends on `atlbase.h`.
- Android release builds require `android/key.properties`, Android SDK `cmdline-tools`, and accepted SDK licenses.
- iPhone builds require macOS and Xcode. This repo is prepared for that handoff, but the artifact cannot be produced from Windows.
