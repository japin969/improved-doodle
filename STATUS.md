# Jaylircy Build Status

## Current Phase
Fase 1 — YTMusic Client + Parser (in progress, build 1.0.0+7 pending)

## Last Build
- Status: (di-build 1.0.0+7)
- Run: —
- APK: —
- Time: —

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