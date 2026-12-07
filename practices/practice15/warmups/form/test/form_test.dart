import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_warmup/form_app.dart';

void main() {
  testWidgets('invalid form stays open and corrected form submits', (
    tester,
  ) async {
    await tester.pumpWidget(const FormWarmup());
    await tester.tap(find.text('Save contact'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ava');
    await tester.enterText(fields.at(1), 'ava@example.com');
    await tester.tap(find.text('Save contact'));
    await tester.pump();
    expect(find.text('Saved contact: Ava'), findsOneWidget);
  });
}
