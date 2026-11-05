# CSS3344 Lab 03 - Rajang River Cruise

A Flutter booking and destination details screen for the Rajang River Cruise in Sibu, built with a Model-View-ViewModel architecture.

## Architecture

- `lib/models/cruise_destination.dart` contains the destination data model.
- `lib/viewmodels/cruise_booking_viewmodel.dart` owns booking selections, rating count, and theme state through `ChangeNotifier`.
- `lib/views/cruise_booking_screen.dart` assembles the responsive page.
- `lib/views/widgets/` contains the image, title/rating, action bar, description, and booking controls.

The screen uses a scrolling portrait layout and a side-by-side landscape layout. The included Rajang River banner is bundled locally in `assets/images/rajang_river.png`.

## Run

```powershell
flutter pub get
flutter run
```

## Build Android APK

```powershell
flutter build apk --debug
```
