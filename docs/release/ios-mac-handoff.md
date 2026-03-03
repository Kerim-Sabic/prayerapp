# iPhone Mac Handoff

This repo is prepared for iPhone builds, but the actual build must happen on macOS with Xcode.

## On the Mac

1. Install Xcode from the App Store.
2. Install CocoaPods:

```bash
sudo gem install cocoapods
```

3. Install Flutter and confirm:

```bash
flutter doctor -v
```

4. Copy the full project to the Mac.

## Open and sign

1. From the project root run:

```bash
flutter pub get
cd ios
pod install
open Runner.xcworkspace
```

2. In Xcode select the `Runner` target.
3. Set a valid Apple Developer Team.
4. If required, change the bundle identifier from `com.kerim.manarah` to your own unique identifier.

## Run on iPhone

1. Connect the iPhone by cable.
2. Enable Developer Mode on the phone if iOS prompts for it.
3. Trust the Mac on the device.
4. Back in the project root run:

```bash
flutter devices
flutter run -d <iphone-device-id>
```

## What to validate on the iPhone

- splash transition quality
- prayer reminder permission flow
- location permission flow
- live Qibla compass behavior
- Quran playback and mini-player controls

## Archive later if needed

For local install, `flutter run` or Xcode device run is enough. TestFlight and App Store submission are out of scope for this phase.
