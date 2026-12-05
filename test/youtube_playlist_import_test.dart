import 'package:flutter_test/flutter_test.dart';
import 'package:musify/services/youtube_playlist_import.dart';

void main() {
  const id = 'PLgzTt0k8mXzEk586ze4BjvDXR7c-TUSnx';
  test('accepts YouTube and YouTube Music playlist links', () {
    expect(
      youtubePlaylistId('https://music.youtube.com/playlist?list=$id&si=hello'),
      id,
    );
    expect(youtubePlaylistId('https://www.youtube.com/playlist?list=$id'), id);
    expect(youtubePlaylistId('https://youtu.be/abc?list=$id'), id);
    expect(
      youtubePlaylistId('https://www.youtube.com/watch?v=abc&list=$id'),
      id,
    );
    expect(
      youtubePlaylistId(
        'https://music.youtube.com/playlist?list=RDCLAK5uy_lBNUteBRencHzKelu5iDHwLF6mYqjL-JU',
      ),
      isNotNull,
    );
  });
  test('rejects unsafe links and malformed playlist ids', () {
    for (final url in [
      'http://youtube.com/playlist?list=$id',
      'https://youtube.com.evil.test/playlist?list=$id',
      'https://evil@youtube.com/playlist?list=$id',
      'https://youtube.com:8443/playlist?list=$id',
      'https://youtube.com/playlist?list=$id&list=anotherOne123',
      'https://youtube.com/playlist?list=bad',
      'https://youtube.com/watch?v=abcdef',
      'javascript:alert(1)',
    ]) {
      expect(youtubePlaylistId(url), isNull, reason: url);
    }
  });
}
