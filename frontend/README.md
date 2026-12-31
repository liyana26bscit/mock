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
calculator, history, and guide. Selecting a topic opens a category-specific
preliminary eligibility self-check with document suggestions and preparation
guidance. The checklist progress is local to the screen; items marked required
are required only for this preparation checklist, not official agency rules.
The four-stage guide shows overall progress and can locally track external
submission and reference-saving steps. Continuing opens the local-only sample
form with that category preselected.
Password-reset links open the
Flutter Web app with a one-time token in the URL fragment; configure the
backend's `RESOLVEA_PASSWORD_RESET_URL` to the frontend base URL.

The personalized Dashboard shows clearly labeled sample grievance data. Its
complaint form validates category, subject, description, and department; its
submission, tracking, and history actions are local-only demonstrations and do
not send or persist real grievance records. Tracking looks up demo reference
numbers and shows current status, submission date, and sample progress updates.
Attachments are limited to five
PDF/JPG/PNG files at 5 MB each, checked by extension and file signature, and
previewed in memory; no file content or path is uploaded. These client-side
checks are not a substitute for server-side validation in a production upload
service. PDF previews use `pdfrx`; Windows desktop builds may require Developer
Mode. Category descriptions, eligibility self-checks, document checklists, and
the preselected form are demonstration flows, not agency services or official
eligibility rulings. Answers, checklist progress, and guide progress stay in
the screen and are not sent or saved.

