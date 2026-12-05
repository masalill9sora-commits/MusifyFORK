import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/theme/app_themes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storage;

  setUpAll(() async {
    storage = await Directory.systemTemp.createTemp('musify_theme_test');
    Hive.init(storage.path);
    await Hive.openBox('settings');
  });

  tearDownAll(() async {
    await Hive.close();
    await storage.delete(recursive: true);
  });

  test('dark surfaces remain neutral and keep the selected accent', () {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1DB954),
      brightness: Brightness.dark,
    );
    final theme = getAppTheme(scheme);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF121212));
    expect(theme.colorScheme.primary, scheme.primary);
    expect(theme.colorScheme.onSurface, const Color(0xFFF5F5F5));
  });

  test('pure black and light themes remain available', () {
    final dark = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1DB954),
      brightness: Brightness.dark,
    );
    usePureBlackColor.value = true;
    expect(getAppTheme(dark).scaffoldBackgroundColor, Colors.black);
    usePureBlackColor.value = false;
    final light = ColorScheme.fromSeed(seedColor: const Color(0xFF1DB954));
    expect(getAppTheme(light).scaffoldBackgroundColor, light.surface);
  });
}
