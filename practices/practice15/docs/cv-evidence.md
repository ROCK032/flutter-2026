# CV claims and source evidence

Use this map to open a file and explain the skill before retaining it on the CV. Having the file is evidence of implementation, not proof of interview fluency.

| CV claim | File to open | What to explain |
| --- | --- | --- |
| Flutter, multiple screens | [UsersScreen](../lib/features/users/users_screen.dart), [UserTile](../lib/features/users/widgets/user_tile.dart) | Layout constraints and route arguments |
| Dart and JSON models | [User, Address and Geo](../lib/features/users/user.dart) | Final fields, nested parsing and the string coordinate contract |
| Provider / ChangeNotifier | [main](../lib/main.dart), [UsersModel](../lib/features/users/users_model.dart) | Provider scope, notifications, watch/read/select |
| REST with http | [ApiClient](../lib/core/api/api_client.dart) | URI, headers, timeout, status codes and injected client |
| Repository interfaces and fakes | [interface and HTTP implementation](../lib/features/users/user_repository.dart), [fake](../lib/features/users/fake_user_repository.dart) | Dependency injection and controlled failures |
| Preferences | [SettingsModel](../lib/features/settings/settings_model.dart) | Small settings, async writes and limitations |
| Secure storage | [SecureStore](../lib/core/storage/secure_store.dart), [AuthModel](../lib/features/auth/auth_model.dart) | Platform-backed token storage and simulated authentication |
| Offline file cache | [UsersCache](../lib/features/users/users_cache.dart), [repository](../lib/features/users/user_repository.dart) | Last successful response, per-host files and connection-only fallback |
| Unit tests | [model tests](../test/features/users/users_model_test.dart), [repository tests](../test/features/users/user_repository_test.dart) | Assertions, fake data and exception mapping |
| Widget tests | [Retry test](../test/features/users/users_screen_test.dart) | Pumping, tapping and observing loading |
| Git | Commit history in this repository | Explain one actual change and why it has its own commit |
| Signed Android release | [Gradle](../android/app/build.gradle.kts), [pubspec](../pubspec.yaml), [published release](https://github.com/ROCK032/flutter-2026/releases/tag/v1.0.1) | Version/build number, private key and APK versus AAB |

## Learning, rather than implemented claims

- **Server-backed authentication:** AuthModel creates a demo token locally; there is no credential verification endpoint.
- **Async cancellation:** UsersModel now guards disposal and ignores late results; cancellation of the underlying network request remains a separate concern.
- **Cache expiry and recovery:** cached data has no expiry, and corrupted-file parsing is not recovered in UsersCache.

The CV does not claim production authentication, GraphQL, professional employment or technologies without source evidence.
