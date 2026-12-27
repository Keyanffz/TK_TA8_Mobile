# TK_TA8_Mobile

App Android untuk wali murid dan guru TK Tarbiyatul Athfal 8, dibuat dengan Flutter. Data dan aturan bisnis ada di repo `TK_TA8_BE` (Laravel); app ini hanya klien API-nya. Pembaca laporan: Key, dalam Bahasa Indonesia.

## Perintah

- jalankan: `flutter run` (API lokal lewat `adb reverse tcp:8000 tcp:8000`)
- build rilis: `scripts/build-rilis.sh` (butuh kunci rilis milik Key, lihat `docs/rilis.md`). Tanpa kunci, APK rilis sengaja tidak ditandatangani.
- format: `dart format .`
- lint dan tipe: `flutter analyze`
- test: `flutter test`, satu proses saja. Dua `flutter test` bersamaan merusak cache kompilasi; kalau test macet tanpa pesan, hapus `build/test_cache`.

## Konvensi

- Impor `package:material_ui/material_ui.dart`, bukan `package:flutter/material.dart` (usang sejak Flutter 3.50, tipenya tidak bisa dicampur).
- State memakai Riverpod 3 tanpa code generation: `Provider`, `FutureProvider`, `Notifier`, `AsyncNotifier`. Jangan `StateNotifierProvider` atau `ChangeNotifierProvider`.
- Widget hanya menampilkan. Pengambilan dan pengolahan data ada di `*_view_model.dart` atau repository.
- Semua request lewat `KlienApi`, semua galat berbentuk `GalatApi` (lihat `lib/data/services/`).
- Nama kelas, variabel, dan teks UI memakai istilah di glosarium `PROMPT_BE_TK.md` bagian C4 (Murid, bukan Siswa; Password, bukan Kata sandi).
- Komentar hanya untuk alasan yang tidak terlihat dari kode.
- Tiap ViewModel dan repository punya unit test, tiap halaman punya widget test. Jaringan di test diganti `testing/adaptor_palsu.dart`.

## Batasan

Selalu: jalankan format, analyze, dan test sebelum melapor; catat perubahan file di `docs/dokumentasi.md`.

Tanya dulu: menambah paket, mengubah alur login atau penyimpanan token, meminta izin Android baru, mengubah kontrak API (dikerjakan di repo BE).

Jangan: commit atau push tanpa diminta, membaca `.env`, `key.properties`, atau file keystore, memakai API production untuk uji, menaikkan AGP ke 10 (belum didukung Flutter 3.50).

Kerjakan satu fase dari PRD yang sedang berjalan, lalu berhenti dan tunggu konfirmasi.

## Aturan desain

- Sebelum pekerjaan UI, baca DESIGN.md dan pakai komponen yang sudah ada sebelum membuat baru.
- Kalau kamu mengubah pola UI (bukan sekadar halaman baru dengan pola lama), edit DESIGN.md di tempat dan tambahkan satu entri di DESIGN-LOG.md.
- DESIGN-LOG.md hanya konteks; yang mengikat DESIGN.md.

## Dokumen

- `DESIGN.md`: wajib dibaca sebelum pekerjaan UI. `DESIGN-LOG.md`: dibaca hanya saat akan mengubah pola yang ada.
- `docs/ARCHITECTURE.md`: peta app.
- `docs/prd/aplikasi-mobile-v1.md` (wali) dan `docs/prd/aplikasi-mobile-v2-guru.md` (guru): cakupan, fase, dan keputusan yang menunggu.
- `docs/decisions/`: keputusan teknis.
- Kontrak API: `PROMPT_BE_TK.md` bagian A7 dan `storage/api-docs/api.json` di repo `TK_TA8_BE`.
- Setiap perubahan file (baru maupun lama) dicatat di `docs/dokumentasi.md`.
