import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  bool _disposed = false;

  Future<void> load() async {
    if (loading || _disposed) return;

    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _repo.getAll();
      if (_disposed) return;
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (exception) {
      if (_disposed) return;
      error = exception;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> createUser(User draft) async {
    if (_disposed) return;
    // Ждём, пока сервер вернёт пользователя с присвоенным ID.
    final created = await _repo.create(draft);
    if (_disposed) return;

    // Новый пользователь идёт первым, за ним все текущие пользователи.
    items = [created, ...items];
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
