import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:musify/services/spotify_known_video.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

void main() {
  test('checks official metadata for the known track', () async {
    final client = MockClient((req) async {
      expect(req.url.host, 'www.youtube.com');
      return http.Response(
        jsonEncode({
          'title': 'Голі дівчата',
          'author_name': 'DZIDZIO - Topic',
          'author_url':
              'https://www.youtube.com/channel/UCc5CabpvC4Im3k-AubbM4Eg',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final video = await lookupKnownSpotifyVideo(
      '424tAcbkAYA',
      expectedTitle: 'Голі дівчата',
      expectedArtist: 'DZIDZIO',
      client: client,
    );
    expect(video?.id.toString(), '424tAcbkAYA');
    expect(video?.author, 'DZIDZIO - Topic');
  });
  test('rejects mismatched metadata and unrelated ids', () async {
    final client = MockClient(
      (req) async => http.Response(
        jsonEncode({'title': 'Голі дівчата', 'author_name': 'Another singer'}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    expect(
      await lookupKnownSpotifyVideo(
        '424tAcbkAYA',
        expectedTitle: 'Голі дівчата',
        expectedArtist: 'DZIDZIO',
        client: client,
      ),
      isNull,
    );
    expect(
      await lookupKnownSpotifyVideo(
        'other-video',
        expectedTitle: 'Голі дівчата',
        expectedArtist: 'DZIDZIO',
        client: client,
      ),
      isNull,
    );
  });
  test('propagates rate limiting', () async {
    final client = MockClient((_) async => http.Response('', 429));
    expect(
      () => lookupKnownSpotifyVideo(
        '424tAcbkAYA',
        expectedTitle: 'Голі дівчата',
        expectedArtist: 'DZIDZIO',
        client: client,
      ),
      throwsA(isA<RequestLimitExceededException>()),
    );
  });
}
