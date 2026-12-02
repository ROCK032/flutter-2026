# Practice 13 notes

## Level 2

If `UsersModel` creates its own repository, I cannot write
`final model = UsersModel(FakeUserRepository(fail: true));`
in the Arrange step because the constructor takes no repository argument.

## Level 4

A widget with a const constructor can be reused and has its own rebuild scope.
It appears by name in DevTools and can be pumped and tested on its own.

## Level 5

The reproduced input was user 1 (Leanne Graham) with the number `-37.3159`
in `address.geo.lat`. The API contract represents the field as a string.

```text
type 'double' is not a subtype of type 'String' in type cast
package:practice13/features/users/user.dart 8:35          new Geo.fromJson
package:practice13/features/users/user.dart 36:14         new Address.fromJson
package:practice13/features/users/user.dart 85:24         new User.fromJson
.dart_tool/latitude_trace_test.dart 17:60                 _MalformedUsersRepository.getAll.<fn>
===== asynchronous gap ===========================
dart:async                                                new Future.microtask
.dart_tool/latitude_trace_test.dart 17:26                 _MalformedUsersRepository.getAll
package:practice13/features/users/users_model.dart 25:34  UsersModel.load
.dart_tool/latitude_trace_test.dart 32:17                 main.<fn>
```

- **Message.** A decoded JSON number reached the string cast for `geo.lat`.
- **First application frame.** `Geo.fromJson` at `user.dart:8:35` is the cast.
- **Call path.** `UsersModel.load` awaited the temporary repository's
  `getAll`. The asynchronous gap leads to `User.fromJson`, `Address.fromJson`
  and `Geo.fromJson`.

`Geo.fromJson` enforces the data contract. The repository handles invalid
server data by turning the failure into `BadResponseException` so the screen
can show a generic error.
