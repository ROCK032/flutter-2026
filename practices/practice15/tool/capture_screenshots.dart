// Run from the Users root:
// flutter test tool/capture_screenshots.dart --update-goldens
// These are actual app widgets rendered with deterministic fake data.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_app/features/settings/settings_model.dart';
import 'package:users_app/features/users/fake_user_repository.dart';
import 'package:users_app/features/users/users_model.dart';
import 'package:users_app/features/users/users_screen.dart';

Future<void> loadScreenshotFont() async {
  final configUri = File('.dart_tool/package_config.json').absolute.uri;
  final config = jsonDecode(
    await File.fromUri(configUri).readAsString(),
  ) as Map<String, dynamic>;
  final packages = config['packages'] as List<dynamic>;
  final flutter = packages.cast<Map<String, dynamic>>().firstWhere(
    (package) => package['name'] == 'flutter',
  );
  final packageDirectory = Directory.fromUri(
    configUri.resolve(flutter['rootUri'] as String),
  );
  final sdkRoot = packageDirectory.parent.parent.path;
  final font = File(
    '$sdkRoot/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
  );
  final loader = FontLoader('Roboto');
  loader.addFont(font.readAsBytes().then(ByteData.sublistView));
  await loader.load();
  final icons = FontLoader('MaterialIcons');
  icons.addFont(
    File(
      '$sdkRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    ).readAsBytes().then(ByteData.sublistView),
  );
  await icons.load();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  for (final failure in [false, true]) {
    final name = failure ? 'offline' : 'list';
    testWidgets('capture $name', (tester) async {
      tester.view.physicalSize = const Size(420, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(loadScreenshotFont);
      final model = UsersModel(FakeUserRepository(fail: failure));
      final settings = SettingsModel(
        SharedPreferencesAsync(),
        dark: false,
        city: null,
      );
      await tester.runAsync(model.load);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: model),
            ChangeNotifierProvider.value(value: settings),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.light().copyWith(
              textTheme: ThemeData.light().textTheme.apply(
                fontFamily: 'Roboto',
              ),
            ),
            home: const UsersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (failure) {
        expect(find.text('No connection'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
      } else {
        expect(find.text('Ava Stone'), findsOneWidget);
      }
      await expectLater(
        find.byType(UsersScreen),
        matchesGoldenFile('../docs/$name.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      model.dispose();
      settings.dispose();
    });
  }
}
