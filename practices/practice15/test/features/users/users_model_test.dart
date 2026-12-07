import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/features/users/user.dart';
import 'package:users_app/features/users/users_model.dart';
import 'package:users_app/core/api/api_exception.dart';

import '../../fakes/fake_user_repository.dart';
import '../../fixtures/user_json.dart';

void main() {
  for (final fail in [true, false]) {
    test('load ignores a late result after dispose, fail=$fail', () async {
      final model = UsersModel(
        FakeUserRepository(fail: fail, delay: const Duration(milliseconds: 1)),
      );
      final pending = model.load();
      model.dispose();

      await expectLater(pending, completes);
      expect(model.items, isEmpty);
      expect(model.error, isNull);
    });
  }

  test('createUser ignores a late result after dispose', () async {
    final model = UsersModel(
      FakeUserRepository(delay: const Duration(milliseconds: 1)),
    );
    final draft = User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    final pending = model.createUser(draft);
    model.dispose();

    await expectLater(pending, completes);
    expect(model.items, isEmpty);
  });

  test('load sets items from the repository', () async {
    final model = UsersModel(FakeUserRepository());
    addTearDown(model.dispose);

    await model.load();

    expect(model.items, hasLength(2));
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });
  test('load sets error on no connection', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    addTearDown(model.dispose);

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
