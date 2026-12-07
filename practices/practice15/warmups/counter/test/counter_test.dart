import 'package:counter_warmup/counter_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('both routes change the same counter', (tester) async {
    await tester.pumpWidget(const CounterWarmup());
    await tester.tap(find.byKey(const Key('increment')));
    await tester.pump();
    await tester.tap(find.text('Open second screen'));
    await tester.pumpAndSettle();
    expect(find.text('Count: 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('increment')));
    await tester.pump();
    expect(find.text('Count: 2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Count: 2'), findsOneWidget);
  });
}
