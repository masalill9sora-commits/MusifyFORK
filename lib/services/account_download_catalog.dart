/// Portable metadata only: never upload downloaded audio or local file paths.
List<Map<String, dynamic>> portableAccountDownloads(Iterable<dynamic> songs) {
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final value in songs) {
    if (value is! Map) continue;
    final id = value['ytid'];
    // Only YouTube IDs can be downloaded by makeSongOffline today.
    if (id is! String || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)) continue;
    final title = value['title'];
    if (title is! String || title.trim().isEmpty || !seen.add(id)) continue;
    if (out.length >= 5000)
      throw const FormatException('Too many saved downloads');
    final artist = value['artist'];
    final duration = value['duration'];
    out.add({
      'ytid': id,
      'title': title.length <= 200 ? title : title.substring(0, 200),
      if (artist is String)
        'artist': artist.length <= 200 ? artist : artist.substring(0, 200),
      // Rebuild public thumbnails instead of leaking file paths or signed URLs.
      'highResImage': 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
      'lowResImage': 'https://i.ytimg.com/vi/$id/default.jpg',
      if (duration is num && duration.isFinite && duration >= 0)
        'duration': duration,
      'isLive': false,
    });
  }
  return out;
}

List<Map<String, dynamic>> mergeAccountDownloads(Iterable<dynamic> rows) {
  final all = <dynamic>[];
  for (final row in rows) {
    if (row is Map && row['songs'] is List) all.addAll(row['songs'] as List);
  }
  return portableAccountDownloads(all);
}

/// Prevent an account switch from uploading the previous user's local library.
bool accountMaySync(Object? boundOwner, String currentOwner) =>
    boundOwner == null || boundOwner == currentOwner;
