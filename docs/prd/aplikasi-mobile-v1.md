# Rencana aplikasi mobile TK Tarbiyathul Athfal 8

Status: disetujui Key 2026-12-25 (wali dulu). Fase 0 sampai 4 selesai 2026-12-25. Fase 5 berjalan: APK 1.0.2 dengan tombol update sudah dibuat dan ditandatangani, menunggu uji di HP sungguhan, rilis di GitHub, dan akun wali di production.

Alasan teknis dan sumbernya ada di Second Brain: `_Umum/Riset Arsitektur Mobile Flutter.md`. Temuan khusus TK: catatan Fitur proyek TK.

## Tujuan

App Android untuk wali murid, memakai API Laravel yang sudah jalan. Yang tidak bisa diberikan web dengan baik dan menjadi alasan app ini dibuat: notifikasi langsung ke HP (tagihan, pembayaran, pengumuman) dan sesi yang tidak cepat habis.

## Cakupan

| Versi | Isi |
|---|---|
| v1 | wali murid: masuk, beranda, tagihan dan kwitansi, kegiatan, pengumuman, agenda, notifikasi, profil, data anak |
| v2 | guru dan Kepala Sekolah: login Google, absen dengan lokasi dan swafoto, absensi murid, unggah foto kegiatan |
| tetap di web | PPDB, pencatatan keuangan, rapor, import, CMS, pengaturan |

Semula yang tetap di web dibuka lewat tautan dari app; sejak 2026-12-28 app tidak lagi mengajak ke web (lihat `aplikasi-mobile-v2-guru.md`), dan isian lengkap data anak pindah ke app (Fase 7b di berkas yang sama). Pekerjaan yang tersisa berupa formulir panjang atau tabel lebar yang jarang dibuka dari HP.

iPhone tidak masuk v1 karena build iOS butuh macOS. Wali pengguna iPhone tetap memakai web.

## Pilihan teknis

| Hal | Pilihan | Alasan |
|---|---|---|
| Versi | Flutter 3.50.4, Dart 3.14.4 | stabil terbaru |
| Arsitektur | MVVM resmi Flutter: view, ViewModel, repository, service | tanpa lapisan use-case; aturan bisnis sudah di Laravel |
| State | Riverpod 3 tanpa code generation | memuat, galat, cache, dan muat ulang sudah bawaan; mirip TanStack Query di web |
| Navigasi | `go_router` | rekomendasi resmi; satu tempat untuk menjaga halaman yang butuh login |
| HTTP | `dio` | satu interceptor untuk token dan format galat API |
| Token | `flutter_secure_storage` | terenkripsi dengan Android Keystore |
| Model | ditulis tangan, tanpa code generation | hasil percobaan `swagger_parser` terlalu besar, lihat `docs/decisions/0001-model-ditulis-tangan.md` |
| Tampilan | warna dan istilah sama dengan web; font sendiri sejak 2026-12-25 (Gabarito, Atkinson Hyperlegible Next); mode terang saja | arah "Buku Cerita" sudah disetujui |

Tidak dipakai di v1: mode offline, tema gelap, multi bahasa, flavor build, `freezed`.

## Struktur folder

```
lib/
  main.dart
  config/              alamat API lewat --dart-define
  routing/router.dart
  data/
    services/          klien API, penyimpanan token
    repositories/      auth, tagihan, kegiatan, pengumuman, ...
  domain/models/
  ui/
    core/              tema, badge status, tampilan memuat/kosong/galat
    masuk/  beranda/  tagihan/  kegiatan/  pengumuman/  agenda/
    notifikasi/  profil/  anak/
test/
testing/               fake repository dan contoh JSON
```

## Perubahan backend

Dua hal ini mengubah auth, migration, paket, dan kontrak API, jadi menurut `AGENTS.md` BE harus disetujui Key dulu. Dikerjakan di repo `TK_TA8_BE` dengan branch dan PR sendiri.

1. **Batas tidak dipakai untuk token mobile (dibutuhkan Fase 1).** Sekarang 1 hari untuk semua. Usul: token bernama `mobile` 30 hari, web tetap 1 hari. Batas 30 hari sejak login tidak berubah, jadi wali masuk ulang paling sering sebulan sekali.
2. **Push (Fase 4).** Kolom `fcm_token` di token login, endpoint `PUT /wali/perangkat`, dan saluran FCM di `NotifikasiDatabase`, tanpa paket baru. Token HP menempel di token login supaya push berhenti begitu wali keluar atau password-nya direset. Isi push dibuat umum ("Ada tagihan baru") tanpa nama anak dan nominal karena lewat server Google; rinciannya dibuka di app.

## Fase

Tiap fase berhenti di akhir dan menunggu konfirmasi Key.

### Fase 0: fondasi

- Pasang Flutter dan Android command-line tools, arahkan ke JDK 21 yang sudah ada.
- `flutter create`, `git init`, daftarkan repo ke Second Brain, buat file konteks (`AGENTS.md`, `DESIGN.md`, dan seterusnya).
- Tema, klien API beserta format galatnya, coba `swagger_parser`, CI GitHub Actions.
- Uji memakai emulator Android (pilihan Key 2026-12-25), HP sungguhan menyusul.
- Selesai kalau: app terbuka di emulator, berhasil memanggil `/health` BE lokal, dan `flutter analyze` serta `flutter test` lolos.

### Fase 1: masuk

- Login NIS dan password, ganti password awal yang wajib, lengkapi profil, tetap masuk setelah app ditutup, keluar akun, pilih anak.
- Perubahan backend nomor 1.
- Selesai kalau: semua kode galat (`PASSWORD_WAJIB_DIGANTI`, `ACCOUNT_INACTIVE`, 401, 429) punya perilaku yang diuji.

### Fase 2: beranda dan tagihan

- Beranda, daftar dan detail tagihan, riwayat pembayaran, buka kwitansi PDF.
- Kegiatan dan pengumuman terbaru baru masuk beranda di Fase 3, bersama halamannya.
- Berhenti untuk review desain sebelum halaman lain dibuat.

### Fase 3: halaman wali lainnya

- Kegiatan dengan foto, pengumuman dengan lampiran, agenda, notifikasi, profil, data anak, tambah anak.

### Fase 4: push

- Perubahan backend nomor 2, proyek Firebase (`docs/firebase.md`), ketukan notifikasi membuka halaman yang sesuai.
- App butuh paket `firebase_core` dan `firebase_messaging`, serta izin notifikasi Android 13 ke atas. Izinnya diminta setelah wali masuk, dengan penjelasan.
- Selesai 2026-12-25: push menyala di production dan kiriman dari server Google diuji di emulator. Sisa kecil: `PushFcmService` di BE memakai field `fid` (`docs/decisions/0003-push-memakai-installation-id.md`).

### Fase 5: uji coba dan rilis

- Skill `security-audit` dan audit antislop, ikon app, tanda tangan APK, uji coba ke beberapa wali, lalu rilis.
- Tambahan permintaan Key 2026-12-28: tombol unduh di beranda web untuk HP Android, serta halaman Versi Aplikasi dengan tombol update di menu Akun (`docs/decisions/0004-update-app-lewat-github-releases.md`).
- Butuh akun wali di production. Per 2026-12-25 belum ada satu pun, jadi sekolah harus mengisi NIS dan membagikan kartu akun dulu.

### Fase 6: v2 guru

- Rencananya di `docs/prd/aplikasi-mobile-v2-guru.md`.

## Aturan tiap halaman

- Punya keadaan memuat, kosong, dan galat dengan tombol Coba Lagi.
- Target sentuh minimal 48 dp dan tetap terbaca saat ukuran huruf HP diperbesar.
- ViewModel dan repository punya unit test, halaman utama punya widget test.
- Uji memakai BE lokal dan `DemoSeeder`, bukan production.

## Risiko

- **App tidak dipakai.** Uji acak di 132 sekolah (Kraft & Bolves 2022) menemukan pemakaian app komunikasi sekolah rendah tanpa pendampingan. Karena itu ada uji coba kecil sebelum rilis, dan web tetap lengkap.
- **Aturan pemasangan APK.** Verifikasi developer Android diperluas ke semua app di 2027.
- **Tutorial usang.** Material dipisah dari SDK di Flutter 3.50, jadi banyak contoh kode di internet tidak bisa disalin mentah.

## Keputusan Key

| Keputusan | Usul | Dibutuhkan sebelum | Jawaban |
|---|---|---|---|
| urutan pengguna | wali dulu, guru di v2 | Fase 0 | setuju, 2026-12-25 |
| unduh Flutter SDK 3.50.4 (1,5 GB, situs resmi Google) dan Android command-line tools | ya | Fase 0 | setuju, 2026-12-25 |
| ID paket, tidak bisa diganti setelah rilis | `cloud.tarbiyathulathfal8.app` | Fase 0 | dipakai, masih bisa diganti sebelum rilis |
| batas token mobile 30 hari | ya | Fase 1 | setuju, 2026-12-25; PR 44, di-deploy 2026-12-25 |
| push lewat Firebase | ya | Fase 4 | setuju, 2026-12-25 |
| jalur rilis | uji coba lewat akun distribusi terbatas (gratis, maks 50 HP), lalu Play Store atas nama sekolah | Fase 5 | |

Pertimbangan untuk urutan pengguna: guru sudah aktif di production dan absen tiap hari dari HP, jadi app guru lebih cepat terpakai. Wali tetap diusulkan dulu karena push paling berguna untuk wali, dan halamannya lebih sederhana (tanpa kamera dan lokasi) sehingga cocok sebagai app Flutter pertama.
