# Jaylircy

Jaylircy adalah aplikasi musik berbasis Flutter (Dart) untuk streaming musik
via YouTube Music, dengan metadata fallback dari Deezer/iTunes dan player
native Android (Fase 8+).

- Package / applicationId: `com.jaylircy.app`
- minSdk 24 (Android 7), targetSdk 34
- Flutter 3.24.x (stable), build hanya via GitHub Actions (tanpa build lokal)

## Cara Download APK

1. Buka halaman **Releases** di repository GitHub.
2. Download asset `jaylircy-<version>-<build>.apk` dari release terbaru
   (tag `v<version>+<build>`).
3. Buka file di HP dan izinkan install dari sumber apa pun jika diminta.
4. Buka aplikasi Jaylircy.

APK release di-build dengan obfuscation (`--obfuscate` dan
`--split-debug-info`). Simpan artifact `debug-info-<sha>` bila ingin
debug symbol.

## Build (otomatis)

Setiap push ke `main` menjalankan `.github/workflows/build.yml`:
`flutter analyze` → `flutter test` → `flutter build apk --release`
(obfuscated) → upload artifact → GitHub Release.

Kalau secret `KEYSTORE_BASE64` belum di-set, build release memakai
debug signing (masih bisa diinstall, tapi tidak signed production).
Setelahnya konfigurasi signing di repo Settings → Secrets and variables → Actions.

## Branch Strategy

- `main` — satu-satunya branch. Setiap push trigger build APK + GitHub Release otomatis.
- Tidak ada branch dev, tidak ada feature branch, tidak ada PR workflow.
- Untuk development: edit → commit → push ke main → tunggu ~5 menit → download APK dari Release.

## Status

Lihat `STATUS.md` dan `CHANGELOG.md`.