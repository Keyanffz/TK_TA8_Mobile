/// Ukuran kotak dan jarak yang sama di semua halaman. Lihat bagian Layout di DESIGN.md.
abstract final class Ukuran {
  /// Sudut satu kotak di `Grup`, juga foto dan isian. `KartuUtama` lebih bulat karena paling penting.
  static const sudut = 16.0;

  /// Jarak isi ke tepi kiri dan kanan kotaknya.
  static const isi = 18.0;

  /// Tinggi minimal satu kotak, cukup untuk dua baris tulisan dan jempol guru yang sudah sepuh.
  static const tinggiBaris = 76.0;

  /// Bar hijau di atas halaman, tanpa bagian jam. Hanya bertambah kalau huruf HP dibesarkan.
  static const tinggiBar = 72.0;

  /// Dari tepi kiri layar ke judul di bar, cukup untuk tombol kembali.
  static const awalJudul = 70.0;

  /// Tombol yang terlihat di bar hijau: anak, kelas, dan lonceng.
  static const tombolBar = 44.0;

  /// Jarak kosong di sekeliling [tombolBar], supaya area sentuhnya tetap 48.
  static const tepiSentuh = (48 - tombolBar) / 2;

  static const antarKotak = 10.0;
  static const antarBagian = 20.0;

  /// Dari judul, kalimat, atau tombol ke daftar yang dijelaskannya.
  static const keIsi = 12.0;
}
