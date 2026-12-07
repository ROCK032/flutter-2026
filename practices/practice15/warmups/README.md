# Three live-coding warm-ups

These are **reference implementations prepared with Codex**, not the student's timed attempts. Each folder is an independent Flutter app generated with `flutter create --empty --platforms=android`.

| Folder | Exercise | Main files |
| --- | --- | --- |
| [counter](counter/) | ChangeNotifier above MaterialApp; two screens change the same count | `lib/counter_app.dart` |
| [repository_states](repository_states/) | Injected fake, loading/error/empty/data, failure on demand, Retry | `lib/items_model.dart`, `lib/items_app.dart` |
| [form](form/) | Two fields, validators, stable controllers, dispose and plain-function tests | `lib/form_app.dart`, `lib/validation.dart` |

From an exercise folder:

```sh
flutter pub get
flutter run
flutter test
```

The repository exercise has `data`, `empty` and `error` controls. Retry uses the selected mode, so it continues to fail until you select another mode.

## Independent attempt

1. Create a new empty Flutter app in a separate attempt folder.
2. Start a 20-minute timer; spend the first two minutes saying the plan aloud.
3. Write, narrate and run after each small change.
4. At 20 minutes, stop and commit the actual result, even if incomplete.
5. Record the commit, working behavior, blocking point and minute-18 explanation in [NOTES](../NOTES.md#practice-15-interview-day).
6. Compare with the reference after stopping.
7. Repeat exercise 2 at least two days later without looking at either implementation.

Do not describe copied reference code as an independent live-coding result.
