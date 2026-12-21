# Jaylircy Build Status

## Current Phase
Fase 0 — DONE

## Last Build
- Status: SUCCESS (code build 1.0.0+5)
- Run: #50736369433
- APK: https://github.com/japin969/improved-doodle/releases/tag/v1.0.0+5
- Time: 2026-12-21T05:39Z
- Note: commit 1.0.0+6 hanya update STATUS/CHANGELOG (docs), kode/APK sama dengan 1.0.0+5.

## Last Test Report (from HP)
- Status: (menunggu)
- Notes: —

## Next Phase
Fase 1 — YTMusic Client + Parser

## Notes
- GitHub signing secrets belum di-set. Build release memakai debug signing fallback
  (masih bisa diinstall, tapi tidak production-signed). Setup KEYSTORE_BASE64,
  KEYSTORE_PASSWORD, KEY_PASSWORD, KEY_ALIAS bila perlu signing production nanti.
- Build 1.0.0+1 gagal: workflow file issue (`secrets` tidak boleh di step `if`) — diperbaiki di 1.0.0+2.
- Build 1.0.0+2 gagal: Maven Central HTTP 429 (transien) — rebuild 1.0.0+3.
- Build 1.0.0+3 gagal: `network_security_config.xml` tidak ada — ditambah di 1.0.0+4.
- Build 1.0.0+4 gagal: R8 missing classes Google Play Core — proguard + `-dontwarn` ditambah di 1.0.0+5.
- Build 1.0.0+5 SUKSES: APK + GitHub Release v1.0.0+5 (app-release.apk, ~38 MB, obfuscated).