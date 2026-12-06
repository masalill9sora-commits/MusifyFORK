import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:musify/services/account_download_catalog.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/community_service.dart';
import 'package:musify/services/library_merge_service.dart';
import 'package:musify/services/local_sync/sync_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AccountSyncStatus { signedOut, syncing, synced, error, differentAccount }

/// Syncs a CRDT library with optimistic concurrency; a different account is
/// never allowed to upload this installation's existing local library.
class AccountSyncService {
  AccountSyncService._();
  static final instance = AccountSyncService._();
  static const _ownerKey = 'accountSyncOwnerV1';
  static const _categories = {
    SyncCategory.favourites,
    SyncCategory.playlists,
    SyncCategory.recent,
    SyncCategory.recap,
    SyncCategory.radio,
  };
  final status = ValueNotifier(AccountSyncStatus.signedOut);
  final savedDownloads = ValueNotifier<List<Map<String, dynamic>>>([]);
  StreamSubscription? _authSub, _userSub;
  Timer? _debounce, _periodic;
  Future<void>? _initializing, _inFlight;
  bool _again = false;

  Future<void> initialize() =>
      _initializing ??= _init().catchError((Object e, StackTrace st) {
        _initializing = null;
        status.value = AccountSyncStatus.error;
        Error.throwWithStackTrace(e, st);
      });

  Future<void> _init() async {
    await CommunityService.instance.initialize();
    _authSub = CommunityService.instance.client.auth.onAuthStateChange.listen((
      event,
    ) {
      if (event.session?.user == null) {
        _debounce?.cancel();
        savedDownloads.value = [];
        status.value = AccountSyncStatus.signedOut;
      } else {
        unawaited(sync());
      }
    });
    final keys = _categories.expand((c) => syncCategoryKeys[c]!).toSet();
    _userSub = Hive.box('user').watch().listen((event) {
      if (keys.contains(event.key)) schedule();
    });
    userOfflineSongs.addListener(schedule);
    _periodic = Timer.periodic(
      const Duration(minutes: 2),
      (_) => unawaited(sync()),
    );
    await sync();
  }

  Future<void> dispose() async {
    _debounce?.cancel();
    _periodic?.cancel();
    await _authSub?.cancel();
    await _userSub?.cancel();
    userOfflineSongs.removeListener(schedule);
    _authSub = null;
    _userSub = null;
    _initializing = null;
  }

  void schedule() {
    if (CommunityService.instance.user == null) return;
    if (_inFlight != null) {
      _again = true;
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 4), () => unawaited(sync()));
  }

  Future<void> sync() {
    if (_inFlight != null) {
      _again = true;
      return _inFlight!;
    }
    final future = _drain();
    _inFlight = future;
    return future.whenComplete(() => _inFlight = null);
  }

  Future<void> _drain() async {
    do {
      _again = false;
      await _run();
    } while (_again);
  }

  Future<void> _run() async {
    final service = CommunityService.instance;
    final user = service.user;
    if (user == null) {
      status.value = AccountSyncStatus.signedOut;
      savedDownloads.value = [];
      return;
    }
    final owner = user.id;
    final local = Hive.box('userNoBackup');
    final previousOwner = local.get(_ownerKey);
    if (!accountMaySync(previousOwner, owner)) {
      savedDownloads.value = [];
      status.value = AccountSyncStatus.differentAccount;
      return;
    }
    bool sameUser() => service.user?.id == owner;
    status.value = AccountSyncStatus.syncing;
    try {
      // Bind before touching cloud. Sign out never clears data or this guard.
      if (previousOwner == null) {
        await local.put(_ownerKey, owner);
        await local.flush();
      }
      if (!sameUser()) return;
      final client = service.client;
      var completed = false;
      for (var i = 0; i < 5 && !completed; i++) {
        if (!sameUser()) return;
        final row = await client
            .from('musify_account_library')
            .select('revision,document')
            .eq('owner_id', owner)
            .maybeSingle()
            .timeout(const Duration(seconds: 20));
        if (!sameUser()) return;
        if (row == null) {
          final document = await LibraryMergeService.exportLibrary(
            categories: _categories,
          );
          if (!sameUser()) return;
          try {
            await client
                .from('musify_account_library')
                .insert({
                  'owner_id': owner,
                  'revision': 1,
                  'document': document,
                })
                .timeout(const Duration(seconds: 20));
            completed = true;
          } on PostgrestException catch (e) {
            if (e.code != '23505') rethrow;
          }
        } else {
          final remote = row['document'];
          final revision = row['revision'];
          if (remote is! Map || revision is! int)
            throw const FormatException('Invalid account library');
          final merged = await LibraryMergeService.mergeLibrary(
            Map<String, dynamic>.from(remote),
            categories: _categories,
          );
          if (!sameUser()) return;
          if (canonicalSync(merged.library) == canonicalSync(remote)) {
            completed = true;
          } else {
            final result = await client
                .from('musify_account_library')
                .update({
                  'revision': revision + 1,
                  'document': merged.library,
                  'updated_at': DateTime.now().toUtc().toIso8601String(),
                })
                .eq('owner_id', owner)
                .eq('revision', revision)
                .select('revision')
                .timeout(const Duration(seconds: 20));
            completed = result.isNotEmpty;
          }
        }
      }
      if (!completed) throw StateError('Sync conflict, try again');
      if (!sameUser()) return;
      final device = LibraryMergeService.deviceId;
      final songs = portableAccountDownloads(userOfflineSongs.value);
      await client
          .from('musify_account_downloads')
          .upsert({
            'owner_id': owner,
            'device_id': device,
            'songs': songs,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          }, onConflict: 'owner_id,device_id')
          .timeout(const Duration(seconds: 20));
      if (!sameUser()) return;
      final rows = await client
          .from('musify_account_downloads')
          .select('songs')
          .eq('owner_id', owner)
          .timeout(const Duration(seconds: 20));
      if (!sameUser()) return;
      savedDownloads.value = mergeAccountDownloads(rows);
      status.value = AccountSyncStatus.synced;
    } catch (_) {
      if (sameUser()) status.value = AccountSyncStatus.error;
    }
  }
}
