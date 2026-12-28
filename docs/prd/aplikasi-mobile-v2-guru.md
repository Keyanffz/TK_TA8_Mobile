# PRD: aplikasi mobile untuk guru dan Kepala Sekolah

Status: disetujui Key 2026-12-28. Revisi Key hari yang sama: satu halaman masuk untuk semua orang, dan Kepala Sekolah ikut bisa masuk. Semua fase selesai dikerjakan hari itu. Yang belum: login dengan akun Google sungguhan (menunggu `docs/google.md`), push dari server Firebase ke HP guru (backend-nya sudah di-deploy), dan mencobanya di HP sungguhan di sekolah. Versi 1.1.0 disiapkan, daftar ujinya di `docs/rilis.md` bagian 3. Menggantikan "Fase 6: v2 guru" di `aplikasi-mobile-v1.md`. Key memutuskan mulai sekarang, sebelum v1 dipakai wali.

## Masalah dan scope

Guru sudah memakai web di production dan absen tiap hari dari HP. Di browser, kamera dan lokasi harus diizinkan lagi kalau browser melupakannya, dan guru masuk ulang setelah sehari tidak dipakai. App menyimpan keduanya, dan absensi murid lebih cepat dicatat dari HP di kelas.

| Masuk app guru | Tetap di web |
|---|---|
| masuk dengan Google | rapor |
| absen masuk, pulang, izin, sakit, pulang lebih awal, susulan, riwayat | catat pembayaran dan tagihan |
| daftar murid kelasnya dan kontak wali | hari sekolah, tanggal libur, ekspor |
| absensi murid harian dan rekap bulanan | membuat pengumuman |
| kegiatan kelas beserta fotonya | modul dengan izin khusus (keuangan, data murid, website, laporan absensi) |
| baca pengumuman, agenda, notifikasi | pekerjaan Kepala Sekolah selain absensi guru: review rapor, NIS, keuangan, PPDB, pengaturan |

Di luar scope: mode offline, iPhone.

## Perilaku

- **Satu app dan satu halaman masuk.** Isiannya "NIS anak atau email" dan password, dengan tombol Google di bawahnya. Wali memakai NIS, guru memakai Google, Kepala Sekolah bisa keduanya. App mengirim isian ber-@ ke login staf dan yang lain ke login wali, lalu membuka menu sesuai akunnya.
- **Menu tiap peran berbeda** (keputusan Key 2026-12-28), paling banyak empat tab karena lima tidak muat di HP kecil saat huruf dibesarkan (DESIGN-LOG 2026-12-25). Tab kedua berisi yang diurus tiap peran, tiga lainnya tetap di tempatnya, dan tab yang halamannya belum ada tidak ditampilkan.

  | Peran | Tab |
  |---|---|
  | Wali | Beranda, Tagihan, Kabar, Akun |
  | Guru | Beranda, Kelas, Kabar, Akun |
  | Kepala Sekolah | Beranda, Guru, Kabar, Akun |

- **Absen guru sendiri tetap di Beranda.** Tab Kelas untuk murid-muridnya.
- **Tanpa ajakan ke web** (permintaan Key 2026-12-28): pekerjaan yang tetap di web tidak disebut atau ditautkan di app.
- **Beranda Kepala Sekolah:** kartu utamanya absen hari ini, sama dengan guru. Di bawahnya berapa guru yang belum absen, jumlah yang belum selesai (rapor, PPDB, NIS, data murid), pengumuman, agenda, lalu jumlah murid, guru, kelas, dan wali.
- **Beranda guru:** kartu utamanya absen hari ini, dengan satu tombol sesuai jamnya, atau alasan kenapa belum bisa absen. Di bawahnya kelas yang diampu beserta status absensinya, pengumuman, dan agenda. Riwayat absensinya sendiri di menu Akun.
- **Alur absen:** lokasi dicari sambil guru mengambil swafoto, lalu Kirim. Izin dan sakit tidak meminta lokasi. Diterima atau ditolak selalu keputusan backend, dan pesannya ditampilkan apa adanya.
- **Kelas:** pilih kelas kalau lebih dari satu, daftar murid, tombol telepon dan WhatsApp ke wali, lalu absensi murid. Semua murid bawaannya hadir, guru hanya mengubah yang tidak masuk.
- **Guru** (tab Kepala Sekolah): absensi semua guru hari ini, yang belum absen paling atas, lalu koreksi dan akses susulan dari nama gurunya. Dipilih karena dibutuhkan tiap hari dan mendesak di pagi hari. Absen Kepala Sekolah sendiri tampil terpisah di bawah dan tidak ikut dihitung.
- **Kabar:** isi yang sama dengan app wali, ditambah tombol Tambah Kegiatan. Kegiatan yang dicatat sendiri bisa diubah dan dihapus dari halamannya; Kepala Sekolah bisa untuk semua kegiatan.
- **Notifikasi HP:** aturannya sama dengan wali, isinya hanya label jenis. Absen yang dikirim sendiri dan rapor yang diajukan tidak membunyikan HP, cukup ada di daftar notifikasi.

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

- Ayah dan ibu mengisi data anak yang sama dari dua HP: yang kedua ditolak untuk isian yang sudah terisi, lalu isian itu tidak ditanyakan lagi.
- Lokasi mati, ditolak, atau hanya kasar: pesan dengan tombol ke pengaturan HP. Absen izin dan sakit tetap bisa.
- Android mematikan app saat kamera terbuka: foto diambil kembali lewat `retrieveLostData()`.
- Jam absen tutup saat alur terbuka, atau absen sudah tercatat dari web: kembali ke Beranda dengan keterangan terbaru.
- Kiriman gagal karena sinyal: foto dan lokasi tetap ada, tinggal Kirim lagi. Kalau ternyata sudah tersimpan, backend menolak dobel dan statusnya dimuat ulang.
- Akun Google tidak terdaftar atau berbeda dari yang pertama: pesan backend ditampilkan.
- Guru tanpa kelas: tab Kelas menjelaskan bahwa Kepala Sekolah yang menentukan wali kelas.
- Absensi murid yang belum disimpan: ditanyakan sebelum pindah tanggal, pindah kelas, keluar, atau menutup app dengan tombol kembali. Kalau Android mematikan app di latar belakang, isiannya hilang, karena data murid tidak disimpan di HP.
- Murid yang sudah pindah tetapi pernah dicatat: tetap tampil di tanggal itu, hanya bisa dilihat, dan tidak ikut dikirim.
- Wali kelas dan guru pendamping mengisi tanggal yang sama: yang terakhir menyimpan yang berlaku, sama dengan web.
- Swafoto dihapus dari HP setelah terkirim dan saat keluar.
- Kegiatan terkirim tetapi balasannya hilang karena sinyal: saat disimpan lagi, app memeriksa dulu ke backend supaya kegiatan dan fotonya tidak dobel.
- Android mematikan app saat kamera kegiatan terbuka: isian dan foto yang sudah dipilih kembali, juga kalau kameranya dibatalkan.
- Lebih dari 10 foto: sisanya ditambah lewat Ubah, paling banyak 30 per kegiatan.
- Notifikasi diketuk saat formulir kegiatan terisi: ditanyakan dulu sebelum isiannya dibuang.
- Guru absen sendiri selagi Kepala Sekolah mengisi form: backend menolak, pesannya ditampilkan, dan datanya dimuat ulang.
- Koreksi menjadi izin, sakit, atau tidak hadir: absen pulang yang akan terhapus disebut sebelum dikirim.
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

### Fase 7: absensi guru, lalu rilis 1.1.0

- `geolocator` dan `image_picker`, semua jenis absen, susulan, riwayat, untuk guru dan Kepala Sekolah.
- Label tombol unduh di web untuk guru diganti, karena app-nya sudah bisa dipakai guru.
- [x] Setiap keadaan `langkahAbsen()` punya test.
- [x] Masuk, sakit, pulang lebih awal, susulan, dan riwayat jalan di emulator Android 16 dengan backend lokal, termasuk edge case lokasi, kamera, kiriman gagal, dan jam tutup. Absen pulang di jamnya baru dicoba sampai alurnya ditutup karena jamnya habis dan sampai ditolak karena sudah tercatat, belum sampai diterima.
- [ ] Absen masuk dan pulang diuji di HP sungguhan di sekolah sebelum dibagikan.

### Fase 8: kelas dan absensi murid

- Daftar murid, kontak wali, absensi harian, rekap bulanan.
- Hari sekolah, tanggal libur, ekspor, dan foto murid tidak masuk. Foto dilewati karena menampilkannya berarti menyimpannya di HP.
- [x] Menyimpan absensi satu kelas mengirim semua murid aktif, dan tanggal yang terkunci menampilkan alasannya.
- [x] Kelas yang semuanya hadir tercatat dalam dua ketukan dari Beranda.
- [x] Jalan di emulator Android 16 dengan backend lokal: satu kelas, dua kelas, tanpa kelas, simpan, ubah lalu simpan lagi, tanggal libur, dan koneksi putus saat menyimpan.
- [ ] Dicoba guru di HP sungguhan di depan kelas, termasuk tombol WhatsApp.

Urutan sesudah ini (keputusan Key 2026-12-28): Fase 8b, Fase 7b, lalu Fase 9. Tiap bagian di sesi sendiri.

### Fase 8b: tab Guru untuk Kepala Sekolah

- Absensi semua guru hari ini, lalu koreksi dan akses susulan dari nama gurunya.
- API sudah ada: `GET /absensi/harian`, `POST /absensi/koreksi`, `PATCH /absensi/{id}/koreksi`, `POST` dan `DELETE /absensi/susulan`.
- Ikut masuk: rekap bulanan, dan lampiran foto surat dari galeri. Tidak masuk: ekspor dan melampirkan PDF (lampiran PDF yang sudah ada tetap bisa dibuka).
- [x] Kepala Sekolah melihat siapa yang belum absen hari ini, mengoreksi absen, dan memberi akses susulan dari app. Diuji di emulator Android 16 dengan backend lokal, termasuk tanggal lain, hari bukan hari kerja, absen yang terlupa, swafoto, lampiran, mencabut akses, penolakan backend, dan koneksi putus.
- [ ] Dicoba Kepala Sekolah di HP sungguhan pada pagi hari sekolah.

### Fase 7b: formulir data anak untuk wali

- Pilihan Key 2026-12-28, pengganti tombol "Lengkapi di Web" di halaman Data Anak. Endpoint-nya sudah ada: `PATCH /wali/anak/{id}`. Acuan isian: formulir di `/dashboard/anak/{id}` repo web.
- Yang ditanyakan hanya isian kosong, dibagi per bagian yang disimpan sendiri-sendiri. Kesehatan ikut, dan tetap bisa ditambah sesudah data wajibnya lengkap.
- Tidak masuk: mengubah isian yang sudah terisi (hanya sekolah), dan ringkasan semua isian yang sudah tersimpan seperti di web.
- [x] Wali melengkapi data anak tanpa keluar dari app, dan tidak ada lagi ajakan ke web. Dijaga `test/ajakan_ke_web_test.dart`.
- [x] Jalan di emulator Android 16 dengan backend lokal: anak yang datanya kosong banyak, tinggal sedikit, dan sudah lengkap; orang tua meninggal dan anak yang tinggal dengan wali; NIK yang sudah dipakai dan batas hariannya; koneksi putus lalu simpan lagi; keluar di tengah pengisian.
- [ ] Dicoba wali di HP sungguhan.

### Fase 9: kegiatan dan push guru

- Tambah kegiatan dengan maksimal 10 foto, ubah dan hapus kegiatan sendiri, notifikasi.
- Backend (PR sendiri): `PUT /perangkat` untuk semua peran, dan push untuk guru serta Kepala Sekolah. `PUT /wali/perangkat` tetap ada karena dipakai app 1.0.2.
- Tidak masuk: keterangan dan urutan foto (di web ada).
- [x] Kegiatan ditambah, diubah, dan dihapus dari app, dan wali melihat hasilnya. Diuji di emulator Android 16 dengan backend lokal: beberapa foto, tanpa foto, kamera, jaringan macet, balasan hilang lalu simpan lagi, dan keluar di tengah pengisian.
- [x] HP guru dan Kepala Sekolah terdaftar di backend dengan alamat Firebase sungguhan, dan ketukan push membuka halaman yang sesuai. Push-nya tiruan di emulator, belum dari server Firebase.
- [ ] Push absensi dan pengumuman sampai ke HP guru lewat server Firebase dan membuka halaman yang sesuai.
- [ ] Dicoba guru di HP sungguhan.

## Keputusan dan pertanyaan terbuka

| Keputusan | Usul | Dibutuhkan sebelum | Jawaban |
|---|---|---|---|
| satu app atau app guru terpisah | satu app | Fase 6 | setuju, 2026-12-28 |
| Kepala Sekolah | semula ditunda | Fase 6 | ikut masuk app, lewat password atau Google, 2026-12-28 |
| paket `google_sign_in` dan perubahan alur login | ya | Fase 6 | setuju, 2026-12-28 |
| batas login guru di HP | 30 hari tanpa dipakai, sama dengan wali | Fase 6 | setuju, 2026-12-28; Kepala Sekolah ikut karena aturannya per app, bukan per peran |
| `geolocator`, `image_picker`, dan izin lokasi | ya | Fase 7 | setuju, 2026-12-28, saat Key meminta Fase 7 dimulai |
| menu tiap peran | tab kedua berbeda | Fase 8 | setuju, 2026-12-28 |
| lokasi palsu (aplikasi fake GPS) | belum ditangani, sama dengan web; kalau perlu, tambah penanda di backend | Fase 7 | |
| rincian per tanggal dari rekap satu guru | belum, tunggu permintaan Kepala Sekolah | setelah Fase 8b | |
| endpoint `PUT /perangkat` | ya | Fase 9 | setuju, 2026-12-28 |
| keterangan dan urutan foto kegiatan dari app | belum, tunggu permintaan guru | setelah Fase 9 | |
| wali kelas mencatat pembayaran dari app | belum, tunggu permintaan guru | setelah Fase 9 | |
