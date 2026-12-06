import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart' show logger;
import 'package:musify/services/artist_service.dart' show ytMusicClient;
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/services/proxy_manager.dart' show ytClient;
import 'package:musify/services/spotify_known_video.dart';
import 'package:musify/services/spotify_playlist_import.dart';
import 'package:musify/services/spotify_song_matching.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/utilities/formatter.dart';
import 'package:musify/utilities/url_launcher.dart';
import 'package:musify/widgets/mini_player.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// A CSV row and its original position, used to preserve playlist order.
typedef _ImportRow = ({int index, String title, String artist});

class ImportSpotifyPlaylistPage extends StatefulWidget {
  const ImportSpotifyPlaylistPage({super.key});

  @override
  State<ImportSpotifyPlaylistPage> createState() =>
      _ImportSpotifyPlaylistPageState();
}

class _ImportSpotifyPlaylistPageState extends State<ImportSpotifyPlaylistPage> {
  // Shared across page instances so navigating away and reopening the page
  // can't spawn a second import running concurrently with the first.
  static bool _importRunning = false;

  // Limit concurrency and leave a short pause between batches.
  static const _batchSize = 3;
  static const _batchPause = Duration(milliseconds: 350);

  final _csvController = TextEditingController();
  final _spotifyUrlController = TextEditingController();
  final _playlistNameController = TextEditingController();
  bool _isImporting = false;
  String? _fileName;
  int _processedCount = 0;
  int _totalCount = 0;

  @override
  void dispose() {
    _csvController.dispose();
    _spotifyUrlController.dispose();
    _playlistNameController.dispose();
    super.dispose();
  }

  Future<void> _chooseFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result.isEmpty || !mounted) return;

    final file = result.single;
    final path = file.path;
    if (path == null) return;
    _csvController.text = await File(path).readAsString();
    if (!mounted) return;
    setState(() => _fileName = file.name);
  }

  Future<void> _importFromLink() async {
    if (_isImporting) return;
    if (_importRunning) {
      showToast(context, context.l10n!.spotifyPlaylistAlreadyImporting);
      return;
    }
    if (spotifyPlaylistId(_spotifyUrlController.text) == null) {
      showToast(context, context.l10n!.spotifyLinkInvalid);
      return;
    }
    _importRunning = true;
    setState(() {
      _isImporting = true;
      _totalCount = 0;
    });
    SpotifyPublicPlaylist playlist;
    try {
      playlist = await loadPublicSpotifyPlaylist(_spotifyUrlController.text);
    } catch (_) {
      if (mounted) showToast(context, context.l10n!.spotifyLinkUnavailable);
      return;
    } finally {
      _importRunning = false;
      if (mounted) setState(() => _isImporting = false);
    }
    if (!mounted) return;
    String csv(String value) => '"${value.replaceAll('"', '""')}"';
    _playlistNameController.text = playlist.name;
    _csvController.text = [
      'Song,Artist',
      ...playlist.tracks.map(
        (track) => '${csv(track.title)},${csv(track.artist)}',
      ),
    ].join('\n');
    await _importPlaylist();
  }

  Future<void> _importPlaylist() async {
    if (_isImporting) return;
    if (_importRunning) {
      showToast(context, context.l10n!.spotifyPlaylistAlreadyImporting);
      return;
    }
    final playlistName = _playlistNameController.text.trim();
    if (playlistName.isEmpty) {
      showToast(context, context.l10n!.enterPlaylistName);
      return;
    }
    final records = _parseCsv(_csvController.text);
    if (records.length < 2) {
      showToast(context, context.l10n!.spotifyPlaylistEmpty);
      return;
    }

    final headers = records.first
        .map((header) => header.replaceFirst('\ufeff', '').trim().toLowerCase())
        .toList();
    bool isNameColumn(String header) =>
        !header.contains('id') &&
        !header.contains('uri') &&
        !header.contains('url') &&
        !header.contains('genre');
    final songIndex = headers.indexWhere(
      (header) =>
          (header.contains('song') || header.contains('track')) &&
          isNameColumn(header),
    );
    final artistIndex = headers.indexWhere(
      (header) => header.contains('artist') && isNameColumn(header),
    );
    if (songIndex == -1 || artistIndex == -1) {
      showToast(context, context.l10n!.spotifyPlaylistInvalid);
      return;
    }

    final songs = records.skip(1).where((row) {
      return row.length > songIndex &&
          row.length > artistIndex &&
          row[songIndex].trim().isNotEmpty;
    }).toList();
    if (songs.isEmpty) {
      showToast(context, context.l10n!.spotifyPlaylistEmpty);
      return;
    }

    final rows = songs.indexed
        .map(
          (entry) => (
            index: entry.$1,
            title: entry.$2[songIndex].trim(),
            artist: entry.$2[artistIndex].trim(),
          ),
        )
        .toList();

    _importRunning = true;
    setState(() {
      _isImporting = true;
      _processedCount = 0;
      _totalCount = rows.length;
    });

    // Key results by their CSV position so retry results remain ordered.
    final foundByIndex = <int, Map>{};
    List<_ImportRow> missingRows;
    var rateLimited = false;
    try {
      final firstPass = await _searchBatch(
        rows,
        onProgress: (n) {
          if (mounted) setState(() => _processedCount += n);
        },
      );
      foundByIndex.addAll(firstPass.found);
      missingRows = firstPass.missing;
      rateLimited = firstPass.rateLimited;

      // Retry misses once, unless the service is actively rate-limiting us.
      if (!rateLimited && missingRows.isNotEmpty) {
        // Include the retry work in the progress total.
        if (mounted) setState(() => _totalCount += missingRows.length);
        final retryPass = await _searchBatch(
          missingRows,
          onProgress: (n) {
            if (mounted) setState(() => _processedCount += n);
          },
        );
        foundByIndex.addAll(retryPass.found);
        missingRows = retryPass.missing;
        rateLimited = retryPass.rateLimited;
      }
    } finally {
      _importRunning = false;
    }

    final foundSongs = [
      for (final row in rows)
        if (foundByIndex[row.index] case final song?) song,
    ];

    if (!mounted) return;
    if (foundSongs.isEmpty) {
      setState(() => _isImporting = false);
      final missingText = rows
          .map((row) => '${row.title} - ${row.artist}')
          .join('\n');
      await Clipboard.setData(ClipboardData(text: missingText));
      if (mounted) {
        showToastWithButton(
          context,
          '${context.l10n!.spotifyPlaylistImportFailed}\n${context.l10n!.spotifyPlaylistImportResult(0, rows.length)}\n${context.l10n!.spotifyPlaylistMissingSongs}',
          context.l10n!.copy,
          () => Clipboard.setData(ClipboardData(text: missingText)),
          duration: const Duration(seconds: 8),
          icon: FluentIcons.warning_24_regular,
        );
      }
      return;
    }
    final (_, playlistId) = createCustomPlaylist(playlistName, null, context);
    addSongsInCustomPlaylist(context, playlistId, foundSongs);
    setState(() => _isImporting = false);

    final resultText = rateLimited
        ? '${context.l10n!.spotifyPlaylistImportFailed}\n${context.l10n!.spotifyPlaylistImportResult(foundSongs.length, rows.length)}'
        : context.l10n!.spotifyPlaylistImportResult(
            foundSongs.length,
            rows.length,
          );
    if (missingRows.isNotEmpty) {
      final missingText = missingRows
          .map((row) => '${row.title} - ${row.artist}')
          .join('\n');
      await Clipboard.setData(ClipboardData(text: missingText));
      if (mounted) {
        showToastWithButton(
          context,
          '$resultText\n${context.l10n!.spotifyPlaylistMissingSongs}',
          context.l10n!.copy,
          () => Clipboard.setData(ClipboardData(text: missingText)),
          duration: const Duration(seconds: 8),
          icon: FluentIcons.warning_24_regular,
        );
      }
    } else {
      showToast(context, resultText);
    }
  }

  /// Resolves [rows] in batches and stops when rate limiting is detected.
  /// Results are keyed by the rows' original positions for retry merging.
  Future<({Map<int, Map> found, List<_ImportRow> missing, bool rateLimited})>
  _searchBatch(
    List<_ImportRow> rows, {
    required void Function(int processedCount) onProgress,
  }) async {
    final found = <int, Map>{};
    final missing = <_ImportRow>[];
    for (var i = 0; i < rows.length; i += _batchSize) {
      final batch = rows.skip(i).take(_batchSize).toList();
      final batchResults = await Future.wait(
        batch.map((row) async {
          final (match, wasRateLimited) = await _findSongWithRetry(
            '${row.title} ${row.artist}',
            expectedArtist: row.artist,
            expectedTitle: row.title,
          );
          return (row, match, wasRateLimited);
        }),
      );
      var batchRateLimited = false;
      for (final (row, match, wasRateLimited) in batchResults) {
        if (wasRateLimited) batchRateLimited = true;
        if (match == null) {
          missing.add(row);
        } else {
          found[row.index] = match;
        }
      }
      onProgress(batchResults.length);
      if (batchRateLimited) {
        missing.addAll(rows.skip(i + _batchSize));
        return (found: found, missing: missing, rateLimited: true);
      }
      await Future.delayed(_batchPause);
    }
    return (found: found, missing: missing, rateLimited: false);
  }

  /// Search music and regular videos independently so a failure in one
  /// provider does not prevent the other from being tried.
  Future<(Map<String, dynamic>?, bool)> _findSongWithRetry(
    String query, {
    String? expectedArtist,
    String? expectedTitle,
  }) async {
    if (expectedArtist == null ||
        expectedTitle == null ||
        expectedArtist.trim().isEmpty ||
        expectedTitle.trim().isEmpty) {
      return (null, false);
    }
    final queries = spotifySearchQueries(expectedTitle, expectedArtist);

    Map<String, dynamic> layout(Video video) {
      final song = Map<String, dynamic>.from(returnSongLayout(0, video));
      // The formatter splits on the first dash, which breaks titles such as
      // "Napoleon's Song - Remix". Keep the source playlist's verified labels.
      song['title'] = expectedTitle;
      song['artist'] = expectedArtist;
      return song;
    }

    // Each source gets a transient retry; a repeated rate limit stops import.
    Future<(Video?, bool)> attempt(Future<Video?> Function() operation) async {
      for (var i = 0; i < 2; i++) {
        try {
          return (await operation(), false);
        } on RequestLimitExceededException {
          if (i == 1) return (null, true);
          await Future.delayed(const Duration(seconds: 5));
        } catch (e, stackTrace) {
          if (i == 1) {
            logger.log(
              'Error searching Spotify import match for "$query"',
              error: e,
              stackTrace: stackTrace,
            );
            return (null, false);
          }
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
      return (null, false);
    }

    // An exact official upload omitted from search can still have public
    // oEmbed metadata even when YouTube's player endpoint rejects this device.
    // This only checks title/artist, not playback availability.
    final knownId = knownSpotifyVideoId(expectedTitle, expectedArtist);
    if (knownId != null) {
      final (video, limited) = await attempt(
        () => lookupKnownSpotifyVideo(
          knownId,
          expectedTitle: expectedTitle,
          expectedArtist: expectedArtist,
        ),
      );
      if (limited) return (null, true);
      if (video != null) return (layout(video), false);
    }

    for (final search in queries.take(2)) {
      final (video, limited) = await attempt(
        () => ytMusicClient.music
            .searchSong(
              search,
              matches: (title, artist) => isSafeMusicMatch(
                expectedTitle: expectedTitle,
                expectedArtist: expectedArtist,
                musicTitle: title,
                musicArtist: artist,
              ),
            )
            .timeout(const Duration(seconds: 15)),
      );
      if (limited) return (null, true);
      if (video != null) return (layout(video), false);
    }

    for (final search in queries.reversed.take(2)) {
      final (video, limited) = await attempt(() async {
        final results = await ytClient.search
            .search(search)
            .timeout(const Duration(seconds: 15));
        for (final candidate in results.take(20)) {
          if (isSafeVideoMatch(
            expectedTitle: expectedTitle,
            expectedArtist: expectedArtist,
            videoTitle: candidate.title,
            videoAuthor: candidate.author,
          ))
            return candidate;
        }
        return null;
      });
      if (limited) return (null, true);
      if (video != null) return (layout(video), false);
    }
    return (null, false);
  }

  List<List<String>> _parseCsv(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    var field = StringBuffer();
    var quoted = false;

    for (var index = 0; index < input.length; index++) {
      final character = input[index];
      if (character == '"') {
        if (quoted && index + 1 < input.length && input[index + 1] == '"') {
          field.write('"');
          index++;
        } else {
          quoted = !quoted;
        }
      } else if (character == ',' && !quoted) {
        row.add(field.toString());
        field = StringBuffer();
      } else if ((character == '\n' || character == '\r') && !quoted) {
        if (character == '\r' &&
            index + 1 < input.length &&
            input[index + 1] == '\n') {
          index++;
        }
        row.add(field.toString());
        field = StringBuffer();
        if (row.any((value) => value.trim().isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        field.write(character);
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      if (row.any((value) => value.trim().isNotEmpty)) rows.add(row);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n!.importSpotifyPlaylistTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n!.spotifyLinkInstructions),
            const SizedBox(height: 12),
            TextField(
              controller: _spotifyUrlController,
              enabled: !_isImporting,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: context.l10n!.spotifyLinkLabel,
                hintText: 'https://open.spotify.com/playlist/…',
                filled: true,
                fillColor: colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isImporting ? null : _importFromLink,
              icon: const Icon(FluentIcons.link_24_regular),
              label: Text(
                _isImporting
                    ? context.l10n!.spotifyPlaylistImporting
                    : context.l10n!.spotifyLinkButton,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n!.spotifyCsvAlternative,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(context.l10n!.importSpotifyPlaylistInstructions),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => launchURL(
                Uri.parse('https://www.chosic.com/spotify-playlist-exporter/'),
              ),
              icon: const Icon(FluentIcons.open_24_regular),
              label: Text(context.l10n!.openChosicExporter),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isImporting ? null : _chooseFile,
              icon: const Icon(FluentIcons.document_add_24_regular),
              label: Text(_fileName ?? context.l10n!.chooseCsvFile),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _playlistNameController,
              enabled: !_isImporting,
              decoration: InputDecoration(
                labelText: '${context.l10n!.playlistName} *',
                hintText: context.l10n!.spotifyPlaylistNameHint,
                filled: true,
                fillColor: colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _csvController,
              enabled: !_isImporting,
              minLines: 10,
              maxLines: 18,
              decoration: InputDecoration(
                labelText: context.l10n!.pasteCsv,
                hintText: context.l10n!.spotifyCsvHint,
                alignLabelWithHint: true,
                filled: true,
                fillColor: colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isImporting ? null : _importPlaylist,
              icon: _isImporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(FluentIcons.arrow_upload_24_regular),
              label: Text(
                _isImporting
                    ? context.l10n!.spotifyPlaylistImporting
                    : context.l10n!.importPlaylist,
              ),
            ),
            if (_isImporting && _totalCount > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _processedCount / _totalCount,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n!.spotifyPlaylistProgress(
                  _processedCount,
                  _totalCount,
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: MiniPlayer.playerHeight + 24),
          ],
        ),
      ),
    );
  }
}
