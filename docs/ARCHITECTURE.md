# Arsitektur

Mengikuti panduan arsitektur resmi Flutter (MVVM). Repo pasangan: `TK_TA8_BE` (Laravel, semua aturan bisnis) dan `TK_TA8_FE` (web, acuan tampilan).

## Lapisan

1. `lib/ui/<fitur>/`: halaman dan ViewModel-nya. Halaman membaca provider, tidak memanggil API.
2. `lib/data/repositories/`: satu per jenis data, mengubah JSON jadi model.
3. `lib/data/services/`: pembungkus ke luar app. `KlienApi` satu-satunya pintu ke backend.

`lib/ui/core/` berisi tema dan widget yang dipakai lebih dari satu fitur. Lapisan use-case tidak dipakai karena aturan bisnis ada di Laravel.

## Request dan galat

- Backend membalas `{ success, message, data, meta }`. `KlienApi` membuka bungkusnya dan hanya menyerahkan `data`.
- Semua kegagalan dilempar sebagai `GalatApi` dengan `kode`, `pesan`, galat per isian, dan lama menunggu untuk 429.
- Balasan 200 yang bukan JSON dianggap galat jaringan. Penyebab umumnya Wi-Fi yang minta login dulu.
- Riverpod mengulang provider yang gagal. `jedaCobaUlang` membatasinya ke galat jaringan, sekali setelah satu detik, karena selama mengulang layar tetap menampilkan keadaan memuat.

## Sesi dan penjaga halaman

- `sesiProvider` (`lib/ui/sesi/`) satu-satunya sumber keadaan masuk: `BelumMasuk` atau `SudahMasuk`. Saat app dibuka, token dibaca dari `Penyimpanan` lalu diperiksa ke `GET /auth/me`.
- `arahkan()` di `lib/routing/rute.dart` menentukan halaman yang boleh dibuka, dengan urutan wajib dari backend: masuk, ganti password awal, lengkapi profil, beranda. Halaman tidak berpindah sendiri; cukup ubah sesi.
- 401 dan `ACCOUNT_INACTIVE` dari endpoint mana pun mengeluarkan wali lewat `KlienApi.penolakanSesi`. Galat jaringan tidak pernah menghapus token.
- Keluar selalu menghapus token di HP, walau server tidak terjangkau. Dalam keadaan itu token di server mati sendiri 30 hari sejak login.
- Token dan id anak terpilih disimpan `flutter_secure_storage`, terenkripsi dengan Android Keystore.

## Konfigurasi

Alamat API dari `--dart-define=API_URL`. Bawaannya `http://localhost:8000/api/v1`, jadi build tanpa pengaturan tidak menyentuh production. HTTP tanpa TLS hanya diizinkan di manifest debug.

## Yang mudah terlewat

- Signed URL foto berganti di setiap respons. Cache gambar harus memakai id foto sebagai kunci.
- `url` di notifikasi berisi path web (`/dashboard/tagihan/12`), app harus memetakannya sendiri.
- Token `mobile` 30 hari baru berlaku setelah branch BE `be/token-mobile-30-hari` di-deploy. Sebelum itu token mati setelah sehari tidak dipakai.
- `adb reverse` ke emulator bisa terlepas sendiri. Untuk emulator pakai `--dart-define=API_URL=http://10.0.2.2:8000/api/v1`.
