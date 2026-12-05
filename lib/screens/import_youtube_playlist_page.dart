import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart' show logger;
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/services/proxy_manager.dart' show ytClient;
import 'package:musify/services/youtube_playlist_import.dart';
import 'package:musify/utilities/feature_text.dart';
import 'package:musify/utilities/formatter.dart';
import 'package:musify/widgets/mini_player_bottom_space.dart';

class ImportYoutubePlaylistPage extends StatefulWidget {
  const ImportYoutubePlaylistPage({super.key});
  @override
  State<ImportYoutubePlaylistPage> createState() =>
      _ImportYoutubePlaylistPageState();
}

class _ImportYoutubePlaylistPageState extends State<ImportYoutubePlaylistPage> {
  static bool _importRunning = false;
  static const maxTracks = 1000;
  final _url = TextEditingController();
  bool _busy = false;
  int _count = 0;
  String? _message;
  bool _error = false;
  String t(String uk, String ru, String en) =>
      featureText(context, uk: uk, ru: ru, en: en);
  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final id = youtubePlaylistId(_url.text);
    if (id == null) {
      setState(() {
        _error = true;
        _message = t(
          'Встав правильне посилання на плейлист YouTube або YouTube Music.',
          'Вставьте правильную ссылку на плейлист YouTube или YouTube Music.',
          'Enter a valid YouTube or YouTube Music playlist link.',
        );
      });
      return;
    }
    if (_busy) return;
    if (_importRunning) {
      setState(() {
        _error = true;
        _message = t(
          'Імпорт уже триває. Дочекайся завершення.',
          'Импорт уже выполняется. Дождитесь завершения.',
          'An import is already running. Please wait.',
        );
      });
      return;
    }
    _importRunning = true;
    setState(() {
      _busy = true;
      _count = 0;
      _message = null;
    });
    try {
      final playlist = await ytClient.playlists
          .get(id)
          .timeout(const Duration(seconds: 30));
      final songs = <Map<String, dynamic>>[];
      var truncated = false;
      await for (final video
          in ytClient.playlists
              .getVideos(id)
              .timeout(const Duration(seconds: 30))) {
        if (songs.length == maxTracks) {
          truncated = true;
          break;
        }
        songs.add(returnSongLayout(songs.length, video));
        if (mounted) setState(() => _count = songs.length);
      }
      if (!mounted) return;
      if (songs.isEmpty) {
        setState(() {
          _error = true;
          _message = t(
            'Не знайдено доступних пісень. Перевір доступ до плейлиста.',
            'Не найдено доступных песен. Проверьте доступ к плейлисту.',
            'No available tracks found. Check playlist access.',
          );
        });
        return;
      }
      final (_, newId) = createCustomPlaylist(
        playlist.title.trim().isEmpty ? 'YouTube' : playlist.title.trim(),
        playlist.thumbnails.mediumResUrl,
        context,
      );
      addSongsInCustomPlaylist(context, newId, songs);
      setState(() {
        _error = false;
        _message = t(
          'Додано пісень: ${songs.length}. Плейлист у бібліотеці.',
          'Добавлено песен: ${songs.length}. Плейлист в библиотеке.',
          'Added ${songs.length} tracks. Find the playlist in your library.',
        );
        final sourceCount = playlist.videoCount;
        if (sourceCount != null && sourceCount > songs.length) {
          _message =
              '$_message\n${t('У джерелі вказано $sourceCount відео; недоступні або повторні могли бути пропущені.', 'В источнике указано $sourceCount видео; недоступные или повторные могли быть пропущены.', 'The source lists $sourceCount videos; unavailable or duplicate items may have been skipped.')}';
        }
        if (truncated)
          _message =
              '$_message\n${t('Імпортовано перші $maxTracks доступних пісень.', 'Импортированы первые $maxTracks доступных песен.', 'Imported the first $maxTracks available tracks.')}';
      });
    } catch (e, stack) {
      logger.log('YouTube playlist import failed', error: e, stackTrace: stack);
      if (mounted)
        setState(() {
          _error = true;
          _message = t(
            'Не вдалося імпортувати. Перевір посилання, доступ до плейлиста та з’єднання й спробуй ще раз.',
            'Не удалось импортировать. Проверьте ссылку, доступ к плейлисту и соединение и попробуйте снова.',
            'Could not import. Check the link, playlist access and connection, then try again.',
          );
        });
    } finally {
      _importRunning = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('YouTube / YouTube Music')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t(
                  'Встав посилання на плейлист, доступний за посиланням.',
                  'Вставьте ссылку на плейлист, доступный по ссылке.',
                  'Paste a link to an accessible playlist.',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(
                  'Приватні та недоступні треки можуть бути пропущені. Повтори імпорт, якщо джерело тимчасово недоступне.',
                  'Приватные и недоступные треки могут быть пропущены. Повторите импорт, если источник временно недоступен.',
                  'Private or unavailable tracks may be skipped. Retry if the source is temporarily unavailable.',
                ),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _url,
                enabled: !_busy,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: t(
                    'Посилання на плейлист',
                    'Ссылка на плейлист',
                    'Playlist link',
                  ),
                  hintText: 'https://music.youtube.com/playlist?list=…',
                  filled: true,
                  fillColor: colors.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _busy ? null : _import,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(FluentIcons.arrow_upload_24_regular),
                label: Text(
                  _busy
                      ? t(
                          'Завантаження: $_count',
                          'Загрузка: $_count',
                          'Loading: $_count',
                        )
                      : t('Імпортувати', 'Импортировать', 'Import'),
                ),
              ),
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(
                  _message!,
                  style: TextStyle(
                    color: _error ? colors.error : colors.onSurface,
                  ),
                ),
              ],
              const MiniPlayerBottomSpace(),
            ],
          ),
        ),
      ),
    );
  }
}
