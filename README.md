# MusifyFORK

[English](#english) · [Русский](#русский)

## English

MusifyFORK is an independent fork of [Musify](https://github.com/gokadzev/Musify) by Valeri Gokadze and its contributors. It is based on the 10.7.2 source, with upstream fixes from the fork's initial `master`. This fork is not affiliated with Spotify or YouTube.

### Changes in this fork

- A Spotify-inspired dark interface, updated home screen, mini player and navigation.
- A single import menu in the library and settings: public Spotify playlists by link or CSV, and accessible YouTube / YouTube Music playlists by link. Spotify tracks are matched to available YouTube results; audio is not downloaded from Spotify. Matches may be missing or incorrect.
- Account-based audio publishing with an optional cover and a self-declared artist credit. Published tracks appear alongside other songs on the home screen and in search; users can manage their own uploads in settings.
- Grouped settings for playback, library and data, device sync and other options. Existing Musify functionality and app translations remain available.
- Account access from the home avatar; private sync of playlists, favourites and listening history. The saved downloads list is synced; audio files remain on the device and must be downloaded again on another device. A device is bound to its first account to prevent accidental cross-account library mixing.
- Playlist playback defaults to repeat all; the player controls can still change repeat mode.

### Import limitations

An internet connection is required. Private, unavailable or duplicate YouTube items may be skipped; a YouTube import is limited to 1,000 available tracks. Spotify links must point to an accessible playlist; its page may not expose all tracks. CSV and search matching can also be incomplete. Check the result and retry if necessary.

### Community publishing

This test build is configured for a shared Supabase project. Its project URL and publishable key are intentionally public; never put a service-role key or database password in the app or repository. Schema and storage policies are in [`supabase/migrations`](supabase/migrations). Public audio is limited to 30 MiB per file and cover art to 5 MiB. Artists' names are self-declared, not verified. There is no automated copyright verification or moderation. Publish only music you have rights to share.

Before opening registration to the public, configure an appropriate SMTP provider for confirmation emails in Supabase, and review quotas, moderation and abuse controls. Public uploads and storage can incur costs. The account, upload and playback flow has **not yet been tested end-to-end on a real Android device**.

### Build

Install Flutter 3.50.1 and the Android SDK, then:

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --flavor github
```

The debug APK is normally at `build/app/outputs/flutter-apk/app-github-debug.apk`. Debug builds use the builder's local debug key: they will not necessarily update earlier test APKs signed with a different key. Do not commit signing keys. Release builds require your own securely stored signing configuration. Original upstream release workflows are retained, but are not configured or tested for this fork. The fork's update endpoint has not yet been set up; automatic updates are not ready.

### License and credits

[GNU GPL v3 or later](LICENSE). Copyright belongs to the original authors and contributors; original license notices remain in the source. See the [upstream project](https://github.com/gokadzev/Musify) for its history and contributors.

---

## Русский

MusifyFORK — независимый форк [Musify](https://github.com/gokadzev/Musify), созданного Valeri Gokadze и участниками проекта. За основу взят исходный код 10.7.2 с исправлениями оригинальной ветки `master` на момент создания форка. Форк не связан со Spotify или YouTube.

### Что добавлено и изменено

- Тёмный интерфейс в стиле Spotify, обновлённые главный экран, мини-плеер и навигация.
- Единое меню импорта в библиотеке и настройках: доступные плейлисты Spotify по ссылке или через CSV, YouTube / YouTube Music — по ссылке. Для треков Spotify подбираются доступные результаты YouTube; аудио из Spotify не скачивается. Часть совпадений может отсутствовать или быть неточной.
- Публикация аудио через аккаунт: обложка по желанию и указание исполнителя пользователем. Опубликованные песни появляются вместе с остальными на главной и в поиске; управлять своими публикациями можно в настройках.
- Настройки сгруппированы по воспроизведению, библиотеке и данным, синхронизации и другим разделам. Существующие функции Musify и языки приложения сохранены.
- Вход в аккаунт с аватара на главной; приватная синхронизация плейлистов, избранного и истории. Синхронизируется список загрузок, но аудиофайлы остаются на устройстве: на другом устройстве их нужно скачать заново. Устройство привязывается к первому аккаунту, чтобы случайно не смешать библиотеки.
- При запуске плейлиста по умолчанию включается повтор всех треков; режим можно изменить в плеере.

### Ограничения импорта

Нужно подключение к интернету. Приватные, недоступные или повторяющиеся видео YouTube могут быть пропущены; лимит одного импорта — 1000 доступных треков. Ссылка Spotify должна вести на доступный плейлист; страница может отдавать не все треки. При импорте CSV и поиске совпадений тоже возможны пропуски. Проверьте результат и при необходимости повторите импорт.

### Публикация музыки

Тестовая сборка подключена к общему проекту Supabase. URL проекта и публикуемый ключ намеренно открыты; не добавляйте в приложение или репозиторий ключ service role и пароль базы данных. Схема и правила доступа находятся в [`supabase/migrations`](supabase/migrations). Лимит аудиофайла — 30 МиБ, обложки — 5 МиБ. Имя исполнителя указывается пользователем и не проверяется. Автоматической проверки авторских прав и модерации нет. Публикуйте только музыку, на которую у вас есть права.

Перед открытием регистрации для всех настройте подходящий SMTP-провайдер для писем подтверждения в Supabase и продумайте лимиты, модерацию и защиту от злоупотреблений. Публичные загрузки и хранение могут повлечь расходы. Полный сценарий регистрации, публикации и воспроизведения **ещё не проверен на реальном Android-устройстве**.

### Сборка

Установите Flutter 3.50.1 и Android SDK, затем выполните:

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --flavor github
```

Debug APK обычно находится в `build/app/outputs/flutter-apk/app-github-debug.apk`. Debug-сборка использует локальный ключ разработчика и может не установиться поверх старой тестовой сборки с другим ключом. Не публикуйте ключи подписи. Для релизной сборки нужна собственная безопасно хранимая конфигурация подписи. Оригинальные release-workflow сохранены, но не настроены и не проверены для этого форка. Адрес обновлений форка ещё не настроен; автоматические обновления пока не готовы.

### Лицензия и авторы

[GNU GPL v3 или более поздняя версия](LICENSE). Авторские права принадлежат авторам и участникам оригинального проекта; лицензионные уведомления сохранены в коде. История и участники — в [оригинальном репозитории](https://github.com/gokadzev/Musify).
