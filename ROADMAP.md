# Roadmap Jaylircy

Total 13 fase (Fase 0 → Fase 13). Satu fase per iterasi. Setiap fase selesai harus:
build APK lewat GitHub Actions sukses, di-update `STATUS.md` + `CHANGELOG.md`, lalu
lapor user dan tunggu feedback.

## Fase 0 — Setup Project
Flutter project, dependencies, struktur folder, GitHub Actions, signing config, obfuscation.
Verifikasi: build APK sukses, install di HP, app buka tanpa crash.

## Fase 1 — YTMusic Client + Parser
`ytmusic_constants.dart`, `ytmusic_client.dart`, `ytmusic_parser.dart`.
`getText`, `getThumbnails`, `parseMusicItem`, `parseShelvesFromContents`.
Verifikasi: unit test parser dengan fixture, semua lulus.

## Fase 2 — YTMusic Browse (Home/Explore/Charts/Moods)
`browsePage(browseId, continuation)`, `getHome`, `getExplore`, `getCharts`, `getMoods`.
Verifikasi: test live, print JSON.

## Fase 3 — YTMusic Search
`searchPage(query, filter, continuation)`, `searchMusic`, `getSearchSuggestions`.
Verifikasi: search "Tulus" return 20+ item.

## Fase 4 — YTMusic Play
`playTrack(videoId)` → `streamUrl`, queue, related, lyrics.
Verifikasi: `playTrack "fJ9rUzIMcZQ"` return streamUrl valid.

## Fase 5 — YTMusic Album/Artist/Lyrics
`getPlaylistOrAlbum`, `getArtist`, `getLyrics`. Continuation untuk playlist/album.
Verifikasi: album & artist return lengkap.

## Fase 6 — Spotify Meta
`deezer_client.dart`, `itunes_client.dart`, `spotify_oembed.dart`, `searchSpotify`, `getSpotifyTrackInfo`.
Verifikasi: search return cover HD.

## Fase 7 — Search Repository
Merge YTMusic + Deezer, dedup by videoId.
Verifikasi: search "Tulus" return unified track dengan cover HD.

## Fase 8 — Kotlin AudioService
`AudioService.kt` (MediaSessionService + ExoPlayer), `AudioChannelBridge.kt`
(MethodChannel + EventChannel), `DeviceInfo.kt` (memoryClass, model, storage).
Verifikasi: MethodChannel bisa play/pause dari Flutter.

## Fase 9 — Flutter UI: Theme + Home
Theme dark, Material 3, transparent glass (NO blur). HomeScreen: shelf horizontal,
pull to refresh. Bottom nav 4 tab (Home, Search, Library, Profile).
Verifikasi: home tampil dengan data live.

## Fase 10 — Flutter UI: Player
MiniPlayer (floating, glass), FullPlayer (Hero transition, visualizer subtle iOS-style).
Verifikasi: tap track → mini player → expand → full player.

## Fase 11 — Download + Local Store
`download_repository.dart`, `playlist_store.dart` (`playlists.json`, `recently.json`, `metadata.json`).
Verifikasi: download 1 lagu → play offline → file ada di storage.

## Fase 12 — Library Screen
Downloads, Playlists, Recently Played, Playlist detail.
Verifikasi: add to playlist, play from playlist.

## Fase 13 — Profile + Polish
ProfileScreen (device info, stats, settings), PerformanceConfig (isLowEnd detection),
visualizer off di low-end.
Verifikasi: semua fitur jalan di HP Android 7 RAM 3 GB.