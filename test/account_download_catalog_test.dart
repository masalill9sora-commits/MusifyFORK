import 'package:flutter_test/flutter_test.dart';
import 'package:musify/services/account_download_catalog.dart';

void main() {
  test('removes private local paths, invalid ids and duplicate songs', () {
    final result = portableAccountDownloads([
      {
        'ytid': '424tAcbkAYA',
        'title': 'Голі дівчата',
        'artist': 'DZIDZIO',
        'audioPath': '/private/a.mp3',
        'artworkPath': '/private/art.jpg',
        'image': '/private/cover.jpg',
        'highResImage': 'https://example.com/private?token=secret',
      },
      {'ytid': '424tAcbkAYA', 'title': 'duplicate'},
      {'ytid': 'community:123', 'title': 'not a YouTube id'},
      {'ytid': '../bad', 'title': 'unsafe'},
    ]);
    expect(result, hasLength(1));
    expect(result.first['ytid'], '424tAcbkAYA');
    expect(result.first.containsKey('audioPath'), isFalse);
    expect(result.first.containsKey('artworkPath'), isFalse);
    expect(result.first.toString(), isNot(contains('/private')));
    expect(result.first.toString(), isNot(contains('token=secret')));
  });
  test('merges the lists from different devices without duplicate ids', () {
    final result = mergeAccountDownloads([
      {
        'songs': [
          {'ytid': '424tAcbkAYA', 'title': 'Song'},
        ],
      },
      {
        'songs': [
          {'ytid': '424tAcbkAYA', 'title': 'Song'},
          {'ytid': 'NDT6k7_y3AY', 'title': 'Second'},
        ],
      },
    ]);
    expect(result.map((x) => x['ytid']), ['424tAcbkAYA', 'NDT6k7_y3AY']);
  });
  test('never syncs a different account over this device library', () {
    expect(accountMaySync(null, 'account-a'), isTrue);
    expect(accountMaySync('account-a', 'account-a'), isTrue);
    expect(accountMaySync('account-a', 'account-b'), isFalse);
    expect(accountMaySync(23, 'account-b'), isFalse);
  });
}
