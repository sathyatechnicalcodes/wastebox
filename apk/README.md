# Release APKs (`apk/`)

Copy the compiled release APK into this folder after building with Flutter locally or downloading it from GitHub Actions.

## Option 1: Download Built APK from GitHub Actions (No Local Install Required)

This repository includes `.github/workflows/build-apk.yml` which builds `wastebox-release.apk` automatically on every push to `Source-Code/` (or manually):

1. Open **https://github.com/sathyatechnicalcodes/wastebox/actions**.
2. Click **Build WasteBox Android APK** → select the latest green run (or click **Run workflow** to pass a custom HTTPS `api_base_url`).
3. Scroll to **Artifacts** and download **`wastebox-release-apk`**.
4. Unzip it and install **`wastebox-release.apk`** on your Android phone or emulator.

## Option 2: Build & Run Locally on Android Emulator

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
