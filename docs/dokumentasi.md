# Dokumentasi Perubahan: TK_TA8_Mobile

Catatan semua perubahan file (baru dan lama), terbaru di atas. Dipakai sebagai acuan saat menyusun prompt berikutnya.

## 2026-12-25: Isian kecil di bawah layar

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/kerangka_lembar.dart` | ubah | lembar setinggi isinya di bawah, naik bersama keyboard; `lembarPenuh` untuk beranda |
| `lib/ui/masuk/masuk_screen.dart` | ubah | petunjuk lupa password pindah ke pesan galat |
| `android/app/src/main/res/values*/styles.xml` | ubah | bingkai fokus bawaan Android dimatikan |
| `test/ui/letak_masuk_test.dart`, `testing/muat_font.dart`, `testing/aplikasi_uji.dart` | baru | letak isian di dua ukuran HP, dengan font asli |

## 2026-12-25: Revisi jarak dan letak

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/tema/tema.dart` | ubah | empat ukuran huruf tanpa jarak antarhuruf tambahan |
| `lib/ui/core/kerangka_lembar.dart` | ubah | isi menempel ke atas, `denganMerek` menggantikan `denganLogo` dan `blokPenuh` |
| `lib/ui/core/form/periksa_form.dart` | ubah | keyboard ditutup saat form dikirim |
| `lib/ui/beranda/pemilih_anak.dart` | ubah | tombol ganti anak sebaris dengan nama |
| `lib/routing/router.dart` | ubah | pindah halaman tanpa animasi |
| `test/ui/alur_masuk_test.dart` | ubah | letak halaman masuk tetap saat keyboard muncul dan hilang |

## 2026-12-25: Revisi tampilan Fase 1

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/kerangka_lembar.dart` | ubah | blok hijau setinggi judul; `blokPenuh` untuk layar pembuka |
| `lib/ui/core/sembilan_bintang.dart` | hapus | motif bintang tidak dipakai |
| `lib/ui/lengkapi_profil/`, `lib/ui/beranda/` | ubah | sapaan netral, keterangan nomor HP tidak dobel |

## 2026-12-25: Fase 1, masuk

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/pengguna.dart` | baru | wali dan anak dari `/auth/me` |
| `lib/data/services/penyimpanan.dart` | baru | token dan anak terpilih, terenkripsi |
| `lib/data/services/klien_api.dart`, `galat_api.dart` | ubah | token, POST dan PUT, pengumuman sesi ditolak |
| `lib/data/repositories/auth_repository.dart` | baru | login, profil, password, keluar |
| `lib/routing/` | baru | rute dan penjaga urutan masuk |
| `lib/ui/sesi/`, `masuk/`, `ganti_password/`, `lengkapi_profil/`, `beranda/` | baru | keadaan sesi dan halamannya; beranda masih sementara |
| `lib/ui/core/form/`, `kerangka_lembar.dart` | baru | komponen form dan kerangka halaman |
| `lib/ui/pembuka/` | ubah | memeriksa sesi, bukan lagi `/health` |
| `test/`, `testing/` | baru dan ubah | test sesi, rute, aturan isian, penyimpanan, dan alur layar penuh |

Paket baru: `go_router`, `flutter_secure_storage`.

## 2026-12-25: Fase 0, fondasi

| File | Jenis | Ringkasan |
|---|---|---|
| `android/`, `pubspec.yaml`, `analysis_options.yaml`, `.metadata` | baru | hasil `flutter create` 3.50.4; ID `cloud.tarbiyathulathfal8.app`, izin INTERNET, `allowBackup` mati, HTTP hanya di debug |
| `lib/config/konfigurasi.dart` | baru | nama sekolah dan alamat API dari `--dart-define` |
| `lib/data/services/klien_api.dart`, `galat_api.dart` | baru | klien API, sepuluh jenis galat, aturan coba ulang otomatis |
| `lib/ui/core/tema/`, `lib/ui/core/tampilan_galat.dart` | baru | warna dan font dari web, tampilan galat bersama |
| `lib/ui/pembuka/`, `lib/main.dart` | baru | layar pembuka yang mengecek koneksi ke `/health` |
| `assets/` | baru | logo dari repo web, font Andika dan Baloo 2 beserta lisensinya |
| `test/`, `testing/adaptor_palsu.dart` | baru | test klien API dan layar pembuka |
| `.github/workflows/ci.yml` | baru | format, analyze, test |
| `AGENTS.md`, `CLAUDE.md`, `DESIGN.md`, `DESIGN-LOG.md`, `docs/`, `README.md` | baru | file konteks standar |

Belum dipasang karena belum dipakai: `intl`, `cached_network_image` (Fase 2 dan 3).
