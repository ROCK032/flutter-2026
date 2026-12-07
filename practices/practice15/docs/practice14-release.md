# Practice 14 · Users

Bassarbek Shynggyskhan

Android application ID `kz.bassarbek.users`. App version `1.0.1+2`.

## Run

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

The first sign-in uses the local demo form. Enter `demo@example.com` and
`practice14` to reach the users list. In the fake build, the list contains
Ava Stone and Leo Park and works in airplane mode.

```sh
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
```

For staging, Settings → About should show `staging` and `example.invalid`.
The users list should show `No connection`. A debug-only Settings tile allows
testing another HTTPS host. An empty value restores the build host.

## Android signing

Create the upload key outside the project. Keep the password in a password
manager and back up the key to private storage outside this laptop.

```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE\upload-keystore.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

In the ignored `android/key.properties`, enter your own values. Use forward
slashes for the absolute path on Windows.

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:/Users/YOUR_NAME/upload-keystore.jks
```

```sh
git check-ignore android/key.properties upload-keystore.jks
git log --all --diff-filter=A --name-only -- '*.jks' '*.keystore' ':(glob)**/key.properties'
```

## Branding and verification

The source PNGs are in `assets/branding/`. Regenerate the platform resources
after changing the image files.

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
bash tool/check_layers.sh
git grep -n fromEnvironment -- lib
```

Flutter analysis reported no issues. Formatting and the layer check passed,
and all 10 Flutter tests passed in GitHub Actions. Compile-time values for
local, fakes, staging and production were also checked.

[Verification and Android build](https://github.com/ROCK032/flutter-2026/actions/runs/47084180564)

## Release

```sh
flutter build apk --debug
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
keytool -printcert -jarfile build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Archive the arm64 APK and matching `build/symbols/` together in
`releases/1.0.1+2/`. Publish the APK on GitHub Release `v1.0.1`, titled
`Users 1.0.1 (2)`. The AAB is for store distribution.

[Users 1.0.1 (2) release](https://github.com/ROCK032/flutter-2026/releases/tag/v1.0.1)

Download the APK onto an arm64 Android phone and install it from the file.
With Wi-Fi disabled, open the app on mobile data and let the list load once.
Enable airplane mode, force-stop, and reopen the app to check the cached list.
Deny camera access when selecting Take photo, rotate the phone, and check
About for `1.0.1 (2)`, `release`, `prod`, and
`jsonplaceholder.typicode.com`.

On a physical Android phone, the ARM64 release APK was installed from the
file. The users list loaded on mobile data and remained available after the
app restarted in airplane mode. The app continued to work after camera access
was denied and after screen rotation. See the [About screenshot](../screenshot_about_release.png).

## Pre-release checklist

- [x] Application ID and SDKs · `build.gradle.kts`
- [x] App version and build number · `pubspec.yaml`
- [x] Signing exclusions in Git · `.gitignore`
- [x] Upload keystore created and used for signing · certificate in `NOTES.md`. Off-device backup confirmed.
- [x] Local, staging and production configuration and fake repository · `env.dart`
- [x] About screen and licenses · `Settings → About` source
- [x] Display name and adaptive launcher icon · manifest and mipmaps
- [x] Native splash and Android 12 theme · `values-v31/styles.xml`
- [x] Release internet permission · main manifest
- [x] Static analysis, formatting, tests and layer check · Actions log
- [x] Signed obfuscated APK and matching symbols archived · `releases/1.0.1+2/`
- [x] Android App Bundle built and signature verified · `app-release.aab`
- [x] Real-phone installation and smoke tests · [About screenshot](../screenshot_about_release.png)
- [x] GitHub Release with signed APK and AAB · [release screenshot](../screenshot_release_page.png)
