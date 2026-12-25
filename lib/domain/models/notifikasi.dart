import '../../utils/format.dart';

class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.url,
    required this.dibaca,
    required this.waktu,
  });

  factory Notifikasi.fromJson(Map<String, dynamic> json) => Notifikasi(
    id: json['id'] as String,
    judul: json['judul'] as String,
    pesan: json['pesan'] as String,
    url: json['url'] as String,
    dibaca: json['dibaca_at'] != null,
    waktu: waktuSekolah(json['created_at'] as String),
  );

  final String id;
  final String judul;
  final String pesan;

  /// Path halaman web. Diubah ke halaman app oleh `ruteDariWeb`.
  final String url;
  final bool dibaca;
  final DateTime waktu;

  Notifikasi setelahDibaca() => Notifikasi(
    id: id,
    judul: judul,
    pesan: pesan,
    url: url,
    dibaca: true,
    waktu: waktu,
  );
}
