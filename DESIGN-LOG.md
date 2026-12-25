# DESIGN-LOG: TK_TA8_Mobile

Riwayat perubahan pola desain beserta alasan. Terbaru di atas. Hanya konteks; yang mengikat adalah DESIGN.md.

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
