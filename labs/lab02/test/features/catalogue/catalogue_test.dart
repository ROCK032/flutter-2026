import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/catalogue/book.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/catalogue_repository.dart';
import 'package:reading_tracker/features/catalogue/fake_catalogue_repository.dart';

void main() {
  final sample = FakeCatalogueRepository.books.first;

  test('book parses the nested edition and round trips', () {
    final book = Book.fromJson(sample.toJson());
    expect(book.title, 'The Hobbit');
    expect(book.edition?.title, 'The Hobbit');
    expect(book.toJson(), sample.toJson());
  });

  test('book rejects a malformed year', () {
    expect(
      () => Book.fromJson({...sample.toJson(), 'first_publish_year': '1937'}),
      throwsFormatException,
    );
  });

  test('catalogue searches by author and normalizes the query', () async {
    final model = CatalogueModel(const FakeCatalogueRepository());
    addTearDown(model.dispose);
    await model.load(' Tolkien ');
    expect(model.query, 'Tolkien');
    expect(model.books.single.id, sample.id);
    expect(model.loading, isFalse);
  });

  test('catalogue records an offline error', () async {
    final model = CatalogueModel(
      const FakeCatalogueRepository(error: NoConnectionException()),
    );
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test(
    'catalogue stores live data and serves the matching query offline',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'reading-tracker-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      var offline = false;
      final client = ApiClient(
        MockClient((request) async {
          expect(request.url.host, 'openlibrary.org');
          expect(request.url.queryParameters['q'], 'hobbit');
          expect(request.headers.containsKey('Authorization'), isFalse);
          if (offline) throw const SocketException('offline');
          return http.Response(
            '{"docs":[{"key":"/works/OL27482W","title":"The Hobbit"}]}',
            200,
          );
        }),
        const SecureStore(),
        onUnauthorized: () {},
      );
      final repository = HttpCatalogueRepository(
        client,
        directory: () async => directory,
      );
      final online = await repository.search('hobbit');
      expect(online.cached, isFalse);
      offline = true;
      final cached = await repository.search('hobbit');
      expect(cached.cached, isTrue);
      expect(cached.books.single.title, 'The Hobbit');
    },
  );
}
