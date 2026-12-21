# KILO.md — Instruksi Developer Jaylircy

Documen ini adalah instruksi kerja untuk agent developer (Kilo/Code) pada repo ini.
Sebelum mulai setiap iterasi, baca `STATUS.md`, `TEST_REPORT.md`, dan `CHANGELOG.md`.

## Alur Kerja Loop (WAJIB)

1. Baca `STATUS.md` — fase yang berjalan dan status build terakhir.
2. Baca `TEST_REPORT.md` — laporan testing dari HP/user (OK/BUG + findings).
3. Baca `CHANGELOG.md` — versi/build number terakhir dan apa yang sudah masuk.
4. Kerjakan SATU fase saja. Jangan lanjut ke fase berikutnya.
5. Update `CHANGELOG.md` dengan entry baru dan naikkan `version` di `pubspec.yaml`
   (`1.0.0+1` → `1.0.0+2` → dst).
6. Commit dengan pesan jelas: `feat: <deskripsi> (Fase X)`, `fix: ...`, `chore: ...`.
7. Push ke `main`.
8. Tunggu GitHub Actions (`build.yml`) selesai — max 15 menit.
9. Baca hasil/log. Kalau gagal: baca error → patch → push ulang (loop max 3x).
   Kalau masih gagal setelah 3x: tulis error di `STATUS.md` dan lapor user.
10. Kalau sukses: update `STATUS.md` (fase selesai + link artifact/release) dan lapor user.
11. Lapor user dengan link APK/release dan daftar tes manual. TUNTUK FEEDBACK sebelum lanjut fase.
12. STOP dan tunggu user. Jangan lanjut fase tanpa "lanjut"/"ok".

## Aturan Branch (KRITIS)

- Branch tunggal: `main`. Tidak ada `dev`, tidak ada `feature/*`, tidak ada PR workflow.
- Setiap push ke `main` otomatis trigger `build.yml` → build APK → GitHub Release.
- Sebelum push: `git branch --show-current` harus output `main`.
- Kalau bukan `main`: `git checkout main` dulu (atau `git checkout -b main` kalau belum ada).
- Alur push:
  `git checkout main && git pull origin main && (edit) && git add . && git commit -m "feat: <deskripsi> (Fase X)" && git push origin main`
- Kenapa: `build.yml` hanya trigger di `main`. Push ke branch lain = tanpa build = tanpa APK = tidak bisa dites.
- JANGAN pernah: `git push origin dev`, `git push origin feature/xxx`, `git push --all`, `git push --force`
  (kecuali benar-benar perlu dan sudah melapor user dulu).

## Aturan Kontak

- Setelah build sukses, lapor user dengan link GitHub Release/artifact dan checklist manual.
- Tunggu feedback user sebelum memulai fase berikutnya.

## Aturan Commit

- Format: `feat: ... (Fase X)`, `fix: ... (Fase X)`, `chore: ... (Fase X)`.
- Pesan jelas. Tidak ada file rahasia dalam commit.

## Anti-Pattern

- Jangan commit `android/key.properties`, `*.jks`, `*.keystore`, `.env`, token apa pun.
- Jangan pakai `^`/`latest` untuk dependency kritis — pin versi di `pubspec.yaml`.
- Jangan push ke branch selain `main`.