import 'tagihan.dart';

enum NadaInfo {
  info('Info sekolah'),
  penting('Penting'),
  peringatan('Perhatian');

  const NadaInfo(this.label);

  factory NadaInfo.dariApi(String kode) =>
      values.firstWhere((n) => n.name == kode, orElse: () => info);

  final String label;
}

class InfoSekolah {
  const InfoSekolah({
    required this.judul,
    required this.isi,
    required this.nada,
    required this.berlakuSampai,
  });

  factory InfoSekolah.fromJson(Map<String, dynamic> json) {
    final sampai = json['berlaku_sampai'] as String?;
    return InfoSekolah(
      judul: json['judul'] as String,
      isi: json['isi'] as String,
      nada: NadaInfo.dariApi(json['nada'] as String),
      berlakuSampai: sampai == null ? null : DateTime.parse(sampai),
    );
  }

  final String judul;
  final String isi;
  final NadaInfo nada;
  final DateTime? berlakuSampai;
}

class Agenda {
  const Agenda({
    required this.judul,
    required this.mulai,
    required this.selesai,
  });

  factory Agenda.fromJson(Map<String, dynamic> json) => Agenda(
    judul: json['judul'] as String,
    mulai: DateTime.parse(json['tanggal_mulai'] as String),
    selesai: DateTime.parse(json['tanggal_selesai'] as String),
  );

  final String judul;
  final DateTime mulai;
  final DateTime selesai;
}

/// Balasan `GET /dashboard` untuk wali.
class Beranda {
  const Beranda({
    required this.tagihan,
    required this.totalBelumBayar,
    required this.agenda,
    required this.info,
  });

  factory Beranda.fromJson(Map<String, dynamic> json) {
    final info = json['info_sekolah'] as Map<String, dynamic>?;
    return Beranda(
      tagihan: [
        for (final t in json['tagihan_aktif'] as List)
          Tagihan.fromJson(t as Map<String, dynamic>),
      ],
      totalBelumBayar: json['total_belum_bayar'] as int,
      agenda: [
        for (final a in json['agenda_mendatang'] as List)
          Agenda.fromJson(a as Map<String, dynamic>),
      ],
      info: info == null ? null : InfoSekolah.fromJson(info),
    );
  }

  final List<Tagihan> tagihan;
  final int totalBelumBayar;
  final List<Agenda> agenda;
  final InfoSekolah? info;
}
