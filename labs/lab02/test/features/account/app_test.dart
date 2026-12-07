import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/session_model.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/catalogue/catalogue_repository.dart';
import 'package:reading_tracker/features/catalogue/fake_catalogue_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_repository.dart';
import 'package:reading_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryStore extends SecureStore {
  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
  @override
  Future<String?> readToken() async => token;
}

Future<void> mount(
  WidgetTester tester, {
  bool signedIn = true,
  ApiException? catalogueError,
  ApiException? shelfError,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SessionModel(MemoryStore(), signedIn: signedIn),
        ),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        Provider<CatalogueRepository>.value(
          value: FakeCatalogueRepository(error: catalogueError),
        ),
        Provider<ShelfRepository>.value(
          value: FakeShelfRepository(error: shelfError),
        ),
      ],
      child: const ReadingTracker(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('auth gate signs in and signs out', (tester) async {
    await mount(tester, signedIn: false);
    expect(find.text('Discover books'), findsNothing);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'demo-password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Discover books'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('catalogue shows a specific error and Retry', (tester) async {
    await mount(tester, catalogueError: const ServerException(503));
    expect(find.text('Server error (503). Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shelf shows offline error and Retry', (tester) async {
    await mount(tester, shelfError: const NoConnectionException());
    await tester.tap(find.text('My shelf'));
    await tester.pumpAndSettle();
    expect(
      find.text('You are offline. Check your connection.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('opens a book, saves the form, then removes the shelf entry', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.text('The Hobbit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my shelf'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '300');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Already on your shelf'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('My shelf'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 300 pages'), findsOneWidget);
    await tester.tap(find.byTooltip('Reading summary'));
    await tester.pumpAndSettle();
    expect(find.text('Reading summary'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Want to read'),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove book'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Browse books'), findsOneWidget);
  });
}
