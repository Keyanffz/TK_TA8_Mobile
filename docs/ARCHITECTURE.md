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

- `sesiProvider` (`lib/ui/sesi/`) satu-satunya sumber keadaan masuk: `BelumMasuk`, `WaliMasuk`, atau `StafMasuk` (guru dan Kepala Sekolah). Perannya dari `role` di balasan backend (`Akun.fromJson`). Saat app dibuka, token dibaca dari `Penyimpanan` lalu diperiksa ke `GET /auth/me`.
- `arahkan()` di `lib/routing/rute.dart` menentukan halaman yang boleh dibuka, dengan urutan wajib dari backend: masuk, ganti password awal, lengkapi profil, beranda. Halaman tidak berpindah sendiri; cukup ubah sesi.
- Halaman masuknya satu. `AuthRepository.masuk` mengirim isian yang berisi @ ke `/auth/staff/login`, selain itu ke `/auth/wali/login`. Tombol Google meminta ID token lewat `AkunGoogle`, lalu backend memeriksanya di `/auth/staff/google`.
- `arahkan()` juga menahan guru dan Kepala Sekolah dari halaman yang hanya untuk wali, dan sebaliknya (`/absen/`). `/kelas` hanya untuk guru, `/guru` hanya untuk Kepala Sekolah.
- Pergantian sesi langsung memindahkan halaman, jadi `masuk`, `gantiPassword`, dan `simpanProfil` menerima `saatDiterima`: ditunggu sesudah backend menerima dan sebelum sesinya berganti. Isinya `FormViewModel.tandaiBerhasil`, supaya centang di tombol sempat terlihat.
- 401 dan `ACCOUNT_INACTIVE` dari endpoint mana pun mengeluarkan wali lewat `KlienApi.penolakanSesi`. Galat jaringan tidak pernah menghapus token.
- Keluar selalu menghapus token di HP, walau server tidak terjangkau. Dalam keadaan itu token di server mati sendiri 30 hari sejak login.
- Token dan id anak terpilih disimpan `flutter_secure_storage`, terenkripsi dengan Android Keystore.

## Halaman per peran

- Semua peran memakai router yang sama. `urusan` di `MenuUtama` memilih cabang untuk tab kedua menurut peran. `BerandaScreen` dan `AkunScreen` menyerahkan ke versi stafnya di `lib/ui/staf/`.
- Kabar, notifikasi, dan versi aplikasi dipakai semua peran. Backend yang membatasi isinya per akun.
- Staf menerima pengumumannya sendiri yang masih draf, jadi `Pengumuman.terbit` bisa null.

## Absensi guru dan Kepala Sekolah

- `AbsensiHariIni.langkah()` menentukan tombol dan keterangan di beranda dari balasan `GET /absensi/hari-ini`. Jamnya selalu `waktu_server`. Diterima atau ditolak tetap keputusan backend, dan jarak yang tampil hanya informasi.
- `absensiHariIniProvider` memuat ulang dirinya saat jam absen buka atau tutup. Alur yang terbuka memakai provider yang sama: kalau tidak bisa dikirim lagi (`masihBisa`), halamannya kembali ke beranda.
- Beranda staf memuat absen dan ringkasannya (`/dashboard`) terpisah, supaya absen tetap bisa dibuka saat ringkasannya gagal.
- `AbsenViewModel` memegang lokasi dan foto satu alur. Keduanya bertahan saat kiriman gagal.
- `LokasiHp.halangan` selesai dulu sebelum kamera dibuka, karena kamera menutupi pertanyaan izin dari Android. Pencariannya berjalan selama kamera terbuka.
- Foto diambil aplikasi kamera HP, jadi app tidak meminta izin kamera. `image_picker` menaruh fotonya di folder sementara app tanpa menghapusnya. `KameraHp.buang` membuangnya saat halaman absen ditutup (terkirim atau tidak) dan saat keluar.
- Android bisa mematikan app selama kamera terbuka. Isian alurnya disimpan di `Penyimpanan` selama itu, lalu `MenuUtama` membuka alurnya lagi bersama fotonya.

## Kegiatan kelas

- `IsianKegiatanScreen` dipakai untuk kegiatan baru dan mengubahnya. Rutenya memakai `parentNavigatorKey`, jadi menutupi menu bawah. Yang masih bisa memindahkan halaman dari luar hanya ketukan push, dan itu lewat `tinggalkanKegiatan`.
- `Staf.bisaMengurus` hanya menentukan tombolnya. Yang menolak tetap `KegiatanKelasPolicy` di backend, dengan membandingkan id profil guru (`Staf.idGuru`), bukan id akun.
- Fotonya dipindah ke folder `foto-kegiatan` di folder sementara app, terpisah dari berkas `image_picker`. `KameraHp.buang` dari alur absen karena itu tidak menyentuhnya, dan sebaliknya. Folder itu dihapus saat formulirnya ditutup (terkirim atau tidak), saat app dibuka tanpa kamera yang ditunggu, dan saat keluar.
- `DrafKegiatan` disimpan di `Penyimpanan` selama kamera atau galeri terbuka. Kalau app dimatikan Android, `MenuUtama` membuka formulirnya lagi, juga kalau kameranya dibatalkan.
- `KlienApi.kirimBanyakFoto` tidak punya batas waktu kirim total. Yang dibatasi lama berhentinya, 30 detik tanpa kemajuan. Kemajuannya mendahului yang sampai sebesar buffer kirim HP, sekitar setengah MB.
- Balasan yang hilang bisa berarti kegiatannya sudah tersimpan. Sesudah galat jaringan atau server, percobaan berikutnya mencari dulu kegiatan yang sama persis (`cariKegiatan`), atau foto yang belum dikenal saat mengubah, sebelum mengirim lagi. Kalau judulnya diubah di antara dua percobaan, kegiatannya bisa dobel.
- Mengubah mengirim yang berubah saja, berurutan: isian, foto yang dihapus, foto baru. Yang sudah selesai tidak diulang.
- Kelas guru berasal dari data Beranda, sedangkan Kepala Sekolah dari `GET /kelas` (paling banyak 100, disaring yang tahun ajarannya aktif).

## Kelas dan absensi murid

- `absensiKelasProvider` berisi satu kelas di satu tanggal: yang tersimpan di backend dan yang sedang diisi guru. Beranda dan tab Kelas memakai lembar yang sama, jadi status di Beranda ikut berubah begitu disimpan.
- Isian yang belum disimpan hanya ada di memori, karena data murid tidak disimpan di HP. Saat dimuat ulang, isian itu dipasang lagi di atas data terbaru.
- `belumDisimpanProvider` menyebut lembar yang berubah. Semua jalan yang bisa menghilangkannya (tanggal, kelas, keluar, tombol kembali) lewat `tinggalkanIsian`.
- `GET /kelas/{id}/absensi-murid` ikut memuat murid yang sudah pindah kalau pernah dicatat, sedangkan `PUT` menolak kiriman yang memuat mereka. `KelasRepository` mencocokkannya dengan `GET /kelas/{id}`, dan hanya kalau tanggal itu sudah dicatat.
- Penolakan `BUSINESS_RULE` saat menyimpan memuat ulang daftarnya, supaya simpan berikutnya memakai murid yang terbaru.
- Data murid untuk guru memakai `GET /murid/{id}` dan model yang sama dengan Data Anak milik wali. Kontaknya digabung dari akun wali dan formulir orang tua; nomor yang sama disebut sekali.
- `nomorWhatsApp` hanya meloloskan angka nomor HP Indonesia, dan `tel:` hanya angka dan `+`.

## Formulir data anak

- `FormulirAnak` menghitung dari `GET /murid/{id}`: isian mana yang ditanyakan, mana yang wajib, dan isi `PATCH /wali/anak/{id}`. Yang wajib mengikuti `data_kurang` dari backend; app hanya menambah yang bergantung pada jawaban yang belum disimpan (pekerjaan lainnya, wali, nomor kontak utama).
- Isian wajib yang tidak diterima endpoint itu (misalnya tempat lahir) disebut di Data Anak sebagai urusan sekolah, tanpa tombol.
- `BagianFormulir` adalah urutan pengisian sekaligus daftar field-nya. Field baru cukup ditambah di sana, di `_label`, dan di `pilihanIsian` kalau punya daftar. Yang tidak disebut jenisnya di `IsianAnak` jadi isian teks.
- Tiap bagian dikirim sendiri dan hanya berisi yang baru dijawab. Backend mengabaikan nilai yang sama, jadi mengirim ulang sesudah sinyal putus aman.
- Isian yang belum disimpan hanya ada di `lengkapiProvider`. `formulirBelumDisimpanProvider` memberi tahu menu bawah, dan semua jalan keluar (tombol kembali, tab Akun, menutup app, formulir anak lain) lewat `tinggalkanFormulir`.
- Penolakan `VALIDATION_ERROR` memuat ulang datanya, karena ayah dan ibu bisa mengisi dari HP masing-masing. Isian yang ternyata sudah terisi hilang dari form dan pesannya pindah ke atas tombol.
- NIK yang ditolak dibatasi 10 kali sehari per akun, dan sesudah itu semua penyimpanan ditolak. NIK diperiksa bentuknya dulu, dan yang baru saja ditolak tidak dikirim lagi sebelum diubah.
- `tinggal_dengan` hanya ada di app, untuk menentukan apakah data wali ditanyakan.

## Absensi semua guru

- `absensiHarianProvider` berisi semua peserta di satu tanggal dan dipakai Beranda, tab Guru, detail, dan formnya. Yang untuk hari ini memuat ulang dirinya tiap menit selama terlihat.
- `AbsensiHarian.tindakan()` menentukan tombol di detail. Diterima atau ditolak tetap keputusan backend; penolakan `BUSINESS_RULE` memuat ulang datanya.
- Tanggal daftar ada di alamat (`/guru?tanggal=`), dan tanpa tanggal berarti hari ini. Alamat detail dan form selalu menyebut tanggalnya, supaya koreksi yang terbuka sampai lewat tengah malam tidak pindah hari.
- Form memegang pilihan statusnya sejak dibuka. Yang ikut data terbaru hanya status sekarang dan peringatan absen pulang yang akan terhapus.
- Swafoto dan lampiran gambar hanya ada di memori, tidak lewat `GudangFoto`. Lampiran PDF harus ditulis ke folder sementara supaya bisa dibuka aplikasi lain, dan dihapus begitu halaman detailnya ditutup.
- Lampiran koreksi diambil dari galeri lewat `KameraHp` dengan penanda `untukLampiran`. Kalau Android mematikan app saat itu, fotonya dibuang dan alur absen tidak ikut terbuka.
- `idStafProvider` membedakan baris Kepala Sekolah sendiri: tidak ikut hitungan guru dan tidak bisa diberi akses susulan.

## Bagian di dalam tab

`HalamanBagian` mencatat pil yang terbuka di alamat halaman (`/kabar?bagian=`, `/kelas?id=&bagian=`, `/guru?bagian=rekap`). Tanpa itu, tautan ke bagian yang sama dianggap tidak berubah dan pilnya diam. `Rute.kelasDiampu` selalu menyebut bagiannya, jadi baris kelas di Beranda selalu membuka Absensi. Dibuka lewat menu, bagian terakhir dipertahankan.

## Menu dan data per anak

- Menu bawah memakai `StatefulShellRoute`: tiap tab menyimpan halamannya sendiri. Menu dibuang saat keluar, jadi data wali sebelumnya ikut hilang.
- Beranda dan daftar tagihan mengikuti anak terpilih. Riwayat pembayaran dan Kabar berisi semua anak: `/pembayaran` tidak punya saringan murid, dan kegiatan sudah menyebut kelasnya.
- `anakMenunggakProvider` hanya diminta kalau anaknya lebih dari satu, sekali untuk semua anak. Gagal memuatnya berarti tanpa penanda, halamannya tidak terganggu.
- Saat app dibuka kembali, `MenuUtama` memuat ulang beranda, tagihan, dan jumlah notifikasi. Kabar tidak ikut, supaya daftar yang sedang digulir tidak kembali ke awal.
- Provider di tab yang tidak terlihat dijeda Riverpod. Muat ulangnya baru berjalan saat tabnya dibuka.
- Kegiatan, pengumuman, dan notifikasi memakai `DaftarBertahap`, 20 per halaman. Tagihan dan pembayaran diambil satu halaman berisi 100. Lebih dari itu belum ditampilkan (komentar `ponytail:` di `tagihan_repository.dart`).

## Foto

Alamat foto bertanda tangan dan berganti di setiap balasan. `GudangFoto` menyimpan fotonya di folder sementara app dengan kunci id foto, tanpa mengirim token, dan folder itu dihapus saat keluar. Alasannya di `docs/decisions/0002-foto-dan-html-tanpa-paket.md`.

## Notifikasi dan tautan

- `ruteDariWeb` mengubah path web di notifikasi jadi halaman app. Koreksi absensi membuka riwayat di bulannya, dan akses susulan membuka beranda. Path yang halamannya hanya ada di web (misalnya PPDB dan rapor) tidak membuka apa pun dari daftar notifikasi, hanya ditandai dibaca. `/mudarris/murid/{id}` juga begitu: halamannya ada di app, tetapi hanya untuk guru, sedangkan notifikasinya untuk Kepala Sekolah.
- Tautan di pengumuman dibuka `PembukaTautan`, hanya untuk `https`, `http`, `mailto`, dan `tel`.

## Push

- `PushHp` membungkus Firebase. `pushProvider` hidup selama menu utama terbuka: memeriksa izin, mendaftarkan HP, dan memperbarui jumlah notifikasi saat push datang ketika app terbuka (Android tidak menampilkannya sendiri).
- Yang dikirim ke backend adalah Firebase Installation ID, di field `fcm_token`. Alasannya di `docs/decisions/0003-push-memakai-installation-id.md`.
- Wali mendaftar lewat `PUT /wali/perangkat`, guru dan Kepala Sekolah lewat `PUT /perangkat`, supaya wali tetap mendapat push dari backend yang belum diperbarui. Kalau backend belum punya yang kedua, pendaftaran staf gagal diam-diam dan diulang tiap app dibuka kembali.
- Backend tidak mengirim push untuk absen yang dikirim sendiri dan rapor yang diajukan (`JenisNotifikasi::lewatPush`). Kalimat tawarannya di `tawarkanPush` mengikuti yang benar-benar dikirim ke tiap peran.
- Tiap pengguna ditanya sekali setelah masuk. Kalau memilih nanti atau menolak, tawarannya pindah ke halaman Notifikasi.
- Ketukan diterima `MenuUtama`, jadi menunggu pengguna masuk dan profil wali lengkap, lalu dibuka lewat `ruteDariWeb`. Yang halamannya tidak ada di app membuka daftar notifikasi.
- Meniru push tanpa akun layanan Firebase: di emulator dengan `adb root`, kirim broadcast `com.google.android.c2dm.intent.RECEIVE` ke paket app dengan `-p`, berisi `google.message_id`, `gcm.n.e`, `gcm.notification.*`, `id`, dan `url`. Tunggu sekitar 6 detik sesudah menekan Home, karena Firebase tidak menampilkan apa pun selama app masih dianggap terbuka.
- Keluar melepas HP dari Firebase. Itu butuh internet, jadi diulang saat app dibuka dan belum ada yang masuk.
- Saluran Android `kabar` dibuat di `MainActivity.kt`. Id-nya harus sama dengan `channel_id` di `PushFcmService` repo BE.

## Kwitansi dan lampiran

`KlienApi.unduh` mengambil PDF dengan token, lalu `PembukaBerkas` menyimpannya di folder sementara app dan membukanya di aplikasi PDF milik HP. Folder itu dihapus saat keluar. Izin media bawaan `open_filex` dibuang di `AndroidManifest.xml` karena berkasnya milik app sendiri.

## Update app

- `versiTerbaruProvider` membaca `WEB_URL/aplikasi/versi.json` saat menu utama tampil dan saat app dibuka kembali. `adaUpdateProvider` membandingkan `kode`-nya dengan `appBuildNumber` bawaan Flutter, untuk titik di tab Akun dan di baris Versi Aplikasi. Gagal memeriksa dianggap tidak ada update.
- Kemajuan unduhan ada di `updateProvider`, bukan di halamannya, supaya tetap jalan saat wali membuka halaman lain.
- `PembaruanRepository.unduh` menyimpan APK di folder yang sama dengan kwitansi. APK yang sudah utuh tidak diunduh lagi, karena wali bisa kembali dari layar izin Android tanpa memasangnya. Menu utama memanggil `buangTerpasang` saat app dibuka, jadi APK versi yang sudah terpasang tidak tertinggal.
- Tombol "Buka" di pemasang Android membuat tugas baru, sedangkan kartu versi sebelumnya tertinggal di daftar aplikasi terakhir. `MainActivity.kt` menutup kartu lain milik app ini setiap app dimulai dari awal.
- `PembukaBerkas.pasang` meminta `MainActivity.kt` memeriksa nama paket dan tanda tangan APK, baru membuka layar pembaruan Android. Alasannya di `docs/decisions/0004-update-app-lewat-github-releases.md`.
- Kedua file di atas dialihkan situs ke GitHub Releases. Cara menerbitkannya di `docs/rilis.md`.

## Konfigurasi

Alamat API dari `--dart-define=API_URL`, alamat web dari `WEB_URL`. Bawaannya `http://localhost:8000/api/v1` dan `http://localhost:3000`, jadi build tanpa pengaturan tidak menyentuh production. HTTP tanpa TLS hanya diizinkan di manifest debug.

## Yang mudah terlewat

- Saringan murid di `/tagihan` bernama `filter[murid_id]`, di `/dashboard` cukup `murid_id`. Nama yang salah tidak ditolak backend, hasilnya hanya tidak tersaring.
- `getInitialMessage` dari Firebase bisa memberikan ketukan yang sama dua kali dalam satu proses. `PushHp` hanya mengambilnya sekali.
- Build Android gagal tanpa `android/app/google-services.json`. Berkasnya tidak ada di git, cara mendapatkannya di `docs/firebase.md`.
- `adb reverse` ke emulator bisa terlepas sendiri. Untuk emulator pakai `--dart-define=API_URL=http://10.0.2.2:8000/api/v1`.
- Google menawarkan menyalakan "Location Accuracy" setiap kali lokasi dicari selama itu mati, dan menolaknya membuat paket `geolocator` galat. `LokasiHp` lalu memakai GPS saja sampai app ditutup. Tanpa itu dialognya muncul terus. Kalau tawarannya baru dijawab sesudah pencarian habis waktu (20 detik), galatnya tidak sempat terbaca, jadi percobaan berikutnya bergantian antara bantuan Google dan GPS saja.
- Tanpa bertanya, Android menyebut izin yang ditolak seterusnya sebagai "ditolak" biasa. `periksaLokasiLagi` karena itu tidak mengganti sebab yang sudah tampil.
