/*
 * Copyright (C) 2026 Valeri Gokadze
 * Musify is free software under the GNU GPL v3 or later.
 */
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:musify/widgets/playlist_artwork.dart';

/// The header chips filter real home content; the avatar opens settings.
class HomeFilterBar extends StatelessWidget {
  const HomeFilterBar({
    required this.labels,
    required this.selected,
    required this.onSelected,
    required this.settingsLabel,
    required this.onSettings,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final String settingsLabel;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final height = math.max<double>(
      56,
      MediaQuery.textScalerOf(context).scale(14) + 24,
    );
    return SizedBox(
      height: height,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          Tooltip(
            message: settingsLabel,
            child: Material(
              color: colors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onSettings,
                customBorder: const CircleBorder(),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          for (var index = 0; index < labels.length; index++) ...[
            Semantics(
              selected: selected == index,
              button: true,
              child: Material(
                color: selected == index
                    ? colors.primary
                    : colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(40),
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () => onSelected(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: Text(
                        labels[index],
                        maxLines: 1,
                        style: TextStyle(
                          color: selected == index
                              ? colors.onPrimary
                              : colors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Compact shortcuts backed by actual playlist data.
class HomeQuickPlaylists extends StatelessWidget {
  const HomeQuickPlaylists({
    required this.playlists,
    required this.onOpen,
    super.key,
  });
  final List<Map> playlists;
  final ValueChanged<Map> onOpen;

  @override
  Widget build(BuildContext context) {
    if (playlists.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 310 ? 1 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: playlists
              .take(2)
              .map(
                (playlist) => SizedBox(
                  width: width,
                  height: math.max(
                    54,
                    MediaQuery.textScalerOf(context).scale(13) * 2.3 + 10,
                  ),
                  child: Material(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onOpen(playlist),
                      child: Row(
                        children: [
                          PlaylistArtwork(
                            playlistArtwork: playlist['image'] as String?,
                            size: 54,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                playlist['title']?.toString() ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

/// A real entry point into Musify's listening stats, not a Spotify Wrapped claim.
class HomeStatsBanner extends StatelessWidget {
  const HomeStatsBanner({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onOpen,
    super.key,
  });
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF9BCFF5), Color(0xFF7B56E7), Color(0xFFB4DB61)],
        ),
      ),
      padding: const EdgeInsets.all(3),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Material(
          color: const Color(0xFF14131B),
          child: InkWell(
            onTap: onOpen,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _SoundWavePainter()),
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 220),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFCBC1FF),
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFD5CFFF),
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onPressed: onOpen,
                        child: Text(
                          buttonLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SoundWavePainter extends CustomPainter {
  const _SoundWavePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [
      const Color(0xFF6559E9),
      const Color(0xFF94C8FF),
      const Color(0xFFB8D96A),
    ];
    for (var i = 0; i < 7; i++) {
      final radius = size.width * (.20 + i * .095);
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: .24 - i * .023)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 + i * 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final oval = Rect.fromCenter(
        center: center,
        width: radius * 2,
        height: radius * .82,
      );
      canvas.drawArc(oval, -math.pi * .95, math.pi * 1.9, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
