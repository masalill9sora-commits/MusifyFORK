import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart';
import 'package:musify/services/account_sync_service.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/community_service.dart';
import 'package:musify/widgets/mini_player_bottom_space.dart';

String _t(BuildContext context, String key) {
  const en = <String, String>{
    'community': 'My uploads',
    'description': 'Manage your account and published songs.',
    'account': 'Account',
    'upload': 'Publish a song',
    'empty': 'No published songs yet.',
    'signedOutEmpty': 'Sign in to see your published songs.',
    'loadError': 'Could not load songs. Check your connection and try again.',
    'retry': 'Try again',
    'more': 'Load more',
    'signin': 'Sign in',
    'signup': 'Create account',
    'email': 'Email',
    'password': 'Password',
    'name': 'Artist name',
    'switchSignup': 'Need an account? Create one',
    'switchSignin': 'Already have an account? Sign in',
    'authError': 'Could not sign in or create an account. Check your details and connection.',
    'confirmEmail': 'Check your email to confirm your account, then sign in.',
    'signedIn': 'Signed in',
    'signout': 'Sign out',
    'title': 'Song title',
    'artist': 'Artist',
    'credit': 'Who is credited?',
    'self': 'Me',
    'original': 'Original artist',
    'chooseAudio': 'Choose audio file',
    'chooseCover': 'Choose cover (optional)',
    'fileHelp': 'Audio: MP3, M4A, AAC, WAV, FLAC or OGG, up to 30 MB. Cover: JPG, PNG or WebP, up to 5 MB.',
    'rights': 'I own this music or have permission to publish it publicly.',
    'publish': 'Publish',
    'required': 'Add a title, artist, audio file and confirm your rights.',
    'invalidFile': 'Unsupported or oversized file. Check the file limits.',
    'publishError':
        'Could not publish. Check your connection, storage limits and account.',
    'published': 'Your song is public.',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'deleteQuestion': 'Delete this song for everyone?',
    'deleted': 'Song removed.',
    'deleteError': 'Could not completely remove the song. Try again.',
    'play': 'Play',
    'signInFirst': 'Sign in to publish a song.',
    'nameHint': 'Your artist name shown publicly',
    'loading': 'Loading…',
    'noPlayback': 'Unable to play this song.',
  };
  const uk = <String, String>{
    'community': 'Мої публікації',
    'description': 'Керуй акаунтом і своїми опублікованими піснями.',
    'account': 'Акаунт',
    'upload': 'Опублікувати пісню',
    'empty': 'У тебе ще немає опублікованих пісень.',
    'signedOutEmpty': 'Увійди, щоб побачити свої публікації.',
    'loadError':
        'Не вдалося завантажити пісні. Перевір з’єднання та спробуй ще раз.',
    'retry': 'Спробувати ще',
    'more': 'Показати ще',
    'signin': 'Увійти',
    'signup': 'Створити акаунт',
    'email': 'Електронна пошта',
    'password': 'Пароль',
    'name': 'Ім’я виконавця',
    'switchSignup': 'Немає акаунта? Створити',
    'switchSignin': 'Уже є акаунт? Увійти',
    'authError':
        'Не вдалося увійти або створити акаунт. Перевір дані та з’єднання.',
    'confirmEmail': 'Перевір пошту, підтвердь акаунт і потім увійди.',
    'signedIn': 'Вхід виконано',
    'signout': 'Вийти',
    'title': 'Назва пісні',
    'artist': 'Виконавець',
    'credit': 'Кого вказати виконавцем?',
    'self': 'Себе',
    'original': 'Оригінального автора',
    'chooseAudio': 'Вибрати аудіофайл',
    'chooseCover': 'Вибрати обкладинку (необов’язково)',
    'fileHelp': 'Аудіо: MP3, M4A, AAC, WAV, FLAC або OGG до 30 МБ. Обкладинка: JPG, PNG або WebP до 5 МБ.',
    'rights': 'Я маю права або дозвіл публічно розмістити цю музику.',
    'publish': 'Опублікувати',
    'required': 'Додай назву, виконавця, аудіофайл і підтвердь права.',
    'invalidFile':
        'Формат не підтримується або файл завеликий. Перевір обмеження.',
    'publishError':
        'Не вдалося опублікувати. Перевір з’єднання, ліміти сховища й акаунт.',
    'published': 'Пісню опубліковано для всіх.',
    'cancel': 'Скасувати',
    'delete': 'Видалити',
    'deleteQuestion': 'Видалити цю пісню для всіх?',
    'deleted': 'Пісню видалено.',
    'deleteError': 'Не вдалося повністю видалити пісню. Спробуй ще раз.',
    'play': 'Слухати',
    'signInFirst': 'Увійди, щоб опублікувати пісню.',
    'nameHint': 'Твоє ім’я виконавця буде видно всім',
    'loading': 'Завантаження…',
    'noPlayback': 'Не вдалося відтворити пісню.',
  };
  const ru = <String, String>{
    'community': 'Мои публикации',
    'description': 'Управляйте аккаунтом и своими опубликованными песнями.',
    'account': 'Аккаунт',
    'upload': 'Опубликовать песню',
    'empty': 'У вас пока нет опубликованных песен.',
    'signedOutEmpty': 'Войдите, чтобы увидеть свои публикации.',
    'loadError':
        'Не удалось загрузить песни. Проверьте соединение и попробуйте снова.',
    'retry': 'Повторить',
    'more': 'Показать ещё',
    'signin': 'Войти',
    'signup': 'Создать аккаунт',
    'email': 'Электронная почта',
    'password': 'Пароль',
    'name': 'Имя исполнителя',
    'switchSignup': 'Нет аккаунта? Создать',
    'switchSignin': 'Уже есть аккаунт? Войти',
    'authError':
        'Не удалось войти или создать аккаунт. Проверьте данные и соединение.',
    'confirmEmail': 'Проверьте почту, подтвердите аккаунт и затем войдите.',
    'signedIn': 'Вы вошли',
    'signout': 'Выйти',
    'title': 'Название песни',
    'artist': 'Исполнитель',
    'credit': 'Кого указать исполнителем?',
    'self': 'Себя',
    'original': 'Оригинального автора',
    'chooseAudio': 'Выбрать аудиофайл',
    'chooseCover': 'Выбрать обложку (необязательно)',
    'fileHelp': 'Аудио: MP3, M4A, AAC, WAV, FLAC или OGG до 30 МБ. Обложка: JPG, PNG или WebP до 5 МБ.',
    'rights':
        'У меня есть права или разрешение публично разместить эту музыку.',
    'publish': 'Опубликовать',
    'required':
        'Добавьте название, исполнителя, аудиофайл и подтвердите права.',
    'invalidFile': 'Формат не поддерживается или файл слишком большой. Проверьте ограничения.',
    'publishError': 'Не удалось опубликовать. Проверьте соединение, лимиты хранилища и аккаунт.',
    'published': 'Песня опубликована для всех.',
    'cancel': 'Отмена',
    'delete': 'Удалить',
    'deleteQuestion': 'Удалить эту песню для всех?',
    'deleted': 'Песня удалена.',
    'deleteError': 'Не удалось полностью удалить песню. Попробуйте снова.',
    'play': 'Слушать',
    'signInFirst': 'Войдите, чтобы опубликовать песню.',
    'nameHint': 'Ваше имя исполнителя будет видно всем',
    'loading': 'Загрузка…',
    'noPlayback': 'Не удалось воспроизвести песню.',
  };
  final language = Localizations.localeOf(context).languageCode;
  return (language == 'uk'
          ? uk
          : language == 'ru'
          ? ru
          : en)[key] ??
      en[key] ??
      key;
}

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});
  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final service = CommunityService.instance;
  List<Map<String, dynamic>> tracks = [];
  bool loading = true, error = false, more = true, busy = false;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh({bool append = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      if (!append) {
        loading = true;
        error = false;
      }
    });
    try {
      await service.initialize();
      final user = service.user;
      if (user == null) {
        if (mounted)
          setState(() {
            tracks = [];
            more = false;
            error = false;
          });
        return;
      }
      final offset = append ? tracks.length : 0;
      final result = await service.client
          .from('musify_tracks')
          .select()
          .eq('owner_id', user.id)
          .order('created_at', ascending: false)
          .range(offset, offset + 19);
      final items = result.map(Map<String, dynamic>.from).toList();
      if (!mounted) return;
      setState(() {
        tracks = append ? [...tracks, ...items] : items;
        more = items.length == 20;
        error = false;
      });
    } catch (_) {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted)
        setState(() {
          loading = false;
          busy = false;
        });
    }
  }

  void toast(String key) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t(context, key))));
  }

  Future<void> _account() async {
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AccountPortalPage()));
    if (mounted) await _refresh();
  }

  Future<void> _publish() async {
    if (service.user == null) {
      toast('signInFirst');
      await _account();
      if (!mounted || service.user == null) return;
    }
    if (!mounted) return;
    final added = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const _PublishPage()));
    if (added == true && mounted) {
      toast('published');
      await _refresh();
    }
  }

  Future<void> _delete(Map<String, dynamic> track) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t(ctx, 'deleteQuestion')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t(ctx, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t(ctx, 'delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await service.deleteTrack(track);
      if (mounted) {
        toast('deleted');
        await _refresh();
      }
    } catch (_) {
      toast('deleteError');
      if (mounted) await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_t(context, 'community')),
        actions: [
          IconButton(
            onPressed: loading ? null : _account,
            tooltip: _t(context, 'account'),
            icon: const Icon(FluentIcons.person_circle_24_regular),
          ),
          IconButton(
            onPressed: loading ? null : _publish,
            tooltip: _t(context, 'upload'),
            icon: const Icon(FluentIcons.add_24_regular),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Text(
                    _t(context, 'description'),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _publish,
                    icon: const Icon(FluentIcons.arrow_upload_24_regular),
                    label: Text(_t(context, 'upload')),
                  ),
                  const SizedBox(height: 20),
                  if (error) ...[
                    Text(_t(context, 'loadError')),
                    TextButton(
                      onPressed: _refresh,
                      child: Text(_t(context, 'retry')),
                    ),
                  ] else if (tracks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        _t(
                          context,
                          service.user == null ? 'signedOutEmpty' : 'empty',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else ...[
                    for (final track in tracks)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: SizedBox.square(
                            dimension: 52,
                            child:
                                service.coverUrl(
                                      track['cover_path'] as String?,
                                    ) !=
                                    null
                                ? Image.network(
                                    service.coverUrl(
                                      track['cover_path'] as String?,
                                    )!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      FluentIcons.music_note_2_24_regular,
                                    ),
                                  )
                                : ColoredBox(
                                    color: colors.surfaceContainerHigh,
                                    child: const Icon(
                                      FluentIcons.music_note_2_24_regular,
                                    ),
                                  ),
                          ),
                        ),
                        title: Text(
                          track['title']?.toString() ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          track['artist']?.toString() ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () async {
                          await audioHandler.addPlaylistToQueue(
                            [service.songMap(track)],
                            replace: true,
                            startIndex: 0,
                            shuffle: false,
                          );
                        },
                        trailing: service.user?.id == track['owner_id']
                            ? IconButton(
                                tooltip: _t(context, 'delete'),
                                onPressed: () => _delete(track),
                                icon: const Icon(FluentIcons.delete_24_regular),
                              )
                            : IconButton(
                                tooltip: _t(context, 'play'),
                                onPressed: () async {
                                  await audioHandler.addPlaylistToQueue(
                                    [service.songMap(track)],
                                    replace: true,
                                    startIndex: 0,
                                    shuffle: false,
                                  );
                                },
                                icon: const Icon(FluentIcons.play_24_filled),
                              ),
                      ),
                    if (more)
                      TextButton(
                        onPressed: busy ? null : () => _refresh(append: true),
                        child: Text(_t(context, 'more')),
                      ),
                  ],
                  const MiniPlayerBottomSpace(),
                ],
              ),
            ),
    );
  }
}

class AccountPortalPage extends StatefulWidget {
  const AccountPortalPage({super.key});
  @override
  State<AccountPortalPage> createState() => _AccountPortalPageState();
}

class _AccountPortalPageState extends State<AccountPortalPage> {
  final service = CommunityService.instance;
  final sync = AccountSyncService.instance;
  bool loading = true, failed = false, restoring = false;
  int restored = 0, total = 0, restoreFailed = 0;

  String t(String uk, String ru, String en) {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'uk'
        ? uk
        : code == 'ru'
        ? ru
        : en;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    try {
      await service.initialize();
      if (mounted)
        setState(() {
          loading = false;
          failed = false;
        });
      unawaited(sync.initialize().catchError((Object _) {}));
    } catch (_) {
      if (mounted)
        setState(() {
          loading = false;
          failed = true;
        });
    }
  }

  Future<void> _auth(bool signup) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AccountPage(initialSignup: signup),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (service.user != null)
      unawaited(
        sync.initialize().then((_) => sync.sync()).catchError((Object _) {}),
      );
  }

  Future<void> _signOut() async {
    if (restoring) return;
    await sync.sync();
    if (!mounted) return;
    final failedSync = sync.status.value != AccountSyncStatus.synced;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t(ctx, 'signout')),
        content: Text(
          failedSync
              ? t(
                  'Синхронізація не завершена. Локальні дані залишаться на пристрої, але останні зміни можуть не зберегтися в акаунті. Вийти?',
                  'Синхронизация не завершена. Данные останутся на устройстве, но последние изменения могут не сохраниться в аккаунте. Выйти?',
                  'Sync did not finish. Local data remains on this device, but recent changes may not be saved to the account. Sign out?',
                )
              : t(
                  'Локальні завантаження залишаться на цьому пристрої.',
                  'Локальные загрузки останутся на этом устройстве.',
                  'Local downloads will remain on this device.',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t(ctx, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t(ctx, 'signout')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await service.client.auth.signOut();
    if (mounted) setState(() {});
  }

  Future<void> _restore(List<Map<String, dynamic>> songs) async {
    if (restoring) return;
    // makeSongOffline checks that the file really exists, not just its flag.
    final missing = songs;
    setState(() {
      restoring = true;
      restored = 0;
      restoreFailed = 0;
      total = missing.length;
    });
    for (final song in missing) {
      if (!mounted || service.user == null) break;
      final ok = await makeSongOffline(song);
      if (mounted)
        setState(() {
          restored++;
          if (!ok) restoreFailed++;
        });
    }
    if (!mounted) return;
    setState(() => restoring = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          t(
            'Завершено: $restored із $total, помилок: $restoreFailed',
            'Завершено: $restored из $total, ошибок: $restoreFailed',
            'Finished: $restored of $total, failed: $restoreFailed',
          ),
        ),
      ),
    );
    await sync.sync();
  }

  String _syncText(AccountSyncStatus status) => switch (status) {
    AccountSyncStatus.signedOut => t(
      'Увійди, щоб синхронізувати бібліотеку.',
      'Войдите для синхронизации библиотеки.',
      'Sign in to sync your library.',
    ),
    AccountSyncStatus.syncing => t(
      'Синхронізація…',
      'Синхронизация…',
      'Syncing…',
    ),
    AccountSyncStatus.synced => t(
      'Бібліотеку синхронізовано',
      'Библиотека синхронизирована',
      'Library synced',
    ),
    AccountSyncStatus.error => t(
      'Не вдалося синхронізувати. Спробуй ще раз.',
      'Не удалось синхронизировать. Повторите попытку.',
      'Could not sync. Try again.',
    ),
    AccountSyncStatus.differentAccount => t(
      'Цей пристрій уже прив’язаний до іншого акаунта. Синхронізацію зупинено, щоб не змішати бібліотеки.',
      'Это устройство уже привязано к другому аккаунту. Синхронизация остановлена, чтобы не смешать библиотеки.',
      'This device is linked to a different account. Sync is stopped to avoid mixing libraries.',
    ),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_t(context, 'account'))),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : failed
        ? Center(
            child: TextButton(
              onPressed: () {
                setState(() => loading = true);
                unawaited(_init());
              },
              child: Text(_t(context, 'retry')),
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (service.user == null) ...[
                Text(
                  t(
                    'Увійди, щоб зберігати плейлисти та список завантажень.',
                    'Войдите, чтобы сохранять плейлисты и список загрузок.',
                    'Sign in to save playlists and your download list.',
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => _auth(false),
                  child: Text(_t(context, 'signin')),
                ),
                TextButton(
                  onPressed: () => _auth(true),
                  child: Text(_t(context, 'signup')),
                ),
              ] else ...[
                CircleAvatar(
                  radius: 36,
                  child: Text(
                    (service.user!.userMetadata?['display_name']
                                ?.toString()
                                .trim()
                                .isNotEmpty ??
                            false)
                        ? service.user!.userMetadata!['display_name']
                              .toString()
                              .trim()
                              .characters
                              .first
                              .toUpperCase()
                        : 'M',
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    service.user!.userMetadata?['display_name']?.toString() ??
                        '',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Center(child: Text(service.user!.email ?? '')),
                const SizedBox(height: 20),
                ValueListenableBuilder<AccountSyncStatus>(
                  valueListenable: sync.status,
                  builder: (_, state, __) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_syncText(state)),
                      TextButton.icon(
                        onPressed: state == AccountSyncStatus.syncing
                            ? null
                            : () => unawaited(sync.sync()),
                        icon: const Icon(Icons.sync),
                        label: Text(
                          t('Синхронізувати', 'Синхронизировать', 'Sync now'),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Text(
                  t(
                    'Збережені завантаження',
                    'Сохранённые загрузки',
                    'Saved downloads',
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  t(
                    'У хмарі зберігається лише список. Аудіо треба скачати на кожен пристрій.',
                    'В облаке хранится только список. Аудио нужно скачать на каждое устройство.',
                    'Only the list is stored in the cloud. Download audio on each device.',
                  ),
                ),
                ValueListenableBuilder<List<Map<String, dynamic>>>(
                  valueListenable: sync.savedDownloads,
                  builder: (_, songs, __) => Column(
                    children: [
                      if (restoring)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            '$restored / $total${restoreFailed > 0 ? ' • $restoreFailed ${t('помилок', 'ошибок', 'failed')}' : ''}',
                          ),
                        ),
                      if (songs.isNotEmpty)
                        FilledButton.icon(
                          onPressed: restoring ? null : () => _restore(songs),
                          icon: const Icon(Icons.download),
                          label: Text(
                            t(
                              'Скачати відсутні',
                              'Скачать отсутствующие',
                              'Download missing',
                            ),
                          ),
                        ),
                      for (final song in songs)
                        ListTile(
                          title: Text(song['title']?.toString() ?? ''),
                          subtitle: Text(song['artist']?.toString() ?? ''),
                          trailing: ValueListenableBuilder<List>(
                            valueListenable: userOfflineSongs,
                            builder: (_, offline, __) => Icon(
                              offline.any(
                                    (s) =>
                                        s is Map && s['ytid'] == song['ytid'],
                                  )
                                  ? Icons.download_done
                                  : Icons.cloud_download_outlined,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.library_music_outlined),
                  title: Text(_t(context, 'community')),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CommunityPage(),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: restoring ? null : _signOut,
                  child: Text(_t(context, 'signout')),
                ),
              ],
              const MiniPlayerBottomSpace(),
            ],
          ),
  );
}

class _AccountPage extends StatefulWidget {
  const _AccountPage({this.initialSignup = false});
  final bool initialSignup;
  @override
  State<_AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<_AccountPage> {
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController();
  bool signup = false, busy = false;
  @override
  void initState() {
    super.initState();
    signup = widget.initialSignup;
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    if (email.text.trim().isEmpty ||
        password.text.length < 6 ||
        (signup && name.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t(context, 'authError'))));
      return;
    }
    setState(() => busy = true);
    try {
      final auth = CommunityService.instance.client.auth;
      if (signup) {
        final response = await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {'display_name': name.text.trim()},
        );
        if (!mounted) return;
        if (response.session == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_t(context, 'confirmEmail')),
              duration: const Duration(seconds: 8),
            ),
          );
          setState(() => signup = false);
        } else {
          Navigator.pop(context);
        }
      } else {
        await auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        if (mounted) Navigator.pop(context);
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_t(context, 'authError'))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_t(context, signup ? 'signup' : 'signin'))),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (signup) ...[
          TextField(
            controller: name,
            enabled: !busy,
            maxLength: 100,
            decoration: InputDecoration(
              labelText: _t(context, 'name'),
              helperText: _t(context, 'nameHint'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: email,
          enabled: !busy,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(labelText: _t(context, 'email')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: password,
          enabled: !busy,
          obscureText: true,
          autofillHints: [
            if (signup) AutofillHints.newPassword else AutofillHints.password,
          ],
          decoration: InputDecoration(labelText: _t(context, 'password')),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: busy ? null : submit,
          child: Text(
            _t(
              context,
              busy
                  ? 'loading'
                  : signup
                  ? 'signup'
                  : 'signin',
            ),
          ),
        ),
        TextButton(
          onPressed: busy ? null : () => setState(() => signup = !signup),
          child: Text(_t(context, signup ? 'switchSignin' : 'switchSignup')),
        ),
      ],
    ),
  );
}

class _PublishPage extends StatefulWidget {
  const _PublishPage();
  @override
  State<_PublishPage> createState() => _PublishPageState();
}

class _PublishPageState extends State<_PublishPage> {
  final title = TextEditingController(), artist = TextEditingController();
  PlatformFile? audio, cover;
  String credit = 'self';
  bool rights = false, busy = false;
  @override
  void initState() {
    super.initState();
    artist.text =
        CommunityService.instance.user?.userMetadata?['display_name']
            ?.toString() ??
        '';
  }

  @override
  void dispose() {
    title.dispose();
    artist.dispose();
    super.dispose();
  }

  Future<void> pick(bool isAudio) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: isAudio
          ? CommunityService.audioTypes.keys.toList()
          : CommunityService.imageTypes.keys.toList(),
    );
    if (!mounted || result.isEmpty) return;
    final selected = result.single;
    final limit = (isAudio ? 30 : 5) * 1024 * 1024;
    final size = await selected.length();
    if (!mounted) return;
    if (size == null || size <= 0 || size > limit) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t(context, 'invalidFile'))));
      return;
    }
    setState(() {
      if (isAudio) {
        audio = selected;
      } else {
        cover = selected;
      }
    });
  }

  Future<void> publish() async {
    if (busy) return;
    if (title.text.trim().isEmpty ||
        artist.text.trim().isEmpty ||
        audio == null ||
        !rights) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t(context, 'required'))));
      return;
    }
    setState(() => busy = true);
    try {
      await CommunityService.instance.publish(
        audio: audio!,
        cover: cover,
        title: title.text,
        artist: artist.text,
        credit: credit,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_t(context, 'publishError'))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_t(context, 'upload'))),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: title,
          enabled: !busy,
          maxLength: 140,
          decoration: InputDecoration(labelText: _t(context, 'title')),
        ),
        const SizedBox(height: 12),
        Text(
          _t(context, 'credit'),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        RadioGroup<String>(
          groupValue: credit,
          onChanged: (v) {
            if (v != null && !busy)
              setState(() {
                credit = v;
                if (v == 'self')
                  artist.text =
                      CommunityService
                          .instance
                          .user
                          ?.userMetadata?['display_name']
                          ?.toString() ??
                      artist.text;
              });
          },
          child: Column(
            children: [
              RadioListTile<String>(
                value: 'self',
                title: Text(_t(context, 'self')),
              ),
              RadioListTile<String>(
                value: 'original',
                title: Text(_t(context, 'original')),
              ),
            ],
          ),
        ),
        TextField(
          controller: artist,
          enabled: !busy,
          maxLength: 100,
          decoration: InputDecoration(labelText: _t(context, 'artist')),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: busy ? null : () => pick(true),
          icon: const Icon(FluentIcons.music_note_2_24_regular),
          label: Text(
            audio?.name ?? _t(context, 'chooseAudio'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        OutlinedButton.icon(
          onPressed: busy ? null : () => pick(false),
          icon: const Icon(FluentIcons.image_24_regular),
          label: Text(
            cover?.name ?? _t(context, 'chooseCover'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _t(context, 'fileHelp'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: rights,
          onChanged: busy ? null : (v) => setState(() => rights = v ?? false),
          title: Text(_t(context, 'rights')),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: busy ? null : publish,
          child: Text(_t(context, busy ? 'loading' : 'publish')),
        ),
        const MiniPlayerBottomSpace(),
      ],
    ),
  );
}
