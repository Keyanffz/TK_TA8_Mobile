# Merilis aplikasi ke wali

## 1. Buat kunci rilis (sekali seumur aplikasi)

```bash
scripts/buat-kunci-rilis.sh
```

Hasilnya dua file: `~/kunci/tk-ta8-rilis.jks` dan `android/key.properties`. Keduanya rahasia dan tidak ikut git. Simpan salinannya di tempat lain, misalnya flashdisk sekolah. Kalau hilang, aplikasi yang sudah terpasang tidak bisa diperbarui: wali harus menghapusnya dan memasang yang baru.

## 2. Buat APK

```bash
scripts/build-rilis.sh
```

Hasilnya `build/tk-ta8-<versi>.apk`, sudah ditandatangani dan tersambung ke situs asli. Ini satu-satunya file yang dibagikan ke wali. APK yang dibuat hanya untuk `android-arm64` lebih kecil, tetapi tetap terpasang lalu crash di HP 32-bit. Untuk versi berikutnya, naikkan `version` di `pubspec.yaml` lebih dulu. Angka setelah `+` harus selalu bertambah, kalau tidak HP menolak pembaruannya.

Skrip itu menampilkan sidik kunci penandatangan. Nilainya harus selalu sama dengan ini:

`7bc96bbe06dee854c077bf1ebe41438436d25aed6fbded82911be420a0b61bac`

## 3. Coba di HP sendiri

- Pasang APK-nya, lalu cek ikon dan namanya.
- Masuk dengan akun wali yang asli.
- Buka tagihan, kwitansi, foto kegiatan, dan pengumuman dengan lampiran.
- Izinkan notifikasi, tutup aplikasinya, lalu minta sekolah mengirim satu pengumuman.
- Ketuk notifikasinya, dan pastikan pengumumannya terbuka.
- Besarkan huruf HP, lalu buka lagi beranda dan tagihan.

## 4. Uji coba ke beberapa wali

Syaratnya: NIS murid sudah diisi dan kartu akun sudah dibagikan sekolah. Mulai dari 5 sampai 10 wali dengan merek HP yang berbeda-beda, selama satu sampai dua minggu.

Pesan yang bisa dikirim ke wali:

> Bapak/Ibu, TK Tarbiyatul Athfal 8 sedang mencoba aplikasi untuk wali murid. Lewat aplikasi ini Bapak/Ibu bisa melihat tagihan, pembayaran, kegiatan, dan pengumuman sekolah.
>
> Cara memasang di HP Android:
> 1. Unduh file yang kami kirim, lalu buka.
> 2. Kalau HP meminta izin memasang aplikasi dari sumber ini, izinkan.
> 3. Buka aplikasinya, lalu masuk dengan NIS anak dan password di kartu akun.
>
> Kalau ada yang tidak jalan atau membingungkan, mohon kirim fotonya ke sini.

Yang perlu dicatat: berapa wali yang berhasil masuk tanpa dibantu, di langkah mana mereka berhenti, dan apakah notifikasinya sampai.

## 5. Terbitkan di GitHub

Langkah ini yang membuat tombol unduh di web dan tombol Update Aplikasi di app menemukan versi baru. `scripts/build-rilis.sh` sudah menyiapkan dua filenya di `build/rilis/`. Ganti nomor versi dan catatannya:

```bash
gh release create v1.0.2 build/rilis/tk-ta8.apk build/rilis/versi.json --title "Versi 1.0.2" --notes "Halaman Versi Aplikasi dengan tombol update"
```

- Push commit versinya dulu, karena tag `v1.0.2` dibuat dari `main` yang ada di GitHub.
- Kedua file wajib ikut dan namanya tidak boleh diganti. Jangan ditandai sebagai pre-release, karena yang dibaca hanya rilis terbaru yang biasa.
- Lakukan setelah APK yang sama lolos dicoba di HP sendiri (bagian 3). Begitu terbit, semua wali ditawari versi itu.
- Kalau ternyata rusak, terbitkan perbaikannya dengan angka setelah `+` yang lebih besar. Menghapus rilisnya hanya menolong wali yang belum update, karena Android tidak bisa mundur ke versi lama.
- Wali yang memakai 1.0.1 atau sebelumnya belum punya tombol update, jadi harus memasang 1.0.2 sekali secara manual. Yang lama tidak perlu dihapus.

## 6. Jalur rilis

| Jalur | Biaya dan syarat | Cocok untuk |
|---|---|---|
| kirim APK langsung | tidak ada | uji coba sekarang |
| akun distribusi terbatas Google | gratis, maksimal 50 HP | uji coba setelah aturan 2027 berlaku |
| Play Store | 25 USD sekali bayar, kebijakan privasi, akun uji untuk peninjau. Akun pribadi baru wajib uji tertutup 12 orang selama 14 hari | rilis ke semua wali |

Google memperluas verifikasi developer ke semua aplikasi di 2027, jadi mengirim APK langsung hanya untuk sementara. Sumbernya di Second Brain, `_Umum/Riset Arsitektur Mobile Flutter.md`.
