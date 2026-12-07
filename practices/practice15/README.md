# Users — a Flutter REST client

A users directory for browsing contacts, viewing profiles and reopening the last successful list when the network is unavailable.

| Users list | No connection and Retry |
| --- | --- |
| <img src="docs/list.png" alt="Users list with demo contacts" width="300"> | <img src="docs/offline.png" alt="No connection state with Retry" width="300"> |

These screenshots show the actual Flutter widgets rendered with deterministic fake data in the Flutter test engine.

## Run it

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
```

Sign in with `demo@example.com` and `practice14`. Sign-in is a **local simulation**; credentials are not authenticated by a server. Fake users work without a network and live in memory. The real API configuration uses JSONPlaceholder, a demonstration API whose create operations are not durable server storage.

**Try it on an Android phone:** [Users 1.0.1 (2), Release v1.0.1](https://github.com/ROCK032/flutter-2026/releases/tag/v1.0.1) — download [the signed ARM64 APK](https://github.com/ROCK032/flutter-2026/releases/download/v1.0.1/app-arm64-v8a-release.apk). Version in `pubspec.yaml`: `1.0.1+2`.

The existing release contains the Practice 14 code and its 10 tests; this Practice 15 source adds the verified lifetime fix and has 13 tests. The APK has not been rebuilt for that change.

For offline cache, load the real users once online, then disable the network and reload. Fake mode demonstrates the list without exercising the file-cache fallback.

## Architecture (five lines)

- `lib/features/<name>/` — screens, ChangeNotifier models and user data operations grouped by feature.
- `lib/core/api/` — ApiClient, HTTPS URIs, a ten-second timeout and sealed ApiException types.
- `UserRepository` is an interface; HTTP and fake implementations are injected into UsersModel.
- Storage: shared_preferences for settings, flutter_secure_storage for the demo token, files for the users cache.
- `flutter test` — 13 unit/widget tests covering JSON models, repository errors, model lifetime, loading and Retry.

## Team

| Area | Owner | Reviewer |
| --- | --- | --- |
| Users, auth, settings, profile, API, storage, tests and Android release | Bassarbek Shynggyskhan ([ROCK032](https://github.com/ROCK032)) | Self-review, individual coursework |

## Decisions

| Choice | Reason | Alternative and cost |
| --- | --- | --- |
| Provider and ChangeNotifier | Share state across screens and test the model separately | Screen-local setState would require passing and synchronizing shared state |
| Inject UserRepository and http Client | Deterministic demo data and network-failure tests | Constructing real networking inside screens couples UI and transport |
| Fall back to cache on a connection failure | Reopen the last successful list without hiding server or schema errors | Falling back on every exception can conceal API failures |
| Cache per API host | Keep development-host data separate | One shared cache can show data from another environment |

Current limitations: sign-in is simulated; there is no server-backed account system, cache expiry or corrupted-file recovery. UsersModel ignores late results after disposal; it does not cancel the underlying request.

## Interview Day

- [Practice 15 guide and remaining real activities](PRACTICE15.md)
- [One-page CV](docs/cv.pdf)
- [Files behind the CV skills](docs/cv-evidence.md)
- [Twenty provisional answers and three interview stories](INTERVIEW.md)
- [Real bug investigation and its regression tests](docs/bug-investigation.md)
- [Notes, reviews and actual-timing worksheets](NOTES.md#practice-15-interview-day)
- [Three independent warm-up applications](warmups/README.md)

The full lecture question bank is missing. Questions 10 and 14 match the topics specified in the practice brief; the remaining numbering must be checked against the lecture.

## Checks and release evidence

```sh
flutter test
bash tool/check_layers.sh
flutter test tool/capture_screenshots.dart --update-goldens
```

[Practice 14 build and device verification](docs/practice14-release.md) preserves the signing, environment, build and phone checks. [GitHub Actions run](https://github.com/ROCK032/flutter-2026/actions/runs/47084180564).

Warm-ups are separate Flutter packages; run their tests and analyzer from their own folders. Reference implementations do not count as the student's independent timed attempts.

Practice 15 is prepared as an individual submission. The guide and notes use solo self-review in place of the brief's peer activities.
