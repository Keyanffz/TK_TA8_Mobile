/// Ukuran kotak dan jarak yang sama di semua halaman. Lihat bagian Layout di DESIGN.md.
abstract final class Ukuran {
  /// Sudut satu kotak di `Grup`, juga foto dan isian. `KartuUtama` lebih bulat karena paling penting.
  static const sudut = 16.0;

  /// Jarak isi ke tepi kiri dan kanan kotaknya.
  static const isi = 18.0;

  /// Tinggi minimal satu kotak, cukup untuk dua baris tulisan dan jempol guru yang sudah sepuh.
  static const tinggiBaris = 76.0;

  static const antarKotak = 10.0;
  static const antarBagian = 20.0;

  /// Dari judul, kalimat, atau tombol ke daftar yang dijelaskannya.
  static const keIsi = 12.0;
}
