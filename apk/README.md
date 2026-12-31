# apk/

Release APKs are copied here after a build. Generated artifacts — do not edit by hand.

```powershell
cd ..\frontend
flutter build apk --release
Copy-Item ..\frontend\build\app\outputs\flutter-apk\app-release.apk .\resolvea-1.0.0.apk
```

Install on a connected phone with `adb install -r <file>.apk`, or with
`flutter install` from `frontend/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
