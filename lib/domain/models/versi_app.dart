class VersiApp {
  const VersiApp({required this.nama, required this.kode, this.ukuran = 0});

  factory VersiApp.fromJson(Map<String, dynamic> json) => VersiApp(
    nama: json['versi'] as String,
    kode: json['kode'] as int,
    ukuran: json['ukuran'] as int,
  );

  final String nama;

  /// Angka setelah `+` di pubspec. Android menolak pembaruan yang angkanya tidak lebih besar.
  final int kode;

  /// Ukuran APK dalam byte.
  final int ukuran;
}
