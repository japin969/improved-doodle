# Jaylircy Build Status

## Current Phase
Fase 8 — DONE

## Last Build
- Status: SUCCESS (code build 1.0.0+25)
- Run: #50967205731 (Build APK) / #50967205489 (CI analyze+test)
- APK: https://github.com/japin969/improved-doodle/releases/tag/v1.0.0+25
- Time: 2026-12-22T03:58Z
- Note: PATCH playTrack strategi scrape = commit 3f0fc72, build 1 percobaan SUKSES (CI+build hijau, release v1.0.0+25). youtube_explode_dart 2.5.3 (primary scraping HTML YouTube, tanpa Innertube client version) + fallback Innertube ANDROID 21.03.36 / ANDROID_VR 1.65.10 / IOS 20.11.6 / WEB_REMIX dengan visitorData + header X-Goog-Visitor-Id. YtPlayResult.successfulSource (youtube_explode/innertube_android/innertube_vr/innertube_ios/innertube_web). 19 uji offline (play_track 15 + scraper 4) lulus, analyze bersih.

## Last Test Report (from HP)
- Status: (menunggu)
- Notes: —

## Next Phase
Fase 9 — UI Home/Search/Player lengkap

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