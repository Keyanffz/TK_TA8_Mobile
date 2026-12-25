---
name: TK_TA8_Mobile
description: Hijau logo sekolah yang berani, hangat seperti buku cerita, tetap jelas untuk urusan uang orang tua
omitted:
  - Elevation & Depth: belum ada elemen yang terangkat
---

# DESIGN: TK_TA8_Mobile

Sumber kebenaran: `lib/ui/core/tema/` dan `lib/ui/core/`.
Terakhir diverifikasi: 2026-12-25. Riwayat perubahan pola: DESIGN-LOG.md.

## Overview

Warna dan font sama dengan web (`TK_TA8_FE`), tetapi polos: tanpa ornamen hias dan tanpa sapaan keagamaan (keputusan Key 2026-12-25). Pengguna utama wali murid yang membuka app sebentar dari HP, sering dengan satu tangan. Tiap layar punya satu hal paling penting. Dial: ENERGY 2 / RHYTHM 2 / MOTION 1. Mode terang saja.

## Colors

Token di `lib/ui/core/tema/warna.dart`, nilainya mengikuti `globals.css` repo web.

- `hijau` #0D8905: warna utama dari logo, boleh untuk blok besar. Teks di atasnya putih (4,57:1).
- `hijauTua` #0A6E04: teks hijau kecil di latar terang.
- `garisIsian` #8F8875: tepi kolom isian, lebih gelap dari web supaya kontrasnya 3:1.
- `bintang` #FFF001: aksen dari bintang logo, hanya di atas hijau, dan hanya untuk teks 20 tebal ke atas (kontras 3,85:1). Belum dipakai di halaman mana pun.
- `latar` #FBF8F1 dan `teks` #1F2A24: dasar halaman.
- `bahaya` #B42318: terlambat dan galat isian.

## Typography

Baloo 2 untuk judul, Andika untuk isi. Andika dirancang untuk pembaca pemula: l, I, dan 1 mudah dibedakan, penting untuk NIS dan password. Empat ukuran di `tema.dart`: 14, 16, 20, 28, semuanya tanpa jarak antarhuruf tambahan. Jangan menulis `fontSize` di halaman.

## Layout

- Jarak kelipatan 4: tepi layar 20, antar isian 16, sebelum tombol 20.
- Halaman sebelum beranda memakai `KerangkaLembar`: lembar krem setinggi isinya menempel di bawah layar, blok hijau mengisi sisanya. Jangan menyisakan ruang krem kosong di bawah tombol.
- Saat keyboard muncul, lembar naik tepat di atasnya dan logo mengecil. Kalau layar tidak cukup, yang terpotong logonya, bukan isiannya.
- Pembuka dan masuk memakai `denganMerek`: logo, nama sekolah, dan judul satu kelompok di tengah blok hijau. Halaman langkah berjudul rata kiri tepat di atas lembar.
- Lembar di halaman masuk hanya berisi NIS, password, dan tombol. Petunjuk lupa password muncul bersama galatnya.
- `lembarPenuh` untuk halaman isi (beranda), bukan form.
- Identitas sekolah cukup dari logo, hijau, dan Baloo 2.
- Galat form tampil tepat di atas tombol kirim, karena bagian atas form bisa di luar layar.
- Halaman harus tetap bisa digulir saat huruf HP dibesarkan dua kali.

## Shapes

Sudut 12 untuk tombol, 16 untuk lembar.

## Motion

Pindah halaman sebelum beranda tanpa animasi, supaya blok hijau dan logo tampak diam. Selain itu bawaan Material.

## Voice & Content

- Bahasa Indonesia, menyapa "Anda", kalimat pendek.
- Galat menyebut sebab dan langkahnya. Pesan dari backend ditampilkan apa adanya.
- Label tombol berupa tindakan dengan huruf besar tiap kata: "Coba Lagi".

## Components

| Nama | Path | Dipakai untuk | Jangan dipakai untuk |
|---|---|---|---|
| `KerangkaLembar` | `lib/ui/core/kerangka_lembar.dart` | halaman tanpa menu: pembuka, masuk, ganti password, lengkapi profil | halaman di dalam menu utama |
| `KolomPassword` | `lib/ui/core/form/kolom_password.dart` | semua isian password, dengan tombol tampilkan | isian lain (pakai `TextFormField`) |
| `TombolKirim` | `lib/ui/core/form/tombol_kirim.dart` | mengirim form, menghitung mundur setelah 429 | tombol yang tidak memanggil backend |
| `PesanGalat` | `lib/ui/core/form/pesan_galat.dart` | galat form dan sebab sesi berakhir | galat satu isian (pakai `forceErrorText`) |
| `TampilanGalat` | `lib/ui/core/tampilan_galat.dart` | data gagal dimuat, dengan tombol Coba Lagi | galat form |

## Do's and Don'ts

- Pakai komponen yang sudah ada sebelum membuat baru.
- Target sentuh minimal 48 dp.
- Tanpa emoji, gradien, dan ikon di setiap judul.
- Tanpa bintang atau ornamen lain dari web, dan tanpa "Assalamu'alaikum". Sapaan cukup "Halo, <nama>".
- Di dalam `KerangkaLembar` jangan memakai `ListTile`: tingginya salah dihitung saat teks membungkus, dan halaman jadi meluber.
- Jangan memakai `ColorScheme.fromSeed`: hijau logo ikut bergeser.

## Cara menambah halaman atau fitur baru

1. Buat `lib/ui/<fitur>/<fitur>_screen.dart` dan `<fitur>_view_model.dart`.
2. Ambil data lewat repository atau `KlienApi`, bukan `dio` langsung.
3. Tampilkan `AsyncValue` dengan `when`: memuat, galat (`TampilanGalat`), isi. Isi kosong punya kalimatnya sendiri.
4. Form: `FormViewModel` untuk pengiriman, `periksaForm` untuk memeriksa isian dan menggulir ke yang salah.
5. Tulis widget test untuk tiap keadaan, ditambah kontras, ukuran sentuh, dan huruf dua kali lipat (contoh: `test/ui/alur_masuk_test.dart`).
