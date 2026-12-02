import 'package:flutter_test/flutter_test.dart';
import 'package:practice13/features/users/users_model.dart';
import 'package:practice13/core/api/api_exception.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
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
