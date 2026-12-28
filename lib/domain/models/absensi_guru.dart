import '../../utils/format.dart';
import 'absensi.dart';

/// Yang bisa dilakukan Kepala Sekolah di absensi satu orang pada satu tanggal.
enum TindakanAbsen {
  koreksi('koreksi', 'Koreksi Status', 'Mengganti status yang tercatat'),
  catatMasuk('catat-masuk', 'Catat Absen Masuk', 'Dicatat oleh Anda'),
  catatPulang('catat-pulang', 'Catat Absen Pulang', 'Dicatat oleh Anda'),
  susulan(
    'susulan',
    'Beri Akses Susulan',
    'Guru mengirim absennya sendiri dengan swafoto',
  );

  const TindakanAbsen(this.path, this.judul, this.keterangan);

  final String path;
  final String judul;

  /// Supaya "Catat" dan "Beri Akses" terbaca bedanya sebelum dibuka.
  final String keterangan;
}

/// Absensi satu guru atau Kepala Sekolah di satu tanggal.
class PesertaAbsensi {
  const PesertaAbsensi({
    required this.id,
    required this.nama,
    required this.jabatan,
    required this.hari,
    required this.akses,
  });

  factory PesertaAbsensi.fromJson(Map<String, dynamic> json, DateTime tanggal) {
    final user = json['user'] as Map<String, dynamic>;
    Absensi? absen(String jenis) => switch (json[jenis]) {
      final Map<String, dynamic> isi => Absensi.fromJson(isi),
      _ => null,
    };
    return PesertaAbsensi(
      id: user['id'] as int,
      nama: user['nama'] as String,
      jabatan: user['jabatan'] as String?,
      hari: HariAbsensi(
        tanggal,
        masuk: absen('masuk'),
        pulang: absen('pulang'),
      ),
      akses: [
        for (final a in json['akses_susulan'] as List)
          AksesSusulan.fromJson(a as Map<String, dynamic>),
      ],
    );
  }

  /// Id akunnya, sama dengan [Staf.id].
  final int id;
  final String nama;
  final String? jabatan;
  final HariAbsensi hari;

  /// Termasuk yang sudah dipakai atau kedaluwarsa.
  final List<AksesSusulan> akses;

  /// Null kalau belum absen masuk.
  StatusAbsensi? get status => hari.masuk?.status;

  List<AksesSusulan> get aksesAktif => [
    for (final a in akses)
      if (a.aktif) a,
  ];

  /// Yang perlu diketahui tanpa membuka detailnya, atau null.
  String? get keterangan {
    final HariAbsensi(:tanggal, :masuk, :pulang, :jam) = hari;
    final datang = status?.datang ?? false;
    final bagian = [
      ?jam,
      if (datang && masuk?.waktu == null) 'masuk tanpa jam',
      if (pulang != null && pulang.waktu == null) 'pulang tanpa jam',
      if (pulang?.pulangAwal ?? false) 'lebih awal',
      // Hari ini jam pulangnya bisa saja belum buka.
      if (datang && pulang == null && tanggal.isBefore(hariIniDiSekolah()))
        'tidak absen pulang',
      if (!datang) ?masuk?.keterangan,
      for (final a in aksesAktif)
        'akses ${a.jenis.name} susulan belum digunakan',
    ].join(', ');
    if (bagian.isEmpty) return null;
    return bagian[0].toUpperCase() + bagian.substring(1);
  }

  /// Jenis absen yang masih bisa diberi akses susulan.
  List<JenisAbsen> get jenisSusulan {
    final HariAbsensi(:masuk, :pulang) = hari;
    bool belumDiberi(JenisAbsen jenis) =>
        !aksesAktif.any((a) => a.jenis == jenis);
    final berhalangan =
        status == StatusAbsensi.izin || status == StatusAbsensi.sakit;
    return [
      if ((masuk == null || masuk.tidakHadirOtomatis) &&
          belumDiberi(JenisAbsen.masuk))
        JenisAbsen.masuk,
      if (pulang == null && !berhalangan && belumDiberi(JenisAbsen.pulang))
        JenisAbsen.pulang,
    ];
  }
}

/// Balasan `GET /absensi/harian`: semua guru aktif dan Kepala Sekolah di satu tanggal.
class AbsensiHarian {
  const AbsensiHarian({
    required this.tanggal,
    required this.alasan,
    required this.bisaBeriSusulan,
    required this.peserta,
  });

  factory AbsensiHarian.fromJson(Map<String, dynamic> json) {
    final tanggal = DateTime.parse(json['tanggal'] as String);
    final mulai = switch (json['tanggal_mulai']) {
      final String iso => DateTime.parse(iso),
      _ => null,
    };
    final alasan = json['tanggal_libur'] as bool
        ? 'Tanggal ini libur sekolah sehingga tidak ada absensi.'
        : !(json['hari_kerja'] as bool)
        ? 'Tanggal ini bukan hari kerja sehingga tidak ada absensi.'
        : mulai != null && tanggal.isBefore(mulai)
        ? 'Absensi baru berlaku mulai ${formatTanggal(mulai)}.'
        : null;
    final semua = [
      for (final p in (json['peserta'] as List).cast<Map<String, dynamic>>())
        PesertaAbsensi.fromJson(p, tanggal),
    ];
    return AbsensiHarian(
      tanggal: tanggal,
      alasan: alasan,
      bisaBeriSusulan: json['bisa_beri_susulan'] as bool,
      peserta: [
        for (final status in _urutan)
          for (final p in semua)
            if (p.status == status &&
                (alasan == null ||
                    p.hari.masuk != null ||
                    p.hari.pulang != null))
              p,
      ],
    );
  }

  /// Yang perlu perhatian lebih dulu. Null untuk yang belum absen.
  static const _urutan = [
    null,
    StatusAbsensi.tidakHadir,
    StatusAbsensi.terlambat,
    StatusAbsensi.izin,
    StatusAbsensi.sakit,
    StatusAbsensi.hadir,
    StatusAbsensi.lain,
  ];

  final DateTime tanggal;

  /// Sebab tidak ada absensi di tanggal ini, atau null di hari absensi biasa.
  final String? alasan;

  /// Keputusan backend: hanya hari ini dan hari kerja terakhir sebelumnya.
  final bool bisaBeriSusulan;

  /// Di luar hari absensi hanya yang ternyata punya catatan.
  final List<PesertaAbsensi> peserta;

  PesertaAbsensi? cari(int? id) => peserta.where((p) => p.id == id).firstOrNull;

  /// Tanpa Kepala Sekolah yang sedang masuk. Absennya sendiri tampil di Beranda.
  List<PesertaAbsensi> guru(int? idSendiri) => [
    for (final p in peserta)
      if (p.id != idSendiri) p,
  ];

  List<TindakanAbsen> tindakan(PesertaAbsensi p, {required bool diriSendiri}) {
    final HariAbsensi(:masuk, :pulang) = p.hari;
    final bisaDicatat = alasan == null;
    return [
      if (masuk != null) TindakanAbsen.koreksi,
      if (masuk == null && bisaDicatat) TindakanAbsen.catatMasuk,
      if ((p.status?.datang ?? false) && pulang == null && bisaDicatat)
        TindakanAbsen.catatPulang,
      if (bisaBeriSusulan && !diriSendiri && p.jenisSusulan.isNotEmpty)
        TindakanAbsen.susulan,
    ];
  }
}

/// "3 guru belum absen", kalimat pertama yang dicari di pagi hari.
String sebutBelumAbsen(List<PesertaAbsensi> guru) =>
    switch (guru.where((p) => p.status == null).length) {
      0 => 'Semua guru sudah tercatat',
      final n => '$n guru belum absen',
    };

/// Jumlah tiap status satu orang dalam satu bulan. `ringkasan` kosong kalau belum ada.
typedef RekapGuru = ({String nama, String ringkasan});

RekapGuru rekapGuruDariJson(Map<String, dynamic> json) {
  final tanpaPulang = json['tidak_absen_pulang'] as int;
  return (
    nama: (json['user'] as Map<String, dynamic>)['nama'] as String,
    ringkasan: [
      ringkasAbsensi((s) => json[s.nilaiApi] as int? ?? 0),
      if (tanpaPulang > 0) '$tanpaPulang kali tidak absen pulang',
    ].where((bagian) => bagian.isNotEmpty).join(', '),
  );
}
