# Merilis aplikasi

Satu APK untuk wali, guru, dan Kepala Sekolah. Menunya mengikuti akun yang masuk.

## 1. Buat kunci rilis (sekali seumur aplikasi)

```bash
scripts/buat-kunci-rilis.sh
```

Hasilnya dua file: `~/kunci/tk-ta8-rilis.jks` dan `android/key.properties`. Keduanya rahasia dan tidak ikut git. Simpan salinannya di tempat lain, misalnya flashdisk sekolah. Kalau hilang, aplikasi yang sudah terpasang tidak bisa diperbarui: semua orang harus menghapusnya dan memasang yang baru.

## 2. Buat APK

```bash
scripts/build-rilis.sh
```

Hasilnya `build/tk-ta8-<versi>.apk`, sudah ditandatangani dan tersambung ke situs asli. Ini satu-satunya file yang dibagikan. APK yang dibuat hanya untuk `android-arm64` lebih kecil, tetapi tetap terpasang lalu crash di HP 32-bit. Untuk versi berikutnya, naikkan `version` di `pubspec.yaml` lebih dulu. Angka setelah `+` harus selalu bertambah, kalau tidak HP menolak pembaruannya.

Skrip itu menampilkan sidik kunci penandatangan. Nilainya harus selalu sama dengan ini:

`7bc96bbe06dee854c077bf1ebe41438436d25aed6fbded82911be420a0b61bac`

## 3. Coba di HP sendiri

Sebelum mulai:

- Daftarkan aplikasinya di Google (`docs/google.md`). Tanpa itu guru tidak bisa masuk.
- APK rilis tersambung ke situs asli, jadi semua yang disimpan adalah data sungguhan. Isi dengan yang sebenarnya, dan hapus kegiatan yang dibuat hanya untuk mencoba.
- Nomor 7 sampai 9 butuh akun wali, yang baru ada sesudah sekolah mengisi NIS seorang murid.
- Kalau HP-nya masih memakai 1.0.2, kerjakan nomor 9 dulu. Sesudah 1.1.0 terpasang, HP tidak bisa kembali ke 1.0.2 tanpa menghapus aplikasinya.

Daftar uji, dari yang paling penting:

1. **Masuk sebagai guru.** Tekan Masuk dengan Google, lalu pilih akun guru.
   Benar: Beranda terbuka dengan kartu "Absensi hari ini", dan menunya Beranda, Kelas, Kabar, Akun. Kalau muncul "Belum masuk" padahal akunnya sudah dipilih, periksa lagi nama paket dan sidik di `docs/google.md`.
2. **Absen masuk.** Di sekolah, pada jam absen masuk: tekan Absen Masuk, izinkan lokasi yang akurat, ambil swafoto, lalu Kirim Absen.
   Benar: tertulis jarak ke sekolah, lalu "Absen masuk tercatat pukul ...", dan jamnya tampil di Beranda.
3. **Absensi murid.** Buka Kelas, ketuk murid yang tidak masuk dan pilih sebabnya, lalu Simpan Absensi.
   Benar: tandanya berubah jadi "Sudah Dicatat", juga di baris kelas itu di Beranda.
4. **Tambah kegiatan.** Buka Kabar, tekan Tambah Kegiatan, isi judul, tambah satu foto dari kamera dan satu dari galeri, lalu Simpan Kegiatan.
   Benar: tertulis "Kegiatan tersimpan." dan kedua fotonya tampil tegak. Wali kelas itu langsung bisa melihatnya.
5. **Notifikasi ke HP guru.** Di HP guru, izinkan notifikasi, lalu tutup aplikasinya. Di HP lain, masuk sebagai Kepala Sekolah, buka Guru, pilih guru itu, lalu Beri Akses Susulan untuk absen pulang. Lakukan sebelum gurunya absen pulang.
   Benar: HP guru menampilkan "Akses absen susulan". Diketuk, Beranda terbuka dengan baris absen pulang susulan. Sesudah itu cabut aksesnya.
6. **Tab Guru sebagai Kepala Sekolah.** Buka Guru, lalu ketuk guru dari nomor 2.
   Benar: semua guru ada di daftar, dan jam serta swafoto guru itu sama dengan yang tadi dikirim.
7. **Wali melengkapi data anak.** Di Beranda wali, ketuk Lengkapi Data, isi satu bagian dengan data yang benar, lalu simpan. Yang sudah disimpan hanya bisa diubah sekolah.
   Benar: bagian berikutnya terbuka, dan bagian yang sudah disimpan tidak ditanyakan lagi saat formulirnya dibuka ulang.
8. **Titik merah untuk wali dengan dua anak.** Pilih anak yang tagihannya tidak terlambat, sementara tagihan anak satunya terlambat.
   Benar: ada titik merah di tombol nama anak, dan "Tagihan terlambat" di bawah nama anak satunya. Kalau tidak ada wali dengan keadaan ini, lewati. Jangan membuat tagihan palsu.
9. **Update dari 1.0.2.** Pasang [APK 1.0.2](https://github.com/Keyanffz/TK_TA8_Mobile/releases/download/v1.0.2/tk-ta8.apk), masuk sebagai wali, dan izinkan notifikasi. Lalu pasang APK 1.1.0 tanpa menghapus yang lama.
   Benar: Beranda langsung terbuka tanpa masuk lagi, anak yang dipilih tetap sama, Versi Aplikasi di menu Akun menyebut 1.1.0, dan pengumuman baru dari sekolah tetap sampai sebagai notifikasi. Tombol Update Aplikasi baru bisa dicoba sesudah rilisnya terbit (bagian 5).

Kalau masih ada waktu: ikon dan nama aplikasi, kwitansi, pengumuman dengan lampiran, absen pulang, tombol WhatsApp ke wali, dan semua halaman utama dengan huruf HP dibesarkan.

## 4. Uji coba ke beberapa guru dan wali

Syarat untuk guru: akun Google-nya sudah terdaftar di data guru, dan nomor 1 di atas berhasil. Mulai dari dua atau tiga guru.

Syarat untuk wali: NIS murid sudah diisi dan kartu akun sudah dibagikan sekolah. Mulai dari 5 sampai 10 wali dengan merek HP yang berbeda-beda, selama satu sampai dua minggu.

Pesan yang bisa dikirim ke guru:

> Bapak/Ibu Guru, aplikasi TK Tarbiyatul Athfal 8 sekarang bisa dipakai guru. Lewat aplikasi ini Bapak/Ibu bisa absen, mencatat absensi murid, dan menambah kegiatan kelas beserta fotonya.
>
> Cara memasang di HP Android:
> 1. Unduh file yang kami kirim, lalu buka.
> 2. Kalau HP meminta izin memasang aplikasi dari sumber ini, izinkan.
> 3. Buka aplikasinya, tekan Masuk dengan Google, lalu pilih akun Google yang biasa dipakai untuk masuk ke web sekolah.
> 4. Saat pertama kali absen, izinkan lokasi. Aplikasi memakainya hanya saat Bapak/Ibu absen, untuk memastikan absennya dari sekolah.
>
> Kalau absen di aplikasi bermasalah, absen dulu lewat web seperti biasa, lalu kirim foto layarnya ke sini.

Pesan yang bisa dikirim ke wali:

> Bapak/Ibu, TK Tarbiyatul Athfal 8 sedang mencoba aplikasi untuk wali murid. Lewat aplikasi ini Bapak/Ibu bisa melihat tagihan, pembayaran, kegiatan, dan pengumuman sekolah, serta melengkapi data anak.
>
> Cara memasang di HP Android:
> 1. Unduh file yang kami kirim, lalu buka.
> 2. Kalau HP meminta izin memasang aplikasi dari sumber ini, izinkan.
> 3. Buka aplikasinya, lalu masuk dengan NIS anak dan password di kartu akun.
>
> Kalau ada yang tidak jalan atau membingungkan, mohon kirim fotonya ke sini.

Yang perlu dicatat: berapa guru dan wali yang berhasil masuk tanpa dibantu, di langkah mana mereka berhenti, dan apakah notifikasinya sampai.

## 5. Terbitkan di GitHub

Langkah ini yang membuat tombol unduh di web dan tombol Update Aplikasi di app menemukan versi baru. `scripts/build-rilis.sh` sudah menyiapkan dua filenya di `build/rilis/`. Untuk versi berikutnya, ganti nomor versi dan catatannya:

```bash
gh release create v1.1.0 build/rilis/tk-ta8.apk build/rilis/versi.json --title "Versi 1.1.0" --notes 'Untuk wali murid:
- Data anak bisa dilengkapi langsung di aplikasi.
- Kalau anak Anda lebih dari satu, titik merah di tombol nama anak berarti ada tagihan anak lain yang terlambat.
- Tulisan dan tampilannya lebih mudah dibaca.

Untuk guru dan Kepala Sekolah:
- Aplikasi ini sekarang juga untuk guru dan Kepala Sekolah. Guru masuk dengan akun Google.
- Absen masuk dan pulang dari HP, termasuk izin dan sakit.
- Guru bisa mencatat absensi murid dan menambah kegiatan kelas beserta fotonya.
- Kepala Sekolah bisa melihat dan mengoreksi absensi semua guru.

Sudah punya aplikasinya? Buka Akun, lalu Versi Aplikasi, lalu tekan Update Aplikasi. Anda tidak perlu masuk lagi.
Belum punya? Unduh tk-ta8.apk di bawah ini dengan HP Android.'
```

- Push commit versinya dulu, karena tag `v1.1.0` dibuat dari `main` yang ada di GitHub.
- Kedua file wajib ikut dan namanya tidak boleh diganti. Jangan ditandai sebagai pre-release, karena yang dibaca hanya rilis terbaru yang biasa.
- Lakukan setelah APK yang sama lolos dicoba di HP sendiri (bagian 3). Begitu terbit, semua pengguna ditawari versi itu.
- Kalau ternyata rusak, terbitkan perbaikannya dengan angka setelah `+` yang lebih besar. Menghapus rilisnya hanya menolong yang belum update, karena Android tidak bisa mundur ke versi lama.
- Sesudah terbit, coba tombolnya di satu HP yang masih memakai 1.0.2: Akun, Versi Aplikasi, Update Aplikasi. Benar kalau 1.1.0 terpasang dan akunnya tetap masuk.
- Web dengan label tombol unduh untuk guru di-deploy sesudah rilis ini terbit. Kalau terbalik, guru mengunduh 1.0.2, yang hanya menerima akun wali.
- Wali yang memakai 1.0.1 atau sebelumnya belum punya tombol update, jadi harus memasang versi terbaru sekali secara manual. Yang lama tidak perlu dihapus.

## 6. Jalur rilis

| Jalur | Biaya dan syarat | Cocok untuk |
|---|---|---|
| kirim APK langsung | tidak ada | uji coba sekarang |
| akun distribusi terbatas Google | gratis, maksimal 50 HP | uji coba setelah aturan 2027 berlaku |
| Play Store | 25 USD sekali bayar, kebijakan privasi, akun uji untuk peninjau. Akun pribadi baru wajib uji tertutup 12 orang selama 14 hari | rilis ke semua wali dan guru |

Google memperluas verifikasi developer ke semua aplikasi di 2027, jadi mengirim APK langsung hanya untuk sementara. Sumbernya di Second Brain, `_Umum/Riset Arsitektur Mobile Flutter.md`.
