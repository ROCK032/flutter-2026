import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';

class TestStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'demo-token';
}

void main() {
  final uri = Uri.https('example.com', '/shelf');

  for (final (status, error) in <(int, Matcher)>[
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>()),
    (429, isA<RequestException>()),
  ]) {
    test('maps HTTP $status to its exception', () async {
      final client = ApiClient(
        MockClient((_) async => http.Response('', status)),
        const SecureStore(),
        onUnauthorized: () {},
      );
      addTearDown(client.close);
      await expectLater(
        client.send('GET', uri, expected: {200}),
        throwsA(error),
      );
    });
  }

  test('maps SocketException to NoConnectionException', () async {
    final client = ApiClient(
      MockClient((_) async => throw const SocketException('offline')),
      const SecureStore(),
      onUnauthorized: () {},
    );
    addTearDown(client.close);
    await expectLater(
      client.send('GET', uri, expected: {200}),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test(
    'a shelf 401 invokes the session handler and the request has the token',
    () async {
      var signedOut = false;
      final client = ApiClient(
        MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer demo-token');
          return http.Response('', 401);
        }),
        TestStore(),
        onUnauthorized: () => signedOut = true,
      );
      addTearDown(client.close);
      await expectLater(
        client.send('GET', uri, expected: {200}, authenticated: true),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(signedOut, isTrue);
    },
  );
}
