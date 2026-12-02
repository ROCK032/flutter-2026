import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:practice13/features/users/user.dart';

import '../../fixtures/user_json.dart';

void main() {
  test('parses user name, city, and latitude', () {
    final json = jsonDecode(userJson) as Map<String, dynamic>;

    final user = User.fromJson(json);

    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, isA<double>());
    expect(user.address.geo.lat, -37.3159);
  });
  test('throws TypeError when id is a string', () {
    final json = jsonDecode(userJson) as Map<String, dynamic>;
    json['id'] = '1';

    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('Geo.fromJson rejects latitude as a number', () {
    final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
