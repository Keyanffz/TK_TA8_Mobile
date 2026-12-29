---
name: TK_TA8_Mobile
description: Hijau logo sekolah yang berani, hangat seperti buku cerita, tetap jelas untuk urusan uang orang tua
---

# DESIGN: TK_TA8_Mobile

Sumber kebenaran: `lib/ui/core/tema/` dan `lib/ui/core/`.
Terakhir diverifikasi: 2026-12-28. Riwayat perubahan pola: DESIGN-LOG.md.

## Overview

Warna sama dengan web (`TK_TA8_FE`), tetapi polos dan dengan font sendiri: tanpa ornamen hias dan tanpa sapaan keagamaan (keputusan Key 2026-12-25). Pengguna utama wali murid yang membuka app sebentar dari HP, sering dengan satu tangan. Tiap layar punya satu hal paling penting. Dial: ENERGY 2 / RHYTHM 2 / MOTION 2. Mode terang saja, kecuali bagian jam dan baterai yang mengikuti tema HP.

## Colors

Token di `lib/ui/core/tema/warna.dart`, nilainya mengikuti `globals.css` repo web.

- `hijau` #0D8905: warna utama dari logo, boleh untuk blok besar. Teks di atasnya putih (4,57:1).
- `hijauTua` #0A6E04: teks hijau kecil di latar terang.
- `garisIsian` #8F8875: tepi kolom isian, lebih gelap dari web supaya kontrasnya 3:1.
- `bintang` #FFF001: aksen dari bintang logo, hanya di atas hijau, dan hanya untuk teks 20 tebal ke atas (kontras 3,85:1). Belum dipakai di halaman mana pun.
- `latar` #FBF8F1 dan `teks` #1F2A24: dasar halaman sebelum beranda.
- `latarMenu` #F3EFE6 (`--secondary` web): dasar halaman di dalam menu, supaya kartu putih terbaca tanpa garis tepi.
- `bahaya` #B42318: terlambat dan galat isian. Nominal tetap berwarna `teks`; yang merah hanya keterangan terlambatnya.
- `menunggu` #8A5A00 di atas `menungguLembut` #FDF1D3: status yang masih berjalan dan info penting dari sekolah.
- `netralLembut` #EEEDE8: status yang sudah tidak berlaku, misalnya Dibatalkan.

## Typography

Gabarito untuk seluruh app: dibuat untuk platform belajar, ramah tanpa terlihat seperti font mainan. Atkinson Hyperlegible Next (`hurufKode`) hanya untuk isian NIS, password, dan nomor tagihan, karena 0 dan O serta l, I, dan 1 tidak bisa tertukar. Jangan memakainya untuk nominal dan tanggal: angka nolnya bergaris miring.

Berbeda dari web (Baloo 2 dan Andika) atas keputusan Key 2026-12-25.

Tujuh ukuran di `tema.dart`, semuanya tanpa jarak antarhuruf tambahan. Jangan menulis `fontSize` di halaman.

| Ukuran | Dipakai untuk |
|---|---|
| 36 | nominal di kartu utama, tidak di tempat lain |
| 28 | judul halaman sebelum beranda, judul isi pengumuman dan kegiatan, nomor versi |
| 22 | hanya judul di bar hijau, di semua halaman |
| 20 | judul bagian, judul kartu utama |
| 18 tebal | judul baris di semua daftar: kelas, murid, guru, tagihan, pengumuman, agenda, notifikasi, menu |
| 16 | semua kalimat dan keterangan di bawah judul |
| 14 | hanya label pendek: lencana, petak tanggal, waktu, menu bawah, dan keterangan di bawah isian |

 Nominal selalu lewat `formatRupiah`, supaya "Rp" tidak terpisah baris dari angkanya.

## Layout

- Jarak kelipatan 4: tepi layar 20, antar isian 16, sebelum tombol 20.
- Ukuran kotak dan jaraknya sama di semua halaman, lewat `Ukuran` di `lib/ui/core/tema/ukuran.dart` (permintaan Key 2026-12-28). Jangan menulis angkanya sendiri di halaman.

| Ukuran | Nilai |
|---|---|
| sudut kotak | 16 |
| tinggi minimal satu baris | 76 |
| isi ke tepi kiri dan kanan kotak | 18, juga di `KartuUtama`, supaya tulisannya sejajar |
| antarkotak dalam satu daftar | 10 |
| judul bagian, kalimat, atau tombol ke daftarnya | 12 |
| antarbagian, dan dari bar hijau ke isi | 20 |
| tinggi bar hijau, tanpa bagian jam | 72 |
| tepi kiri layar ke judul di bar | 70 |
| tombol yang terlihat di bar (anak, kelas, lonceng) | 44, area sentuhnya 48 |

- Satu kotak per baris untuk yang berdiri sendiri atau bisa ditekan: kelas, murid, guru, menu, tindakan (pilihan Key 2026-12-28, gambar B). Jangan menyatukannya lagi jadi satu kotak bergaris.
- Rincian satu benda (label dan nilai, jumlah tiap status) satu kotak tanpa garis, dipisahkan jarak 16. Yang bisa ditekan tidak ikut di dalamnya.
- Halaman sebelum beranda memakai `KerangkaLembar`: lembar krem setinggi isinya menempel di bawah layar, blok hijau mengisi sisanya. Jangan menyisakan ruang krem kosong di bawah tombol.
- Saat keyboard muncul, lembar naik tepat di atasnya dan logo mengecil. Kalau layar tidak cukup, yang terpotong logonya, bukan isiannya.
- Pembuka dan masuk memakai `denganMerek`: logo, nama sekolah, dan judul satu kelompok di tengah blok hijau. Halaman langkah berjudul rata kiri tepat di atas lembar.
- Satu halaman masuk untuk semua orang: NIS anak atau email, password, tombol Masuk, lalu tombol Google. Jangan menanyakan peran; akunnya yang menentukan (permintaan Key 2026-12-28). Tombol Google hilang selama keyboard terbuka, supaya Masuk tetap tepat di atasnya.
- Bagian jam dan baterai mengikuti tema HP, bukan warna app: putih dengan ikon gelap, atau hitam dengan ikon putih saat HP memakai mode gelap (permintaan Key 2026-12-28). Blok hijau mulai tepat di bawahnya. `BilahStatus` yang menggambarnya, di `Halaman` dan `KerangkaLembar`. Foto selayar penuh tetap hitam.
- Halaman di dalam menu memakai `Halaman`: judul di bar hijau yang diam, isi bergulir di bawahnya. Semua kartu berada di bawah bar dan tidak menumpang di tepinya (permintaan Key 2026-12-25). Kartu terpenting (`KartuUtama`) paling atas, satu per halaman.
- Tinggi bar dan letak judulnya sama persis di semua halaman semua peran, supaya tidak melompat saat pindah halaman (permintaan Key 2026-12-28). Isi bar hanya logo atau tombol kembali, judul, dan `aksi`. Jangan menaruh apa pun yang menambah tingginya. `test/ui/core/bar_halaman_test.dart` membuka setiap alamat halaman dan gagal kalau ada yang berbeda.
- Logo 40 di kiri bar halaman utama tab mengisi tempat tombol kembali di halaman turunan. Tanpa itu judulnya bergeser ke samping saat tombol kembali muncul.
- Judul tab sama dengan nama tabnya, kecuali tab Kelas untuk guru dengan satu kelas, yang memakai nama kelasnya. Sapaan ada di baris pertama isi Beranda (`Sapaan`), sehingga nama yang panjang tetap utuh.
- Judul paling banyak dua baris. Yang lebih panjang otomatis jadi 16, tiga baris, dengan tinggi bar yang sama.
- Huruf di bar membesar paling banyak 1,34 kali, sama dengan `AppBar` bawaan Flutter, dan tinggi bar ikut naik sampai sekitar 87 di semua halaman. Isi halamannya tetap mengikuti ukuran huruf HP sepenuhnya.
- Menu bawah berbeda tiap peran, paling banyak empat tab. Tab kedua berisi yang diurus peran itu (Tagihan untuk wali, Kelas untuk guru, Guru untuk Kepala Sekolah), tiga lainnya tetap di tempatnya.
- Pojok kanan atas milik tombol anak (`aksi`), tetap di tempat saat halaman digulir dan selalu di samping judul. Tombolnya hanya berisi huruf awal, nama, dan panah, supaya barnya lega dan tagihan di bawahnya yang paling menonjol (pilihan Key 2026-12-29, gambar A). Kelas anak ada di menunya dan di halaman Akun. Kalau layarnya sempit atau huruf HP dibesarkan, huruf awal namanya disembunyikan supaya namanya muat. Nama yang tetap tidak muat terpotong di tombol dan utuh di menunya.
- Bagian yang sejajar (Kegiatan, Pengumuman, Agenda; Absensi, Murid, Rekap; Absensi, Rekap) dipilih lewat `PilBagian` tepat di bawah bar hijau, di parameter `bawah`: jalur putih dengan pil hijau di bagian yang terbuka, dan tidak ikut bergulir. Yang paling sering dipakai paling kiri. Lebar pil mengikuti tulisannya, supaya semuanya terbaca utuh di layar 320 dp.
- Halaman yang hanya berisi daftar tidak memakai kartu utama.
- Daftar orang untuk guru dan Kepala Sekolah memakai `BarisTautan.orang`, dengan huruf awal nama dan status di bawah nama. Sebagian guru sudah sepuh, jadi barisnya jangan dikecilkan demi memuat lebih banyak (permintaan Key 2026-12-28).
- Halaman jangan menyisakan layar kosong (permintaan Key 2026-12-28). Isi dengan yang membantu pekerjaan di halaman itu, misalnya kebiasaan absen bulan itu dan tombol menghubungi gurunya, bukan hiasan. Kalau memang tidak ada datanya, pakai `KotakKosong.sehalaman` dengan langkah berikutnya.
- Hal yang jarang dibuka punya baris sendiri di menu Akun dan halamannya sendiri, bukan kotak tambahan di bawah menu (permintaan Key 2026-12-28).
- Kotak yang isinya terpotong (pengumuman) diberi penanda "Lihat Detail", dan seluruh kotaknya bisa dipencet.
- Beranda guru dan Kepala Sekolah: kartu utamanya absen hari ini, dengan satu tombol sesuai jamnya. Yang jarang dipakai (Izin atau Sakit, Pulang Lebih Awal) jadi `TextButton` di bawahnya. Tepat di bawah kartunya hal harian peran itu: kelas yang absensinya belum dicatat, atau berapa guru belum absen. Riwayat absensinya sendiri ada di Akun.
- Jumlah yang tidak bisa ditindaklanjuti dari app disebut apa adanya ("Belum selesai"), tanpa kata yang menyuruh. Jumlah yang jarang berubah di paling bawah.
- Alur absen satu halaman tanpa nomor langkah. Yang tidak butuh isian langsung membuka kamera, jadi sisanya tinggal Kirim. Swafotonya besar, mengisi layar, supaya wajahnya bisa diperiksa sebelum dikirim. Tombol Kirim baru ada setelah ada foto.
- Daftar yang diisi sekaligus (absensi murid): satu kotak per murid, pilihannya terbuka di dalam kotak itu sendiri, satu saja pada satu waktu. Tombol simpannya menetap di bawah daftar bersama ringkasannya, hanya ada selama ada yang perlu disimpan, dan menepi selama papan ketik terbuka.
- Daftar yang dipantau (absensi guru): satu kalimat besar tentang yang paling mendesak ("3 guru belum absen"), jumlah status lain di bawahnya, lalu barisnya dengan yang perlu perhatian paling atas. Kalimat yang sama jadi judul baris Beranda yang membukanya.
- Yang bisa dilakukan untuk satu orang ditaruh di halaman detailnya, satu kotak per tindakan, sesudah foto dan rinciannya. Yang tidak bisa dilakukan tidak ditampilkan. Dua tindakan yang namanya mirip diberi keterangan bedanya di barisnya.
- Formulir panjang dibagi per bagian, satu bagian per layar, dan tiap bagian disimpan sendiri supaya bisa dilanjutkan kapan saja. Yang sudah terisi tidak ditanyakan lagi, dan bagian yang lengkap dilewati. "Bagian 2 dari 6" dan bilahnya tepat di bawah bar hijau, lewat `bawah`, supaya tetap terlihat saat digulir.
- Tombol utamanya "Simpan dan Lanjut", dan "Simpan" di bagian terakhir. Di bawahnya "Isi Nanti", atau "Isi Sisanya Nanti" kalau sebagian sudah diisi: yang sudah diisi disimpan, yang wajib menyusul. Bagian yang semuanya boleh kosong memakai "Lewati".
- Formulir yang membuat atau mengubah satu benda (kegiatan) menutupi menu bawah, jadi keluarnya hanya lewat tombol kembali, dan papan ketik serta fotonya dapat tempat lebih. Yang sudah pasti tidak ditanyakan: kelas yang cuma satu ditulis sebagai kalimat.
- Foto di formulir: petak tiga kolom dengan tombol hapus di pojoknya, urutannya sama dengan yang dilihat wali. Tombol "Ambil Foto" dan "Pilih dari Galeri" di bawahnya, dan diganti keterangan saat batasnya tercapai.
- Kiriman yang bisa lama (beberapa foto) menyebut kemajuannya di tombol: "Mengirim foto 36%", lalu "Menyimpan...". Isiannya terkunci selama itu.
- Yang mencatat sesuatu bisa mengurusnya dari halaman detailnya, lewat tombol teks "Ubah" dan "Hapus" di bawah isinya, sebelum fotonya. Orang lain tidak melihat tombolnya.
- Tombol untuk menambah ada di atas daftarnya dan ikut bergulir. Tetap tampil selama datanya dimuat, supaya daftarnya tidak melompat turun.
- Isian wajib tidak diberi tanda; yang boleh kosong berlabel "(opsional)". Kalau satu bagian semuanya opsional, cukup satu kalimat di atasnya.
- Isian yang bergantung pada jawaban lain muncul tepat di bawahnya, tidak ditampilkan dulu dalam keadaan mati.
- Akibat yang tidak bisa dibatalkan disebut di form tepat di atas tombol kirim, hanya saat pilihan itu dipilih. Tanpa dialog tambahan. Dialog hanya untuk tindakan yang tidak punya form, misalnya mencabut akses.
- Nilai bawaan harus terbaca beda dari yang tersimpan: "Hadir" bawaan berupa teks redup, yang sudah dicatat berlencana hijau.
- Pemilih bulan dan tanggal menetap di atas daftar. Kalau tempatnya kurang dari 360 dp, ikut bergulir lewat `kepala`.
- Kalau pesan galat mendorong tombol kirim ke luar layar, halaman ikut bergulir supaya tombolnya tetap terlihat. `TombolKirim` yang mengurusnya, di semua form.
- Tautan dari Beranda selalu membuka bagian yang dimaksud, bukan bagian yang terakhir dibuka. Lewat menu bawah, bagian terakhir dipertahankan.
- Tombol hijau penuh hanya untuk tindakan utama halaman. Tombol yang berulang per baris (Kwitansi, WhatsApp) memakai `FilledButton.tonal`.
- Tombol teks yang rata kiri dengan teks atau isian di atasnya memakai `tombolTeksRata`. Kartu yang diakhiri tombol teks memakai `diakhiriTombolTeks`.
- Tagihan tunggal lengkap di kartu utama dan tidak diulang di daftar. Di beranda, beberapa tagihan cukup jumlahnya, supaya info dari sekolah tidak terdorong ke luar layar.
- Keadaan memuat dan galat menempati kartu utama, supaya halaman tidak melompat saat datanya datang.
- Teks dan tombol yang sebaris memakai `Wrap`, supaya tombolnya turun saat huruf HP dibesarkan. Judul yang panjangnya berubah-ubah ditaruh di baris sendiri di atasnya.
- Identitas sekolah cukup dari logo, hijau, dan Gabarito.
- Ikon app: logo utuh di atas `hijau`, tidak dipotong dan tidak diubah warnanya (`mipmap-anydpi-v26/ic_launcher.xml`). Nama di bawahnya "TK TA 8"; di tempat lain selalu nama lengkap.
- Galat form tampil tepat di atas tombol kirim, karena bagian atas form bisa di luar layar.
- Galat satu isian hilang begitu isiannya dibetulkan, dan pesan penolakan hilang begitu sebabnya diperiksa lagi. Layar tidak boleh memuat keadaan lama dan baru yang bertentangan.
- Halaman harus tetap bisa digulir saat huruf HP dibesarkan dua kali.

## Shapes

Makin penting makin bulat: kartu utama dan lembar 24; semua kotak lain, foto, tombol, dan isian 16; petak tanggal 14, lencana 8. Hanya tombol anak yang bulat penuh; menunya 20.

## Elevation & Depth

`KartuUtama` berbayangan tipis supaya terbaca lebih dulu, dan menu turun karena melayang di atas isi. Kartu lain rata, dipisahkan warna latar.

## Motion

- Pindah halaman sebelum beranda tanpa animasi, supaya blok hijau dan logo tampak diam.
- Bilah cicilan terisi sekali saat tampil, supaya wali melihat pembayarannya sudah masuk. Satu-satunya yang lebih lama (600 ms), karena yang dibaca adalah geraknya.
- Animasi hanya untuk menjawab yang baru dilakukan pengguna atau menunjukkan yang baru berubah. Lamanya `lamaGerak` (200 ms), sekali jalan, tanpa pantulan, dan tidak ada yang masuk berurutan. Yang berputar hanya proses yang benar-benar berjalan.
- Isi yang berganti di tempatnya memakai `GantiHalus`: yang lama memudar keluar, yang baru masuk, tingginya menyusul. Yang datanya sama tidak berkedip.
- Tombol kirim: putaran dan teks selama mengirim, lalu centang 400 ms sebelum halamannya tertutup. Ukurannya tidak berubah dan tetap hijau, karena sedang bekerja, bukan mati. Tombol Google berputar di tempat logonya, tanpa centang.
- Pesan galat terbuka dan tertutup halus, dengan satu getar (`mediumImpact`) saat muncul.
- Kartu absen di beranda berganti sesudah halaman absen selesai tertutup, supaya perubahannya terlihat.
- Isi halaman muncul halus sekali sesudah pemuatan pertama, bukan setiap dimuat ulang.
- Getar pendek (`selectionClick`) saat memilih: anak, kelas, radio, status murid, dan pil.
- `AnimatedSize` tidak boleh dipakai saat animasi HP mati, bukan diberi durasi nol: layoutnya jadi galat. `GantiHalus` sudah mengurusnya.
- Semuanya mati kalau HP mengurangi animasi, termasuk putaran di tombol dan jeda centang. Getar tetap, karena punya pengaturannya sendiri di HP.

## Voice & Content

- Bahasa Indonesia yang resmi dan baku, menyapa "Anda", kalimat pendek (permintaan Key 2026-12-28). Mudah dipahami orang tua dan guru yang sepuh, bukan bahasa surat dinas.

| Jangan | Gunakan |
|---|---|
| kalau | jika |
| pakai, memakai, dipakai | gunakan, menggunakan, digunakan |
| bisa, tidak bisa | dapat, tidak dapat; "mungkin" untuk dugaan |
| supaya | agar |
| lewat (cara) | melalui |
| lewat (waktu) | setelah, melewati |
| dulu | terlebih dahulu |
| tadi | sebelumnya |
| jadi (kata sambung) | sehingga, atau pecah jadi dua kalimat |
| punya | memiliki |
| Halo, | Selamat datang, |

- Tetap apa adanya: "HP", "update", "Coba Lagi", nama menu, istilah di glosarium, dan kalimat dari backend. `test/bahasa_formal_test.dart` gagal kalau ada kata yang tidak formal di teks app.
- Galat menyebut sebab dan langkahnya. Pesan dari backend ditampilkan apa adanya.
- Info dari sekolah, alasan pembatalan, dan nama tagihan ditampilkan persis seperti ditulis sekolah.
- Label tombol berupa tindakan dengan huruf besar tiap kata: "Coba Lagi".
- Jangan menyuruh pengguna pindah ke web, baik lewat tombol maupun kalimat (permintaan Key 2026-12-28). Yang belum bisa dikerjakan di app tidak ditawarkan; tampilkan datanya saja. `test/ajakan_ke_web_test.dart` gagal kalau ada tulisan yang menyebut web.
- Perubahan yang belum disimpan dan akan hilang ditanyakan dulu lewat `tanyaBuang`: "Buang perubahan absensi?", dengan pilihan Kembali dan Buang. Selama belum disimpan, tab-nya diberi `TitikPenanda`.
- Versi baru app disebut "update" (permintaan Key 2026-12-28), kata yang sama dengan Play Store.
- Izin Android diminta setelah app menjelaskan gunanya, dan selalu bisa ditunda. Untuk lokasi, penjelasannya tertulis di halaman absen di belakang pertanyaan Android, supaya tidak ada langkah tambahan. Yang ditunda tidak ditanyakan lagi, cukup ditawarkan di halaman terkait.
- Halangan dari HP (lokasi mati, izin ditolak) menyebut sebabnya dan punya satu tombol yang membukanya. Sesudah dibereskan, app melanjutkan sendiri.
- Yang sudah disebut pesan backend tidak diulang di kotak lain di halaman yang sama.
- Status di lencana memakai huruf besar tiap kata: "Belum Dicatat", "Tidak Hadir".

## Components

| Nama | Path | Dipakai untuk | Jangan dipakai untuk |
|---|---|---|---|
| `KerangkaLembar` | `lib/ui/core/kerangka_lembar.dart` | halaman tanpa menu: pembuka, masuk, ganti password, lengkapi profil | halaman di dalam menu utama |
| `KolomTeks` | `lib/ui/core/form/kolom_teks.dart` | semua isian teks, pengganti `TextFormField`: galatnya hilang begitu dibetulkan | password (pakai `KolomPassword`) |
| `KolomPassword` | `lib/ui/core/form/kolom_password.dart` | semua isian password, dengan tombol tampilkan | isian lain (pakai `KolomTeks`) |
| `TombolKirim` | `lib/ui/core/form/tombol_kirim.dart` | mengirim form: putaran, centang, dan hitung mundur setelah 429 dari `KeadaanForm` | tombol yang tidak memanggil backend |
| `GantiHalus` | `lib/ui/core/gerak.dart` | isi yang berganti di tempatnya: status, keterangan, memuat ke isi | animasi masuk tiap kartu; di `KerangkaLembar` tanpa `tinggiTetap` |
| `TombolGoogle` | `lib/ui/masuk/tombol_google.dart` | halaman masuk | tombol lain |
| `PesanGalat` | `lib/ui/core/form/pesan_galat.dart` | galat form dan sebab sesi berakhir | galat satu isian (pakai `forceErrorText`) |
| `Halaman` | `lib/ui/core/halaman.dart` | semua halaman di dalam menu bawah | halaman sebelum beranda (pakai `KerangkaLembar`) |
| `BarHalaman` | `lib/ui/core/halaman.dart` | bar hijau di `Halaman`; satu-satunya tempat mengatur tinggi dan letak judul | dipasang langsung di halaman |
| `IsiDariBackend` | `lib/ui/core/halaman.dart` | isi `Halaman` dari provider: memuat, galat, tarik untuk memuat ulang | data yang tidak berasal dari backend |
| `KartuUtama` | `lib/ui/core/kartu.dart` | hal terpenting di halaman, lewat `utama` | kartu kedua di halaman yang sama |
| `Grup` | `lib/ui/core/kartu.dart` | satu kotak per baris: kelas, murid, guru, tagihan, pengumuman, agenda, menu | rincian satu benda |
| `Grup.menyatu` | `lib/ui/core/kartu.dart` | rincian satu benda di satu kotak, boleh dengan `foto` di atasnya | baris yang bisa ditekan |
| `IsiKotak` | `lib/ui/core/kartu.dart` | isi satu kotak di `Grup` yang bukan `BarisTautan`: jarak ke tepi dan tinggi minimalnya | di dalam `Grup.menyatu`, `KartuUtama` |
| `JudulBagian` | `lib/ui/core/kartu.dart` | judul di atas satu daftar, dengan "Lihat Semua" kalau ada; jarak ke daftarnya sudah termasuk | judul di dalam kotak |
| `BilahStatus` | `lib/ui/core/bilah_status.dart` | latar jam dan baterai di kerangka halaman | halaman biasa (sudah ada di `Halaman` dan `KerangkaLembar`) |
| `BarisTautan` | `lib/ui/core/baris.dart` | baris di `Grup` yang membuka halaman lain, boleh dengan `lencana` status; `.orang` untuk daftar murid dan guru | di dalam `Grup.menyatu` |
| `BarisRincian`, `BarisJumlah` | `lib/ui/core/baris.dart` | baris di `Grup.menyatu`: label dan nilainya, atau label dan angka rata kanan | di dalam `Grup` |
| `FotoSekolah` | `lib/ui/core/foto_sekolah.dart` | foto kegiatan dan pengumuman, disimpan sementara di HP; wajib diberi nama untuk pembaca layar; `petak` untuk grid tiga kolom | gambar dari `assets/`, foto absensi (pakai `FotoAbsensi`) |
| `TombolBukaPdf` | `lib/ui/core/buka_pdf.dart` | kwitansi dan lampiran | tautan web |
| `TombolMuatLagi` | `lib/ui/core/daftar_bertahap.dart` | akhir daftar yang dipaginasi | memuat ulang (cukup ditarik) |
| `KotakCatatan` | `lib/ui/core/kartu.dart` | catatan berikon di dalam `KartuUtama`: cara bayar, lokasi | galat form (pakai `PesanGalat`) |
| `PilihanRadio` | `lib/ui/core/form/pilihan_radio.dart` | satu pilihan wajib, paling banyak empat dan pendek | pilihan yang banyak atau boleh dikosongkan (pakai `KolomPilihan`) |
| `KolomPilihan`, `KolomTanggal` | `lib/ui/core/form/kolom_ketuk.dart` | satu dari daftar panjang yang terbuka dari bawah layar, dan tanggal di dalam form; `tahunDulu: false` untuk selain tanggal lahir | tanggal di atas daftar (pakai `PemilihTanggal`) |
| `IsianAnak` | `lib/ui/akun/isian_anak.dart` | satu isian formulir data anak menurut nama field-nya di API | form lain |
| `PemilihBulan`, `PemilihTanggal` | `lib/ui/core/pemilih_bulan.dart` | daftar per bulan (agenda, riwayat, rekap) atau per tanggal sampai hari ini (absensi murid) | tanggal lahir (pakai `KolomTanggal`) |
| `HalamanBagian` | `lib/ui/core/pil_bagian.dart` | tab dengan beberapa bagian sejajar; bagian yang terbuka tercatat di alamat halaman | satu bagian saja (pakai `Halaman`), pilihan di dalam form (pakai `PilihanRadio`) |
| `RekapBulanan` | `lib/ui/core/rekap_bulanan.dart` | jumlah tiap status per orang dalam satu bulan | rincian per tanggal |
| `FotoAbsensi` | `lib/ui/guru/foto_absensi.dart` | swafoto dan lampiran orang lain, utuh dan hanya di memori | foto kegiatan (pakai `FotoSekolah`) |
| `bukaFotoPenuh` | `lib/ui/core/foto_penuh.dart` | memperbesar foto selayar penuh | - |
| `PratinjauFoto` | `lib/ui/core/pratinjau_foto.dart` | satu foto dari HP sebelum dikirim; `BingkaiFoto` tempatnya selama belum ada | foto dari backend, beberapa foto (pakai `IsianFoto`) |
| `IsianFoto` | `lib/ui/kabar/isian_foto.dart` | beberapa foto di formulir kegiatan, yang tersimpan dan yang baru | swafoto dan lampiran |
| `TombolPilih` | `lib/ui/core/tombol_pilih.dart` | yang sedang ditampilkan di pojok kanan atas: anak, kelas | pilihan di dalam isi halaman |
| `KepalaNama` | `lib/ui/core/kartu.dart` | orang yang punya halaman ini, di `KartuUtama` | baris daftar |
| `KotakKosong` | `lib/ui/core/kartu.dart` | satu kalimat pengganti daftar yang kosong atau terkunci; `.sehalaman` kalau itu satu-satunya isi halaman | galat memuat (pakai `TampilanGalat`) |
| `RingkasanBulan` | `lib/ui/absensi/ringkasan_bulan.dart` | jumlah tiap status absensi satu orang dalam sebulan: Akun staf, detail absensi guru | rekap banyak orang (pakai `RekapBulanan`) |
| `TombolHubungi` | `lib/ui/core/tombol_hubungi.dart` | WhatsApp dan telepon ke wali atau guru | tautan lain |
| `RincianAnak` | `lib/ui/akun/rincian_anak.dart` | data diri anak untuk wali dan gurunya | kontak wali |
| `SegmentedButton` | temanya di `tema.dart` | satu dari beberapa status pendek di dalam baris daftar; tegak saat huruf dibesarkan | pilihan wajib di form (pakai `PilihanRadio`) |
| `BerandaStaf`, `KartuAbsen`, `TautanSusulan` | `lib/ui/staf/beranda_staf.dart`, `lib/ui/absensi/kartu_absen.dart` | beranda guru dan Kepala Sekolah | beranda wali |
| `Bulatan` | `lib/ui/core/kartu.dart` | ikon atau huruf awal nama di kiri baris; yang `kecil` (34) di tombol anak | hiasan di judul bagian |
| `PetakTanggal` | `lib/ui/core/petak_tanggal.dart` | agenda dan riwayat, yang dicari berdasarkan tanggal | tanggal yang tahunnya tidak jelas dari sekitarnya |
| `LencanaStatus`, `IkonStatus` | `lib/ui/core/lencana_status.dart` | status tagihan, pembayaran, absensi guru, dan absensi murid dari backend; ikon wajib didampingi teks | hiasan, atau label yang bukan status |
| `KartuKegiatan` | `lib/ui/kabar/kartu_kegiatan.dart` | satu kegiatan dengan foto pertamanya | pengumuman (pakai `BarisPengumuman`) |
| `TitikPenanda` | `lib/ui/core/titik_penanda.dart` | satu hal yang menunggu pengguna: di ikon tab, di baris menu yang harus ditekan, dan di panah `TombolPilih` kalau halnya ada di pilihan yang sedang tidak tampil | jumlah (pakai `LencanaJumlah`), hiasan |
| `bagianKabar`, `BarisBelumDibaca` | `lib/ui/beranda/bagian_kabar.dart` | bagian bawah beranda semua peran: notifikasi, kegiatan, pengumuman, agenda | halaman selain beranda |
| `Sapaan` | `lib/ui/beranda/sapaan.dart` | baris pertama beranda semua peran, lewat `kepala` | halaman selain beranda |
| `Lonceng`, `LencanaJumlah` | `lib/ui/notifikasi/lonceng.dart` | jumlah notifikasi yang belum dibaca | angka lain |
| `tawarkanPush`, `KotakPushMati` | `lib/ui/notifikasi/tawaran_push.dart` | menawarkan izin notifikasi: dialog sekali setelah masuk, lalu kotak di halaman Notifikasi | izin lain |
| `RingkasanTagihan` | `lib/ui/tagihan/ringkasan_tagihan.dart` | kartu utama beranda dan tab Tagihan | detail satu tagihan (pakai `KepalaNominal`) |
| `PemilihAnak` | `lib/ui/beranda/pemilih_anak.dart` | halaman yang isinya per anak, lewat `aksi`; menunya hanya ada kalau anaknya lebih dari satu, dan menandai anak yang tagihannya terlambat | halaman yang berisi semua anak (riwayat pembayaran) |
| `TampilanGalat` | `lib/ui/core/tampilan_galat.dart` | data gagal dimuat, dengan tombol Coba Lagi | galat form |

## Do's and Don'ts

- Pakai komponen yang sudah ada sebelum membuat baru.
- Target sentuh minimal 48 dp.
- Tombol Google mengikuti pedoman mereknya: latar putih, logo berwarna asli, kalimat "Masuk dengan Google". Jangan diwarnai hijau atau diganti kalimatnya.
- Tanpa emoji, gradien, dan ikon di setiap judul.
- Tanpa bintang atau ornamen lain dari web, dan tanpa "Assalamu'alaikum". Sapaan cukup "Selamat datang, <nama>".
- Di dalam `KerangkaLembar` jangan memakai `ListTile`: tingginya salah dihitung saat teks membungkus, dan halaman jadi meluber.
- Jangan memakai `ColorScheme.fromSeed`: hijau logo ikut bergeser.

## Cara menambah halaman atau fitur baru

1. Buat `lib/ui/<fitur>/<fitur>_screen.dart` dan `<fitur>_view_model.dart`.
2. Ambil data lewat repository atau `KlienApi`, bukan `dio` langsung.
3. Di dalam menu, pakai `Halaman` dan `IsiDariBackend`; keadaan memuat, galat, dan muat ulang sudah termasuk. Isi kosong punya kalimatnya sendiri.
4. Form: `FormViewModel` untuk pengiriman, `periksaForm` untuk memeriksa isian dan menggulir ke yang salah. Di dalam aksi `kirim`, panggil `tandaiBerhasil()` tepat sebelum menutup halaman; jangan dipanggil kalau halamannya tetap terbuka.
5. Tulis widget test untuk tiap keadaan, ditambah kontras, ukuran sentuh, dan huruf dua kali lipat (contoh: `test/ui/tagihan_test.dart`).
6. Daftarkan alamatnya di `test/ui/core/bar_halaman_test.dart`. Test itu gagal selama ada halaman yang belum terdaftar.
