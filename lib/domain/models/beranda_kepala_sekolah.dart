import 'agenda.dart';
import 'pengumuman.dart';

typedef Hitungan = ({String label, int jumlah});

/// Balasan `GET /dashboard` untuk Kepala Sekolah. Keuangan dan grafiknya tetap dilihat di web.
class BerandaKepalaSekolah {
  const BerandaKepalaSekolah({
    required this.perluTindakan,
    required this.sekolah,
    required this.pengumuman,
    required this.agenda,
  });

  factory BerandaKepalaSekolah.fromJson(Map<String, dynamic> json) {
    final tertunda = json['tertunda'] as Map<String, dynamic>;
    final statistik = json['statistik'] as Map<String, dynamic>;
    return BerandaKepalaSekolah(
      perluTindakan: [
        for (final (kunci, label) in const [
          ('rapor_diajukan', 'Rapor menunggu review'),
          ('pendaftaran_baru', 'Pendaftar PPDB baru'),
          ('murid_menunggu_nis', 'Murid menunggu NIS'),
          ('murid_data_belum_lengkap', 'Data murid belum lengkap'),
        ])
          if (tertunda[kunci] as int > 0)
            (label: label, jumlah: tertunda[kunci] as int),
      ],
      sekolah: [
        for (final (kunci, label) in const [
          ('murid_aktif', 'Murid aktif'),
          ('guru_aktif', 'Guru aktif'),
          ('kelas', 'Kelas'),
          ('wali_murid', 'Wali murid'),
        ])
          (label: label, jumlah: statistik[kunci] as int),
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
  }

  /// Hanya yang jumlahnya lebih dari nol.
  final List<Hitungan> perluTindakan;
  final List<Hitungan> sekolah;
  final List<Pengumuman> pengumuman;
  final List<Agenda> agenda;
}
