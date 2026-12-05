/// Accept only genuine HTTPS YouTube playlist links, never arbitrary hosts.
String? youtubePlaylistId(String text) {
  final uri = Uri.tryParse(text.trim());
  const hosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'music.youtube.com',
    'youtu.be',
  };
  if (uri == null ||
      uri.scheme.toLowerCase() != 'https' ||
      !hosts.contains(uri.host.toLowerCase()) ||
      uri.hasPort ||
      uri.userInfo.isNotEmpty)
    return null;
  final ids = uri.queryParametersAll['list'];
  if (ids == null || ids.length != 1) return null;
  final id = ids.single;
  if (!RegExp(r'^[A-Za-z0-9_-]{10,128}$').hasMatch(id)) return null;
  // Dynamic mixes and private lists may fail at the source; do not reject
  // public YouTube Music playlists based on their prefix.
  return id;
}
