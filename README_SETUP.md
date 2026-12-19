# SUPER AI Android APK project

This is an early Android prototype with:
- Hindi / English interface toggle
- Text chat demo (local placeholder replies; not connected to a real AI model)
- Speech-to-text and text-to-speech support, depending on Android speech services and permissions

## Build APK with GitHub Actions
1. Upload the contents of this package to the root of your `super-ai` GitHub repository.
2. Ensure `.github/workflows/android-apk.yml` is present. If the mobile upload screen hides `.github`, create the folders and file using GitHub's web editor.
3. Open the repository's **Actions** tab.
4. Select **Build SUPER AI Android APK** and tap **Run workflow** (or wait for the push-triggered build).
5. When the run succeeds, open it and download the `super-ai-android-apk` artifact.
6. Extract the artifact ZIP and install `app-release.apk` on your Android phone.

## Important
This package is not itself an APK. The APK is produced only after the GitHub Actions build succeeds.
Real AI responses require a secure backend and an AI provider API. Never put private API keys inside the Android app.
