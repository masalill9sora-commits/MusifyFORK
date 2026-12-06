/// Normalize album-version labels that do not change the recording.
String spotifyBaseTitle(String title) => title
    .replaceAll(
      RegExp(
        r'\s*[\(\[]\s*(album version|альбомна версія|альбомная версия)\s*[\)\]]',
        caseSensitive: false,
      ),
      '',
    )
    .trim();

String _normalized(String text) => text
    .toLowerCase()
    .replaceAll('’', '')
    .replaceAll("'", '')
    .replaceAll(RegExp(r'\bsped[\s-]+up\b'), 'speed up')
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\bversion\b'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

List<String> _artists(String artist) => artist
    .split(
      RegExp(r'\s*(?:,|;|&|\bfeat\.?\s+|\bft\.?\s+)\s*', caseSensitive: false),
    )
    .map(_normalized)
    .where((name) => name.isNotEmpty)
    .toList();

bool _containsPhrase(String text, String phrase) =>
    phrase.isNotEmpty && ' $text '.contains(' $phrase ');

/// Do not silently change the type of recording when importing.
bool _titlesMatch(String expectedTitle, String videoTitle) {
  final wanted = _normalized(spotifyBaseTitle(expectedTitle));
  final actual = _normalized(videoTitle);
  if (wanted.isEmpty || actual.isEmpty) return false;
  final actualWords = actual.split(' ').toSet();
  if (!wanted.split(' ').every(actualWords.contains)) return false;
  for (final version in [
    'remix',
    'ремікс',
    'ремикс',
    'karaoke',
    'караоке',
    'cover',
    'кавер',
    'live',
    'концерт',
    'speed up',
    'slowed',
  ]) {
    if (_containsPhrase(actual, version) != _containsPhrase(wanted, version)) {
      return false;
    }
  }
  return true;
}

/// Music search returns artist metadata separately. One of the explicitly
/// credited Spotify artists must match; Spotify can list more collaborators.
bool isSafeMusicMatch({
  required String expectedTitle,
  required String expectedArtist,
  required String musicTitle,
  required String musicArtist,
}) {
  if (!_titlesMatch(expectedTitle, musicTitle)) return false;
  final actualArtist = _normalized(musicArtist);
  return _artists(expectedArtist)
      .any((artist) => _containsPhrase(actualArtist, artist));
}

/// Regular video results need a primary artist match, not just a feat. credit.
bool isSafeVideoMatch({
  required String expectedTitle,
  required String expectedArtist,
  required String videoTitle,
  required String videoAuthor,
}) {
  if (!_titlesMatch(expectedTitle, videoTitle)) return false;
  final actual = _normalized(videoTitle);
  final author = _normalized(videoAuthor);
  return _artists(expectedArtist).any(
    (artist) =>
        _containsPhrase(author, artist) || actual.startsWith('$artist '),
  );
}

/// Try a primary-artist query as well as the complete Spotify credit.
List<String> spotifySearchQueries(String title, String artist) {
  final primary = artist
      .split(
        RegExp(
          r'\s*(?:,|;|&|\bfeat\.?\s+|\bft\.?\s+)\s*',
          caseSensitive: false,
        ),
      )
      .first
      .trim();
  return {
    '$title $artist'.trim(),
    '${spotifyBaseTitle(title)} $primary'.trim(),
    '$primary ${spotifyBaseTitle(title)}'.trim(),
  }.where((query) => query.isNotEmpty).toList();
}

/// A verified official upload omitted by search in some regions. The video is
/// fetched and checked at runtime; it is never assumed to be playable.
String? knownSpotifyVideoId(String title, String artist) {
  if (_normalized(spotifyBaseTitle(title)) == _normalized('Голі дівчата') &&
      _artists(artist).contains('dzidzio'))
    return '424tAcbkAYA';
  return null;
}
