# Jaylircy Build Status

## Current Phase
Fase 1 — DONE

## Last Build
- Status: SUCCESS (code build 1.0.0+7)
- Run: #50743496627
- APK: https://github.com/japin969/improved-doodle/releases/tag/v1.0.0+7
- Time: 2026-12-21T06:34Z
- Note: commit 1.0.0+8 hanya update STATUS/CHANGELOG (docs), kode/APK sama dengan 1.0.0+7.

## Last Test Report (from HP)
- Status: (menunggu)
- Notes: —

## Next Phase
Fase 2 — YTMusic Browse (Home/Explore/Charts/Moods)

## Notes
- GitHub signing secrets belum di-set. Build release memakai debug signing fallback
  (masih bisa diinstall, tapi tidak production-signed). Setup KEYSTORE_BASE64,
  KEYSTORE_PASSWORD, KEY_PASSWORD, KEY_ALIAS bila perlu signing production nanti.
- Build 1.0.0+1 gagal: workflow file issue (`secrets` tidak boleh di step `if`) — diperbaiki di 1.0.0+2.
- Build 1.0.0+2 gagal: Maven Central HTTP 429 (transien) — rebuild 1.0.0+3.
- Build 1.0.0+3 gagal: `network_security_config.xml` tidak ada — ditambah di 1.0.0+4.
- Build 1.0.0+4 gagal: R8 missing classes Google Play Core — proguard + `-dontwarn` ditambah di 1.0.0+5.
- Build 1.0.0+5 SUKSES: APK + GitHub Release v1.0.0+5 (app-release.apk, ~38 MB, obfuscated).
- Build 1.0.0+7 run 1 gagal: analyze info `dangling_library_doc_comments` di fixtures — diperbaiki di commit 123aa4d, build ulang SUKSES (run #50743496627) + release v1.0.0+7. Parser + client test lulus.
- Build 1.0.0+8 docs-only (STATUS/CHANGELOG), kode/APK sama dengan 1.0.0+7.