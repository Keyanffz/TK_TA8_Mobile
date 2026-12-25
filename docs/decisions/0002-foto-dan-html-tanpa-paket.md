# 0002. Foto dan isi pengumuman tanpa paket tambahan

- Status: accepted
- Tanggal: 2026-12-25

## Konteks
Alamat foto berganti di setiap balasan, jadi cache bawaan Flutter mengunduh ulang foto yang sama. Isi pengumuman berupa HTML, tetapi backend hanya meloloskan 16 tag sederhana (`config/purify.php`).

## Keputusan
Foto disimpan `GudangFoto` di folder sementara app dengan kunci id foto. HTML dibaca `lib/utils/html_sederhana.dart` menjadi teks biasa, tanpa WebView.

## Alternatif yang ditolak
- `cached_network_image`: membawa basis data SQLite sendiri, dan foldernya harus dihapus terpisah saat keluar.
- `flutter_widget_from_html`: mendukung jauh lebih banyak dari 16 tag itu, termasuk gambar dan video yang memang tidak diizinkan backend.

## Konsekuensi
- Foto anak ikut terhapus bersama kwitansi saat wali keluar, lewat satu tempat.
- Kalau backend menambah tag yang diloloskan, pembaca HTML harus ditambah juga. Tag yang belum dikenal tetap tampil teksnya.
- Jumlah foto tersimpan tidak dibatasi; Android membersihkan folder sementara saat penyimpanan menipis.
