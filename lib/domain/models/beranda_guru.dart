import 'agenda.dart';
import 'kegiatan.dart';
import 'pengumuman.dart';

typedef KelasDiampu = ({int id, String nama, int jumlahMurid});

/// Balasan `GET /dashboard` untuk guru. Progres rapor dan tagihan kelas tetap dilihat di web.
class BerandaGuru {
  const BerandaGuru({
    required this.kelas,
    required this.kegiatan,
    required this.pengumuman,
    required this.agenda,
  });

  factory BerandaGuru.fromJson(Map<String, dynamic> json) => BerandaGuru(
    kelas: [
      for (final k in json['kelas_saya'] as List)
        (
          id: (k as Map<String, dynamic>)['id'] as int,
          nama: k['nama'] as String,
          jumlahMurid: k['jumlah_murid'] as int,
        ),
    ],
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
  );

  final List<KelasDiampu> kelas;
  final List<Kegiatan> kegiatan;
  final List<Pengumuman> pengumuman;
  final List<Agenda> agenda;
}
