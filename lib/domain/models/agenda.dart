class Agenda {
  const Agenda({
    required this.judul,
    required this.deskripsi,
    required this.mulai,
    required this.selesai,
  });

  factory Agenda.fromJson(Map<String, dynamic> json) => Agenda(
    judul: json['judul'] as String,
    deskripsi: json['deskripsi'] as String?,
    mulai: DateTime.parse(json['tanggal_mulai'] as String),
    selesai: DateTime.parse(json['tanggal_selesai'] as String),
  );

  final String judul;
  final String? deskripsi;
  final DateTime mulai;
  final DateTime selesai;
}
