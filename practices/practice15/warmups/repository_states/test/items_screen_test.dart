import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_warmup/items_app.dart';

void main() {
  testWidgets('demo controls expose loading, error, Retry, empty and data', (
    tester,
  ) async {
    await tester.pumpWidget(const ItemsWarmup());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Ava Stone'), findsOneWidget);
    await tester.tap(find.text('error'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the list'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('empty'));
    await tester.pumpAndSettle();
    expect(find.text('No users yet'), findsOneWidget);
    await tester.tap(find.text('data'));
    await tester.pumpAndSettle();
    expect(find.text('Ava Stone'), findsOneWidget);
  });
}
