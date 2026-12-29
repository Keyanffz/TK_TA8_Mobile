# Dokumentasi Perubahan: TK_TA8_Mobile

Catatan semua perubahan file (baru dan lama), terbaru di atas. Dipakai sebagai acuan saat menyusun prompt berikutnya.

## 2026-12-29: Bar hijau 72 dp dan kartu app yang tertinggal (1.1.3)

Permintaan Key sesudah memakai 1.1.2: bar hijaunya dibesarkan sedikit (gambar A), dan sesudah update dari dalam app, kartu versi lama tidak hilang dari daftar aplikasi terakhir.

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/tema/ukuran.dart`, `tema.dart` | ubah | bar 72, judul di titik 70, tombol 44; huruf 22 untuk judul bar |
| `lib/ui/core/halaman.dart`, `tombol_pilih.dart`, `kartu.dart` | ubah | memakai ukuran baru |
| `lib/ui/beranda/pemilih_anak.dart` | ubah | huruf awal nama disembunyikan menurut lebar layar dan ukuran huruf, supaya nama terbaca utuh di 320 dp |
| `android/app/src/main/kotlin/.../MainActivity.kt` | ubah | menutup kartu versi sebelumnya saat app dimulai dari awal |
| `test/ui/core/bar_halaman_test.dart` | ubah | ukuran baru, ditambah huruf 1,15 dan 1,3 di 320 dp |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md` | ubah | ukuran bar dan alur sesudah update |
| `pubspec.yaml` | ubah | versi 1.1.3+7 |
| `docs/rilis.md` | ubah | perintah dan catatan rilis 1.1.3, uji update dari 1.1.2 |

## 2026-12-29: File update dihapus setelah terpasang (1.1.3)

Permintaan Key: file APK sekitar 40 MB tidak tertinggal di HP sesudah update.

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/data/repositories/pembaruan_repository.dart` | ubah | `buangTerpasang` menghapus APK versi yang sudah terpasang |
| `lib/ui/menu/menu_utama.dart` | ubah | memanggilnya setiap app dibuka dalam keadaan masuk |
| `test/data/pembaruan_repository_test.dart`, `test/ui/versi_test.dart` | ubah | yang terpasang dihapus, yang lebih baru tetap, dan dipanggil saat app dibuka |
| `test/ui/guru/guru_screen_test.dart` | ubah | mengabaikan penghapusan file update itu |

## 2026-12-29: Tombol di bar hijau diperkecil (1.1.2)

Permintaan Key: tombol nama anak di Beranda kebesaran. Key memilih gambar A dari tiga ukuran.

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/tema/ukuran.dart` | ubah | `tombolBar` 40 dan `tepiSentuh` 4 |
| `lib/ui/core/tombol_pilih.dart` | ubah | pil 40 dp; jarak kosong di sekelilingnya ikut membuka menu, dan pembaca layar memakai area 48 |
| `lib/ui/beranda/pemilih_anak.dart` | ubah | tombolnya hanya huruf awal dan nama; kelas tetap di menu |
| `lib/ui/core/kartu.dart` | ubah | `Bulatan` punya ukuran `kecil` (30) |
| `lib/ui/notifikasi/lonceng.dart` | ubah | 40 dp, area sentuh 48 |
| `lib/ui/core/halaman.dart` | ubah | tepi kanan yang terlihat tetap 20 |
| `test/ui/core/bar_halaman_test.dart` | ubah | tinggi dan tepi kanan tombol di semua halaman, dan menekan jarak kosongnya |
| `test/ui/pemilih_anak_test.dart` | ubah | membaca label gabungan yang diterima pembaca layar |
| `DESIGN.md`, `DESIGN-LOG.md` | ubah | aturan dan alasan ukuran tombol |
| `pubspec.yaml` | ubah | versi 1.1.2+6 |
| `docs/rilis.md` | ubah | perintah dan catatan rilis 1.1.2, uji update dari 1.1.1 |

## 2026-12-28: Tinggi bar hijau yang sama

Permintaan Key: bar dan judulnya tidak boleh melompat saat pindah halaman. Rancangan yang dibandingkan dan alasannya ada di `DESIGN-LOG.md`.

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/halaman.dart` | ubah | `BarHalaman`: tinggi 64 dp dan letak judul yang sama, logo di tempat tombol kembali, judul panjang mengecil; `bawah` pindah ke bawah bar; `sapaan` dibuang |
| `lib/ui/core/tema/ukuran.dart` | ubah | `tinggiBar` dan `awalJudul` |
| `lib/ui/core/pil_bagian.dart` | ubah | jalur putih dengan pil hijau, karena sekarang di latar krem |
| `lib/ui/beranda/sapaan.dart` | baru | "Selamat datang, <nama>" di baris pertama Beranda |
| `lib/ui/beranda/beranda_screen.dart`, `lib/ui/staf/beranda_staf.dart` | ubah | judul "Beranda", sapaan lewat `kepala` |
| `lib/ui/beranda/pemilih_anak.dart` | ubah | huruf awal nama disembunyikan di tombol saat huruf HP dibesarkan |
| `lib/ui/akun/lengkapi_data_anak_screen.dart` | ubah | warna kemajuan formulir untuk latar krem |
| `test/ui/core/bar_halaman_test.dart` | baru | semua alamat halaman ketiga peran di lima ukuran layar dan huruf: tinggi bar, letak dan ukuran judul, judul tidak terpotong, tombol muat; gagal juga kalau ada halaman yang belum terdaftar |
| `test/ui/alur_masuk_test.dart`, `staf_test.dart`, `kabar_test.dart` | ubah | menyesuaikan sapaan yang jadi satu kalimat dan tepi bawah bar |
| `DESIGN.md`, `DESIGN-LOG.md` | ubah | aturan bar, tabel ukuran, komponen baru |

Tidak ada paket, izin Android, kontrak API, atau nomor versi yang berubah.

## 2026-12-28: Kotak terpisah, bagian jam, dan bahasa formal (1.1.1)

Masukan Key sesudah mencoba 1.1.0 di HP. Rancangannya dipilih dari `anti-slop/gambar-pilihan-daftar/`, hasilnya di `anti-slop/gambar-rapi-1-1-1/`.

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/tema/ukuran.dart` | baru | sudut, tinggi baris, dan jarak yang sama untuk semua halaman |
| `lib/ui/core/bilah_status.dart` | baru | latar jam dan baterai mengikuti tema HP, juga saat temanya diganti selagi app terbuka |
| `lib/ui/core/halaman.dart`, `kerangka_lembar.dart` | ubah | memakai `BilahStatus`, blok hijau mulai di bawahnya |
| `lib/ui/core/kartu.dart`, `baris.dart` | ubah | `Grup` satu kotak per baris, `Grup.menyatu` tanpa garis dan boleh berfoto; `IsiKotak` dan `JudulBagian` menggantikan jarak yang ditulis di tiap halaman |
| `lib/ui/staf/`, `kelas/`, `guru/`, `absensi/`, `akun/`, `tagihan/`, `kabar/`, `notifikasi/`, `beranda/` | ubah | kotak terpisah, judul baris 18, kalimat 16; riwayat pembayaran dan notifikasi yang kosong memakai `KotakKosong.sehalaman` |
| `lib/ui/sesi/tombol_keluar.dart` | ubah | `baris: true` untuk menu Akun |
| `lib/` (semua teks UI) | ubah | bahasa resmi dan baku, padanannya di Voice & Content `DESIGN.md` |
| `testing/tulisan_app.dart` | baru | pembaca teks di kode, dipakai dua penjaga di bawah |
| `test/bahasa_formal_test.dart` | baru | gagal kalau kata yang tidak formal muncul lagi |
| `test/ajakan_ke_web_test.dart` | ubah | memakai `tulisan_app.dart`, isinya sama |
| `test/ui/core/bilah_status_test.dart`, `kartu_test.dart` | baru | warna bagian jam di tema terang dan gelap, ukuran kotak, jarak judul |
| `test/` lainnya | ubah | menyesuaikan kalimat dan jarak yang baru |
| `pubspec.yaml` | ubah | versi 1.1.1+5 |
| `docs/rilis.md` | ubah | perintah dan catatan rilis 1.1.1, uji update dari 1.1.0, uji bagian jam, pesan ke guru dan wali |
| `DESIGN.md`, `DESIGN-LOG.md` | ubah | tabel ukuran, tabel padanan kata, pola kotak |

Tidak ada paket, izin Android, atau kontrak API yang berubah.

## 2026-12-28: Menyiapkan rilis 1.1.0

| File | Jenis | Ringkasan |
|---|---|---|
| `pubspec.yaml` | ubah | versi 1.1.0+4 |
| `docs/rilis.md` | ubah | untuk wali, guru, dan Kepala Sekolah: sembilan langkah uji HP beserta hasil yang benar, pesan untuk guru, perintah dan catatan rilis 1.1.0, urutan deploy web |
| `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | status: backend sudah di-deploy, 1.1.0 disiapkan |
| `scripts/build-rilis.sh` | ubah | komentar saja |

Kode app tidak berubah. Dibandingkan dengan `v1.0.2`: kunci simpanan token, paket penyimpanannya, dan jalur update tidak berubah, wali tetap mendaftar push lewat `PUT /wali/perangkat`, dan izin Android baru hanya lokasi untuk absen staf.

## 2026-12-28: Penanda anak yang tagihannya terlambat

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/data/repositories/tagihan_repository.dart`, `lib/ui/tagihan/tagihan_view_model.dart` | ubah | `anakMenunggakProvider`: id anak yang punya tagihan terlambat, dari satu permintaan `GET /tagihan?filter[status]=terlambat` |
| `lib/ui/beranda/pemilih_anak.dart`, `lib/ui/core/tombol_pilih.dart` | ubah | titik di panah untuk anak yang sedang tidak tampil, dan "Tagihan terlambat" di menunya |
| `lib/ui/beranda/beranda_screen.dart`, `lib/ui/tagihan/tagihan_screen.dart`, `lib/ui/menu/menu_utama.dart` | ubah | penandanya ikut dimuat ulang saat halaman ditarik dan saat app dibuka kembali |
| `test/ui/pemilih_anak_test.dart` | baru | titik, keterangan, hilang sesudah dibayar, gagal memuat, satu anak, huruf dua kali lipat |
| `test/data/tagihan_repository_test.dart`, `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md` | ubah | test dan aturannya |

## 2026-12-28: Baris besar untuk guru, dan halaman tanpa layar kosong

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/baris.dart`, `lib/ui/core/tema/tema.dart` | ubah | `BarisTautan.orang` dan ukuran huruf 18 |
| `lib/ui/core/tombol_hubungi.dart` | baru | WhatsApp dan telepon, dipindah dari Data Murid supaya dipakai juga untuk guru |
| `lib/ui/absensi/ringkasan_bulan.dart` | baru | jumlah tiap status absensi satu orang dalam sebulan |
| `lib/ui/core/kartu.dart`, `lib/ui/core/rekap_bulanan.dart` | ubah | `KotakKosong.sehalaman`, dan tombol "Catat Absensi Hari Ini" di rekap kelas yang masih kosong |
| `lib/ui/core/pratinjau_foto.dart`, `lib/ui/absensi/absen_screen.dart` | ubah | swafoto besar, `BingkaiFoto` selama belum ada foto |
| `lib/ui/guru/detail_absensi_screen.dart`, `guru_view_model.dart`, `guru_screen.dart`, `lib/data/repositories/absensi_guru_repository.dart` | ubah | nomor HP guru (`GET /guru`), absensinya bulan itu (`GET /absensi?user_id=`), dan baris besar |
| `lib/ui/staf/akun_staf_screen.dart` | ubah | jumlah absensi bulan ini |
| `lib/ui/kelas/`, `lib/domain/models/kelas.dart` | ubah | baris murid lebih besar, NIS di daftar murid |
| `lib/data/services/lokasi_hp.dart` | ubah | tawaran "Location Accuracy" yang dijawab lewat dari 20 detik tidak muncul lagi |
| `lib/ui/kabar/kabar_screen.dart`, `lib/ui/absensi/riwayat_absensi_screen.dart`, `lib/ui/menu/menu_utama.dart` | ubah | keadaan kosong yang baru, muat ulang saat app dibuka kembali |
| `test/`, `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md` | ubah | test dan aturannya |

## 2026-12-28: Perapian UI/UX seluruh app

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/form/kolom_teks.dart` | baru | `KolomTeks`, dipakai semua isian teks: galat hilang begitu dibetulkan |
| `lib/ui/core/form/kolom_password.dart`, `lib/ui/masuk/masuk_screen.dart`, `lib/ui/akun/form_profil.dart`, `tambah_anak_screen.dart`, `isian_anak.dart`, `lib/ui/absensi/absen_screen.dart`, `lib/ui/guru/tindakan_screen.dart`, `lib/ui/kabar/isian_kegiatan_screen.dart`, `lib/ui/kelas/isian_absensi.dart` | ubah | memakai `KolomTeks` |
| `lib/ui/core/pil_bagian.dart` | ubah | lebar pil mengikuti tulisannya, "Pengumuman" tidak terpotong di 320 dp |
| `lib/ui/core/halaman.dart` | ubah | isi blok hijau rata dengan kartu; tombol pojok turun hanya kalau tidak muat |
| `lib/ui/core/baris.dart`, `kartu.dart`, `tema/tema.dart`, `lencana_status.dart`, `buka_pdf.dart` | ubah | `BarisJumlah`, warna judul baris bisa disebut, jarak bawah kartu yang diakhiri tombol teks, `tombolTeksRata`, warna `FilledButton.tonal` di tema, "Belum Dicatat" |
| `lib/ui/absensi/absen_screen.dart`, `kotak_lokasi.dart` | ubah | penolakan lama hilang saat lokasi dicari lagi |
| `lib/ui/absensi/kartu_absen.dart`, `lib/ui/staf/`, `lib/domain/models/beranda_kepala_sekolah.dart` | ubah | urutan dan judul Beranda guru dan Kepala Sekolah; Riwayat Absensi di Akun |
| `lib/ui/kelas/kelas_screen.dart`, `tinggalkan_isian.dart`, `detail_murid_screen.dart` | ubah | bagian yang terbuka tercatat di alamat, dari Beranda selalu Absensi; panggilan yang sudah ada di nama tidak diulang; tombol WhatsApp hijau muda |
| `lib/routing/rute.dart`, `router.dart` | ubah | `/akun/riwayat-absensi` menggantikan `/absen/riwayat`; `bagian` di `/kelas` |
| `lib/domain/models/absensi_guru.dart`, `lib/ui/guru/detail_absensi_screen.dart` | ubah | keterangan di tiap tindakan |
| `lib/ui/akun/form_profil.dart`, `lib/ui/lengkapi_profil/`, `lib/ui/beranda/beranda_screen.dart`, `lib/ui/notifikasi/`, `lib/ui/kabar/isian_foto.dart`, `detail_kegiatan_screen.dart` | ubah | teks bantu, label tombol, dan perataan |
| `test/ui/core/form/kolom_teks_test.dart`, `test/ui/core/pil_bagian_test.dart` | baru | galat isian, semua isian memakai `KolomTeks`, pil di 320 sampai 411 dp, letak lonceng |
| `test/` lainnya | ubah | mengikuti urutan, label, dan rute yang baru |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | aturan dari hasil perapian |

Tanpa paket, izin Android, dan perubahan API baru.

## 2026-12-28: Fase 9, kegiatan dan push untuk guru dan Kepala Sekolah

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/kabar/isian_kegiatan_screen.dart`, `isian_kegiatan_view_model.dart`, `isian_foto.dart` | baru | formulir kegiatan baru dan ubah, fotonya, pengiriman, draf selama kamera terbuka, hapus kegiatan |
| `lib/ui/kabar/kabar_screen.dart`, `detail_kegiatan_screen.dart` | ubah | tombol Tambah Kegiatan; Ubah dan Hapus untuk yang mencatat dan Kepala Sekolah |
| `lib/data/repositories/kabar_repository.dart`, `kelas_repository.dart` | ubah | tambah, ubah, hapus, dan cari kegiatan kembar; daftar kelas aktif |
| `lib/data/services/klien_api.dart` | ubah | `kirimBanyakFoto` dengan kemajuan, putus kalau 30 detik tidak maju |
| `lib/data/services/kamera_hp.dart` | ubah | beberapa foto sekaligus dari galeri, folder sendiri untuk foto kegiatan, alur yang tetap dilanjutkan kalau kamera dibatalkan |
| `lib/domain/models/kegiatan.dart`, `pengguna.dart` | ubah | id foto, id guru pencatat, isian formulir, siapa yang bisa mengurus |
| `lib/data/repositories/notifikasi_repository.dart`, `lib/ui/notifikasi/push_view_model.dart`, `tawaran_push.dart` | ubah | HP guru dan Kepala Sekolah didaftarkan lewat `PUT /perangkat`, tawaran menurut perannya |
| `lib/routing/rute.dart`, `router.dart` | ubah | rute formulir di atas menu bawah; path web kelas, guru, dan riwayat per bulan |
| `lib/ui/absensi/riwayat_absensi_screen.dart`, `absen_view_model.dart` | ubah | riwayat bisa dibuka di bulan tertentu; pemulihan foto pindah ke menu |
| `lib/ui/menu/menu_utama.dart`, `lib/ui/sesi/sesi_view_model.dart` | ubah | melanjutkan formulir kegiatan, bertanya sebelum ketukan push membuang isian, foto kegiatan dihapus saat keluar |
| `lib/ui/core/foto_sekolah.dart`, `form/kolom_ketuk.dart`, `form/aturan_isian.dart` | ubah | `petak`, `tahunDulu`, dan `paling` |
| `test/ui/kabar/` | baru | ViewModel dan tiap keadaan halaman |
| `test/data/`, `test/routing/rute_test.dart`, `test/ui/push_test.dart`, `absensi_test.dart`, `staf_test.dart`, `guru/guru_view_model_test.dart`, `testing/` | ubah | kiriman beberapa foto, kamera, rute, push per peran, dan alat tiruannya |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | pola formulir kegiatan dan push staf |

Tanpa paket dan izin Android baru. Butuh `PUT /perangkat` di repo `TK_TA8_BE`; tanpa itu app tetap jalan, hanya push staf yang diam.

## 2026-12-28: Fase 7b, formulir data anak untuk wali

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/formulir_anak.dart` | baru | bagian formulir, isian yang ditanyakan dan wajib, pilihan, isi kiriman |
| `lib/domain/models/data_anak.dart`, `beranda.dart` | ubah | memuat `FormulirAnak` dan status aktif; `data_lengkap` di beranda |
| `lib/data/repositories/anak_repository.dart`, `lib/data/services/klien_api.dart` | ubah | `lengkapi` lewat `PATCH /wali/anak/{id}` |
| `lib/ui/akun/lengkapi_data_anak_screen.dart`, `lengkapi_data_anak_view_model.dart`, `isian_anak.dart` | baru | formulir per bagian, kemajuannya, peringatan sebelum keluar, isian menurut nama field |
| `lib/ui/akun/data_anak_screen.dart` | ubah | "Lengkapi di Web" jadi "Lengkapi Data" dengan daftar yang kosong; "Tambah Data Kesehatan" |
| `lib/ui/core/form/kolom_ketuk.dart` | baru | `KolomTanggal` dan `KolomPilihan`, berupa tombol yang bisa dibuka dengan keyboard |
| `lib/ui/core/form/tanya_buang.dart` | baru | dialog "Buang ...?" yang dipakai absensi murid dan formulir ini |
| `lib/ui/core/form/pilihan_radio.dart`, `aturan_isian.dart`, `periksa_form.dart`, `tombol_kirim.dart` | ubah | galat radio hilang begitu dipilih; aturan NIK dan angka; bergulir ke isian salah yang teratas; hitung mundur menyebut jam |
| `lib/ui/akun/tambah_anak_screen.dart`, `lib/ui/kelas/tinggalkan_isian.dart`, `detail_murid_screen.dart` | ubah | memakai komponen yang dipisah, perilakunya sama |
| `lib/ui/beranda/beranda_screen.dart` | ubah | baris "Lengkapi Data ..." kalau data anak aktif belum lengkap |
| `lib/ui/menu/menu_utama.dart`, `lib/routing/` | ubah | tab Akun dan tombol kembali bertanya dulu kalau ada isian, titik di tab Akun, `/akun/anak/{id}/lengkapi` |
| `lib/config/konfigurasi.dart` | ubah | keterangan `alamatWeb`, yang tinggal dipakai untuk memeriksa update |
| `test/ajakan_ke_web_test.dart` | baru | gagal kalau ada tulisan di app yang menyebut web |
| `test/domain/formulir_anak_test.dart`, `test/data/anak_repository_test.dart`, `test/ui/akun/`, `test/ui/core/form/kolom_ketuk_test.dart`, `testing/formulir_palsu.dart` | baru | model, repository, ViewModel, tiap keadaan halaman, dan backend tiruannya |
| `test/ui/akun_test.dart`, `test/routing/rute_test.dart`, `test/ui/core/form/aturan_isian_test.dart`, `testing/data_contoh.dart` | ubah | test tombol web dihapus, rute formulir, aturan baru, data contoh |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/` | ubah | pola formulir per bagian |

Tanpa paket dan izin Android baru, dan tanpa perubahan API.

## 2026-12-28: Fase 8b, tab Guru untuk Kepala Sekolah

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/absensi_guru.dart` | baru | absensi semua guru di satu tanggal, urutannya, tindakan yang tersedia, rekap |
| `lib/data/repositories/absensi_guru_repository.dart` | baru | absensi harian, rekap, swafoto, koreksi, catat yang lupa, akses susulan |
| `lib/ui/guru/` | baru | tab Guru, detail absensi dengan foto, satu form untuk empat tindakan, ViewModel |
| `lib/ui/menu/menu_utama.dart`, `lib/routing/` | ubah | tab kedua Kepala Sekolah, `/guru` khusus Kepala Sekolah, tanggalnya di alamat halaman |
| `lib/ui/staf/beranda_kepala_sekolah_screen.dart`, `beranda_staf.dart` | ubah | baris "Absensi guru hari ini" yang membuka tab Guru |
| `lib/ui/core/pil_bagian.dart`, `lib/ui/kabar/kabar_screen.dart` | ubah | `HalamanBagian`; "Lihat Semua" sekarang selalu memindahkan pil, juga untuk bagian yang sama |
| `lib/ui/core/rekap_bulanan.dart` | baru | menggantikan `lib/ui/kelas/rekap_absensi.dart`, dipakai rekap murid dan guru |
| `lib/ui/core/foto_penuh.dart`, `pratinjau_foto.dart` | baru | dipisah dari foto kegiatan dan halaman absen supaya dipakai bersama |
| `lib/ui/core/baris.dart`, `lencana_status.dart` | ubah | `BarisTautan` bisa berlencana, lencana "Belum Absen" |
| `lib/domain/models/absensi.dart`, `pengguna.dart` | ubah | id, jarak, foto, lampiran, dan waktu koreksi; id akun staf |
| `lib/data/services/klien_api.dart`, `pembuka_berkas.dart`, `gudang_foto.dart` | ubah | `perintah` untuk perubahan yang hasilnya hanya kalimat, `kirimFoto` dengan nama bidang, `hapus` satu berkas |
| `lib/ui/absensi/absen_view_model.dart`, `riwayat_absensi_screen.dart`, `absen_screen.dart`, `lib/data/repositories/kelas_repository.dart`, `lib/ui/kelas/kelas_screen.dart`, `lib/ui/kabar/lihat_foto.dart`, `lib/utils/format.dart` | ubah | foto lampiran yang tertinggal tidak membuka alur absen; memakai bagian yang dipisah |
| `test/domain/absensi_guru_test.dart`, `test/data/absensi_guru_repository_test.dart`, `test/ui/guru/` | baru | model, repository, ViewModel, dan tiap halaman |
| `test/ui/kabar_test.dart`, `staf_test.dart`, `test/routing/rute_test.dart`, `testing/data_contoh.dart`, `pembuka_palsu.dart` | ubah | pil Kabar, navbar Kepala Sekolah, penjaga `/guru`, data contoh |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | pola tab Guru |

Tanpa paket dan izin Android baru, dan tanpa perubahan API.

## 2026-12-28: Fase 8, tab Kelas untuk guru

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/kelas.dart` | baru | murid kelas, absensi satu tanggal (tersimpan dan isian), rekap bulanan |
| `lib/data/repositories/kelas_repository.dart` | baru | murid, absensi, simpan semua murid aktif, rekap |
| `lib/ui/kelas/` | baru | halaman Kelas, isian absensi, rekap, data murid dengan telepon dan WhatsApp, peringatan belum disimpan |
| `lib/ui/menu/menu_utama.dart`, `lib/routing/` | ubah | tab kedua per peran, `/kelas` khusus guru, tombol kembali bertanya kalau ada isian |
| `lib/ui/staf/beranda_guru_screen.dart` | ubah | baris kelas bisa diketuk dan menyebut absensi hari ini sudah atau belum dicatat |
| `lib/ui/sesi/tombol_keluar.dart` | ubah | keluar bertanya kalau ada absensi yang belum disimpan |
| `lib/domain/models/data_anak.dart`, `lib/utils/format.dart` | ubah | kontak wali tanpa nomor dobel, `nomorWhatsApp`, `hariIniDiSekolah` |
| `lib/ui/core/pil_bagian.dart`, `tombol_pilih.dart`, `lib/ui/akun/rincian_anak.dart` | baru | dipisah dari Kabar, tombol anak, dan Data Anak supaya dipakai bersama |
| `lib/ui/core/kartu.dart`, `pemilih_bulan.dart`, `halaman.dart`, `lencana_status.dart`, `tema/tema.dart` | ubah | `KotakKosong`, `KepalaNama`, `PemilihTanggal`, `kepala` yang ikut bergulir, lencana absensi murid, tema `SegmentedButton`; bulan yang dipilih jadi simpul sendiri bagi pembaca layar |
| `lib/ui/kabar/kabar_screen.dart`, `lib/ui/beranda/pemilih_anak.dart`, `lib/ui/akun/akun_screen.dart`, `data_anak_screen.dart`, `lib/ui/staf/akun_staf_screen.dart`, `lib/ui/absensi/riwayat_absensi_screen.dart` | ubah | memakai komponen yang dipisah, tampilannya sama |
| `test/domain/kelas_test.dart`, `data_anak_test.dart`, `test/data/kelas_repository_test.dart`, `test/ui/kelas/` | baru | model, repository, ViewModel, dan tiap halaman |
| `test/ui/staf_test.dart`, `test/routing/rute_test.dart`, `test/utils/format_test.dart`, `testing/data_contoh.dart` | ubah | tab per peran, rute kelas, nomor WhatsApp, data contoh kelas |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | pola baru dan keputusan menu tiap peran |

Tanpa paket dan izin Android baru.

## 2026-12-28: Animasi saat mengisi dan mengirim

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/gerak.dart` | baru | `lamaGerak` dan `GantiHalus`, pergantian isi yang dipakai bersama |
| `lib/ui/core/form/form_view_model.dart` | ubah | `KeadaanForm.berhasil` dan `tandaiBerhasil()`, jeda centang 400 ms |
| `lib/ui/core/form/tombol_kirim.dart` | ubah | putaran, centang, ukuran tetap; menerima `keadaan`; menjaga dirinya tetap di layar saat pesan galat terbuka |
| `lib/ui/core/form/pesan_galat.dart` | ubah | terbuka dan tertutup halus, getar saat galat muncul |
| `lib/ui/masuk/tombol_google.dart` | ubah | putaran di tempat logo selama memeriksa |
| `lib/ui/core/form/pilihan_radio.dart`, `lib/ui/kabar/kabar_screen.dart` | ubah | getar saat memilih; geseran pil 300 jadi 250 ms |
| `lib/ui/core/halaman.dart` | ubah | isi muncul halus sesudah pemuatan pertama |
| `lib/ui/absensi/absen_screen.dart` | ubah | foto muncul halus; gulir ke tombol kirim pindah ke `TombolKirim`; selama lokasi dicari tombolnya abu-abu tanpa putaran, karena putarannya sudah ada di kotak lokasi |
| `lib/ui/absensi/kotak_lokasi.dart`, `kartu_absen.dart` | ubah | berganti halus; kartu di beranda menunggu halaman absen tertutup |
| `lib/ui/sesi/sesi_view_model.dart` | ubah | `saatDiterima` di `masuk`, `gantiPassword`, `simpanProfil`; token dan urutannya tidak berubah |
| `lib/ui/masuk/masuk_screen.dart` | ubah | sebab sesi berakhir hilang begitu pengguna mencoba masuk, tidak muncul lagi saat mengetik |
| `lib/ui/akun/form_profil.dart`, `tambah_anak_screen.dart`, `lib/ui/ganti_password/form_password.dart` | ubah | memakai centang; halaman yang sudah ditinggalkan tidak ditutup dua kali |
| `test/ui/core/gerak_test.dart`, `test/ui/core/form/tombol_kirim_test.dart`, `testing/gerak_uji.dart` | baru | tiap keadaan tombol dan pesan galat, animasi mati, pembaca layar, isi tidak berkedip |
| `test/ui/absensi_test.dart`, `kabar_test.dart`, `alur_masuk_test.dart` | ubah | urutan centang lalu kartu beranda, getar pil, pesan yang menutup bertahap |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md` | ubah | aturan Motion dan `GantiHalus` |

Tanpa paket dan izin Android baru.

## 2026-12-28: Fase 7, absensi guru dan Kepala Sekolah

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/absensi.dart` | baru | status hari ini, langkah absen sesuai jam server, jarak ke sekolah, riwayat per hari |
| `lib/data/repositories/absensi_repository.dart` | baru | status hari ini, absen, susulan, riwayat |
| `lib/data/services/lokasi_hp.dart` | baru | izin dan lokasi HP; menunggu bacaan yang cukup tepat, paling lama 20 detik |
| `lib/data/services/kamera_hp.dart` | baru | swafoto dan galeri, foto yang tertinggal saat app dimatikan Android, membuang foto |
| `lib/data/services/klien_api.dart` | ubah | `kirimFoto`, multipart dengan batas waktu kirim 45 detik |
| `lib/data/services/penyimpanan.dart` | ubah | `hapus`, dan catatan alur yang menunggu foto |
| `lib/ui/absensi/` | baru | kartu absen, alur absen, kotak lokasi, riwayat |
| `lib/ui/staf/beranda_staf.dart` | baru | kerangka beranda staf: absen paling atas, ringkasannya dimuat terpisah |
| `lib/ui/staf/beranda_guru_screen.dart`, `beranda_kepala_sekolah_screen.dart` | ubah | kelas dan "Perlu tindakan Anda" turun jadi bagian biasa |
| `lib/ui/menu/menu_utama.dart`, `lib/ui/sesi/sesi_view_model.dart` | ubah | alur yang terputus dilanjutkan; foto dibuang saat keluar |
| `lib/routing/` | ubah | halaman `/absen/...` khusus staf, tautan notifikasi absensi |
| `lib/ui/core/pemilih_bulan.dart`, `form/pilihan_radio.dart`, `KotakCatatan` di `kartu.dart` | baru | dipisah dari Kabar, Tambah Anak, dan Tagihan supaya dipakai bersama |
| `lib/ui/core/lencana_status.dart`, `lib/utils/format.dart` | ubah | lencana status absensi, `formatJam` |
| `android/app/src/main/AndroidManifest.xml`, `pubspec.yaml` | ubah | izin lokasi kasar dan presisi; paket `geolocator` dan `image_picker` |
| `test/domain/absensi_test.dart`, `test/data/absensi_repository_test.dart`, `test/data/services/lokasi_hp_test.dart`, `kamera_hp_test.dart`, `test/ui/absensi_test.dart` | baru | tiap keadaan langkah absen, lokasi, kamera, dan alurnya |
| `test/ui/staf_test.dart`, `test/ui/sesi/`, `test/routing/`, `testing/` | ubah | beranda staf yang baru, GPS dan kamera tiruan |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | pola absen dan statusnya |

Manifest gabungan sudah diperiksa: kedua paket tidak menambah izin lain.

## 2026-12-28: Ajakan ke web dibuang

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/staf/beranda_kepala_sekolah_screen.dart` | ubah | tombol "Kerjakan di Web" dibuang, tinggal jumlahnya |
| `lib/ui/kabar/kabar_screen.dart`, `lib/data/services/akun_google.dart` | ubah | kalimat yang menyuruh ke web dibuang |
| `test/ui/staf_test.dart` | ubah | beranda Kepala Sekolah tidak menyebut web |
| `DESIGN.md`, `DESIGN-LOG.md`, `docs/prd/aplikasi-mobile-v2-guru.md` | ubah | aturannya |

## 2026-12-28: Fase 6, guru dan Kepala Sekolah masuk ke app

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/masuk/masuk_screen.dart` | ubah | satu halaman masuk: NIS anak atau email, password, dan Google |
| `lib/ui/masuk/tombol_google.dart`, `assets/gambar/google.png` | baru | tombol dan logo dari pedoman merek Google |
| `lib/data/services/akun_google.dart` | baru | meminta ID token ke Google |
| `lib/ui/staf/`, `lib/domain/models/beranda_guru.dart`, `beranda_kepala_sekolah.dart` | baru | beranda guru, beranda Kepala Sekolah, dan halaman akunnya |
| `lib/ui/beranda/bagian_kabar.dart`, `lib/ui/akun/baris_versi.dart` | baru | dipisah dari halaman wali supaya dipakai semua peran |
| `lib/domain/models/pengguna.dart`, `lib/data/repositories/auth_repository.dart`, `beranda_repository.dart`, `lib/ui/sesi/` | ubah | sesi wali dan staf, `SudahMasuk` jadi `WaliMasuk`, login staf |
| `lib/routing/rute.dart`, `lib/ui/menu/menu_utama.dart` | ubah | menu tanpa Tagihan untuk staf, tautan notifikasi `/mudarris` |
| `lib/domain/models/pengumuman.dart`, `lib/ui/kabar/`, `lib/ui/notifikasi/` | ubah | pengumuman draf, teks kosong untuk staf, push belum untuk staf |
| `lib/ui/core/kerangka_lembar.dart` | ubah | tinggi keterangan dihitung benar supaya tidak meluber di layar pendek |
| `lib/config/konfigurasi.dart`, `pubspec.yaml` | ubah | client ID Google, paket `google_sign_in` |
| `android/app/src/main/AndroidManifest.xml` | ubah | izin sidik jari bawaan paket Google dibuang |
| `test/ui/staf_test.dart`, `test/data/services/akun_google_test.dart` | baru | login dan halaman staf, pesan galat Google |
| `test/routing/rute_test.dart`, `test/ui/letak_masuk_test.dart`, `test/ui/alur_masuk_test.dart`, `testing/` | ubah | rute staf, letak tombol Google, jenis keyboard isian NIS, akun Google tiruan |

## 2026-12-28: Rencana app guru

| File | Jenis | Ringkasan |
|---|---|---|
| `docs/prd/aplikasi-mobile-v2-guru.md` | baru | cakupan, fase 6 sampai 9, dan keputusan yang menunggu Key |
| `docs/google.md` | baru | langkah mendaftarkan app Android untuk login Google |
| `docs/prd/aplikasi-mobile-v1.md`, `AGENTS.md` | ubah | menunjuk ke rencana baru |

## 2026-12-28: Halaman Versi Aplikasi dan tombol update, versi 1.0.2

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/akun/versi_screen.dart`, `versi_view_model.dart` | baru | halaman Versi Aplikasi: versi terpasang, pemeriksaan versi baru, unduhan, dan tombol update |
| `lib/ui/core/titik_penanda.dart` | baru | titik merah di tab Akun dan di baris Versi Aplikasi saat ada update |
| `lib/ui/core/baris.dart` | ubah | `BarisTautan` bisa diberi `penanda` |
| `lib/routing/rute.dart`, `router.dart` | ubah | `/akun/versi` |
| `lib/data/repositories/pembaruan_repository.dart`, `lib/domain/models/versi_app.dart` | baru | membaca `versi.json` dan mengunduh APK dari situs |
| `lib/data/services/klien_api.dart` | ubah | `unduhKeFile`, langsung ke file dan tanpa token |
| `lib/data/services/pembuka_berkas.dart` | ubah | `pasang`, membuka layar pembaruan Android setelah APK diperiksa |
| `android/app/src/main/kotlin/.../MainActivity.kt` | ubah | memeriksa nama paket dan tanda tangan APK |
| `android/app/src/main/AndroidManifest.xml` | ubah | izin `REQUEST_INSTALL_PACKAGES`, disetujui Key |
| `lib/ui/akun/akun_screen.dart`, `lib/ui/menu/menu_utama.dart` | ubah | baris Versi Aplikasi, dan versi diperiksa saat app dibuka serta dibuka kembali |
| `scripts/build-rilis.sh` | ubah | menyiapkan `build/rilis/tk-ta8.apk` dan `versi.json` |
| `pubspec.yaml` | ubah | versi 1.0.2+3 |
| `test/data/pembaruan_repository_test.dart`, `test/ui/versi_test.dart` | baru | 15 test |
| `test/data/pembuka_berkas_test.dart`, `testing/aplikasi_uji.dart`, `testing/pembuka_palsu.dart` | ubah | APK yang ditolak dibuang, versi terpasang tiruan |
| `docs/decisions/0004-update-app-lewat-github-releases.md` | baru | alasan memakai GitHub Releases dan izin pasang |
| `docs/rilis.md`, `docs/ARCHITECTURE.md`, `docs/prd/aplikasi-mobile-v1.md`, `DESIGN.md`, `DESIGN-LOG.md` | ubah | cara menerbitkan, alur update, status, pola tombol |

## 2026-12-25: Nama pendek di bawah ikon, versi 1.0.1

| File | Jenis | Ringkasan |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | ubah | nama di layar HP "TK TA 8" |
| `pubspec.yaml` | ubah | versi 1.0.1+2 |
| `DESIGN.md`, `docs/rilis.md`, `docs/prd/aplikasi-mobile-v1.md` | ubah | aturan nama di bawah ikon, file yang boleh dibagikan, status |

## 2026-12-25: Fase 5, ikon dan persiapan rilis

| File | Jenis | Ringkasan |
|---|---|---|
| `android/app/src/main/res/mipmap-*` | baru dan ubah | ikon app dari logo sekolah |
| `android/app/build.gradle.kts` | ubah | tanda tangan dari `key.properties`, tidak pernah memakai kunci debug untuk rilis |
| `scripts/buat-kunci-rilis.sh`, `scripts/build-rilis.sh` | baru | membuat kunci sekali, dan membuat APK untuk wali |
| `docs/rilis.md` | baru | langkah rilis dan uji coba |
| `AGENTS.md`, `DESIGN.md`, `docs/prd/aplikasi-mobile-v1.md` | ubah | perintah rilis, aturan ikon, status |

## 2026-12-25: Fase 4, push di sisi app

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/data/services/push_hp.dart` | baru | pembungkus Firebase Cloud Messaging |
| `lib/ui/notifikasi/push_view_model.dart`, `tawaran_push.dart` | baru | izin, pendaftaran HP, dialog, dan kotak tawaran |
| `lib/ui/menu/menu_utama.dart` | ubah | menerima ketukan push dan menawarkan izin |
| `lib/ui/notifikasi/notifikasi_screen.dart` | ubah | kotak saat notifikasi HP belum menyala |
| `lib/ui/sesi/sesi_view_model.dart` | ubah | keluar melepas HP dari Firebase |
| `lib/data/repositories/notifikasi_repository.dart` | ubah | `PUT /wali/perangkat` |
| `lib/data/services/penyimpanan.dart` | ubah | mengingat bahwa izin sudah ditawarkan |
| `lib/ui/core/tema/tema.dart` | ubah | judul dialog memakai Gabarito |
| `android/` | ubah | plugin google-services, saluran `kabar`, ikon notifikasi, pendaftaran lewat FID |
| `pubspec.yaml`, `pubspec.lock` | ubah | `firebase_core`, `firebase_messaging` |
| `test/ui/push_test.dart`, `test/data/services/push_hp_test.dart`, `testing/push_palsu.dart` | baru | 13 test |
| `docs/decisions/0003-push-memakai-installation-id.md` | baru | alasan memakai FID |

## 2026-12-25: Persiapan Fase 4

| File | Jenis | Ringkasan |
|---|---|---|
| `docs/firebase.md` | baru | langkah membuat proyek Firebase |
| `.gitignore` | ubah | `google-services.json` tidak ikut repo |
| `docs/prd/aplikasi-mobile-v1.md` | ubah | rancangan push dan status |

## 2026-12-25: Revisi letak dan jarak kotak

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/halaman.dart` | ubah | kartu utama di bawah blok hijau |
| `lib/ui/core/kartu.dart` | ubah | `Grup` berjarak 12, `Grup.menyatu` untuk rincian dan menu |
| `lib/ui/kabar/baris_pengumuman.dart` | ubah | judul lebih besar dan penanda "Lihat Detail" |
| `lib/ui/beranda/`, `tagihan/`, `akun/`, `notifikasi/` | ubah | jarak antarbagian 24 |
| `test/ui/kabar_test.dart` | ubah | letak kartu utama, jarak kotak, dan "Lihat Detail" |

## 2026-12-25: Fase 3, kabar, notifikasi, dan akun

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/` | baru dan ubah | `kegiatan`, `agenda` (dipindah dari `beranda`), `pengumuman`, `notifikasi`, `data_anak`; `pengguna` memuat alamat, pekerjaan, NIK |
| `lib/data/repositories/` | baru | `kabar`, `notifikasi`, `anak` |
| `lib/data/services/klien_api.dart` | ubah | daftar yang dipaginasi, unduh alamat bertanda tangan tanpa token |
| `lib/data/services/gudang_foto.dart`, `pembuka_tautan.dart` | baru | foto tersimpan di HP sampai keluar; membuka browser |
| `lib/utils/html_sederhana.dart` | baru | membaca isi pengumuman |
| `lib/utils/format.dart` | ubah | waktu notifikasi dan ukuran berkas |
| `lib/ui/kabar/` | baru | tab Kabar, detail kegiatan, foto selayar penuh, detail pengumuman, agenda per bulan |
| `lib/ui/notifikasi/` | baru | daftar notifikasi, lonceng, angka belum dibaca |
| `lib/ui/akun/` | baru dan ubah | profil, ganti password, data anak, tambah anak |
| `lib/ui/ganti_password/`, `lib/ui/lengkapi_profil/` | ubah | formnya dipisah supaya dipakai ulang di Akun |
| `lib/ui/beranda/` | ubah | notifikasi belum dibaca, kegiatan terbaru, pengumuman |
| `lib/ui/core/baris.dart`, `buka_pdf.dart`, `daftar_bertahap.dart`, `foto_sekolah.dart` | baru | komponen bersama |
| `lib/ui/core/halaman.dart`, `tema/tema.dart` | ubah | `bawah` di blok hijau, pesan melayang, warna garis |
| `lib/routing/`, `lib/ui/menu/` | ubah | tab Kabar, rute baru, `ruteDariWeb` |
| `lib/config/konfigurasi.dart` | ubah | `WEB_URL` |
| `test/`, `testing/` | baru dan ubah | test semua yang di atas |

Paket baru: `url_launcher`.

## 2026-12-25: Tombol anak dan font

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/beranda/pemilih_anak.dart` | ubah | satu tombol dengan menu turun |
| `lib/ui/core/halaman.dart` | ubah | `sapaan` dan `aksi` di blok hijau; `kepala` dihapus |
| `assets/font/` | baru dan hapus | Gabarito dan Atkinson Hyperlegible Next beserta lisensi OFL, dari `google/fonts`; Baloo 2 dan Andika dihapus |
| `lib/ui/core/tema/tema.dart` | ubah | Gabarito untuk semua teks, `hurufKode`, bentuk menu |
| `lib/ui/masuk/`, `lib/ui/core/form/kolom_password.dart`, `lib/ui/tagihan/detail_tagihan_screen.dart` | ubah | NIS, password, dan nomor tagihan memakai `hurufKode` |
| `lib/utils/format.dart` | ubah | "Rp" tidak bisa terpisah baris dari angkanya |

## 2026-12-25: Penyegaran tampilan Fase 2

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/ui/core/kartu.dart` | ubah | `KartuUtama`, `Grup`, dan `Bulatan` menggantikan `Kartu` |
| `lib/ui/core/halaman.dart` | ubah | `GulirHalaman`: kartu utama menumpang di tepi blok hijau; memuat dan galat menempati tempat yang sama |
| `lib/ui/core/petak_tanggal.dart` | baru | tanggal untuk agenda dan riwayat |
| `lib/ui/core/lencana_status.dart` | ubah | `IkonStatus`, warna status di satu tempat |
| `lib/ui/core/tema/` | ubah | nominal 36, sudut lebih bulat, `latarMenu`, menu bawah hijau penuh |
| `lib/ui/beranda/` | ubah | anak dipilih sekali ketuk; satu tombol ke tagihan; info sekolah dan agenda dengan ikon dan petak tanggal |
| `lib/ui/tagihan/ringkasan_tagihan.dart` | baru | kartu utama tagihan, bilah cicilan, cara bayar; menggantikan `sisa_tagihan.dart` |
| `lib/ui/tagihan/baris_pembayaran.dart` | baru | menggantikan `kartu_pembayaran.dart`; riwayat dikelompokkan per bulan |
| `lib/ui/akun/`, `lib/ui/sesi/tombol_keluar.dart` | ubah | daftar anak; Keluar bertanya dulu |
| `lib/utils/format.dart` | ubah | nama hari dan singkatan bulan |
| `android/app/src/main/res/` | baru dan ubah | layar peluncuran hijau dengan logo sekolah |

## 2026-12-25: Fase 2, beranda dan tagihan

| File | Jenis | Ringkasan |
|---|---|---|
| `lib/domain/models/tagihan.dart`, `beranda.dart` | baru | tagihan, pembayaran, agenda, info sekolah; status yang belum dikenal app tidak membuat galat |
| `lib/data/repositories/tagihan_repository.dart`, `beranda_repository.dart` | baru | daftar, detail, riwayat, kwitansi, dan beranda per anak |
| `lib/data/services/pembuka_berkas.dart` | baru | menyimpan dan membuka PDF, dibersihkan saat keluar |
| `lib/data/services/klien_api.dart`, `galat_api.dart` | ubah | mengunduh berkas; galat yang tiba sebagai byte tetap terbaca |
| `lib/utils/format.dart` | baru | rupiah, tanggal, dan bulan dalam WIB |
| `lib/ui/core/halaman.dart`, `kartu.dart`, `lencana_status.dart` | baru | kerangka halaman di dalam menu dan komponennya |
| `lib/ui/menu/`, `lib/ui/tagihan/`, `lib/ui/akun/` | baru | menu bawah, daftar dan detail tagihan, riwayat pembayaran, akun |
| `lib/ui/beranda/` | ubah | beranda sungguhan menggantikan yang sementara |
| `lib/ui/sesi/sesi_view_model.dart` | ubah | keluar juga menghapus berkas kwitansi |
| `lib/ui/core/kerangka_lembar.dart` | ubah | `lembarPenuh` dihapus |
| `lib/ui/core/tema/` | ubah | menu bawah, tombol bergaris, warna status |
| `lib/routing/` | ubah | tab, detail tagihan, riwayat |
| `android/app/src/main/AndroidManifest.xml` | ubah | empat izin media dari `open_filex` dibuang |
| `test/`, `testing/` | baru dan ubah | test model, format, repository, berkas, dan semua halaman baru |

Paket baru: `open_filex`, `path_provider`.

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
