import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:musify/services/spotify_song_matching.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// Resolve a known id through public metadata. This verifies the title and
/// credited artist, but it cannot guarantee playback on the user's device.
Future<Video?> lookupKnownSpotifyVideo(
  String id, {
  required String expectedTitle,
  required String expectedArtist,
  http.Client? client,
}) async {
  if (knownSpotifyVideoId(expectedTitle, expectedArtist) != id) return null;
  final ownClient = client == null;
  final c = client ?? http.Client();
  try {
    final response = await c
        .get(
          Uri.https('www.youtube.com', '/oembed', {
            'url': 'https://www.youtube.com/watch?v=$id',
            'format': 'json',
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 429) {
      throw RequestLimitExceededException('YouTube oEmbed rate limited');
    }
    if (response.statusCode != 200) return null;
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map ||
        data['title'] is! String ||
        data['author_name'] is! String)
      return null;
    final title = data['title'] as String;
    final author = data['author_name'] as String;
    if (!isSafeVideoMatch(
      expectedTitle: expectedTitle,
      expectedArtist: expectedArtist,
      videoTitle: title,
      videoAuthor: author,
    ))
      return null;
    final channelUrl = Uri.tryParse(data['author_url']?.toString() ?? '');
    final parts = channelUrl?.pathSegments ?? const <String>[];
    final channel =
        parts.length == 2 &&
            parts.first == 'channel' &&
            parts.last.startsWith('UC')
        ? parts.last
        : 'UC0000000000000000000000';
    return Video(
      VideoId(id),
      title,
      author,
      ChannelId.fromString(channel),
      null,
      null,
      null,
      '',
      null,
      ThumbnailSet(id),
      null,
      const Engagement(0, null, null),
      false,
    );
  } finally {
    if (ownClient) c.close();
  }
}
