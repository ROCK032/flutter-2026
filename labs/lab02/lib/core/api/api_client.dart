import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, this._store, {required this.onUnauthorized});

  factory ApiClient.live(SecureStore store, VoidCallback onUnauthorized) =>
      ApiClient(http.Client(), store, onUnauthorized: onUnauthorized);

  final http.Client _client;
  final SecureStore _store;
  final VoidCallback onUnauthorized;

  Future<Object?> send(
    String method,
    Uri uri, {
    required Set<int> expected,
    bool authenticated = false,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (authenticated) {
      final token = await _store.readToken();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    } else if (uri.host == Env.catalogueHost &&
        Env.catalogueContact.isNotEmpty) {
      request.headers['User-Agent'] =
          'ReadingTracker (${Env.catalogueContact})';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final clock = Stopwatch()..start();
    final response = await _receive(request);
    if (kDebugMode) {
      developer.log(
        '$method ${uri.path} ${response.statusCode} ${clock.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
    final status = response.statusCode;
    if (status == 401) {
      if (authenticated) onUnauthorized();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (!expected.contains(status)) throw RequestException(status);
    if (method == 'DELETE' || status == 204) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      const error = BadResponseException('response body');
      developer.log('Invalid JSON: ${uri.path}', name: 'api');
      throw error;
    }
  }

  Future<http.Response> _receive(http.Request request) async {
    try {
      return await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void close() => _client.close();
}
