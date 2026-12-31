# RESOLVEA frontend

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
flutter pub get
flutter run -d chrome --web-port=8080
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000 # Android emulator
flutter build apk --release
```

Dependencies are declared in `pubspec.yaml`. Run `flutter pub get` after changing
dependencies to refresh `pubspec.lock`. The API address can be overridden with
`--dart-define=API_BASE_URL=...`; use HTTPS for a deployed API.

