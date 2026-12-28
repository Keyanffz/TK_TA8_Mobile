enum StatusAbsensiMurid {
  hadir('Hadir'),
  izin('Izin'),
  sakit('Sakit'),
  alpa('Alpa');

  const StatusAbsensiMurid(this.label);

  final String label;
}

/// "13 hadir, 1 sakit". Status yang tidak ada tidak disebut.
String ringkasStatus(Map<StatusAbsensiMurid, int> jumlah) => [
  for (final s in StatusAbsensiMurid.values)
    if (jumlah[s] case final n? when n > 0) '$n ${s.label.toLowerCase()}',
].join(', ');

/// Murid yang sekarang belajar di satu kelas.
typedef MuridKelas = ({int id, String nama, String panggilan, String? nis});

/// Murid di balasan `GET /kelas/{id}`, tanpa yang sudah pindah, lulus, atau keluar dari kelas itu.
List<MuridKelas> muridAktifDariJson(Map<String, dynamic> kelas) => [
  for (final m in (kelas['murid'] as List).cast<Map<String, dynamic>>())
    if (m['status'] == 'aktif' &&
        const {'aktif', 'naik', 'tinggal'}.contains(m['status_kelas']))
      (
        id: m['id'] as int,
        nama: m['nama_lengkap'] as String,
        panggilan: m['nama_panggilan'] as String,
        nis: m['nis'] as String?,
      ),
];

typedef CatatanMurid = ({StatusAbsensiMurid status, String keterangan});

const CatatanMurid _hadir = (status: StatusAbsensiMurid.hadir, keterangan: '');

/// Yang hadir tidak punya keterangan.
CatatanMurid _rapi(CatatanMurid c) => c.status == StatusAbsensiMurid.hadir
    ? _hadir
    : (status: c.status, keterangan: c.keterangan.trim());

/// Absensi satu murid di satu tanggal.
class BarisAbsensi {
  const BarisAbsensi({
    required this.id,
    required this.nama,
    required this.tersimpan,
    required this.isian,
    required this.aktif,
  });

  final int id;
  final String nama;

  /// Null kalau belum dicatat.
  final CatatanMurid? tersimpan;

  /// Yang tampil di layar. Bawaannya hadir.
  final CatatanMurid isian;

  /// False untuk murid yang sudah tidak di kelas ini. Absensinya hanya bisa dilihat.
  final bool aktif;

  bool get berubah => _rapi(isian) != (tersimpan ?? _hadir);

  BarisAbsensi _dengan(CatatanMurid isian) => BarisAbsensi(
    id: id,
    nama: nama,
    tersimpan: tersimpan,
    isian: isian,
    aktif: aktif,
  );
}

/// Absensi satu kelas di satu tanggal: yang tersimpan di backend dan yang sedang diisi guru.
class AbsensiKelas {
  const AbsensiKelas({required this.alasan, required this.murid});

  /// [idAktif] murid yang masih di kelas ini. Yang belum dicatat pasti masih aktif.
  factory AbsensiKelas.fromJson(
    Map<String, dynamic> json, {
    Set<int> idAktif = const {},
  }) => AbsensiKelas(
    alasan: json['bisa_dicatat'] as bool
        ? null
        : json['alasan'] as String? ??
              'Absensi tanggal ini tidak dapat dicatat.',
    murid: [
      for (final baris in (json['murid'] as List).cast<Map<String, dynamic>>())
        _baris(baris, idAktif),
    ],
  );

  static BarisAbsensi _baris(Map<String, dynamic> json, Set<int> idAktif) {
    final murid = json['murid'] as Map<String, dynamic>;
    final id = murid['id'] as int;
    final tersimpan = switch (json['status']) {
      // Status yang belum dikenal app sengaja jadi galat. Kalau diganti yang lain, menyimpan akan menimpanya.
      final String status => _rapi((
        status: StatusAbsensiMurid.values.byName(status),
        keterangan: json['keterangan'] as String? ?? '',
      )),
      _ => null,
    };
    return BarisAbsensi(
      id: id,
      nama: murid['nama_lengkap'] as String,
      tersimpan: tersimpan,
      isian: tersimpan ?? _hadir,
      aktif: tersimpan == null || idAktif.contains(id),
    );
  }

  /// Sebab tanggalnya tidak bisa dicatat, atau null kalau bisa.
  final String? alasan;
  final List<BarisAbsensi> murid;

  bool get tercatat => murid.any((m) => m.tersimpan != null);

  int get belumDicatat => murid.where((m) => m.tersimpan == null).length;

  bool get berubah => alasan == null && murid.any((m) => m.berubah);

  bool get perluDisimpan => alasan == null && (belumDicatat > 0 || berubah);

  String get ringkasan => ringkasStatus({
    for (final s in StatusAbsensiMurid.values)
      s: murid.where((m) => m.isian.status == s).length,
  });

  /// Isi `absensi` untuk `PUT`. Backend menolak kiriman yang kurang satu murid aktif, atau memuat yang sudah tidak aktif.
  List<Map<String, dynamic>> get kiriman => [
    for (final m in murid)
      if (m.aktif)
        {
          'murid_id': m.id,
          'status': m.isian.status.name,
          'keterangan': switch (_rapi(m.isian).keterangan) {
            '' => null,
            final teks => teks,
          },
        },
  ];

  AbsensiKelas _ganti(BarisAbsensi Function(BarisAbsensi) ubah) =>
      AbsensiKelas(alasan: alasan, murid: [for (final m in murid) ubah(m)]);

  AbsensiKelas ubah(int idMurid, CatatanMurid isian) =>
      _ganti((m) => m.id == idMurid ? m._dengan(isian) : m);

  AbsensiKelas tanpaPerubahan() =>
      _ganti((m) => m._dengan(m.tersimpan ?? _hadir));

  /// Isian yang belum disimpan di [lama] dipasang di data yang baru dimuat ini.
  AbsensiKelas teruskan(AbsensiKelas lama) {
    if (alasan != null) return this;
    final belumDisimpan = {
      for (final m in lama.murid)
        if (m.berubah) m.id: m.isian,
    };
    return _ganti(
      (m) => m.aktif ? m._dengan(belumDisimpan[m.id] ?? m.isian) : m,
    );
  }
}

/// Jumlah tiap status per murid dalam satu bulan.
class RekapKelas {
  const RekapKelas({required this.hariTercatat, required this.murid});

  factory RekapKelas.fromJson(Map<String, dynamic> json) => RekapKelas(
    hariTercatat: json['hari_tercatat'] as int,
    murid: [
      for (final m in (json['murid'] as List).cast<Map<String, dynamic>>())
        (
          nama: (m['murid'] as Map<String, dynamic>)['nama_lengkap'] as String,
          ringkasan: ringkasStatus({
            for (final s in StatusAbsensiMurid.values) s: m[s.name] as int,
          }),
        ),
    ],
  );

  final int hariTercatat;

  /// `ringkasan` kosong untuk murid yang belum pernah dicatat di bulan itu.
  final List<({String nama, String ringkasan})> murid;
}
