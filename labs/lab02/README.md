# Reading Tracker

A reader can find a book, save it to a personal shelf, and track how many pages they have read. The app has a catalogue, a shelf with create/edit/delete, and account settings.

## Screens

These images were captured from the running Flutter demo with fake repositories.

- [Catalogue](docs/screenshot_catalogue.png)
- [Book details](docs/screenshot_book.png)
- [Reading shelf](docs/screenshot_shelf.png)
- [Settings](docs/screenshot_settings.png)

## Offline defence

```powershell
flutter pub get
flutter run --dart-define-from-file=env/demo.json
```

Sign in with any valid email and a password of at least eight characters. Search for “Hobbit”, open the book, add it to the shelf, enter a page goal, then edit or remove it in **My shelf**. Tap the chart icon in My shelf to see totals by reading status and pages read. The demo shelf lives in memory. The sign-in session, theme, catalogue preference and profile photo use device storage.

## Live APIs

The catalogue reads [Open Library Search](https://openlibrary.org/dev/docs/api/search). The shelf uses a JSON Server resource at `/shelf`. The Open Library request includes a contact identifier when you supply `OPEN_LIBRARY_CONTACT`.

```powershell
Copy-Item backend/db.seed.json backend/db.json
npx --yes json-server@1.0.0-beta.15 backend/db.json
```

In another terminal, run the app on the Android emulator.

```powershell
flutter run --dart-define=SHELF_URL=http://10.0.2.2:3000
```

Use a private test database for development and demo data. The app uses simulated sign-in. A local HTTP shelf URL works only in debug. For a live release, set `SHELF_URL` to your HTTPS mock resource's base URL in your own ignored copy of `env/prod.json`. The browser link on the book detail screen opens Open Library.

The Postman collection in `docs/` includes catalogue search and the full shelf CRUD sequence. Run Create before the individual read, edit, and delete requests so it can store the returned ID.

## Architecture

1. Screens render loading, empty, error and data, then send user actions to ChangeNotifier models.
2. Models use repository interfaces.
3. The catalogue repository parses Open Library and saves the last successful search to a file.
4. The shelf repository uses JSON Server or a deterministic fake. The shelf model joins entries and catalogue books by work ID.
5. ApiClient owns HTTP and exception mapping. Only authenticated requests attach the secure token.

## Verification

21 unit and widget tests passed in the Flutter test engine.

```powershell
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
bash tool/check_layers.sh
```

## Android release

Create a private Android keystore and put its alias, passwords and path into the ignored file `android/key.properties`. Use these property names: `keyAlias`, `keyPassword`, `storeFile`, `storePassword`. Use forward slashes in the absolute Windows path.

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/1.1.0 --dart-define-from-file=env/demo.json
```

Install the APK for your phone's architecture, then check About and save the screenshots and recording. Archive the versioned symbols privately. See [release checklist](docs/release-checklist.md), [decisions](docs/decisions.md), and [team](TEAM.md).
