/// Only play public audio from the configured Musify community bucket.
bool isCommunityAudioUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host == 'zxuxszxvehoequbjijzl.supabase.co' &&
      !uri.hasPort &&
      uri.userInfo.isEmpty &&
      uri.path.startsWith('/storage/v1/object/public/musify-audio/');
}
