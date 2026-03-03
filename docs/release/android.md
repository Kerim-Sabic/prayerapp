# Android Local Install

## Prerequisites

- Android Studio or an installed Android SDK
- Android SDK `cmdline-tools`
- Accepted Android SDK licenses
- A release keystore

## Keystore setup

Copy the example file:

```powershell
Copy-Item android\key.properties.example android\key.properties
```

Then fill in your real keystore values in `android/key.properties`.

Generate a keystore if you do not have one yet:

```powershell
keytool -genkeypair -v -keystore manarah-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias manarah
```

## Build the release APK

```powershell
.\tool\build_android_release.ps1
```

Optional AAB:

```powershell
.\tool\build_android_release.ps1 -BuildAppBundle
```

Outputs:

- `dist/android/Manarah-release.apk`
- optional `dist/android/Manarah-release.aab`

## Device install

1. Enable Developer options and USB debugging on the Android phone.
2. Connect the device by USB.
3. Run:

```powershell
flutter devices
flutter install -d <device-id>
```

Or sideload the APK manually from `dist/android/Manarah-release.apk`.

## If the release build fails before compilation

Fix the Android toolchain first:

```powershell
flutter doctor -v
flutter doctor --android-licenses
```

If `cmdline-tools` are missing, install them from Android Studio SDK Manager before retrying.
