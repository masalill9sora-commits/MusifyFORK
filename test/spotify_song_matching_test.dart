import 'package:flutter_test/flutter_test.dart';
import 'package:musify/services/spotify_song_matching.dart';

void main() {
  test('matches verified title and artist despite album-version suffix', () {
    expect(
      isSafeVideoMatch(
        expectedTitle: 'Старі фотографії (Альбомна версія)',
        expectedArtist: 'Скрябін',
        videoTitle: 'Скрябін — Старі фотографії [Official Video]',
        videoAuthor: 'Кузьма Скрябін',
      ),
      isTrue,
    );
  });
  test('rejects a remix and a different title or artist', () {
    expect(
      isSafeVideoMatch(
        expectedTitle: 'Старі фотографії (Альбомна версія)',
        expectedArtist: 'Скрябін',
        videoTitle: 'Старі фотографії (A.Muzon Remix)',
        videoAuthor: 'Скрябін',
      ),
      isFalse,
    );
    expect(
      isSafeVideoMatch(
        expectedTitle: 'Голі дівчата',
        expectedArtist: 'DZIDZIO',
        videoTitle: 'ХА-ХА-ХА',
        videoAuthor: 'DZIDZIO',
      ),
      isFalse,
    );
    expect(
      isSafeVideoMatch(
        expectedTitle: 'Гопа-гопа',
        expectedArtist: 'DZIDZIO',
        videoTitle: 'Гопа-Гопа (feat. DZIDZIO)',
        videoAuthor: 'CJ MARS',
      ),
      isFalse,
    );
  });
  test('handles collaborations and equivalent speed-up spelling safely', () {
    expect(
      isSafeMusicMatch(
        expectedTitle: 'Amour Plastique - There is nothing we can do',
        expectedArtist: 'ImXgine, GUTZ',
        musicTitle: 'Amour Plastique (There is nothing we can do)',
        musicArtist: 'imxgine & GUTZ',
      ),
      isTrue,
    );
    expect(
      isSafeMusicMatch(
        expectedTitle: "Napoleon's Song - Speed Up Version",
        expectedArtist: 'ditto',
        musicTitle: 'Napoleon’s Song (Sped Up)',
        musicArtist: 'ditto',
      ),
      isTrue,
    );
    expect(
      isSafeMusicMatch(
        expectedTitle: "Napoleon's Song - Remix",
        expectedArtist: 'Cromka1',
        musicTitle: "Napoleon's Song (Remix)",
        musicArtist: 'Cromka1',
      ),
      isTrue,
    );
    expect(
      isSafeMusicMatch(
        expectedTitle: "Napoleon's Song - Remix",
        expectedArtist: 'Cromka1',
        musicTitle: "Napoleon's Song (Remix)",
        musicArtist: 'another artist',
      ),
      isFalse,
    );
    expect(
      isSafeMusicMatch(
        expectedTitle: "Napoleon's Song",
        expectedArtist: 'ditto',
        musicTitle: "Napoleon's Song (Sped Up)",
        musicArtist: 'ditto',
      ),
      isFalse,
    );
  });
  test('uses exact known official recording only for the intended track', () {
    expect(knownSpotifyVideoId('Голі дівчата', 'DZIDZIO'), '424tAcbkAYA');
    expect(knownSpotifyVideoId('Голі дівчата (Live)', 'DZIDZIO'), isNull);
    expect(knownSpotifyVideoId('Голі дівчата', 'Another artist'), isNull);
  });
  test('creates both full and shorter artist searches', () {
    final queries = spotifySearchQueries('Amour Plastique', 'ImXgine, GUTZ');
    expect(queries, contains('Amour Plastique ImXgine, GUTZ'));
    expect(queries, contains('Amour Plastique ImXgine'));
    expect(queries, contains('ImXgine Amour Plastique'));
  });
}
