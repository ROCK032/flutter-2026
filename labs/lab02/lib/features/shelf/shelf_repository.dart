import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';

abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);
  Future<ShelfEntry> create(ShelfEntry entry);
  Future<ShelfEntry> update(String id, ShelfEntry entry);
  Future<void> delete(String id);
}

class HttpShelfRepository implements ShelfRepository {
  const HttpShelfRepository(this._api, this.baseUrl);
  final ApiClient _api;
  final String baseUrl;

  Uri _uri([String? id]) {
    final base = Uri.tryParse(baseUrl);
    final localHost =
        base != null &&
        (base.host == '10.0.2.2' ||
            base.host == 'localhost' ||
            base.host == '127.0.0.1');
    if (base == null ||
        base.host.isEmpty ||
        (base.scheme != 'https' &&
            !(kDebugMode && localHost && base.scheme == 'http'))) {
      throw const BackendConfigurationException();
    }
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((segment) => segment.isNotEmpty),
        'shelf',
        ?id,
      ],
    );
  }

  Future<Object?> _send(
    String method,
    Set<int> expected, {
    String? id,
    ShelfEntry? entry,
  }) => _api.send(
    method,
    _uri(id),
    expected: expected,
    authenticated: true,
    body: entry?.toJson(),
  );

  ShelfEntry _parse(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const BadResponseException('shelf item');
    }
    try {
      return ShelfEntry.fromJson(value);
    } on FormatException catch (error) {
      developer.log('Invalid shelf field: ${error.message}', name: 'api');
      throw BadResponseException('shelf.${error.message}');
    }
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    final value = await _send('GET', {200});
    if (value is! List) throw const BadResponseException('shelf list');
    return value.map(_parse).toList(growable: false);
  }

  @override
  Future<ShelfEntry> getById(String id) async =>
      _parse(await _send('GET', {200}, id: id));

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async =>
      _parse(await _send('POST', {201}, entry: entry));

  @override
  Future<ShelfEntry> update(String id, ShelfEntry entry) async =>
      _parse(await _send('PUT', {200}, id: id, entry: entry));

  @override
  Future<void> delete(String id) async {
    await _send('DELETE', {200, 204}, id: id);
  }
}
