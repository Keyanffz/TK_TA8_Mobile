# PRD: aplikasi mobile untuk guru dan Kepala Sekolah

Status: disetujui Key 2026-12-28. Revisi Key hari yang sama: satu halaman masuk untuk semua orang, dan Kepala Sekolah ikut bisa masuk. Fase 6 dan 7 selesai dikerjakan hari itu. Yang belum: login dengan akun Google sungguhan (menunggu `docs/google.md`), dan absen di HP sungguhan di sekolah. Menggantikan "Fase 6: v2 guru" di `aplikasi-mobile-v1.md`. Key memutuskan mulai sekarang, sebelum v1 dipakai wali.

## Masalah dan scope

Guru sudah memakai web di production dan absen tiap hari dari HP. Di browser, kamera dan lokasi harus diizinkan lagi kalau browser melupakannya, dan guru masuk ulang setelah sehari tidak dipakai. App menyimpan keduanya, dan absensi murid lebih cepat dicatat dari HP di kelas.

| Masuk app guru | Tetap di web |
|---|---|
| masuk dengan Google | rapor |
| absen masuk, pulang, izin, sakit, pulang lebih awal, susulan, riwayat | catat pembayaran dan tagihan |
| daftar murid kelasnya dan kontak wali | hari sekolah, tanggal libur, ekspor |
| absensi murid harian dan rekap bulanan | membuat pengumuman |
| kegiatan kelas beserta fotonya | modul dengan izin khusus (keuangan, data murid, website, laporan absensi) |
| baca pengumuman, agenda, notifikasi | pekerjaan Kepala Sekolah selain absen: review rapor, NIS, keuangan, PPDB, pengaturan |

Di luar scope: mode offline, iPhone.

## Perilaku

- **Satu app dan satu halaman masuk.** Isiannya "NIS anak atau email" dan password, dengan tombol Google di bawahnya. Wali memakai NIS, guru memakai Google, Kepala Sekolah bisa keduanya. App mengirim isian ber-@ ke login staf dan yang lain ke login wali, lalu membuka menu sesuai akunnya.
- **Menu guru empat tab:** Beranda, Kelas, Kabar, Akun. Lima tab tidak muat di HP kecil saat huruf dibesarkan (DESIGN-LOG 2026-12-25), jadi absen berada di Beranda.
- **Tanpa ajakan ke web** (permintaan Key 2026-12-28): pekerjaan yang tetap di web tidak disebut atau ditautkan di app.
- **Beranda Kepala Sekolah:** jumlah hal yang menunggu tindakannya, jumlah murid, guru, kelas, dan wali, lalu pengumuman dan agenda. Kartu utamanya absen hari ini, sama dengan guru.
- **Beranda guru:** kartu utamanya absen hari ini, dengan satu tombol sesuai jamnya, atau alasan kenapa belum bisa absen. Di bawahnya kelas yang diampu, pengumuman, dan agenda.
- **Alur absen:** lokasi dicari sambil guru mengambil swafoto, lalu Kirim. Izin dan sakit tidak meminta lokasi. Diterima atau ditolak selalu keputusan backend, dan pesannya ditampilkan apa adanya.
- **Kelas:** pilih kelas kalau lebih dari satu, daftar murid, tombol telepon dan WhatsApp ke wali, lalu absensi murid. Semua murid bawaannya hadir, guru hanya mengubah yang tidak masuk.
- **Kabar:** isi yang sama dengan app wali, ditambah tombol Tambah Kegiatan.

## Constraint

- API sudah ada semua kecuali push. Login memakai `POST /auth/staff/google` dengan `perangkat: mobile`, tanpa perubahan backend.
- Pakai ulang `KlienApi`, `Halaman`, `IsiDariBackend`, `KartuUtama`, `Grup`, layar Kabar, dan update app. `Pengguna` sekarang menganggap semua akun wali, jadi dipecah per peran di Fase 6.
- `langkahAbsen()` di `TK_TA8_FE/src/lib/absensi.ts` adalah acuan tombol dan keterangannya. Jam selalu dari `waktu_server`.

| Paket baru | Untuk | Izin Android |
|---|---|---|
| `google_sign_in` 7.2 (flutter.dev) | login Google, `serverClientId` = client ID web | tidak ada |
| `geolocator` 14.2 (Flutter Favorite) | lokasi absen | lokasi kasar dan presisi, hanya saat dipakai |
| `image_picker` 1.2 (flutter.dev) | swafoto lewat aplikasi kamera HP, foto kegiatan, dan mengecilkannya | tidak ada |

Paket `camera` tidak dipakai: butuh izin kamera dan layar kamera buatan sendiri. Batasnya, aplikasi kamera HP bisa dibalik ke kamera belakang. Backend juga tidak memeriksa wajah, jadi fotonya tetap dilihat Kepala Sekolah seperti sekarang.

## Edge case

- Lokasi mati, ditolak, atau hanya kasar: pesan dengan tombol ke pengaturan HP. Absen izin dan sakit tetap bisa.
- Android mematikan app saat kamera terbuka: foto diambil kembali lewat `retrieveLostData()`.
- Jam absen tutup saat alur terbuka, atau absen sudah tercatat dari web: kembali ke Beranda dengan keterangan terbaru.
- Kiriman gagal karena sinyal: foto dan lokasi tetap ada, tinggal Kirim lagi. Kalau ternyata sudah tersimpan, backend menolak dobel dan statusnya dimuat ulang.
- Akun Google tidak terdaftar atau berbeda dari yang pertama: pesan backend ditampilkan.
- Guru tanpa kelas: tab Kelas menjelaskan bahwa Kepala Sekolah yang menentukan wali kelas.
- Swafoto dihapus dari HP setelah terkirim dan saat keluar.
- HP hilang: Kepala Sekolah memakai "Reset tautan Google" di web, yang mencabut semua login guru itu.

## Fase

Tiap fase berhenti di akhir dan menunggu konfirmasi Key.

### Fase 6: masuk dan beranda guru

- `google_sign_in`, halaman masuk guru, sesi dua peran, menu guru, beranda dengan kelas, pengumuman, dan agenda, halaman Akun.
- Butuh dari Key: dua client OAuth Android (`docs/google.md`).
- [ ] Guru dan Kepala Sekolah masuk dengan akun Google sungguhan. Sudah diuji dengan token tiruan ke backend lokal; layar pilihan akun Google sudah terbuka dari app.
- [x] Kepala Sekolah masuk dengan email dan password.
- [x] Guru tetap masuk setelah app ditutup, dan bisa keluar.
- [x] Alur wali tidak berubah; semua test lama lolos. Yang berubah hanya halaman masuknya: isian NIS juga menerima email, dan ada tombol Google.
- [x] Akun Google tak terdaftar dan guru yang mencoba password mendapat pesan yang jelas.

Sampai Fase 8, menu guru dan Kepala Sekolah hanya tiga tab: Beranda, Kabar, Akun. Tab Kelas muncul bersama halamannya.

### Fase 7: absensi guru, lalu rilis 1.1.0

- `geolocator` dan `image_picker`, semua jenis absen, susulan, riwayat, untuk guru dan Kepala Sekolah.
- Label tombol unduh di web untuk guru diganti, karena app-nya sudah bisa dipakai guru.
- [x] Setiap keadaan `langkahAbsen()` punya test.
- [x] Masuk, sakit, pulang lebih awal, susulan, dan riwayat jalan di emulator Android 16 dengan backend lokal, termasuk edge case lokasi, kamera, kiriman gagal, dan jam tutup. Absen pulang di jamnya baru dicoba sampai alurnya ditutup karena jamnya habis dan sampai ditolak karena sudah tercatat, belum sampai diterima.
- [ ] Absen masuk dan pulang diuji di HP sungguhan di sekolah sebelum dibagikan.

### Fase 7b: formulir data anak untuk wali

- Pilihan Key 2026-12-28, pengganti tombol "Lengkapi di Web" di halaman Data Anak. Endpoint-nya sudah ada: `PATCH /wali/anak/{id}`. Acuan isian: formulir di `/dashboard/anak/{id}` repo web.
- [ ] Wali melengkapi data anak tanpa keluar dari app, dan tidak ada lagi ajakan ke web.

### Fase 8: kelas dan absensi murid

- Daftar murid, kontak wali, absensi harian, rekap bulanan.
- [ ] Menyimpan absensi satu kelas mengirim semua murid aktif, dan tanggal yang terkunci menampilkan alasannya.

### Fase 9: kegiatan dan push guru

- Tambah kegiatan dengan maksimal 10 foto, hapus kegiatan sendiri, notifikasi.
- Backend (PR sendiri): `PUT /wali/perangkat` dan push sekarang hanya untuk wali. Usul: endpoint baru `PUT /perangkat` untuk semua peran, yang lama tetap ada karena dipakai app 1.0.2.
- [ ] Push absensi dan pengumuman sampai ke HP guru dan membuka halaman yang sesuai.

## Keputusan dan pertanyaan terbuka

| Keputusan | Usul | Dibutuhkan sebelum | Jawaban |
|---|---|---|---|
| satu app atau app guru terpisah | satu app | Fase 6 | setuju, 2026-12-28 |
| Kepala Sekolah | semula ditunda | Fase 6 | ikut masuk app, lewat password atau Google, 2026-12-28 |
| paket `google_sign_in` dan perubahan alur login | ya | Fase 6 | setuju, 2026-12-28 |
| batas login guru di HP | 30 hari tanpa dipakai, sama dengan wali | Fase 6 | setuju, 2026-12-28; Kepala Sekolah ikut karena aturannya per app, bukan per peran |
| `geolocator`, `image_picker`, dan izin lokasi | ya | Fase 7 | setuju, 2026-12-28, saat Key meminta Fase 7 dimulai |
| lokasi palsu (aplikasi fake GPS) | belum ditangani, sama dengan web; kalau perlu, tambah penanda di backend | Fase 7 | |
| endpoint `PUT /perangkat` | ya | Fase 9 | |
| wali kelas mencatat pembayaran dari app | belum, tunggu permintaan guru | setelah Fase 9 | |
