# Jaylircy Build Status

## Current Phase
Fase 9.6 — DONE (audit playability + Liquid Glass + resolver logging + floating collapsible nav + script verification tests)

## Last Build
- Status: SUCCESS (code build 1.0.0+32; GitHub Actions ci.yml #51330503106 + build.yml #51330503013 both success on commit 834ba6e)
- GitHub Release v1.0.0+32: https://github.com/japin969/improved-doodle/releases/tag/v1.0.0%2B32 (app-release.apk, obfuscated + split-debug-info, Flutter 3.24.5, JDK 17)
- Local release APK: build/app/outputs/flutter-apk/app-release.apk
- Last Test Report: `flutter test` +164 passed, ~26 skipped (tag `live`), 0 failed; `flutter analyze` — 0 issues (0 error/warning/info)
- Next Phase: Fase 10 — MiniPlayer/FullPlayer/Visualizer (setelah verifikasi audio + UI 9.6 di HP)

## Fase 9.6 Audit 2 (Playability + Liquid Glass)
- Gesture: semua kartu/tombol pakai PressableScale dengan HitTestBehavior.opaque + haptic + AnimatedScale 0.96 (no silent taps).
- Playability bug fixed: track_card_horizontal.dart `playable = track.hasVideoId` → `track.isPlayable` (ADMUSIFY/SoundCloud cards no longer show non-playable).
- playUnifiedTrack/playTopResult: preserve UnifiedTrack source/sourceId/sourceUrl/albumName/previewUrl/genre (native stream native, not re-derived from videoId).
- Resolver: added kDebugMode logging per step (source tried, hasStream, full/urls, error, playByQuery query); playByQuery now cleans title from (Official Video)/(Official Audio)/(Lyrics)/[MV]/[Official Music Video] suffixes (loop until stable).
- Liquid Glass (Lirava style): BackdropFilter(ImageFilter.blur sigmaX/Y=10) ONLY on floating _GlassDock + _MiniPlayerBar (cards in list remain transparent hex-alpha + hairline border, no blur for RAM). Theme #07070A base + glow; surfaces 0xCC14141C, border 0x1AFFFFFF, radius 16-20.
- Floating collapsible bottom nav: dock melipat (compact, hanya ikon tab aktif) saat scroll ke bawah melewati header (~120px), mekar kembali (4 ikon + label) saat scroll ke atas, AnimatedContainer 250ms Curves.easeOutCubic, ValueNotifier/ScrollNotifier via scroll_provider.dart; Home & Search melaporkan offset lewat NotificationListener<ScrollNotification>.
- Widget tests added: test/services/playability_widget_test.dart (4 tests: tap admusify/YTMusic card → setQueue → play; resolver all-fail → error; preview URL never in setQueue) + test/spotify_meta/spotify_web_client_test.dart (6 tests: token scrape+cache 30menit, getDetail entity parse, pathfinder operationName+sha256Hash+bearer, extractId, previewUrl metadata-only).
- version 1.0.0+32; analyze 0 issues; 164 tests pass.

## Fase 9.6 Summary
- Multi-source Home feed: YTMusic + ADMUSIFY (trending/pop/galau/dangdut/akustik) + SoundCloud Trending + 5 curated searches → minimal 8–12 shelf beragam, playable-first, dedupe by videoId/sourceId/title|subtitle, cache TTL 10 menit + pull-to-refresh.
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

## Fase 9 Summary
- Theme dark glass iOS: bg 0xFF08080C, surface 0xFF14141B, seed 0xFF7C3AED,
  accent2 0xFF22D3EE; glass alpha/border/gradient, radius/type tokens; NO
  BackdropFilter/ImageFiltered/blur/Opacity in list.
- `MainScaffold`: 4 tab glass bottom nav (Home/Search/Library/Profile,
  CupertinoIcons) + IndexedStack + thin glass playback bar.
- Home live: `HomeNotifier`/`homeProvider` (getHome + browsePage continuation
  append), per-shelf infinite scroll (near-end listener + `_loadingMore` guard),
  pull-to-refresh, 2–3 skeleton shimmer, error/retry, empty; tap track →
  playbackController.playTrack → AudioChannel queue/play + glass snackbar;
  non-videoId → "Detail ... coming soon".
- Search live: `SearchNotifier`/`searchProvider` (400ms debounce, filter chips
  All/Songs/Albums/Artists/Playlists, topResult card, shelves/items, infinite
  scroll continuation, footer skeleton, error/retry, suggestions/empty),
  CupertinoSearchTextField, HD Deezer cover preference.
- `PlaybackController` minimal: lazy AudioChannel stream subscription,
  `playbackStateProvider` Riverpod 2.5 fix, h:mm:ss + m:ss duration parse.
- `playTrack` resilience: primary + all Innertube fail → max 1 search fallback
  (`searchPage("$title $artist", filter: 'songs')`) → alt videoId (not original,
  fuzzy) → `YoutubeExplodeScraper.fetchStreamData(alt)`; sets streamUrl/
  audioFormats/videoId and `successfulSource = youtube_explode_search_fallback`;
  all fail → null/null. 2 unit tests (success + all-fail).
- Profile clean (debug buttons removed): DeviceInfo card (model/manufacturer,
  Android/SDK, RAM, storage free/total), App card (Jaylircy, APP_VERSION,
  Standard/Lite), no-login card, safe error fallback. Library placeholder glass.
- 3 offline widget tests (MainScaffold 4 tabs + clean Profile, HomeScreen fake
  API shelf/item, SearchScreen filters + empty state). Analyze/test green,
  local release APK build green.

## Fase 9.5 Summary
- Resolver playability `PlaybackController.playFromTrackOrItem`: videoId →
  playTrack; playlistId/browseId (VL/MPREb_/PL/RD/OL) → getPlaylistOrAlbum;
  browseId UC → getArtist (prefers Top Songs) → first track; fallback
  searchPage(title+artist, songs). First track plays immediately (setQueue 1 +
  play), then preloads up to 5 extras and extends queue (max 6, best-effort).
  Wrappers playYtTrack/playUnifiedTrack/playTopResult + togglePlayback.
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
- Analyze clean (0 issues); 140 tests pass; local release APK +29 build SUCCESS.

## Notes
- GitHub signing secrets belum di-set. Build release memakai debug signing fallback
  (masih bisa diinstall, tapi tidak production-signed). Setup KEYSTORE_BASE64,
  KEYSTORE_PASSWORD, KEY_PASSWORD, KEY_ALIAS bila perlu signing production nanti.
- Build 1.0.0+1 gagal: workflow file issue (`secrets` tidak boleh di step `if`) — diperbaiki di 1.0.0+2.
- Build 1.0.0+2 gagal: Maven Central HTTP 429 (transien) — rebuild 1.0.0+3.
- Build 1.0.0+3 gagal: `network_security_config.xml` tidak ada — ditambah di 1.0.0+4.
- Build 1.0.0+4 gagal: R8 missing classes Google Play Core — proguard + `-dontwarn` ditambah di 1.0.0+5.
- Build 1.0.0+5 SUKSES: APK + GitHub Release v1.0.0+5 (app-release.apk, ~38 MB, obfuscated).
- Build 1.0.0+7 run 1 gagal: analyze info `dangling_library_doc_comments` — diperbaiki di 123aa4d, build ulang SUKSES + release v1.0.0+7.
- Build 1.0.0+8 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+7.
- Build 1.0.0+9 run 1 gagal: analyze errors (`YtSection` type, `Timeout` param) — diperbaiki di d24b05c, build ulang SUKSES (run #50780163977) + release v1.0.0+9. api_test lulus; live test di-skip via dart_test.yaml.
- Build 1.0.0+10 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+9.
- Build 1.0.0+11 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+11. Fase 3: searchPage/searchMusic/getSearchSuggestions + 4 model + fixture/test offline; live test tetap di-skip.
- Build 1.0.0+12 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+11.
- Build 1.0.0+13 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+13. Fase 4: playTrack (next+player paralel, UA Android Music, queue/related/lyrics, stream pilihan m4a/webm, graceful degradation) + 3 model + 9 test offline + 3 live test; live tetap di-skip.
- Build 1.0.0+14 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+13.
- Build 1.0.0+15 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+15. Fase 5: getPlaylistOrAlbum (normalisasi VL + continuation), getArtist, getLyrics (reuse _fetchLyricsByBrowseId) + 3 model + fixture/12 test offline + 3 live test; helper fake dipindah ke test/helpers (Fase 4 test tetap lulus); live tetap di-skip.
- Build 1.0.0+16 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+15.
- Build 1.0.0+17 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+17. Fase 6: Deezer/iTunes/oEmbed/SpotifyMetaApi (metadata-only, fallback Deezer→iTunes, oEmbed+embed scrape) + 2 model + exception/constants + 17 test offline + 4 live test; analyze diperbaiki (fake adapter implements/close signature, const, identifier) di 2 commit fix.
- Build 1.0.0+18 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+17.
- Build 1.0.0+19 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+19. Fase 7: SearchRepository (merge YTMusic searchPage + Deezer/iTunes via SpotifyMetaApi.searchSpotify, fuzzy enrichment FuzzyMatch title>=0.8/artist>=0.7, dedup by videoId per shelf + global, continuation YTMusic-only tanpa enrichment, enrich:false bypass, graceful Deezer failure, YTMusic failure propagate) + 3 model (UnifiedTrack/UnifiedSearchShelf/UnifiedSearchPage) + fuzzy_match.dart + fake_apis helper + fixture + 20 test offline (fuzzy 8, unified_track 4, repository 8) + 5 live test tag `live` (skip default). Analyze diperbaiki (const declarations/unnecessary_const) di 2 commit fix (da22767, 9a243b2). Live test dijalankan manual: `flutter test --tags live`.
- Build 1.0.0+21 SUKSES run final (ca9bd6f): analyze + test + release v1.0.0+21. Fase 8: Kotlin AudioService (Media3 MediaSessionService + ExoPlayer) + AudioChannelBridge (MethodChannel jaylircy/audio_methods + EventChannel jaylircy/audio_events, 500ms tick, initial snapshot, error state) + DeviceInfoHandler (jaylircy/device_info); MainActivity wired + release onDestroy; Manifest (FOREGROUND_SERVICE_MEDIA_PLAYBACK/POST_NOTIFICATIONS/WAKE_LOCK + service mediaPlayback); build.gradle media3 1.4.1 (1.5.1 butuh compileSdk 35); proguard keep guava; Dart: AudioItem/PlaybackState/DeviceInfo + AudioChannel + DeviceInfoService + performance_config FutureProvider + main.dart initialize + Profile TEMPORARY debug button (playTrack fJ9rUzIMcZQ → setQueue → play → live stream); 17 test offline. 3 iterasi build fix: analyze const (f68f8df), media3 1.5.1→1.4.1 (b7fb07d), Kotlin compile non-null/Map<String,Any?>/single release (ca9bd6f). Audio VERIFIKASI WAJIB di HP fisik via tombol debug Profile (tidak bisa CI).
- Patch 1.0.0+23 SUKSES run 1 (cde545b): playTrack multi-client fallback
  (ANDROID_MUSIC/ANDROID_VR/IOS/WEB_REMIX) + extraHeaders + ciphered/formats handling
  + YtPlayResult diagnostics + Profile debug (diagnostics + tombol test 2 dQw4w9WgXcQ).
  4 test baru, 13 play test pass. CI #50849787251 + Build APK #50849787049 SUKSES +
  release v1.0.0+23. Audio verifikasi HP via tombol debug (fJ9rUzIMcZQ / dQw4w9WgXcQ)
  — tunggu laporan user. Docs rebuild 1.0.0+24 (STATUS/CHANGELOG, APK sama).
- Build 1.0.0+29 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+29. Fase 9: UI iOS glass (dark, tanpa blur/backdropfilter/opacity di list) + Home/Search live + PlaybackController minimal + playTrack resilience + Profile clean + Library placeholder + 3 widget tests offline. 140 tests pass.
- Build 1.0.0+30 SUKSES run 1: analyze + test (live auto-skip) + release v1.0.0+30. Fase 9.6: Multi-source Home (ADMUSIFY/SoundCloud/Spotify meta) + full-track resolver + total iOS UI overhaul (Apple Music / Auralys aesthetic). 142 tests pass.
