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
}
