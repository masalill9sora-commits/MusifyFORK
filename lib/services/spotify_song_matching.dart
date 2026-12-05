/// Conservative fallback for Spotify titles that differ from YouTube titles.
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
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Reject loose substitutions such as remixes, covers or live performances.
bool isSafeVideoMatch({
  required String expectedTitle,
  required String expectedArtist,
  required String videoTitle,
  required String videoAuthor,
}) {
  final wanted = _normalized(spotifyBaseTitle(expectedTitle));
  final actual = _normalized(videoTitle);
  final artist = _normalized(expectedArtist);
  final author = _normalized(videoAuthor);
  if (wanted.isEmpty || artist.isEmpty) return false;
  final titleWords = wanted.split(' ');
  final actualWords = actual.split(' ').toSet();
  if (!titleWords.every(actualWords.contains)) return false;
  final combined = '$actual $author';
  const unwanted = [
    'remix',
    'ремікс',
    'ремикс',
    'karaoke',
    'караоке',
    'cover',
    'кавер',
    'live',
    'концерт',
    'sped up',
    'slowed',
  ];
  final expected = _normalized(expectedTitle);
  if (unwanted.any((w) => combined.contains(w) && !expected.contains(w)))
    return false;
  // Require the artist in the channel or at the beginning of the title.
  // A mere "feat." credit should not silently substitute another artist's track.
  return author.contains(artist) || actual.startsWith('$artist ');
}
