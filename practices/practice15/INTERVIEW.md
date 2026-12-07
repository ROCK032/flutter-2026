# Users: interview preparation

## Status

This is a **provisional bank** based on the practice brief and the actual Users source. The complete lecture bank was unavailable; only the numbering and topics of questions 10 and 14 are confirmed.

Each answer has three sentences: definition, where it appears in this project, and a deeper detail. Rewrite unfamiliar wording in your own words before rehearsing.

No timed rehearsal is recorded. Add ★ to a heading only after an actual answer takes over 40 seconds or starts vaguely.

## Twenty questions

### 1. What is a widget?

A widget is an immutable description of part of the user interface.
In `lib/features/users/widgets/user_tile.dart`, UserTile describes a user's row and its navigation action.
Flutter can replace widget configurations while retaining matching elements, so rebuilding does not automatically recreate all state.

### 2. StatelessWidget or StatefulWidget?

A StatelessWidget has no separate mutable State object, while a StatefulWidget can retain one across rebuilds.
In `lib/features/auth/login_screen.dart`, LoginScreen keeps controllers and a submitting flag in its State.
A StatelessWidget can still rebuild when a dependency changes, as UsersScreen does when its Provider model notifies listeners.

### 3. What are initState and dispose for?

These lifecycle methods initialize resources once and release resources owned by a State object.
In `lib/features/profile/profile_screen.dart`, initState starts loading the avatar, while `lib/features/auth/login_screen.dart` disposes text controllers.
An asynchronous callback still needs a mounted check before using a widget's context after disposal.

### 4. What belongs in build?

Build describes the UI from the current inputs and state.
In `lib/features/users/users_screen.dart`, build reads the model and chooses loading, error, empty or list content.
Starting network work in build can repeat requests on unrelated rebuilds, so the initial load starts in the provider factory in `lib/main.dart`.

### 5. What is final versus const?

Final permits assignment once, while const requires a compile-time constant value.
In `lib/features/users/user.dart`, User has final fields and a const constructor, but a User parsed from JSON is created at runtime.
A final reference can still point to a mutable list, so final alone does not make a collection immutable.

### 6. How do layout constraints work?

Parents send constraints down, children choose a permitted size, and parents position those children.
In `lib/features/users/users_screen.dart`, Expanded gives the list a bounded share of the Column's height.
A vertical scrollable inside a Column needs a height constraint to avoid receiving unbounded height.

### 7. Why use a list builder?

A builder creates child widgets as needed for the scrolling viewport and its nearby cache.
In `lib/features/users/users_screen.dart`, ListView.separated builds UserTile rows and separators by index.
This avoids eagerly creating every row widget, but it does not paginate the repository's data.

### 8. How does navigation pass data?

Navigator manages a stack of routes, and routes can receive typed constructor arguments.
In `lib/features/users/widgets/user_tile.dart`, tapping a row pushes UserDetailScreen with the selected User.
Passing that object avoids another request, although the detail screen then displays a snapshot of the data.

### 9. When do you use setState or ChangeNotifier?

SetState updates local widget state, while ChangeNotifier exposes changes to listening parts of the tree.
In `lib/features/auth/login_screen.dart` the submitting flag is local, while `lib/features/users/users_model.dart` owns shared list-loading state.
The model accepts a repository and contains no BuildContext, so its behavior can be tested without building a screen.

### 10. What are watch, read and select?

Watch subscribes to a provider, read obtains it without subscribing, and select subscribes to a selected value.
In `lib/features/users/users_screen.dart`, watch observes UsersModel and select observes the city, while `lib/features/users/new_user_screen.dart` uses read in the save action.
Select compares selected results, so returning a mutable collection changed in place can hide updates; the city selection here returns an immutable nullable String.

### 11. What do Future, async and await mean?

A Future represents a later value or error, async permits a function to produce a Future, and await suspends that function until completion.
In `lib/features/users/users_model.dart`, load awaits the repository and then updates the UI state.
Awaiting I/O lets the event loop do other work, but does not move CPU-heavy synchronous work to another isolate.

### 12. Why give async work a stable lifetime?

An operation should start at the lifecycle boundary that owns it rather than whenever a widget rebuilds.
In `lib/main.dart`, the provider factory starts UsersModel loading, while `lib/features/profile/profile_screen.dart` starts avatar loading from initState.
Unawaited marks an intentionally unawaited Future, but does not catch its errors or cancel it.

### 13. How does this REST client make a request?

A REST client sends an HTTP request to a resource and interprets its status and response body.
In `lib/core/api/api_client.dart`, get uses Uri.https, an injected http Client, headers and JSON decoding.
Its ten-second Future timeout limits waiting but does not itself guarantee cancellation of the underlying request.

### 14. Why can JSON int versus double fail?

Decoded JSON numbers can be int or double, so casting a number directly to double can fail for an int.
In `lib/features/users/user.dart`, Geo actually expects coordinate strings and calls double.parse, and `test/features/users/user_test.dart` checks rejection of numeric latitude.
If the API contract allows both numeric forms, use `(value as num).toDouble()`; that conversion would still be wrong for this string-based contract.

### 15. Why parse JSON into models?

Parsing turns untyped boundary data into objects with fields the application can use consistently.
In `lib/features/users/user.dart`, User delegates nested address and coordinate parsing to Address and Geo.
In `lib/features/users/user_repository.dart`, parsing TypeError and FormatException become BadResponseException so malformed data follows the app's typed error path.

### 16. How do you handle different failures?

Typed exceptions represent failures that need different messages or recovery actions.
In `lib/core/api/api_exception.dart`, a sealed hierarchy describes failures, and `lib/features/users/widgets/users_error_view.dart` switches over them.
The repository uses cache only for NoConnectionException, so a server or parsing failure is not silently presented as offline success.

### 17. What is a repository and why inject it?

A repository defines the data operations the app needs without requiring a particular transport.
In `lib/features/users/users_model.dart`, UsersModel receives UserRepository through its constructor, and `lib/main.dart` chooses HTTP or fake.
Tests can control success and failure without a real network, while the model does not know which implementation it received.

### 18. How do the storage options differ?

Preferences store small settings, secure storage stores sensitive values using platform facilities, and a file cache stores data for later reuse.
In this app, `lib/features/settings/settings_model.dart` saves settings, `lib/core/storage/secure_store.dart` stores the demo token, and `lib/features/users/users_cache.dart` saves users.
The cache is separated by API host, but lacks expiry and corrupted-file recovery; storing a demo token securely also does not make sign-in server authentication.

### 19. What are unit and widget tests?

A unit test checks a small behavior, while a widget test builds Flutter UI and drives interactions in a test environment.
In `test/features/users/users_model_test.dart` tests check repository results, and `test/features/users/users_screen_test.dart` taps Retry and checks loading.
These tests do not establish Android signing or native-plugin behavior, so release validation also needs real-device checks.

### 20. What makes an Android release defensible?

A release is a versioned build signed with a key Android uses to verify its publisher.
In `pubspec.yaml` the version is `1.0.1+2`, `android/app/build.gradle.kts` reads signing properties, and `lib/core/env.dart` owns compile-time configuration.
Keystores and passwords stay outside Git, and dart-define values are embedded configuration rather than safe secret storage.

## Three stories

### A bug in five beats

**Real case investigated with Codex during Practice 15 preparation.** Three new regression cases failed before the fix and passed after it; no remembered personal history is invented.

1. **Symptom:** a delayed repository result caused “A UsersModel was used after being disposed.”
2. **Hypothesis ruled out:** error-specific handling; the error case was tested first, but successful loading and creation failed too.
3. **What found it:** a delayed fake and the stack trace exposed notifyListeners after disposal, without real networking.
4. **Fix:** add a model-owned disposal guard, ignore late results and avoid notifying after disposal.
5. **Habit:** test both successful and failed asynchronous completion after the owner's lifetime ends.

Code: `lib/features/users/users_model.dart` and `test/features/users/users_model_test.dart`; the [investigation](docs/bug-investigation.md) records the reproduction and the fix's limits.

**Speaking draft:** “During Practice 15 preparation, we reproduced a lifetime bug in UsersModel with a delayed fake. We first tested the error path, but successful loading failed too, so the failure did not depend on the network result. The stack pointed to notifyListeners after disposal, and createUser had the same problem. We added a model-owned disposal guard and three regression cases. My takeaway is to test what happens when asynchronous work outlives its owner.”

### A design decision

**Speaking draft to restate in your own words:** “I gave UsersModel a UserRepository in its constructor. The alternative was to call HTTP directly from the screen or construct the client inside the model. That would tie the UI to networking and make offline demonstrations and failure tests harder. In `lib/main.dart` I can choose HTTP or fake without changing the screen. The interface costs a little extra code, but gives the same UI deterministic test and demo data.”

Code: `lib/features/users/user_repository.dart`, `lib/features/users/fake_user_repository.dart` and `test/features/users/users_model_test.dart`.

### One thing I would change

**Speaking draft:** “I would make the offline cache recover safely from a corrupted file and show how old cached data is. In `lib/features/users/users_cache.dart`, the saved JSON is parsed directly and has no timestamp. If a stored file is malformed, a network failure can be followed by a second parsing failure instead of a useful empty or error state. I would test that case first, then add an explicit recovery policy and a saved-at timestamp. This would improve offline behavior rather than just make the code look cleaner.”

Code: `lib/features/users/users_cache.dart` and `lib/features/users/user_repository.dart`.

## Individual rehearsal to record

- Draw ten question numbers at random and answer aloud without reading; under 40 seconds each.
- Ask questions 10 and 14 without reading first.
- Record five answers, listen, and write two observations in NOTES.
- Record one story in your own words in under 90 seconds, then listen once and note a correction.
- Add stars based on actual slow or vague answers.
