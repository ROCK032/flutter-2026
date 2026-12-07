import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import 'book.dart';
import 'catalogue_result.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search(String query);
}

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api, {Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final ApiClient _api;
  final Future<Directory> Function() _directory;

  @override
  Future<CatalogueResult> search(String query) async {
    try {
      final value = await _api.send(
        'GET',
        Uri.https(Env.catalogueHost, '/search.json', {
          'q': query.isEmpty ? 'subject:classics' : query,
          'fields': 'key,title,author_name,first_publish_year,editions',
          'limit': '20',
        }),
        expected: {200},
      );
      final books = _parse(value);
      await _remember(query, books);
      return CatalogueResult(books);
    } on NoConnectionException {
      final books = await _cached(query);
      if (books == null) rethrow;
      return CatalogueResult(books, cached: true);
    }
  }

  List<Book> _parse(Object? value) {
    if (value is! Map<String, Object?> || value['docs'] is! List) {
      throw const BadResponseException('catalogue.docs');
    }
    try {
      return List.unmodifiable(
        (value['docs'] as List).map((item) {
          if (item is! Map<String, Object?>) {
            throw const FormatException('docs item');
          }
          return Book.fromJson(item);
        }),
      );
    } on FormatException catch (error) {
      developer.log('Invalid catalogue field: ${error.message}', name: 'api');
      throw BadResponseException('catalogue.${error.message}');
    }
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}${Platform.pathSeparator}catalogue.json');
  }

  Future<void> _remember(String query, List<Book> books) async {
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode({
          'query': query,
          'docs': books.map((book) => book.toJson()).toList(),
        }),
      );
    } on FileSystemException catch (error) {
      developer.log(
        'Could not save catalogue cache',
        error: error,
        name: 'cache',
      );
    }
  }

  Future<List<Book>?> _cached(String query) async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final value = jsonDecode(await file.readAsString());
      if (value is! Map<String, Object?> || value['query'] != query) {
        return null;
      }
      return _parse(value);
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on BadResponseException {
      return null;
    }
  }
}
