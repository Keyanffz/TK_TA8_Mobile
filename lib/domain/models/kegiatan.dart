class Foto {
  const Foto({required this.kunci, required this.url, required this.caption});

  /// Alamatnya berganti di setiap balasan, jadi foto dikenali dari kunci ini.
  final String kunci;
  final String url;
  final String? caption;
}

class Kegiatan {
  const Kegiatan({
    required this.id,
    required this.judul,
    required this.tema,
    required this.deskripsi,
    required this.tanggal,
    required this.kelas,
    required this.guru,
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
    foto: [
      for (final f in json['foto'] as List)
        Foto(
          kunci: 'kegiatan-${(f as Map<String, dynamic>)['id']}',
          url: f['url'] as String,
          caption: f['caption'] as String?,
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
  final List<Foto> foto;
}
