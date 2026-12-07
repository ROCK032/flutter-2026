import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/fake_catalogue_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

const entry = ShelfEntry(
  bookId: 'OL27482W',
  title: 'Saved title',
  author: '',
  pagesRead: 30,
  pageGoal: 100,
  status: ReadingStatus.reading,
  startedOn: null,
  review: '',
);

void main() {
  test('entry encodes nullable date and parses all fields', () {
    final json = entry.toJson();
    expect(ShelfEntry.fromJson(json).toJson(), json);
  });

  test('entry rejects a non-numeric page count', () {
    expect(
      () => ShelfEntry.fromJson({...entry.toJson(), 'pagesRead': '30'}),
      throwsFormatException,
    );
  });

  test('progress is calculated in the model', () {
    expect(entry.progress, .3);
    expect(entry.copyWith(pagesRead: 200).progress, 1.0);
  });

  test('shelf loads the server reply and joins by work ID', () async {
    final repository = FakeShelfRepository();
    await repository.create(entry);
    final model = ShelfModel(repository);
    addTearDown(model.dispose);
    await model.load();
    expect(model.loading, isFalse);
    expect(
      model.combine(FakeCatalogueRepository.books).single.title,
      'The Hobbit',
    );
    expect(model.combine(const []).single.title, 'Saved title');
  });

  test('shelf load exposes an offline failure', () async {
    final model = ShelfModel(
      FakeShelfRepository(error: const NoConnectionException()),
    );
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('reading summary reflects status, page edits, and deletion', () async {
    final model = ShelfModel(FakeShelfRepository());
    addTearDown(model.dispose);
    final current = await model.save(entry);
    final finished = await model.save(
      const ShelfEntry(
        bookId: 'OL14924W',
        title: 'Finished book',
        author: '',
        pagesRead: 200,
        pageGoal: 200,
        status: ReadingStatus.finished,
        startedOn: null,
        review: '',
      ),
    );
    expect(model.readingSummary, (
      planned: 0,
      reading: 1,
      finished: 1,
      pagesRead: 230,
    ));

    await model.save(
      current.copyWith(pagesRead: 100, status: ReadingStatus.finished),
    );
    await model.delete(finished.id ?? '');
    expect(model.readingSummary, (
      planned: 0,
      reading: 0,
      finished: 1,
      pagesRead: 100,
    ));
  });

  test('shelf creates, reads, edits, and removes an entry', () async {
    final repository = FakeShelfRepository();
    final model = ShelfModel(repository);
    addTearDown(model.dispose);
    final saved = await model.save(entry);
    expect(saved.id, 'demo-1');
    expect((await repository.getById('demo-1')).pagesRead, 30);
    await model.save(saved.copyWith(pagesRead: 45));
    expect(model.entries.single.pagesRead, 45);
    await model.delete('demo-1');
    expect(model.entries, isEmpty);
    await expectLater(
      repository.getById('demo-1'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
