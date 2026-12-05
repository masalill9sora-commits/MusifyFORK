import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:musify/services/spotify_playlist_import.dart';

void main() {
  const id = '37i9dQZF1DXcBWIGoYBM5M';
  test('accepts Spotify playlist links and rejects unsafe or invalid URLs', () {
    expect(spotifyPlaylistId('https://open.spotify.com/playlist/$id?si=abc'), id);
    expect(spotifyPlaylistId('https://open.spotify.com/intl-uk/playlist/$id'), id);
    expect(spotifyPlaylistId('spotify:playlist:$id'), id);
    expect(spotifyPlaylistId('https://open.spotify.com.evil.test/playlist/$id'), isNull);
    expect(spotifyPlaylistId('https://open.spotify.com@evil.test/playlist/$id'), isNull);
    expect(spotifyPlaylistId('http://open.spotify.com/playlist/$id'), isNull);
    expect(spotifyPlaylistId('https://open.spotify.com/track/$id'), isNull);
  });
  test('reads tracks in order, filters episodes and preserves text', () async {
    final json = jsonEncode({'props': {'pageProps': {'state': {'data': {'entity': {'name': 'My playlist', 'trackList': [
      {'entityType': 'track', 'title': 'One, "two"', 'subtitle': 'Artist'},
      {'entityType': 'episode', 'title': 'Podcast', 'subtitle': 'Host'},
      {'entityType': 'track', 'title': 'Трек', 'subtitle': 'Виконавець'},
    ]}}}}}});
    final client = MockClient((request) async {
      expect(request.url.host, 'open.spotify.com');
      expect(request.url.path, '/embed/playlist/$id');
      return http.Response.bytes(utf8.encode('<script id="__NEXT_DATA__" type="application/json">$json</script>'), 200);
    });
    final result = await loadPublicSpotifyPlaylist('spotify:playlist:$id', client: client);
    expect(result.name, 'My playlist');
    expect(result.tracks.map((t) => t.title).toList(), ['One, "two"', 'Трек']);
    client.close();
  });
  test('fails without creating an empty import when playlist is unavailable', () async {
    final client = MockClient((_) async => http.Response('not found', 404));
    expect(() => loadPublicSpotifyPlaylist('spotify:playlist:$id', client: client), throwsFormatException);
    expect(() => parseSpotifyEmbed('<html></html>'), throwsFormatException);
    client.close();
  });
}
