import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'catalogue_repository.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this.repository);

  final CatalogueRepository repository;
  List<Book> books = const [];
  ApiException? error;
  bool loading = false;
  bool cached = false;
  String query = '';
  bool _disposed = false;
  int _request = 0;

  Future<void> load([String? search]) async {
    query = search?.trim() ?? query;
    final request = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.search(query);
      if (request != _request || _disposed) return;
      books = result.books;
      cached = result.cached;
    } on ApiException catch (failure) {
      if (request == _request && !_disposed) error = failure;
    } finally {
      if (request == _request && !_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
