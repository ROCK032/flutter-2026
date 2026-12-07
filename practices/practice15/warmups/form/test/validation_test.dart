import 'package:flutter_test/flutter_test.dart';
import 'package:form_warmup/validation.dart';

void main() {
  test('email rule accepts normal and trimmed addresses', () {
    expect(validateEmail('ava@example.com'), isNull);
    expect(validateEmail('  ava+books@example.co.uk  '), isNull);
  });

  test('email rule rejects missing parts and internal whitespace', () {
    for (final value in [
      null,
      '',
      'ava',
      '@example.com',
      'ava@example',
      'ava stone@example.com',
      'ava@example .com',
    ]) {
      expect(validateEmail(value), isNotNull, reason: 'value: $value');
    }
  });

  test('name rule trims before checking its length', () {
    expect(validateName('  Ava  '), isNull);
    expect(validateName(' A '), isNotNull);
    expect(validateName(null), isNotNull);
  });
}
