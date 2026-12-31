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

Login sessions are held in memory only and are discarded when the app restarts.
The Categories page requires an active session and provides searchable Education,
Banking, Electricity, Transport, and Consumer grievance topics alongside the
calculator, history, and guide. Selecting a topic opens the local-only sample
submission form with that category preselected. Password-reset links open the
Flutter Web app with a one-time token in the URL fragment; configure the
backend's `RESOLVEA_PASSWORD_RESET_URL` to the frontend base URL.

The personalized Dashboard shows clearly labeled sample grievance data. Its
submission, tracking, and history actions are local-only demonstrations and do
not send or persist real grievance records. Category descriptions and the
preselected form are also demonstration flows, not a connection to an agency.

