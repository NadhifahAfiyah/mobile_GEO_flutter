<!-- Auto-generated guidance for AI coding agents working on this repo. -->
# Copilot / AI Agent Instructions — geo_catatan

Short summary
- This is a small Flutter mapping app. Main UI is in `lib/main.dart` (single `MapScreen` StatefulWidget). Data model is `lib/catatan_model.dart` (a simple `CatatanModel` wrapping `LatLng`, `note`, `address`).

Big picture
- Single-screen Flutter app that uses `flutter_map` for map UI and `geolocator`/`geocoding` for location/address functionality.
- UI state (saved notes) is kept in memory inside `MapScreen`'s `_MapScreenState` (`_savedNotes`) — no persistence currently.
- Map control is via `MapController` from `flutter_map` and coordinates use `latlong2.LatLng`.

Key files to read first
- `lib/main.dart` — primary UI and location logic (note: currently contains an unfinished `_findMyLocation` function; inspect before changing behavior).
- `lib/catatan_model.dart` — model shape used across the app.
- `pubspec.yaml` — external dependencies: `geolocator`, `geocoding`, `flutter_map`, `latlong2`.
- `test/widget_test.dart` — default scaffold test (still references the sample counter app and may be outdated).

Project-specific patterns & caveats
- Bilingual comments: some inline comments are in Indonesian (e.g., "Fungsi untuk mendapatkan lokasi saat ini"). Keep localization/context in mind when editing comments and UI.
- The app currently keeps notes in-memory (`List<CatatanModel> _savedNotes`). If you add persistence, follow existing model (`CatatanModel`) and update state management inside `MapScreen`.
- `main.dart` uses `flutter_map` + `MapController`. Typical edits will involve adding `Marker` entries and updating the `MapController` when the user saves a note.
- Geolocation flow: permission checks use `Geolocator.isLocationServiceEnabled()` and `Geolocator.checkPermission()` / `requestPermission()`. Keep permission flows consistent across platforms.

Build / test / debug workflow (practical commands)
- Install deps: `flutter pub get` (already used in this workspace).
- Run on connected device or emulator: `flutter run` or `flutter run -d <device-id>`.
- Run Windows desktop: `flutter run -d windows` (project includes `windows/` runner).
- Run tests: `flutter test` (note: update `test/widget_test.dart` if you change app entrypoints or UI text).
- Static analysis: `flutter analyze`.
- Build release APK: `flutter build apk` / iOS: open `ios/Runner.xcworkspace` in Xcode and build, or `flutter build ios` (macOS required).

Integration points & external dependencies
- Mapping: `flutter_map` (check how `MapController` and `MarkerLayer` are used in `lib/main.dart`).
- Geolocation: `geolocator` (permissions + position), `geocoding` (reverse geocoding to get addresses).
- Coordinate type: `latlong2.LatLng` (used in `CatatanModel`).

Tests and CI notes
- The existing `test/widget_test.dart` targets the default Flutter counter app and does not reflect mapping UI. When changing `MyApp` behavior, update tests or replace them with mapping-relevant widget tests.

Style & conventions
- Keep UI logic inside `MapScreen` until refactoring; small repo — prefer minimal, readable changes.
- Naming: model and variables use Indonesian words in places (`CatatanModel`, comment text). Use consistent naming when adding new symbols.

When editing
- Before adding features that change app entrypoints, run `flutter analyze` and `flutter test` locally.
- If you add persistence, prefer lightweight solutions first (e.g., `shared_preferences` for simple lists, `sqflite`/`drift` for structured data). Update `pubspec.yaml` and run `flutter pub get`.
- If you modify location permission flows, test on device (emulators may differ for GPS permissions).

Examples to reference in this repo
- Use `CatatanModel` in `lib/catatan_model.dart` as canonical data shape for saved notes.
- Inspect the `_findMyLocation` stub in `lib/main.dart` for how the author intended to check permissions and obtain `Position`.

If you are unsure
- Run the app (`flutter run`) to see runtime behavior — the codebase is small and visual verification is fast.
- Ask for clarification and point to the exact file(s) you plan to change.

Please review these instructions and tell me if you'd like more examples (e.g., a sample marker save flow, or a suggested test to replace the default counter test).
