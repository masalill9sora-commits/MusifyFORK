import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:musify/utilities/community_search.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const communityUrl = 'https://zxuxszxvehoequbjijzl.supabase.co';
const communityKey = 'sb_publishable_zY_ZD3jbHsV5NotKt5dD7A_XhPG7Hel';

class _SecureSessionStorage extends LocalStorage {
  const _SecureSessionStorage();
  static const _storage = FlutterSecureStorage();
  static const _key = 'musify_supabase_session';
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() async =>
      (await _storage.read(key: _key)) != null;
  @override
  Future<String?> accessToken() => _storage.read(key: _key);
  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);
  @override
  Future<void> persistSession(String value) =>
      _storage.write(key: _key, value: value);
}

final communityCatalogRevision = ValueNotifier<int>(0);

class CommunityService {
  CommunityService._();
  static final instance = CommunityService._();
  Future<void>? _initializing;
  Future<void> initialize() => _initializing ??= _init().then<void>(
    (_) {},
    onError: (Object error, StackTrace stack) {
      _initializing = null;
      Error.throwWithStackTrace(error, stack);
    },
  );
  Future<void> _init() async {
    await Supabase.initialize(
      url: communityUrl,
      publishableKey: communityKey,
      debug: false,
      authOptions: const FlutterAuthClientOptions(
        localStorage: _SecureSessionStorage(),
        detectSessionInUri: false,
      ),
    );
  }

  SupabaseClient get client => Supabase.instance.client;
  User? get user => client.auth.currentUser;
  Future<List<Map<String, dynamic>>> listTracks() async {
    final data = await client
        .from('musify_tracks')
        .select()
        .order('created_at', ascending: false)
        .limit(100);
    return data.map(Map<String, dynamic>.from).toList();
  }

  /// Search the entire public catalog on the server, not just the newest page.
  Future<List<Map<String, dynamic>>> searchTracks(String query) async {
    final terms = communitySearchTerms(query);
    if (terms.isEmpty) return [];
    await initialize();
    var request = client.from('musify_tracks').select();
    for (final term in terms) {
      request = request.or('title.ilike.%$term%,artist.ilike.%$term%');
    }
    final data = await request.order('created_at', ascending: false).limit(15);
    return data
        .map((track) => songMap(Map<String, dynamic>.from(track)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> recentSongs() async {
    await initialize();
    final data = await client
        .from('musify_tracks')
        .select()
        .order('created_at', ascending: false)
        .limit(6);
    return data
        .map((track) => songMap(Map<String, dynamic>.from(track)))
        .toList();
  }

  String audioUrl(String path) =>
      client.storage.from('musify-audio').getPublicUrl(path);
  String? coverUrl(String? path) => path == null || path.isEmpty
      ? null
      : client.storage.from('musify-covers').getPublicUrl(path);
  Map<String, dynamic> songMap(Map<String, dynamic> track) {
    final id = track['id'] as String;
    final cover = coverUrl(track['cover_path'] as String?) ?? '';
    return {
      'id': 'community:$id',
      'ytid': 'community:$id',
      'title': track['title'],
      'artist': track['artist'],
      'highResImage': cover,
      'lowResImage': cover,
      'isLive': false,
      'communityStreamUrl': audioUrl(track['audio_path'] as String),
    };
  }

  static const audioTypes = {
    'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4',
    'aac': 'audio/aac',
    'wav': 'audio/wav',
    'flac': 'audio/flac',
    'ogg': 'audio/ogg',
  };
  static const imageTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };
  Future<void> publish({
    required PlatformFile audio,
    PlatformFile? cover,
    required String title,
    required String artist,
    required String credit,
  }) async {
    final owner = user;
    if (owner == null) throw StateError('Sign in required');
    final audioExt = audio.extension?.toLowerCase();
    final coverExt = cover?.extension?.toLowerCase();
    if (!audioTypes.containsKey(audioExt) ||
        (cover != null && !imageTypes.containsKey(coverExt))) {
      throw ArgumentError('Invalid file type');
    }
    final audioLength = await audio.length();
    final coverLength = cover == null ? null : await cover.length();
    if (audioLength == null ||
        audioLength <= 0 ||
        audioLength > 30 * 1024 * 1024 ||
        (cover != null &&
            (coverLength == null ||
                coverLength <= 0 ||
                coverLength > 5 * 1024 * 1024))) {
      throw ArgumentError('Invalid file size');
    }
    final audioBytes = await audio.readAsBytes();
    final coverBytes = cover == null ? null : await cover.readAsBytes();
    if (audioBytes.isEmpty ||
        audioBytes.length > 30 * 1024 * 1024 ||
        (coverBytes != null &&
            (coverBytes.isEmpty || coverBytes.length > 5 * 1024 * 1024))) {
      throw ArgumentError('Invalid file size');
    }
    final rand = Random.secure();
    final nonce = List.generate(
      16,
      (_) => rand.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final audioPath = '${owner.id}/$nonce.$audioExt';
    final coverPath = cover == null ? null : '${owner.id}/$nonce.$coverExt';
    var audioUploaded = false;
    var coverUploaded = false;
    try {
      await client.storage
          .from('musify-audio')
          .uploadBinary(
            audioPath,
            audioBytes,
            fileOptions: FileOptions(contentType: audioTypes[audioExt]),
          );
      audioUploaded = true;
      if (cover != null && coverPath != null) {
        await client.storage
            .from('musify-covers')
            .uploadBinary(
              coverPath,
              coverBytes!,
              fileOptions: FileOptions(contentType: imageTypes[coverExt]),
            );
        coverUploaded = true;
      }
      await client.from('musify_tracks').insert({
        'title': title.trim(),
        'artist': artist.trim(),
        'credit_type': credit,
        'audio_path': audioPath,
        if (coverPath != null) 'cover_path': coverPath,
      });
      communityCatalogRevision.value++;
    } catch (_) {
      if (audioUploaded) {
        try {
          await client.storage.from('musify-audio').remove([audioPath]);
        } catch (_) {}
      }
      if (coverUploaded && coverPath != null) {
        try {
          await client.storage.from('musify-covers').remove([coverPath]);
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> deleteTrack(Map<String, dynamic> track) async {
    if (user == null || track['owner_id'] != user!.id)
      throw StateError('Not owner');
    await client
        .from('musify_tracks')
        .delete()
        .eq('id', track['id'])
        .eq('owner_id', user!.id);
    communityCatalogRevision.value++;
    await client.storage.from('musify-audio').remove([
      track['audio_path'] as String,
    ]);
    if (track['cover_path'] case final String cover)
      await client.storage.from('musify-covers').remove([cover]);
  }
}
