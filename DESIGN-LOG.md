# DESIGN-LOG: TK_TA8_Mobile

Riwayat perubahan pola desain beserta alasan. Terbaru di atas. Hanya konteks; yang mengikat adalah DESIGN.md.

## 2026-12-29: Bar hijau 72 dp
- Perubahan: tinggi bar 72 dp (tadinya 64), judulnya 22 (tadinya 20), logo 40, tombol anak, kelas, dan lonceng 44 dengan area sentuh tetap 48
- Alasan: sesudah memakai 1.1.2 di HP, Key menilai barnya agak kekecilan. 72 ada di antara bar 1.1.1 (78) dan 1.1.2 (64)
- Tidak dipakai: membesarkan menu bawah (88 dp, tulisan 16), karena yang dimaksud Key bar atas
- Dampak: semua halaman di dalam menu. Ukuran 22 ditambahkan ke daftar huruf, hanya untuk judul bar
- Status: aktif, dipilih Key (gambar A)

## 2026-12-29: Tombol di bar hijau jadi 40 dp
- Perubahan: tombol anak, tombol kelas, dan lonceng 40 dp (tadinya 52) dengan area sentuh tetap 48; tombol anak hanya huruf awal dan nama, tanpa kelas
- Alasan: Key menilai tombol anak kebesaran. Di bar 64 dp sisa jaraknya hanya 6 dp, dan tombol putih itu lebih menarik mata daripada tagihan di bawahnya
- Tidak dipakai: 44 dp dengan kelas tetap tampil, karena dua barisnya rapat; hijau tua dengan huruf putih, karena titik merah tagihan terlambat sulit terlihat di atasnya
- Dampak: Beranda dan Tagihan (wali), Kelas (guru dengan beberapa kelas), Kabar (semua peran)
- Status: bentuknya aktif, ukurannya diganti jadi 44 dp di hari yang sama

## 2026-12-28: Bar hijau setinggi 64 dp di semua halaman
- Perubahan: tinggi bar (tanpa bagian jam) jadi 64 dp dan judulnya 20 di titik yang sama di semua halaman; logo di kiri bar halaman utama tab, di tempat tombol kembali; `PilBagian` dan kemajuan formulir pindah ke bawah bar; judul Beranda jadi "Beranda" dan sapaannya jadi baris pertama isi; huruf di bar membesar paling banyak 1,34 kali
- Alasan: Key menilai bar dan judulnya melompat saat pindah halaman. Tingginya 80, 140, dan 60 dp, dan judulnya 28 atau 20. Dengan pil di dalam bar, bar Kelas, Guru, dan Kabar selalu lebih tinggi
- Tidak dipakai: bar 64 tanpa logo dengan tab bergaris khas Material 3, karena judulnya bergeser ke samping saat tombol kembali muncul; bar dua baris 112 dp (Material 3 ukuran sedang), karena memakan layar kecil, baris atasnya hanya berisi logo di Akun dan Guru, dan judul panjangnya meluber saat huruf dua kali lipat; tempat logo dibiarkan kosong, karena judulnya terlihat menjorok tanpa sebab
- Dampak: semua halaman di dalam menu untuk ketiga peran. Isi halaman Kelas, Guru, dan Kabar naik 16 dp. Halaman sebelum beranda tidak berubah
- Status: aktif, disetujui Key 2026-12-29

## 2026-12-28: Kotak terpisah, bagian jam bawaan HP, dan bahasa formal
- Perubahan: satu kotak per baris (sudut 16, jarak 10, tinggi minimal 76, isi 18) menggantikan satu kotak bergaris; rincian tetap satu kotak tanpa garis; judul baris 18 dan kalimat 16 di semua halaman; jam dan baterai mengikuti tema HP; "Halo," jadi "Selamat datang," dan bahasanya baku
- Alasan: sesudah mencoba 1.1.0 di HP, Key menilai baris yang menyatu mengganggu, hijaunya tidak ada batas dengan bagian jam, ukurannya belum seragam, dan bahasanya kurang formal. Key memilih gambar B dari tiga rancangan
- Dampak: semua halaman. Ukurannya pindah ke `Ukuran`; komponen baru `IsiKotak`, `JudulBagian`, dan `BilahStatus`
- Status: aktif

## 2026-12-28: Penanda anak yang tagihannya terlambat
- Perubahan: titik merah di panah `PemilihAnak` kalau anak yang sedang tidak tampil punya tagihan terlambat; di menunya, anak yang terlambat diberi keterangan "Tagihan terlambat"
- Alasan: Beranda dan tab Tagihan hanya menampilkan satu anak, jadi tunggakan anak yang lain tidak terlihat sampai diganti. Disetujui Key
- Tidak dipakai: jumlah dua anak dijadikan satu, karena pembayarannya dicatat per anak; titik saja di menunya, karena artinya tidak tertulis; titik untuk tagihan yang belum jatuh tempo, karena hampir selalu ada
- Dampak: Beranda dan Tagihan untuk wali dengan lebih dari satu anak. Wali dengan satu anak tidak melihat perubahan
- Status: aktif, belum dinilai Key

## 2026-12-28: Baris besar untuk guru, dan halaman tanpa layar kosong
- Perubahan: daftar murid dan guru memakai baris besar dengan huruf awal nama; NIS di bawah nama murid; detail absensi guru ditambah WhatsApp, Telepon, jumlah bulan itu, dan lima hari terakhir; Akun staf ditambah jumlah absensi bulan ini; swafoto absen dibesarkan; keadaan kosong mengisi halaman dengan ikon dan langkah berikutnya
- Alasan: Key menilai halaman absensi, kelas, dan guru terlihat kosong, dan daftar murid jadi terlalu kecil sesudah panggilannya dibuang. Sebagian guru sudah sepuh
- Tidak dipakai: gambar hiasan untuk mengisi layar; nama 20, karena sama dengan judul bagian
- Dampak: tab Kelas, tab Guru, Akun staf, alur absen, dan keadaan kosong di Kabar
- Status: aktif, belum dinilai Key

## 2026-12-28: Perapian UI/UX seluruh app
- Perubahan: Riwayat Absensi pindah dari Beranda staf ke Akun; di Beranda Kepala Sekolah jumlah guru yang belum absen jadi judul baris pertama, "Perlu tindakan Anda" jadi "Belum selesai", angkanya rata kanan, dan jumlah murid sampai wali pindah ke paling bawah; status absensi kelas di Beranda guru jadi lencana; kartu absen punya judul; pil bagian selebar tulisannya; tombol yang berulang per baris jadi hijau muda; galat isian hilang begitu dibetulkan
- Alasan: dinilai sebagai satu app lewat screenshot. Yang dicari tiap pagi kalah tempat dari yang jarang dibuka, dan judul "Perlu tindakan Anda" menjanjikan tindakan yang tidak ada di app
- Tidak dipakai: menghapus "Belum selesai" (tetap berguna sebagai pengingat); pengumuman di atas foto kegiatan di Beranda (urutan lama sudah dikenal wali, dan pengumuman baru sudah muncul lewat baris notifikasi); "Keterangan (opsional)" di absensi murid, karena terpotong saat huruf dua kali lipat
- Dampak: semua form, Beranda staf, Akun staf, tab Kelas, Kabar di layar kecil. Halaman wali hanya berubah di tombol "Lihat Tagihan" dan teks bantu Profil Saya
- Status: aktif, belum dinilai Key

## 2026-12-28: Formulir kegiatan dan fotonya
- Perubahan: tombol "Tambah Kegiatan" di atas daftar kegiatan; satu formulir untuk kegiatan baru dan mengubahnya, menutupi menu bawah; foto dalam petak tiga kolom; kemajuan kiriman di tombolnya; "Ubah" dan "Hapus" di detail kegiatan
- Alasan: menu bawah yang tetap ada berarti lima jalan keluar yang masing-masing harus bertanya, dan kiriman foto yang selesai saat guru di tab lain akan menarik halamannya. Dengan ditutupi, jalan keluarnya satu
- Tidak dipakai: halaman terpisah untuk mengelola foto seperti di web, karena menambah satu langkah; bilah kemajuan sendiri, karena tombolnya sudah ada di tempat yang sedang dilihat; warna merah untuk Hapus, karena merah di app ini berarti terlambat atau galat; keterangan dan urutan foto, menunggu permintaan guru
- Dampak: Kabar bagian Kegiatan dan detail kegiatan untuk guru dan Kepala Sekolah. Tampilan wali tidak berubah
- Status: aktif, belum dinilai Key

## 2026-12-28: Formulir data anak per bagian
- Perubahan: tombol "Lengkapi di Web" diganti formulir di app, satu bagian per layar dengan 1 sampai 11 isian; tiap bagian disimpan sendiri; kemajuannya di blok hijau; satu baris pengingat di Beranda wali, di bawah tagihan dan info sekolah. Isian tanggal dan daftar panjang jadi komponen bersama berupa tombol, bukan kolom teks yang dikunci
- Alasan: wali mengisi dari HP sebentar-sebentar. Dengan simpan per bagian, yang hilang kalau terputus paling banyak satu layar, dan data keluarga tidak perlu disimpan di HP
- Tidak dipakai: satu halaman panjang seperti di web; draf di HP; daftar semua bagian sebagai halaman pertama, karena menambah satu ketukan; pilihan bawaan (misalnya WNI), karena yang sudah disimpan hanya bisa diubah sekolah; nomor HP di bagian ayah dan ibu yang wajib, karena cukup satu dan ditagih di Kontak utama
- Dampak: Data Anak, Beranda wali, titik di tab Akun, Tambah Anak (kolom tanggalnya memakai komponen baru, tampilannya sama)
- Status: aktif, belum dinilai Key

## 2026-12-28: Tab Guru untuk Kepala Sekolah
- Perubahan: tab kedua Kepala Sekolah berisi absensi semua guru per tanggal dan rekapnya; yang belum absen paling atas; tindakan ada di detail satu orang; satu form dipakai untuk koreksi, catat yang lupa, dan akses susulan; satu baris di Beranda menyebut berapa guru belum absen
- Alasan: di pagi hari yang dicari hanya siapa yang belum datang, jadi kalimat itu paling besar. Di web fotonya dan semua tombolnya tampil di setiap kartu, yang di HP membuat satu layar hanya memuat dua orang
- Tidak dipakai: ringkasan tujuh kotak angka seperti di web, foto kecil di daftar (berarti mengunduh semua foto tiap pagi), pilihan status yang sudah terisi, dan dialog konfirmasi sesudah form
- Dampak: navbar dan Beranda Kepala Sekolah. `HalamanBagian`, `RekapBulanan`, `bukaFotoPenuh`, dan `PratinjauFoto` dipisah dari halaman lama tanpa mengubah tampilannya
- Status: aktif, belum dinilai Key

## 2026-12-28: Menu tiap peran dan tab Kelas
- Perubahan: tab kedua berbeda tiap peran; tab Kelas untuk guru dengan pil Absensi, Murid, dan Rekap; daftar absensi dengan pilihan yang terbuka di bawah nama; tombol simpan menetap di bawah daftar; hadir bawaan dibedakan dari hadir yang tercatat
- Alasan: kebutuhan tiap peran berbeda (permintaan Key). Absensi dibuka paling dulu karena dipakai tiap pagi di depan kelas, dan kelas yang semuanya hadir cukup dua ketukan dari Beranda
- Tidak dipakai: empat tombol status di setiap baris seperti di web, karena 30 murid jadi dua kali lebih panjang dan mudah tersentuh saat menggulir. Foto murid, karena menampilkannya berarti menyimpannya di HP
- Dampak: menu bawah, Beranda guru, tab Kelas. `PilBagian`, `TombolPilih`, `KepalaNama`, dan `KotakKosong` dipisah dari halaman lama tanpa mengubah tampilannya
- Status: aktif, belum dinilai Key

## 2026-12-28: Animasi saat mengisi dan mengirim
- Perubahan: tombol kirim punya putaran dan centang serta tetap hijau selama mengirim; pesan galat, kotak lokasi, kartu absen, dan pemuatan pertama berganti halus; getar pendek saat memilih dan saat galat
- Alasan: Key ingin app terasa lebih hidup. Animasinya dipasang di komponen bersama dan hanya menjawab tindakan pengguna, supaya tidak jadi hiasan
- Tidak dipakai: animasi masuk tiap kartu, pantulan, dan kerangka abu-abu. Tinggi pesan galat memakai `SizeTransition`, karena `AnimatedSize` membuat `KerangkaLembar` meluber saat pesannya menutup
- Dampak: semua form dan semua halaman `IsiDariBackend`. Masuk dan menyimpan jadi 400 ms lebih lama karena centangnya
- Status: aktif, belum dinilai Key

## 2026-12-28: Absen di beranda staf
- Perubahan: kartu utama beranda guru dan Kepala Sekolah jadi absen hari ini; kelas dan "Perlu tindakan Anda" turun jadi bagian biasa, dan yang kosong tidak ditampilkan. Alur absen satu halaman, kameranya langsung terbuka untuk absen masuk, pulang, dan susulan
- Alasan: absen dilakukan tiap hari dan ada batas jamnya, jadi harus terbaca lebih dulu. Key meminta alur sependek mungkin; web memakai langkah bernomor 1 sampai 3
- Dampak: beranda staf, halaman `/absen/...`. Pemilih bulan, pilihan radio, dan kotak catatan dipisah jadi komponen bersama tanpa mengubah tampilannya di halaman lama
- Status: aktif, belum dinilai Key

## 2026-12-28: Tanpa ajakan ke web
- Perubahan: tombol "Kerjakan di Web" di beranda Kepala Sekolah dibuang, begitu juga kalimat yang menyuruh ke web di Kabar guru dan di pesan login Google
- Alasan: Key menilai tulisan seperti itu tidak bagus; app jadi terasa belum selesai
- Dampak: beranda Kepala Sekolah hanya menampilkan jumlah yang menunggu. "Lengkapi di Web" di Data Anak masih ada sampai formulirnya dibuat di app (pilihan Key)
- Status: aktif; "Lengkapi di Web" sudah dibuang, lihat entri formulir data anak

## 2026-12-28: Satu halaman masuk untuk semua peran
- Perubahan: isian NIS menerima email, dan tombol Google ditambah di bawah tombol Masuk; guru dan Kepala Sekolah punya menu tiga tab dengan berandanya sendiri
- Alasan: Key menilai dua percobaan sebelumnya aneh, yaitu tautan "Masuk sebagai Guru" di bawah form wali dan halaman pilihan peran di depan. Tiap akun memang hanya cocok dengan caranya sendiri, jadi peran tidak perlu ditanyakan
- Dampak: halaman masuk, menu bawah, beranda dan akun staf
- Status: aktif, dinilai Key sudah bagus

## 2026-12-28: Halaman Versi Aplikasi dan titik penanda
- Perubahan: baris "Versi Aplikasi" di menu Akun membuka halaman berisi versi dan tombol update; titik merah di tab Akun dan di baris itu saat ada update; unduhannya menampilkan bilah kemajuan setebal bilah cicilan
- Alasan: Key menilai versi dan tombol update yang langsung tampil di halaman Akun kurang rapi. Titiknya perlu karena update tidak terlihat dari luar halaman itu
- Dampak: halaman Akun, menu bawah, `BarisTautan`
- Status: aktif, belum dinilai Key

## 2026-12-25: Meminta izin notifikasi
- Perubahan: dialog penjelasan sekali setelah masuk sebelum pertanyaan Android, lalu kotak di halaman Notifikasi; judul dialog sekarang Gabarito
- Alasan: Android hanya mau bertanya dua kali, jadi wali perlu tahu gunanya dulu; pengingat di Beranda akan mendorong tagihan ke bawah
- Dampak: Beranda setelah masuk pertama kali, halaman Notifikasi, semua dialog
- Status: aktif

## 2026-12-25: Kartu tidak menumpang, jarak lebih lega
- Perubahan: kartu utama turun ke bawah blok hijau; jarak antarkotak 3 jadi 12 dan antarbagian 20 jadi 24; rincian dan menu jadi satu kotak bergaris; pengumuman diberi "Lihat Detail"
- Alasan: Key menilai kartu yang menumpang tampak keluar dari area isi dan masuk ke navbar, dan kotak-kotaknya terlalu mepet
- Dampak: semua halaman di dalam menu
- Status: aktif, disetujui Key

## 2026-12-25: Tab Kabar dan halaman Akun
- Perubahan: menu bawah jadi empat tab; Kegiatan, Pengumuman, dan Agenda di satu tab Kabar dengan pil pilihan di blok hijau; lonceng di pojok kanan atas Kabar; pesan bawah melayang dan bulat
- Alasan: pojok kanan atas Beranda milik tombol anak (permintaan Key), jadi notifikasi diberi baris sendiri di Beranda dan angka di menu bawah. Lima tab tidak muat di HP kecil saat hurufnya dibesarkan
- Dampak: semua halaman Fase 3
- Status: aktif, dinilai Key sudah bagus

## 2026-12-25: Satu tombol anak dan font sendiri
- Perubahan: pilihan anak jadi satu tombol di pojok kanan atas dengan menu turun; Baloo 2 dan Andika diganti Gabarito, dengan Atkinson Hyperlegible Next untuk NIS, password, dan nomor tagihan
- Alasan: Key ingin anak tidak berjejeran dan font yang tidak terkesan buatan AI. Atkinson sempat dicoba untuk semua teks isi, tetapi angka nolnya bergaris miring dan mengganggu di nominal
- Dampak: semua halaman; font app sekarang berbeda dari web
- Status: aktif, disetujui Key

## 2026-12-25: Penyegaran halaman di dalam menu
- Perubahan: kartu utama menumpang di tepi blok hijau dengan nominal 36, bilah cicilan, dan satu tombol; anak dipilih langsung dari blok hijau; daftar jadi `Grup` tanpa garis tepi; petak tanggal untuk agenda dan riwayat; sudut lebih bulat; MOTION 1 jadi 2; layar peluncuran hijau dengan logo
- Alasan: Key menilai versi pertama bagus tetapi biasa saja, dan meminta lebih modern tanpa melenceng jauh. Riset Google (Material 3 Expressive) menunjukkan wadah dan ukuran mempercepat menemukan hal utama, dan mengingatkan agar layar soal uang memakai pola yang sudah dikenal dengan label teks
- Tidak dipakai: kerangka abu-abu saat memuat, karena di uji Viget (136 orang) justru terasa paling lama
- Dampak: semua halaman di dalam menu; halaman masuk hanya sudutnya yang ikut
- Status: aktif, disetujui Key; pilihan anak yang berjejer, kartu yang menumpang, dan jarak kotaknya digantikan entri di atas

## 2026-12-25: Pola halaman di dalam menu
- Perubahan: menu bawah tiga tab, `Halaman` dengan judul di blok hijau yang diam, kartu putih bertepi tipis, lencana status, satu angka besar untuk sisa tagihan
- Alasan: urusan uang harus terbaca sekali lihat; blok hijau dipertahankan supaya terasa satu app dengan halaman masuk
- Dampak: beranda, tagihan, riwayat pembayaran, akun; `lembarPenuh` dihapus
- Status: menu bawah dan `Halaman` aktif, bentuk kartunya digantikan entri di atas

## 2026-12-25: Isian kecil di bawah, blok hijau memanjang
- Perubahan: lembar krem setinggi isinya menempel di bawah dan naik bersama keyboard; logo dan judul di tengah blok hijau
- Alasan: Key menilai jarak dari tombol Masuk ke bawah layar terlalu jauh; revisi sebelumnya salah menangkap maksudnya
- Dampak: semua halaman sebelum beranda
- Status: aktif

## 2026-12-25: Jarak lebih rapat dan letak tetap
- Perubahan: huruf tidak direnggangkan, tepi 24 jadi 20, logo sebaris dengan nama sekolah di tempat yang sama di pembuka dan masuk, kartu anak satu baris, pindah halaman tanpa animasi
- Alasan: Key menilai jaraknya terlalu jauh dan penempatannya tidak rapi saat keyboard muncul dan hilang
- Dampak: semua halaman; `blokPenuh` dihapus
- Status: jarak dan huruf aktif, letak yang tetap digantikan entri di atas

## 2026-12-25: Polos, tanpa bintang dan sapaan Islami
- Perubahan: motif sembilan bintang dan "Assalamu'alaikum" dihapus; blok hijau hanya setinggi judul, form naik ke tengah layar
- Alasan: Key menilai bintangnya jelek dan tidak ingin app terasa terlalu Islami; ruang hijau kosong diisi dengan menggeser form, bukan dengan hiasan
- Dampak: semua halaman sebelum beranda, beranda sementara
- Status: tanpa bintang dan sapaan aktif, letak form digantikan

## 2026-12-25: Pola form dan motif bintang
- Perubahan: kerangka lembar jadi komponen bersama, galat form pindah ke atas tombol kirim, sembilan bintang logo di halaman pembuka dan masuk
- Alasan: di HP kecil galat di atas form tidak terlihat saat tombol ditekan; ruang hijau kosong tidak menunjukkan identitas sekolah
- Dampak: semua halaman sebelum beranda
- Status: motif bintang digantikan entri di atas, pola form aktif

## 2026-12-25: Baseline
- Perubahan: warna, font, dan nada diambil dari web; layar pembuka memakai blok hijau dan lembar krem
- Alasan: wali memakai web dan app bergantian, jadi keduanya harus terasa satu sekolah
- Dampak: seluruh UI
- Status: aktif
