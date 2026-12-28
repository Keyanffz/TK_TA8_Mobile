import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/beranda_guru.dart';
import '../../domain/models/kelas.dart';
import '../../utils/format.dart';
import '../services/klien_api.dart';

final kelasRepositoryProvider = Provider<KelasRepository>(
  (ref) => KelasRepository(ref.watch(klienApiProvider)),
);

/// Kelas, murid, dan absensinya. Guru hanya mendapat kelas yang diampunya.
class KelasRepository {
  const KelasRepository(this._klien);

  final KlienApi _klien;

  /// Kelas di tahun ajaran yang sedang berjalan.
  Future<List<KelasDiampu>> aktif() => _klien.get(
    '/kelas',
    (data) => [
      for (final k in (data as List).cast<Map<String, dynamic>>())
        if ((k['tahun_ajaran'] as Map<String, dynamic>)['is_aktif'] as bool)
          (
            id: k['id'] as int,
            nama: k['nama'] as String,
            jumlahMurid: k['jumlah_murid'] as int,
          ),
    ],
    query: {'per_page': 100},
  );

  Future<List<MuridKelas>> murid(int kelas) => _klien.get(
    '/kelas/$kelas',
    (data) => muridAktifDariJson(data as Map<String, dynamic>),
  );

  Future<AbsensiKelas> absensi(int kelas, DateTime tanggal) async {
    final json = await _klien.get(
      '/kelas/$kelas/absensi-murid',
      (data) => data as Map<String, dynamic>,
      query: {'tanggal': tanggalApi(tanggal)},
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
    isi: {'tanggal': tanggalApi(tanggal), 'absensi': absensi.kiriman},
  );

  Future<RekapKelas> rekap(int kelas, DateTime bulan) => _klien.get(
    '/kelas/$kelas/absensi-murid/rekap',
    (data) => RekapKelas.fromJson(data as Map<String, dynamic>),
    query: {'bulan': tanggalApi(bulan).substring(0, 7)},
  );
}
