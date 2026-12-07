import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({this.error});

  final ApiException? error;
  final Map<String, ShelfEntry> _entries = {};
  int _nextId = 1;

  void _check() {
    if (error case final failure?) throw failure;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    _check();
    return List.unmodifiable(_entries.values);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    _check();
    return _entries[id] ?? (throw const NotFoundException());
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    _check();
    final id = 'demo-${_nextId++}';
    final saved = entry.copyWith(id: id);
    _entries[id] = saved;
    return saved;
  }

  @override
  Future<ShelfEntry> update(String id, ShelfEntry entry) async {
    await getById(id);
    final saved = entry.copyWith(id: id);
    _entries[id] = saved;
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    if (_entries.remove(id) == null) throw const NotFoundException();
  }
}
