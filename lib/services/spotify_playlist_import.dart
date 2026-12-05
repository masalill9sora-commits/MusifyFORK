import 'dart:async';
import 'dart:convert';

import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

typedef SpotifyImportTrack = ({String title, String artist});

class SpotifyPublicPlaylist {
  const SpotifyPublicPlaylist(this.name, this.tracks);
  final String name;
  final List<SpotifyImportTrack> tracks;
}

String? spotifyPlaylistId(String input) {
  final raw = input.trim();
  final spotifyUri = RegExp(r'^spotify:playlist:([A-Za-z0-9]{22})$')
      .firstMatch(raw);
  if (spotifyUri != null) return spotifyUri.group(1);
  final uri = Uri.tryParse(raw);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.toLowerCase() != 'open.spotify.com' ||
      uri.hasPort ||
      uri.userInfo.isNotEmpty)
    return null;
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isNotEmpty &&
      RegExp(r'^intl-[A-Za-z-]+$').hasMatch(segments.first))
    segments.removeAt(0);
  if (segments.isNotEmpty && segments.first == 'embed') segments.removeAt(0);
  if (segments.length != 2 ||
      segments.first != 'playlist' ||
      !RegExp(r'^[A-Za-z0-9]{22}$').hasMatch(segments[1]))
    return null;
  return segments[1];
}

SpotifyPublicPlaylist parseSpotifyEmbed(String source) {
  final script = html.parse(source).querySelector('script#__NEXT_DATA__');
  if (script == null)
    throw const FormatException('Spotify embed data unavailable');
  final dynamic json = jsonDecode(script.text);
  final dynamic entity = json['props']['pageProps']['state']['data']['entity'];
  if (entity is! Map || entity['trackList'] is! List)
    throw const FormatException('Playlist unavailable');
  final tracks = <SpotifyImportTrack>[];
  for (final dynamic item in entity['trackList'] as List) {
    if (item is! Map || item['entityType'] != 'track') continue;
    final title = item['title'];
    final artist = item['subtitle'];
    if (title is String &&
        title.trim().isNotEmpty &&
        artist is String &&
        artist.trim().isNotEmpty) {
      tracks.add((title: title.trim(), artist: artist.trim()));
    }
  }
  if (tracks.isEmpty) throw const FormatException('No available tracks');
  final name = entity['name'];
  return SpotifyPublicPlaylist(
    name is String && name.trim().isNotEmpty ? name.trim() : 'Spotify',
    tracks,
  );
}

Future<SpotifyPublicPlaylist> loadPublicSpotifyPlaylist(
  String input, {
  http.Client? client,
}) async {
  final id = spotifyPlaylistId(input);
  if (id == null) throw const FormatException('Invalid Spotify playlist URL');
  final ownClient = client == null;
  final c = client ?? http.Client();
  try {
    final response = await c
        .get(
          Uri.https('open.spotify.com', '/embed/playlist/$id'),
          headers: {'User-Agent': 'Mozilla/5.0'},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200)
      throw const FormatException('Playlist unavailable');
    return parseSpotifyEmbed(utf8.decode(response.bodyBytes));
  } finally {
    if (ownClient) c.close();
  }
}
