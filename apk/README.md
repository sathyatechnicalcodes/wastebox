# Release APKs (`apk/`)

Copy the compiled release APK into this folder after building with Flutter on a machine that has the **Flutter SDK** and **Android SDK** installed.

## Build & Run on Android Emulator

```powershell
# 1. Verify Flutter & Android toolchain
flutter doctor

# 2. List and launch an Android emulator
flutter emulators
flutter emulators --launch <emulator_id>

# 3. Install packages, analyze, test, and run on the emulator
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api

# 4. Generate a release APK and copy it here
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\wastebox-release.apk -Force
```

> Use `--dart-define=API_BASE_URL=https://your-api.example.com/api` when targeting a deployed HTTPS backend.
