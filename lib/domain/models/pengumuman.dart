import '../../utils/format.dart';
import '../../utils/html_sederhana.dart';
import 'kegiatan.dart';

class Lampiran {
  const Lampiran({
    required this.nama,
    required this.gambar,
    required this.ukuran,
    required this.url,
  });

  final String nama;

  /// Selain gambar, lampiran selalu PDF.
  final bool gambar;

  /// Dalam byte.
  final int ukuran;

  /// Berlaku 30 menit sejak dikirim backend.
  final String url;
}

class Pengumuman {
  const Pengumuman({
    required this.id,
    required this.judul,
    required this.isi,
    required this.lampiran,
    required this.disematkan,
    required this.penulis,
    required this.terbit,
    required this.diubah,
  });

  factory Pengumuman.fromJson(Map<String, dynamic> json) {
    final lampiran = json['lampiran'] as Map<String, dynamic>?;
    return Pengumuman(
      id: json['id'] as int,
      judul: json['judul'] as String,
      isi: json['isi'] as String,
      lampiran: lampiran == null
          ? null
          : Lampiran(
              nama: lampiran['nama'] as String,
              gambar: lampiran['jenis'] == 'gambar',
              ukuran: lampiran['ukuran'] as int,
              url: lampiran['url'] as String,
            ),
      disematkan: json['is_pinned'] as bool,
      penulis: (json['penulis'] as Map<String, dynamic>)['nama'] as String,
      // Wali hanya menerima yang sudah terbit.
      terbit: waktuSekolah(json['published_at'] as String),
      diubah: json['updated_at'] as String,
    );
  }

  final int id;
  final String judul;

  /// HTML yang sudah disaring backend.
  final String isi;
  final Lampiran? lampiran;
  final bool disematkan;
  final String penulis;
  final DateTime terbit;
  final String diubah;

  String get cuplikan => teksDariHtml(isi);

  /// Lampirannya bisa diganti sekolah, jadi waktu ubah ikut jadi kunci.
  Foto? get fotoLampiran {
    final l = lampiran;
    if (l == null || !l.gambar) return null;
    final versi = diubah.replaceAll(RegExp('[^0-9]'), '');
    return Foto(kunci: 'pengumuman-$id-$versi', url: l.url, caption: null);
  }
}
