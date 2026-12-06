/*
 *     Copyright (C) 2026 Valeri Gokadze
 *
 *     Musify is free software: you can redistribute it and/or modify
 *     it under the terms of the GNU General Public License as published by
 *     the Free Software Foundation, either version 3 of the License, or
 *     (at your option) any later version.
 *
 *     Musify is distributed in the hope that it will be useful,
 *     but WITHOUT ANY WARRANTY; without even the implied warranty of
 *     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *     GNU General Public License for more details.
 *
 *     You should have received a copy of the GNU General Public License
 *     along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 *
 *     For more information about Musify, including how to contribute,
 *     please visit: https://github.com/gokadzev/Musify
 */

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/constants/app_constants.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/screens/community_page.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/community_service.dart';
import 'package:musify/services/listening_stats_service.dart';
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/app_utils.dart';
import 'package:musify/utilities/async_loader.dart';
import 'package:musify/utilities/listening_stats_utils.dart';
import 'package:musify/widgets/announcement_box.dart';
import 'package:musify/widgets/home_visuals.dart';
import 'package:musify/widgets/listening_recap_card.dart';
import 'package:musify/widgets/mini_player_bottom_space.dart';
import 'package:musify/widgets/playlist_cube.dart';
import 'package:musify/widgets/recommended_songs_section.dart';
import 'package:musify/widgets/section_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.suggestedPlaylists, this.recommendedSongs});

  // Optional data sources allow deterministic UI tests without network access.
  final Future<List>? suggestedPlaylists;
  final Future<List>? recommendedSongs;

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List> _suggestedPlaylistsFuture;
  late Future<List> _recommendedSongsFuture;
  late Future<List> _publishedSongsFuture;
  int _filter = 0;

  @override
  void initState() {
    super.initState();
    _suggestedPlaylistsFuture =
        widget.suggestedPlaylists ??
        getPlaylists(playlistsNum: recommendedCubesNumber);
    _recommendedSongsFuture = widget.recommendedSongs ?? getRecommendedSongs();
    _publishedSongsFuture = _loadPublishedSongs();
    communityCatalogRevision.addListener(_refreshPublishedSongs);
    externalRecommendations.addListener(_refreshRecommendedSongs);
  }

  @override
  void dispose() {
    communityCatalogRevision.removeListener(_refreshPublishedSongs);
    externalRecommendations.removeListener(_refreshRecommendedSongs);
    super.dispose();
  }

  Future<List> _loadPublishedSongs() async {
    try {
      return await CommunityService.instance.recentSongs();
    } catch (e, stack) {
      logger.log('Error loading published songs', error: e, stackTrace: stack);
      return [];
    }
  }

  void _refreshPublishedSongs() {
    if (mounted) setState(() => _publishedSongsFuture = _loadPublishedSongs());
  }

  void _refreshRecommendedSongs() {
    if (!mounted) return;
    setState(() {
      _recommendedSongsFuture =
          widget.recommendedSongs ?? getRecommendedSongs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final playlistHeight = (MediaQuery.sizeOf(context).width * 0.39).clamp(
      132.0,
      190.0,
    );
    final l10n = context.l10n!;
    return Scaffold(
      body: Column(
        children: [
          HomeFilterBar(
            labels: [
              l10n.allContent,
              l10n.timeMachine,
              l10n.playlists,
              l10n.songs,
            ],
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
            settingsLabel: Localizations.localeOf(context).languageCode == 'uk'
                ? 'Акаунт'
                : Localizations.localeOf(context).languageCode == 'ru'
                ? 'Аккаунт'
                : 'Account',
            onSettings: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AccountPortalPage(),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ValueListenableBuilder<String?>(
                    valueListenable: announcementURL,
                    builder: (_, url, __) {
                      if (url == null) return const SizedBox.shrink();
                      final isSponsor = isSponsorshipAnnouncementUrl(url);
                      return AnnouncementBox(
                        message: isSponsor
                            ? l10n.sponsorProject
                            : l10n.newAnnouncement,
                        url: url,
                        icon: isSponsor
                            ? FluentIcons.heart_24_filled
                            : FluentIcons.megaphone_24_filled,
                        onDismiss: () async {
                          announcementURL.value = null;
                        },
                      );
                    },
                  ),
                  if (_filter == 0) ...[
                    const SizedBox(height: 14),
                    _buildQuickPlaylists(),
                    const SizedBox(height: 22),
                  ],
                  if (_filter == 0 || _filter == 1) ...[
                    _buildStatsBanner(),
                    const SizedBox(height: 10),
                  ],
                  if (_filter == 0 || _filter == 2) ...[
                    _buildSuggestedPlaylists(playlistHeight),
                    _buildSuggestedPlaylists(
                      playlistHeight,
                      showOnlyLiked: true,
                    ),
                  ],
                  if (_filter == 0 || _filter == 1)
                    _buildCurrentMonthRecapSection(),
                  if (_filter == 0 || _filter == 3)
                    _buildRecommendedSongsSection(),
                  const MiniPlayerBottomSpace(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPlaylists() {
    return FutureBuilder<List>(
      future: _suggestedPlaylistsFuture,
      builder: (context, snapshot) {
        final playlists = (snapshot.data ?? [])
            .whereType<Map>()
            .take(2)
            .toList();
        return HomeQuickPlaylists(
          playlists: playlists,
          onOpen: (playlist) =>
              context.push('/home/playlist/${playlist['ytid']}'),
        );
      },
    );
  }

  Widget _buildStatsBanner() {
    return HomeStatsBanner(
      title: context.l10n!.timeMachine,
      subtitle: context.l10n!.listeningStats,
      buttonLabel: context.l10n!.tapToView,
      onOpen: () => context.push('/home/timeMachine'),
    );
  }

  Widget _buildSuggestedPlaylists(
    double playlistHeight, {
    bool showOnlyLiked = false,
  }) {
    if (showOnlyLiked) {
      return ValueListenableBuilder<List<Map>>(
        valueListenable: userLikedPlaylists,
        builder: (_, likedPlaylists, __) => _buildSuggestedPlaylistsSection(
          playlistHeight,
          likedPlaylists
              .where((playlist) => !isArtistPlaylist(playlist))
              .take(recommendedCubesNumber)
              .toList(),
          showOnlyLiked: true,
        ),
      );
    }

    return AsyncLoader<List<dynamic>>(
      future: _suggestedPlaylistsFuture,
      builder: (context, playlists) =>
          _buildSuggestedPlaylistsSection(playlistHeight, playlists),
    );
  }

  Widget _buildSuggestedPlaylistsSection(
    double playlistHeight,
    List<dynamic> playlists, {
    bool showOnlyLiked = false,
  }) {
    if (playlists.isEmpty) return const SizedBox.shrink();

    final sectionTitle = showOnlyLiked
        ? context.l10n!.backToFavorites
        : context.l10n!.suggestedPlaylists;
    final itemsNumber = playlists.length.clamp(0, recommendedCubesNumber);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: sectionTitle),
        SizedBox(
          height:
              playlistHeight +
              16 +
              MediaQuery.textScalerOf(context).scale(14) * 4.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: itemsNumber,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final playlist = playlists[index] as Map;
              final title = playlist['title']?.toString() ?? '';
              return SizedBox(
                width: playlistHeight,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () =>
                        context.push('/home/playlist/${playlist['ytid']}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PlaylistCube(
                          playlist,
                          size: playlistHeight,
                          borderRadius: 6,
                          showTypeLabel: false,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          playlist['isAlbum'] == true
                              ? context.l10n!.album
                              : context.l10n!.playlist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedSongsSection() {
    // Render each source independently; a slow or unavailable source does not
    // suppress the other. Published songs appear in the regular recommendations.
    return FutureBuilder<List>(
      future: _publishedSongsFuture,
      builder: (context, published) => FutureBuilder<List>(
        future: _recommendedSongsFuture,
        builder: (context, recommended) {
          final songs = <dynamic>[...?published.data, ...?recommended.data];
          if (songs.isEmpty) return const SizedBox.shrink();
          return _buildRecommendedForYouSection(context, songs);
        },
      ),
    );
  }

  Widget _buildCurrentMonthRecapSection() {
    return ValueListenableBuilder<bool>(
      valueListenable: wrappedEnabled,
      builder: (_, isEnabled, __) {
        if (!isEnabled) return const SizedBox.shrink();

        final currentMonthKey = listeningStatsMonthKey(DateTime.now());
        final monthStats = listeningStatsService.monthStats(currentMonthKey);
        final songs = listeningStatsService.monthTopSongs(currentMonthKey);
        final displayMinutes = monthDisplayMinutes(monthStats);
        if (displayMinutes <= 0 && songs.isEmpty) {
          return const SizedBox.shrink();
        }

        final previewSongs = songs.take(wrappedShareSongsLimit).toList();
        final periodLabel = formatMonthPeriodLabel(
          Localizations.localeOf(context),
          currentMonthKey,
        );

        return Column(
          children: [
            SectionHeader(
              title: context.l10n!.timeMachine,
              icon: FluentIcons.data_trending_24_filled,
            ),
            ListeningRecapCard(
              periodLabel: periodLabel,
              minutes: displayMinutes,
              songs: previewSongs,
              onSongTap: (index) => _playRecapSongs(previewSongs, index),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => context.push('/home/timeMachine'),
                  icon: const Icon(FluentIcons.arrow_right_24_regular),
                  label: Text(context.l10n!.listeningStats),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _playRecapSongs(
    List<Map<String, dynamic>> songs,
    int index,
  ) async {
    if (songs.isEmpty) return;
    await audioHandler.playPlaylistSong(
      playlist: {'title': context.l10n!.timeMachine, 'list': songs},
      songIndex: index,
    );
  }

  Widget _buildRecommendedForYouSection(
    BuildContext context,
    List<dynamic> data,
  ) {
    return RecommendedSongsSection(
      title: context.l10n!.recommendedForYou,
      songs: data,
      listKeyPrefix: 'home_recommended',
    );
  }
}
