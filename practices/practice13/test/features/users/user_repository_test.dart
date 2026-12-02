import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice13/core/api/api_client.dart';
import 'package:practice13/core/api/api_exception.dart';
import 'package:practice13/core/storage/secure_store.dart';
import 'package:practice13/features/users/user_repository.dart';
import 'package:practice13/features/users/users_cache.dart';
import 'dart:io';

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

    await expectLater(
      repository.getById(99),
      throwsA(isA<ServerException>()),
    );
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
}