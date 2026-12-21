# Jaylircy Build Status

## Current Phase
Fase 6 — DONE

## Last Build
- Status: SUCCESS (code build 1.0.0+17)
- Run: #50813616844
- APK: https://github.com/japin969/improved-doodle/releases/tag/v1.0.0+17
- Time: 2026-12-21T13:45Z
- Note: commit 1.0.0+18 hanya update STATUS/CHANGELOG (docs), kode/APK sama dengan 1.0.0+17.

## Last Test Report (from HP)
- Status: (menunggu)
- Notes: —

## Next Phase
Fase 7 — Search Repository (merge YTMusic + Deezer, dedup by videoId)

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