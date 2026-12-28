import 'agenda.dart';
import 'kegiatan.dart';
import 'pengumuman.dart';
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

/// Balasan `GET /dashboard` untuk wali.
class Beranda {
  const Beranda({
    required this.dataAnakLengkap,
    required this.tagihan,
    required this.totalBelumBayar,
    required this.kegiatan,
    required this.pengumuman,
    required this.agenda,
    required this.info,
  });

  factory Beranda.fromJson(Map<String, dynamic> json) {
    final info = json['info_sekolah'] as Map<String, dynamic>?;
    return Beranda(
      dataAnakLengkap:
          (json['anak'] as Map<String, dynamic>?)?['data_lengkap'] as bool? ??
          true,
      tagihan: [
        for (final t in json['tagihan_aktif'] as List)
          Tagihan.fromJson(t as Map<String, dynamic>),
      ],
      totalBelumBayar: json['total_belum_bayar'] as int,
      kegiatan: [
        for (final k in json['kegiatan_terbaru'] as List)
          Kegiatan.fromJson(k as Map<String, dynamic>),
      ],
      pengumuman: [
        for (final p in json['pengumuman_terbaru'] as List)
          Pengumuman.fromJson(p as Map<String, dynamic>),
      ],
      agenda: [
        for (final a in json['agenda_mendatang'] as List)
          Agenda.fromJson(a as Map<String, dynamic>),
      ],
      info: info == null ? null : InfoSekolah.fromJson(info),
    );
  }

  /// False kalau masih ada isian wajib yang kosong di formulir anak ini.
  final bool dataAnakLengkap;
  final List<Tagihan> tagihan;
  final int totalBelumBayar;
  final List<Kegiatan> kegiatan;
  final List<Pengumuman> pengumuman;
  final List<Agenda> agenda;
  final InfoSekolah? info;
}
