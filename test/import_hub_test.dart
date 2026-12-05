import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/screens/import_hub_page.dart';
import 'package:musify/services/settings_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storage;
  setUpAll(() async {
    storage = await Directory.systemTemp.createTemp('musify_import_hub');
    Hive.init(storage.path);
    await Hive.openBox('settings');
  });
  tearDownAll(() async {
    await Hive.close();
    await storage.delete(recursive: true);
  });
  testWidgets('shows source options and navigates to YouTube', (tester) async {
    offlineMode.value = false;
    final router = GoRouter(
      initialLocation: '/import',
      routes: [
        GoRoute(path: '/import', builder: (_, _) => const ImportHubPage()),
        GoRoute(
          path: '/settings/import-spotify-playlist',
          builder: (_, _) => const Scaffold(body: Text('Spotify form')),
        ),
        GoRoute(
          path: '/settings/import-youtube-playlist',
          builder: (_, _) => const Scaffold(body: Text('YouTube form')),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(find.text('Spotify'), findsOneWidget);
    expect(find.text('YouTube / YouTube Music'), findsOneWidget);
    await tester.tap(find.text('YouTube / YouTube Music'));
    await tester.pumpAndSettle();
    expect(find.text('YouTube form'), findsOneWidget);
    router.dispose();
  });
}
