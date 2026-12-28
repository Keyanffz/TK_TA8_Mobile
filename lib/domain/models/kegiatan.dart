import '../../utils/format.dart';

class Foto {
  const Foto({
    required this.kunci,
    required this.url,
    required this.caption,
    this.id,
  });

  /// Alamatnya berganti di setiap balasan, jadi foto dikenali dari kunci ini.
  final String kunci;
  final String url;
  final String? caption;

  /// Untuk menghapusnya. Null untuk lampiran pengumuman.
  final int? id;
}

/// Yang diisi guru di formulir kegiatan, selain kelas dan fotonya.
typedef IsianKegiatan = ({
  String judul,
  String tema,
  DateTime tanggal,
  String cerita,
});

/// Isi kiriman ke backend. Yang kosong dikirim kosong, supaya bisa dihapus saat mengubah.
Map<String, dynamic> kirimanKegiatan(IsianKegiatan isian) => {
  'judul': isian.judul,
  'tema': isian.tema,
  'tanggal': tanggalApi(isian.tanggal),
  'deskripsi': isian.cerita,
};

class Kegiatan {
  const Kegiatan({
    required this.id,
    required this.judul,
    required this.tema,
    required this.deskripsi,
    required this.tanggal,
    required this.kelas,
    required this.guru,
    required this.idGuru,
    required this.foto,
  });

  factory Kegiatan.fromJson(Map<String, dynamic> json) => Kegiatan(
    id: json['id'] as int,
    judul: json['judul'] as String,
    tema: json['tema'] as String?,
    deskripsi: json['deskripsi'] as String?,
    tanggal: DateTime.parse(json['tanggal'] as String),
    kelas: (json['kelas'] as Map<String, dynamic>)['nama'] as String,
    guru: (json['guru'] as Map<String, dynamic>)['nama'] as String,
    idGuru: (json['guru'] as Map<String, dynamic>)['id'] as int,
    foto: [
      for (final f in json['foto'] as List)
        Foto(
          kunci: 'kegiatan-${(f as Map<String, dynamic>)['id']}',
          url: f['url'] as String,
          caption: f['caption'] as String?,
          id: f['id'] as int,
        ),
    ],
  );

  final int id;
  final String judul;
  final String? tema;
  final String? deskripsi;
  final DateTime tanggal;
  final String kelas;
  final String guru;

  /// Profil guru yang mencatatnya, bukan id akunnya.
  final int idGuru;
  final List<Foto> foto;

  IsianKegiatan get isian => (
    judul: judul,
    tema: tema ?? '',
    tanggal: tanggal,
    cerita: deskripsi ?? '',
  );
}
