import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/ui/route_names.dart';
import 'features/account/login_screen.dart';
import 'features/account/session_model.dart';
import 'features/account/settings_model.dart';
import 'features/account/settings_screen.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/reading_summary_screen.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';
import 'features/shelf/shelf_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore();
  final preferences = await SharedPreferences.getInstance();
  String? token;
  try {
    token = await store.readToken();
  } on PlatformException {
    token = null;
  }
  final session = SessionModel(store, signedIn: token != null);
  final ApiClient? api = Env.useFakes
      ? null
      : ApiClient.live(store, () => unawaited(session.signOut()));
  final CatalogueRepository catalogue = api == null
      ? const FakeCatalogueRepository()
      : HttpCatalogueRepository(api);
  final ShelfRepository shelf = api == null
      ? FakeShelfRepository()
      : HttpShelfRepository(api, Env.shelfUrl);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => session),
        ChangeNotifierProvider(create: (_) => SettingsModel(preferences)),
        Provider<CatalogueRepository>.value(value: catalogue),
        Provider<ShelfRepository>.value(value: shelf),
      ],
      child: const ReadingTracker(),
    ),
  );
}

class ReadingTracker extends StatelessWidget {
  const ReadingTracker({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF38604B),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>(
      (settings) => settings.dark,
    );
    final signedIn = context.select<SessionModel, bool>(
      (session) => session.signedIn,
    );
    final app = MaterialApp(
      key: ValueKey(signedIn),
      debugShowCheckedModeBanner: false,
      title: 'Reading Tracker',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const _Home() : const LoginScreen(),
    );
    return signedIn ? _SignedIn(app) : app;
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (context) {
          final model = CatalogueModel(context.read<CatalogueRepository>());
          unawaited(model.load(context.read<SettingsModel>().defaultQuery));
          return model;
        },
      ),
      ChangeNotifierProvider(
        create: (context) {
          final model = ShelfModel(context.read<ShelfRepository>());
          unawaited(model.load());
          return model;
        },
      ),
    ],
    child: child,
  );
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _tab = 0;
  static const _titles = ['Discover books', 'My reading shelf', 'Settings'];

  Future<void> _openReadingSummary() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: RouteNames.readingSummary),
        builder: (_) => const ReadingSummaryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The badge only rebuilds when the shelf count changes.
    final count = context.select<ShelfModel, int>(
      (model) => model.entries.length,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          if (_tab == 1)
            IconButton(
              onPressed: _openReadingSummary,
              tooltip: 'Reading summary',
              icon: const Icon(Icons.bar_chart),
            ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            const CatalogueScreen(),
            ShelfScreen(openCatalogue: () => setState(() => _tab = 0)),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
            label: 'My shelf',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
