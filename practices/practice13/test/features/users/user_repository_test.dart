import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice13/core/api/api_client.dart';
import 'package:practice13/core/api/api_exception.dart';
import 'package:practice13/core/storage/secure_store.dart';
import 'package:practice13/features/users/user_repository.dart';
import 'package:practice13/features/users/users_cache.dart';

import '../../fixtures/user_json.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('getById maps 404 to NotFoundException', () async {
    final client = MockClient((_) async {
      return http.Response('{"error":"gone"}', 404);
    });
    addTearDown(client.close);

    final api = ApiClient(client, const SecureStore());
    final repository = HttpUserRepository(api, UsersCache());

    await expectLater(
      repository.getById(99),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('getById maps 500 to ServerException', () async {
    final client = MockClient((_) async {
      return http.Response('{"error":"server error"}', 500);
    });
    addTearDown(client.close);

    final api = ApiClient(client, const SecureStore());
    final repository = HttpUserRepository(api, UsersCache());

    await expectLater(repository.getById(99), throwsA(isA<ServerException>()));
  });

  test('getById maps SocketException to NoConnectionException', () async {
    final client = MockClient((_) async {
      throw const SocketException('down');
    });
    addTearDown(client.close);

    final api = ApiClient(client, const SecureStore());
    final repository = HttpUserRepository(api, UsersCache());

    await expectLater(
      repository.getById(99),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('getAll reports the field when latitude is a number', () async {
    final user = jsonDecode(userJson) as Map<String, dynamic>;
    final address = user['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;
    geo['lat'] = -37.3159;
    final client = MockClient(
      (_) async => http.Response(jsonEncode([user]), 200),
    );
    addTearDown(client.close);
    final repository = HttpUserRepository(
      ApiClient(client, const SecureStore()),
      UsersCache(),
    );

    await expectLater(
      repository.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.detail,
          'detail',
          'users: lat is not a String',
        ),
      ),
    );
  });
}
