import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/book.dart';
import 'reading_status.dart';
import 'shelf_book.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  ShelfModel(this.repository);

  final ShelfRepository repository;
  List<ShelfEntry> entries = const [];
  ApiException? error;
  bool loading = false;
  bool _disposed = false;

  ({int planned, int reading, int finished, int pagesRead}) get readingSummary {
    var planned = 0;
    var reading = 0;
    var finished = 0;
    var pagesRead = 0;
    for (final entry in entries) {
      pagesRead += entry.pagesRead;
      switch (entry.status) {
        case ReadingStatus.planned:
          planned++;
        case ReadingStatus.reading:
          reading++;
        case ReadingStatus.finished:
          finished++;
      }
    }
    return (
      planned: planned,
      reading: reading,
      finished: finished,
      pagesRead: pagesRead,
    );
  }

  List<ShelfBook> combine(List<Book> books) {
    final byId = {for (final book in books) book.id: book};
    return entries
        .map((entry) => ShelfBook(entry, byId[entry.bookId]))
        .toList();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final loaded = await repository.getAll();
      if (!_disposed) entries = loaded;
    } on ApiException catch (failure) {
      if (!_disposed) error = failure;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<ShelfEntry> save(ShelfEntry entry) async {
    final id = entry.id;
    final saved = id == null
        ? await repository.create(entry)
        : await repository.update(id, entry);
    if (!_disposed) {
      entries = [
        for (final current in entries)
          if (current.id != saved.id) current,
        saved,
      ];
      notifyListeners();
    }
    return saved;
  }

  Future<void> delete(String id) async {
    await repository.delete(id);
    if (!_disposed) {
      entries = entries.where((entry) => entry.id != id).toList();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
