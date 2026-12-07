import 'package:flutter/foundation.dart';

enum DemoMode { data, empty, error }

class RepositoryFailure implements Exception {
  const RepositoryFailure();
}

abstract interface class ItemsRepository {
  Future<List<String>> load();
}

class FakeItemsRepository implements ItemsRepository {
  DemoMode mode = DemoMode.data;

  @override
  Future<List<String>> load() async {
    final requestedMode = mode;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return switch (requestedMode) {
      DemoMode.data => ['Ava Stone', 'Leo Park'],
      DemoMode.empty => [],
      DemoMode.error => throw const RepositoryFailure(),
    };
  }
}

sealed class ItemsState {
  const ItemsState();
}

class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

class ItemsError extends ItemsState {
  const ItemsError();
}

class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

class ItemsData extends ItemsState {
  ItemsData(List<String> items) : items = List.unmodifiable(items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);
  final ItemsRepository _repository;
  ItemsState state = const ItemsLoading();
  bool _loading = false;
  bool _disposed = false;

  Future<void> load() async {
    if (_loading || _disposed) return;
    _loading = true;
    state = const ItemsLoading();
    notifyListeners();
    try {
      final items = await _repository.load();
      if (_disposed) return;
      state = items.isEmpty ? const ItemsEmpty() : ItemsData(items);
    } on RepositoryFailure {
      if (_disposed) return;
      state = const ItemsError();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
