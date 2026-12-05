import 'package:flutter_test/flutter_test.dart';
import 'package:musify/utilities/community_audio_url.dart';

void main() {
  test('only accepts HTTPS audio URLs in the configured public bucket', () {
    const prefix =
        'https://zxuxszxvehoequbjijzl.supabase.co/storage/v1/object/public/musify-audio/';
    expect(isCommunityAudioUrl('${prefix}user/a.mp3'), isTrue);
    expect(
      isCommunityAudioUrl(
        'http://zxuxszxvehoequbjijzl.supabase.co/storage/v1/object/public/musify-audio/x',
      ),
      isFalse,
    );
    expect(
      isCommunityAudioUrl(
        'https://zxuxszxvehoequbjijzl.supabase.co.evil.test/storage/v1/object/public/musify-audio/x',
      ),
      isFalse,
    );
    expect(
      isCommunityAudioUrl(
        'https://zxuxszxvehoequbjijzl.supabase.co/storage/v1/object/public/musify-covers/x',
      ),
      isFalse,
    );
    expect(
      isCommunityAudioUrl(
        'https://u@zxuxszxvehoequbjijzl.supabase.co/storage/v1/object/public/musify-audio/x',
      ),
      isFalse,
    );
  });
}
