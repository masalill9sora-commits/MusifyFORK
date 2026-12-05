import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/feature_text.dart';
import 'package:musify/widgets/custom_bar.dart';
import 'package:musify/widgets/mini_player_bottom_space.dart';

class ImportHubPage extends StatelessWidget {
  const ImportHubPage({super.key});
  @override
  Widget build(BuildContext context) {
    String t(String uk, String ru, String en) =>
        featureText(context, uk: uk, ru: ru, en: en);
    final online = !offlineMode.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          t('Імпорт плейлистів', 'Импорт плейлистов', 'Import playlists'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t(
                'Звідки перенести музику?',
                'Откуда перенести музыку?',
                'Where is your music?',
              ),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              t(
                'Обери джерело. Плейлист буде збережено у твоїй бібліотеці.',
                'Выберите источник. Плейлист сохранится в вашей библиотеке.',
                'Choose a source. The playlist will be saved to your library.',
              ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            CustomBar(
              'Spotify',
              FluentIcons.music_note_2_24_regular,
              description: t(
                'Публічне посилання або файл CSV',
                'Публичная ссылка или файл CSV',
                'Public link or CSV file',
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              trailing: const Icon(FluentIcons.chevron_right_24_regular),
              onTap: online
                  ? () => context.push('/settings/import-spotify-playlist')
                  : null,
            ),
            const SizedBox(height: 2),
            CustomBar(
              'YouTube / YouTube Music',
              FluentIcons.play_circle_24_regular,
              description: t(
                'Публічне посилання на плейлист',
                'Публичная ссылка на плейлист',
                'Public playlist link',
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
              trailing: const Icon(FluentIcons.chevron_right_24_regular),
              onTap: online
                  ? () => context.push('/settings/import-youtube-playlist')
                  : null,
            ),
            if (!online) ...[
              const SizedBox(height: 16),
              Text(
                t(
                  'Для імпорту вимкни офлайн-режим.',
                  'Для импорта выключите офлайн-режим.',
                  'Turn off offline mode to import.',
                ),
              ),
            ],
            const MiniPlayerBottomSpace(),
          ],
        ),
      ),
    );
  }
}
