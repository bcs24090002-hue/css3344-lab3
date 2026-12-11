# StyleTS - CSS3344 Lab 04

Flutter Android fashion wardrobe app built with Flutter 3.50.3 / Dart 3.14.3.

## Features
- Email signup/login with salted, iterated SHA-256 password hashes.
- Seven selectable aesthetics and a per-user outfit wardrobe.
- Camera capture with permission/error handling and lifecycle cleanup.
- SQLite storage with parameterized queries; outfit photos are saved as JPEG BLOBs.
- Light/dark mode preference stored with Android Keystore-backed secure storage.
- Android minimum SDK 24.

## Run and verify
```sh
flutter pub get
flutter run
flutter analyze
flutter test -j 1 -r expanded
flutter build apk --release
```

The installable Release APK is `build/app/outputs/flutter-apk/app-release.apk`.
