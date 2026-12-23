# Changelog

## [1.0.0+32] — 2026-12-23
### Fixed
- Playability root cause: track_card_horizontal.dart `playable = track.hasVideoId` → `track.isPlayable` (ADMUSIFY/SoundCloud cards no longer show non-playable).
- playUnifiedTrack/playTopResult now preserve UnifiedTrack source/sourceId/sourceUrl/albumName/previewUrl/genre → native stream (admusify_full/soundcloud_hls) instead of re-deriving from videoId.
- MultiSourcePlaybackResolver: added kDebugMode logging per step; playByQuery cleans title from (Official Video)/(Official Audio)/(Lyrics)/[MV]/[Official Music Video] suffixes.
- Floating collapsible bottom nav: dock melipat saat scroll ke bawah, mekar saat scroll ke atas (AnimatedContainer 250ms Curves.easeOutCubic); scroll_provider.dart + NotificationListener di Home/Search.
- Liquid Glass (Lirava): BackdropFilter(ImageFilter.blur sigmaX/Y=10) ONLY on floating _GlassDock + _MiniPlayerBar; cards remain transparent hex-alpha (RAM-safe).
- Spotify Web Client: responseType: ResponseType.plain untuk embed GET (HTML tidak di-parse sebagai JSON); extractId dibuat publik.
### Added
- Widget test: test/services/playability_widget_test.dart (4 tests: tap admusify/YTMusic card → setQueue → play; resolver all-fail → error; preview URL never in setQueue).
- Widget test: test/spotify_meta/spotify_web_client_test.dart (6 tests: token scrape+cache 30menit, getDetail entity parse, pathfinder operationName+sha256Hash+bearer token, extractId, previewUrl metadata-only).
- Service: lib/services/scroll_provider.dart (ScrollNotifier + scrollPixelsProvider).
- Analyze 0 issues; 164 tests pass; v1.0.0+32 (ci #51330503106 + build #51330503013 success; Release v1.0.0+32).

## [1.0.0+31] — 2026-12-23
### Fixed
- Playability: track_card_horizontal.dart `playable = track.hasVideoId` → `track.isPlayable` (ADMUSIFY/SoundCloud cards no longer show music_note/non-playable).
- playUnifiedTrack/playTopResult now preserve UnifiedTrack source/sourceId/sourceUrl/albumName/previewUrl/genre → native stream (admusify_full/soundcloud_hls) instead of re-deriving from videoId.
- MultiSourcePlaybackResolver: added kDebugMode logging per step (source tried, hasStream, full/urls, error, playByQuery query); playByQuery cleans title from (Official Video)/(Official Audio)/(Lyrics)/[MV]/[Official Music Video] suffixes (loop until stable). ADMUSIFY preview guard (full==true && urls not empty) preserved.
- Liquid Glass (Lirava): BackdropFilter(ImageFilter.blur sigmaX/Y=10) ONLY on floating _GlassDock + _MiniPlayerBar; cards in list remain transparent hex-alpha + hairline border (no blur, RAM-safe).
- New widget test: test/services/playability_widget_test.dart (4 tests: tap admusify/YTMusic card → setQueue → play; resolver all-fail → error; preview URL never in setQueue).
- Analyze 0 issues; 158 tests pass; v1.0.0+31 (ci #51323237629 + build #51323237580 success; Release v1.0.0+31).

## [1.0.0+30] — 2026-12-23
### Added
- Fase 9.6 multi-source Home feed: YTMusic + ADMUSIFY (trending/pop/galau/dangdut/akustik) + SoundCloud Trending + 5 curated searches → minimal 8–12 shelf beragam, playable-first, dedupe by videoId/sourceId/title|subtitle, cache TTL 10 menit + pull-to-refresh.
- ADMUSIFY integration: `/api/search`, `/api/section?key=`, `/api/stream` (hanya play jika `full==true && urls` tidak kosong), `/api/lyrics`; model Song/Album/Artist/Section/StreamResult/LyricsResult; client Dio dengan timeout 12–25s + retry 1x.
- SoundCloud integration: scrape `client_id` dari asset JS (cache 30 menit, coba max 5 script), `/search/tracks`, `/resolve`, `/charts` trending, HLS stream via `media.transcodings` filter `protocol==hls` pilih `aac_160k` → ExoPlayer HLS (media3-exoplayer-hls:1.5.1).
- Spotify Web metadata: embed detail (track/album/playlist/artist via `__NEXT_DATA__`), desktop search (Pathfinder API + accessToken scrape, retry 429/5xx), previewUrl hanya metadata — DILARANG diputar.
- YtTrack extended: optional fields `source`, `sourceId`, `sourceUrl`, `albumName`, `year`, `previewUrl`, `genre` (backward compatible, toJson hanya sertakan non-null).
- MultiSourcePlaybackResolver: chain videoId (YTMusic) → admusify_full → soundcloud_hls → playlist/browse resolve → fallback chain YTMusic search → ADMUSIFY search (full) → SoundCloud search (HLS); GUARD KERAS preview tidak pernah diputar.
- LyricsRepository: chain YTMusic → ADMUSIFY → lrclib fallback.
- PlaybackController: refactor pakai resolver, state `currentSource` untuk debug, playYtTrack/playUnifiedTrack/playTopResult wrapper.
- HomeScreen: pakai HomeRepository, multi-source feed, refresh/loadMore, skeleton shimmer, glass snackbar.
- SearchScreen: CupertinoSearchTextField, filter chips, vertical tile 52, infinite scroll, resolver playability semua item.
- ProfileScreen: Apple ID header, inset grouped iOS Settings (icon badge 32x32, label 15, value 14 #8E8E93, divider indent 56), storage format GB/MB benar.
- LibraryScreen: inset cards Downloads/Playlists/Recently Played.
- MainScaffold: floating glass dock pill (radius 32, active highlight 0x1F8B5CF6 200ms), mini player bar (artwork 36, title 13, source label, play/pause/spinner).
- Android: media3-exoplayer-hls:1.5.1 ditambah, proguard keep androidx.media3.**.

### Fixed
- Home feed tidak lagi 2 sparse shelves; rich 8–12 playable-first feed multi-source.
- Semua kartu Home/Search playable via resolver (mix/playlist/album/artist/ADMUSIFY/SoundCloud); loading toast + mini-bar spinner + haptic/scale feedback; no silent taps.
- Preview 30 detik (Deezer/iTunes/Spotify/ADMUSIFY) DILARANG diputar — hanya disimpan sebagai metadata; resolver menolak URL preview dengan guard keras.
- Profile storage unit bug (KB/KB) fixed; Home text clipping (width 148/ellipsis); mini bar controls wired ke togglePlayback.
- Analyze clean (0 issues); 142 tests pass (6 controller + 3 widget + updated tests); local release APK +30 SUCCESS (~50 MB, JDK 17).

### Tests
- `flutter test`: +142 passed, ~26 skipped (tag `live`), 0 failed.
- Local release APK build SUCCESS (~50 MB, obfuscated, JDK 17/Flutter 3.24.5).

## [1.0.0+29] — 2026-12-23
### Added
- Fase 9.5 playability resolver `PlaybackController.playFromTrackOrItem`:
  videoId → playTrack; playlistId/browseId (VL/MPREb_/PL/RD/OL) →
  getPlaylistOrAlbum; browseId UC → getArtist (prefers Top Songs) → first
  track; fallback searchPage(title+artist, songs). First track plays
  immediately (setQueue 1 + play), then preloads up to 5 extras and extends
  queue (max 6, best-effort). Wrappers playYtTrack/playUnifiedTrack/
  playTopResult + togglePlayback; injectable API/audio/stream for tests.
  6 unit tests (videoId, playlist multi-queue, UC artist, resolve fail,
  no-stream, toggle).
- Home rich feed: parallel getHome + getCharts + curated searches (Lagu
  Populer Indonesia 2025, Hits Internasional, Lo-fi Chill; conditional Coffee
  House/Tulus), dedupe by title/item key, playable-first, 5–8 shelf, min 5;
  per-shelf infinite scroll + pull-to-refresh.
- Premium iOS overhaul: ambient radial gradient background (no blur), surfaces
  #14141B/#171720/#1B1B24, no thick card borders, iOS type (34/21/14/12),
  floating glass dock (square_stack_3d_up_fill, active 0x1F8B5CF6 highlight,
  200ms), mini player bar (36 artwork, play/pause, spinner), Home cards 148
  with fixed 148 text width/ellipsis, press scale 0.96 + haptic, type badge,
  dark skeleton, Search vertical 52 tiles, premium chips/cards, Profile iOS
  inset grouped (Apple ID header, colored 32 icon badges, indent-56 dividers),
  Library inset cards, shared PressableScale.
- Profile storage fix: Kotlin DeviceInfoHandler picks larger of external/data
  StatFs and returns MB; Dart formats MB → GB/MB (54900 MB → 54.9 GB).

### Fixed
- All Home/Search cards playable via resolver (mix/playlist/album/artist);
  loading toast + mini-bar spinner + haptic/scale feedback; no silent taps.
- Home no longer 2 sparse shelves; rich 5–8 playable-first feed.
- Profile storage unit bug (KB/KB) fixed; Home text clipping (width 148/
  ellipsis); mini bar controls wired to togglePlayback.
- Analyze clean (0 issues); 140 tests pass (6 controller + 1 profile + updated
  widget tests); local release APK +29 SUCCESS (~49.8 MB, JDK 17).

### Tests
- `flutter test`: +140 passed, ~26 skipped (tag `live`), 0 failed.
- Local release APK build SUCCESS (49.8 MB, obfuscated, JDK 17/Flutter 3.24.5).

## [1.0.0+28] — 2026-12-23
### Docs
- Rebuild dokumen STATUS.md + CHANGELOG (Fase 9 DONE, Next Phase Fase 10) dan
  version 1.0.0+28; kode/APK sama dengan 1.0.0+27 (CI #51249121335 /
  Build #51249121354 SUKSES, release v1.0.0+27). Build docs-only.

## [1.0.0+27] — 2026-12-23
### Added
- Fase 9 UI iOS glass (dark, tanpa blur/backdropfilter/opacity di list):
  `AppTheme` tokens (bg 0xFF0D0D12, surface 0xFF1A1A24, seed 0xFF7C3AED,
  accent2 0xFF22D3EE, glass alpha/border/gradient, radius/type scale).
- `MainScaffold`: 4 tab glass bottom nav (Home/Search/Library/Profile,
  CupertinoIcons) + IndexedStack + thin glass playback bar.
- Home live: `HomeNotifier`/`homeProvider` (`getHome()` + `browsePage`
  continuation append), per-shelf infinite scroll (near-end listener +
  `_loadingMore` guard), pull-to-refresh, 2–3 skeleton shimmer, error/retry,
  empty; tap track → playbackController.playTrack → AudioChannel queue/play +
  glass snackbar; non-videoId → "Detail ... coming soon".
- Search live: `SearchNotifier`/`searchProvider` (400ms debounce, filter chips
  All/Songs/Albums/Artists/Playlists, topResult card, shelves/items, infinite
  scroll continuation, footer skeleton, error/retry, suggestions/empty),
  CupertinoSearchTextField, HD Deezer cover preference (thumbnail > YT).
- `PlaybackController` minimal: lazy AudioChannel stream subscription,
  `playbackStateProvider` Riverpod 2.5 state-value fix, h:mm:ss/m:ss parse.
- Profile clean (debug buttons removed): DeviceInfo card (model/manufacturer,
  Android/SDK, RAM, storage free/total), App card (Jaylircy, APP_VERSION,
  Standard/Lite), no-login card, safe error fallback. Library placeholder glass.
- 3 offline widget tests: MainScaffold 4 tabs + clean Profile (fake home API,
  overridden DeviceInfo/PerformanceConfig), HomeScreen shelf/item offline,
  SearchScreen filters + empty state.

### Fixed
- `playTrack` resilience: primary youtube_explode + all Innertube fail → max 1
  search fallback (`searchPage("$title $artist", filter: 'songs')`) → alt
  videoId (not original, fuzzy) → `YoutubeExplodeScraper.fetchStreamData(alt)`;
  sets streamUrl/audioFormats/videoId and `successfulSource =
  youtube_explode_search_fallback`; all fail → null/null. Max 1 fallback search
  attempt, no loop. 2 unit tests (search alt success; all fail incl search).
- `playbackStateProvider`: Riverpod 2.5 `StateNotifierProvider` returns state
  directly (removed incorrect `.state`).
- `PlaybackController`: lazy audio stream subscription (no channel listen before
  first play), parse "h:mm:ss"/"m:ss".
- Analyze clean (0 errors/warnings/infos); fixed invalid Cupertino icon,
  Directionality in widget tests, skeleton overflow.

### Tests
- `flutter test`: +133 passed, ~26 skipped (tag `live`), 0 failed.
  playTrack fallback 2 tests + 3 widget tests offline.
- Local release APK build SUCCESS (~50.1 MB, obfuscated, JDK 17).

## [1.0.0+26] — 2026-12-22
### Docs
- Update STATUS.md + CHANGELOG: patch playTrack strategi scrape (build 1.0.0+26 docs-only,
  kode/APK sama dengan 1.0.0+25).

## [1.0.0+25] — 2026-12-22
### Fixed
- playTrack strategi scrape baru (patch Fase 4+8): youtube_explode_dart 2.5.3 sebagai PRIMARY
  (scraping HTML watch YouTube + signature decipher internal, tidak bergantung Innertube
  client version) + fallback Innertube clients versi baru (ANDROID 21.03.36 → ANDROID_VR
  1.65.10 → IOS 20.11.6 → WEB_REMIX), berhenti di pertama dengan URL audio langsung.
  visitorData dari `responseContext.next` dikirim ke semua request `/player` (body
  `context.client.visitorData` + header `X-Goog-Visitor-Id`). `YtPlayResult.successfulSource`
  (`youtube_explode`/`innertube_android`/`innertube_vr`/`innertube_ios`/`innertube_web`/null).
  Tombol debug Profile menampilkan `source=X` + tombol test 2 (dQw4w9WgXcQ).
  19 uji offline (play_track 15 + scraper 4) lulus, analyze bersih.
### Fixed
- playTrack `streamUrl == null` di device (patch Fase 4+8): multi-client fallback
  (ANDROID_MUSIC -> ANDROID_VR -> IOS -> WEB_REMIX) dengan header client per klien
  (`X-YouTube-Client-Name/Version`) via `YtMusicClient.post` extraHeaders/queryParams
  (default-compatible); parse `adaptiveFormats` lalu `formats` (legacy); hitung
  ciphered (signatureCipher tanpa url) tanpa crash; merge+dedup audioFormats by url;
  stop di client pertama dengan URL langsung; `_pickStreamUrl` tetap (m4a>webm>other,
  bitrate desc). Tambahan diagnostik `YtPlayResult` (successfulClient/cipheredCount/
  hasStreamingData/debugErrors) tampil di tombol debug Profile + tombol test 2
  (dQw4w9WgXcQ). Fixtures (playerFixtureCiphered/FormatsOnly) + fake (playerResponses,
  record headers) + 4 test baru (VR fallback, all-ciphered, formats-only, extraHeaders)
  — 13 play test pass. CI+build hijau di cde545b (1 percobaan, no patch).

## [1.0.0+22] — 2026-12-21
### Docs
- Update STATUS.md: Fase 8 DONE, Next Phase Fase 9 (UI Home/Search/Player), link APK/release v1.0.0+21
  (build 1.0.0+22 docs-only, kode/APK sama dengan 1.0.0+21).

## [1.0.0+21] — 2026-12-21
### Added
- Kotlin AudioService (Fase 8): `AudioService.kt` (Media3 MediaSessionService + ExoPlayer,
  audio focus/becoming-noisy), `AudioChannelBridge.kt` (MediaController + MethodChannel
  `jaylircy/audio_methods` [initialize/setQueue/play/pause/seekTo/next/previous/
  setRepeatMode/setShuffle/getState] + EventChannel `jaylircy/audio_events` [state snapshot +
  500ms tick saat playing + error state]), `DeviceInfoHandler.kt`
  (`jaylircy/device_info`). MainActivity wired di configureFlutterEngine + release() on onDestroy.
- AndroidManifest: FOREGROUND_SERVICE_MEDIA_PLAYBACK, POST_NOTIFICATIONS, WAKE_LOCK +
  `<service .audio.AudioService foregroundServiceType="mediaPlayback">` dengan
  MediaSessionService intent. build.gradle: media3 1.4.1 (1.5.1 butuh compileSdk 35;
  proyek 34). proguard-rules.pro: keep com.google.common.util.concurrent**.
- Dart: models `AudioItem`/`PlaybackState`/`DeviceInfo`, `AudioChannel` (Method+EventChannel),
  `DeviceInfoService`; `performance_config.dart` (FutureProvider<PerformanceConfig>);
  `main.dart` panggil `AudioChannel.initialize()` sebelum runApp. Profile screen:
  TEMPORARY debug button "DEBUG: Play Test Track (fJ9rUzIMcZQ)" (playTrack → setQueue → play
  → live state stream), disposed on unmount — dihapus/diganti Fase 9.
- 17 test offline (playback_state 7, device_info 8 incl isLowEnd boundary, audio_item 2).
  Audio verifikasi wajib di HP fisik via debug button (tidak bisa CI).

### Fixed
- CI analyze prefer_const_declarations di test Fase 8 (commit f68f8df).
- Build: media3 1.5.1 gagal checkReleaseAarMetadata (butuh compileSdk 35) → turun ke 1.4.1
  (commit b7fb07d).
- Kotlin compile errors: non-null default media metadata (setMediaId/setTitle/setArtist),
  buildStateMap Map<String,Any?> (null error), single MediaSession release (commit ca9bd6f).

## [1.0.0+20] — 2026-12-21
### Docs
- Update STATUS.md: Fase 7 DONE, Next Phase Fase 8 (Kotlin AudioService), link APK/release v1.0.0+19
  (build 1.0.0+20 docs-only, kode/APK sama dengan 1.0.0+19).

## [1.0.0+19] — 2026-12-21
### Added
- SearchRepository (Fase 7): merge YTMusic `searchPage` + Deezer/iTunes via
  `SpotifyMetaApi.searchSpotify`, fuzzy enrichment (`FuzzyMatch`: normalize,
  Levenshtein similarity, artistScore, findBestDeezerMatch title>=0.8/artist>=0.7),
  dedup by `videoId` per shelf + global items, continuation (YTMusic only, tanpa
  enrichment), `enrich: false` bypass, graceful Deezer failure (YTMusic failure
  propagate), `enrichedCount`/`deezerCandidateCount`.
- Models: `UnifiedTrack`, `UnifiedSearchShelf`, `UnifiedSearchPage`
  (`lib/data/models/`).
- `lib/data/repositories/fuzzy_match.dart` (pure utility) and
  `lib/data/repositories/search_repository.dart`.
- Test helpers `test/helpers/fake_apis.dart` + `test/fixtures/search_repository_fixtures.dart`.
- 20 offline tests (`fuzzy_match_test` 8, `unified_track_test` 4,
  `search_repository_test` 8: enrich/count, Deezer-fail graceful, YTMusic propagate,
  continuation skip, enrich:false, dedup by videoId, topResult, multi-shelf) and
  5 tagged live tests (`search_repository_live_test`, skip default; run `flutter test --tags live`).

### Fixed
- CI analyze infos `prefer_const_constructors`/`prefer_const_declarations`/
  `unnecessary_const` di test Fase 7 (2 commit fix: da22767, 9a243b2).

## [1.0.0+18] — 2026-12-21
### Docs
- Update STATUS.md: Fase 6 DONE, Next Phase Fase 7, link APK/release v1.0.0+17
  (build 1.0.0+18 docs-only, kode/APK sama).

## [1.0.0+17] — 2026-12-21
### Added
- Spotify metadata API (metadata-only, tanpa playback): `DeezerTrack` and
  `SpotifyTrackInfo` models, `SpotifyMetaException`, `SpotifyMetaConstants`,
  `DeezerClient`, `ItunesClient`, `SpotifyOembed` (oEmbed + `__NEXT_DATA__`
  embed scrape) and `SpotifyMetaApi` (`searchSpotify` with Deezer → iTunes
  fallback and limit clamp, `getSpotifyTrackInfo`); fixtures, 17 offline tests
  (parsing, 500 mapping, fallback, empty query, limit clamp, oEmbed/embed
  precedence and graceful degradation), and 4 tagged live tests (auto-skip).

### Fixed
- Resolve analyze errors: `HttpClientAdapter` implemented (not extended) with
  `close({bool force})`, const constructors, and local identifier rename.

## [1.0.0+16] — 2026-12-21
### Docs
- Update STATUS.md: Fase 5 DONE, Next Phase Fase 6, link APK/release v1.0.0+15
  (build 1.0.0+16 docs-only, kode/APK sama).

## [1.0.0+15] — 2026-12-21
### Added
- YTMusic standalone API: `YtAlbumResult`, `YtArtistResult`, `YtLyricsResult`
  models; `getPlaylistOrAlbum` (PL/RD/OL → VL normalization, page 1 header +
  tracks, continuation via `musicPlaylistShelfContinuation`/
  `sectionListContinuation`), `getArtist` (immersive/visual header + sections),
  `getLyrics` (next → reuse `_fetchLyricsByBrowseId`); shared
  `FakeYtMusicClientMultiple` helper with continuation keys; 12 offline tests
  and 3 tagged live tests (auto-skip).

## [1.0.0+14] — 2026-12-21
### Docs
- Update STATUS.md: Fase 4 DONE, Next Phase Fase 5, link APK/release v1.0.0+13
  (build 1.0.0+14 docs-only, kode/APK sama).

## [1.0.0+13] — 2026-12-21
### Added
- YTMusic play API: `YtAudioFormat`, `YtLyrics`/`YtLyricsLine`, `YtPlayResult`
  models; `YtMusicApi.playTrack` with parallel `next`+`player` (Android Music
  context/UA), queue/related/lyrics parsing via private helpers, m4a/webm
  stream selection, and graceful degradation when player/lyrics/related fail;
  play fixtures, 9 offline tests, and 3 tagged live tests (auto-skip).

## [1.0.0+12] — 2026-12-21
### Docs
- Update STATUS.md: Fase 3 DONE, Next Phase Fase 4, link APK/release v1.0.0+11
  (build 1.0.0+12 docs-only, kode/APK sama).

## [1.0.0+11] — 2026-12-21
### Added
- YTMusic search API: `YtTopResult`, `YtSearchShelf`, `YtSearchPage` and
  `YtSuggestResult` models; `YtMusicApi.searchPage` (Path A tabbed search +
  Path B continuationContents: `sectionListContinuation` dan
  `musicShelfContinuation`), `searchMusic`, and `getSearchSuggestions` (text +
  entity suggestions), search fixtures, offline API tests, and tagged live
  tests (auto-skip via `dart_test.yaml`).

## [1.0.0+10] — 2026-12-21
### Docs
- Update STATUS.md: Fase 2 DONE, Next Phase Fase 3, link APK/release v1.0.0+9
  (build 1.0.0+10 docs-only, kode/APK sama).

## [1.0.0+9] — 2026-12-21
### Added
- YTMusic browse API: `YtBrowsePage` model, `YtMusicApi.browsePage` with
  continuation/params handling and `getHome`/`getExplore`/`getCharts`/`getMoods`,
  browse fixtures, offline API tests, tagged live tests, and `dart_test.yaml`
  (live tag skipped by default).

### Fixed
- Resolve analyze errors: `YtSection` type in empty page and `Timeout` type for
  test timeouts (commit d24b05c).

## [1.0.0+8] — 2026-12-21
### Docs
- Update STATUS.md: Fase 1 DONE, Next Phase Fase 2, link APK/release v1.0.0+7
  (build 1.0.0+8 docs-only, kode/APK sama).

## [1.0.0+7] — 2026-12-21
### Added
- YTMusic foundation: `YtMusicConstants` (Web Remix/Android Music contexts, user
  agents, search filter params), `YtMusicClient` (POST with retry, timeouts and
  typed errors), `YtMusicParser` (`getText`, `getThumbnails`, `pickBestBanner`,
  `parseMusicItem`, `parseShelvesFromContents`), minimal models
  (`YtThumbnail`, `YtTrack`, `YtSection`, artist/album refs), offline fixtures,
  and parser/client unit tests.

### Fixed
- Resolve `dangling_library_doc_comments` analyze info in the fixtures file.

## [1.0.0+6] — 2026-12-21
### Docs
- Update STATUS.md: Fase 0 DONE, link APK/release v1.0.0+5 (build 1.0.0+6 docs-only, kode sama).

## [1.0.0+5] — 2026-12-21
### Fixed
- Reference `proguard-rules.pro` in the release build type and add
  `-dontwarn com.google.android.play.core.**` plus keep rules for Flutter's
  deferred components, so R8 no longer fails on missing optional Play Core
  classes (`minifyEnabled true`).

## [1.0.0+4] — 2026-12-21
### Fixed
- Add missing `android/app/src/main/res/xml/network_security_config.xml`,
  `android/app/proguard-rules.pro`, and `android/key.properties.example`
  (lost during Android scaffolding; release build failed linking
  `xml/network_security_config`).

## [1.0.0+3] — 2026-12-21
### Fixed
- Rebuild after transient Maven Central HTTP 429 (Too Many Requests) during Gradle
  dependency resolution (`:gradle:compileGroovy`: javawriter/asm). No source changes.

## [1.0.0+2] — 2026-12-21
### Fixed
- Resolve `flutter analyze` infos: add the `flutter` SDK dependency and ignore
  `constant_identifier_names` for the required `APP_NAME`/`APP_VERSION` constants.
- Fix the keystore condition in `build.yml`: `secrets` is not allowed in a step
  `if`, so the workflow now checks the secret in a prior step and decodes it
  only when available (debug signing fallback otherwise).

## [1.0.0+1] — 2026-12-21
### Added
- Initial project setup (Fase 0): Flutter 3.24 project, Riverpod/Dio/cached_network_image/path_provider dependencies, folder structure, dark Material 3 theme, 4-tab scaffold, Android config (minSdk 24, targetSdk 34, Java 17, proguard rules, network security config), GitHub Actions (`ci.yml`, `build.yml`) with APK artifact + GitHub Release, signing fallback, and obfuscation.