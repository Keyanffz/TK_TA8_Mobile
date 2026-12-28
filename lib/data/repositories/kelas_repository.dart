import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/kelas.dart';
import '../services/klien_api.dart';

final kelasRepositoryProvider = Provider<KelasRepository>(
  (ref) => KelasRepository(ref.watch(klienApiProvider)),
);

/// Murid dan absensi di kelas yang diampu guru.
class KelasRepository {
  const KelasRepository(this._klien);

  final KlienApi _klien;

  Future<List<MuridKelas>> murid(int kelas) => _klien.get(
    '/kelas/$kelas',
    (data) => muridAktifDariJson(data as Map<String, dynamic>),
  );

  Future<AbsensiKelas> absensi(int kelas, DateTime tanggal) async {
    final json = await _klien.get(
      '/kelas/$kelas/absensi-murid',
      (data) => data as Map<String, dynamic>,
      query: {'tanggal': _tanggal(tanggal)},
    );
    final data = AbsensiKelas.fromJson(json);
    if (!data.tercatat) return data;
    // Absensi yang sudah tercatat juga memuat murid yang sesudahnya pindah, dan balasannya tidak membedakan mereka.
    final aktif = await murid(kelas);
    return AbsensiKelas.fromJson(json, idAktif: {for (final m in aktif) m.id});
  }

  /// Hasilnya keadaan yang tersimpan di backend sesudahnya.
  Future<AbsensiKelas> simpanAbsensi(
    int kelas,
    DateTime tanggal,
    AbsensiKelas absensi,
  ) => _klien.put(
    '/kelas/$kelas/absensi-murid',
    (data) => AbsensiKelas.fromJson(
      data as Map<String, dynamic>,
      idAktif: {
        for (final m in absensi.murid)
          if (m.aktif) m.id,
      },
    ),
    isi: {'tanggal': _tanggal(tanggal), 'absensi': absensi.kiriman},
  );

  Future<RekapKelas> rekap(int kelas, DateTime bulan) => _klien.get(
    '/kelas/$kelas/absensi-murid/rekap',
    (data) => RekapKelas.fromJson(data as Map<String, dynamic>),
    query: {'bulan': _tanggal(bulan).substring(0, 7)},
  );

  static String _tanggal(DateTime t) => t.toIso8601String().substring(0, 10);
}
