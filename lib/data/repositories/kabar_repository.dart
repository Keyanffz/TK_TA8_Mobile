import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/agenda.dart';
import '../../domain/models/kegiatan.dart';
import '../../domain/models/pengumuman.dart';
import '../services/klien_api.dart';

final kabarRepositoryProvider = Provider<KabarRepository>(
  (ref) => KabarRepository(ref.watch(klienApiProvider)),
);

/// Kegiatan kelas, pengumuman, dan agenda sekolah.
class KabarRepository {
  const KabarRepository(this._klien);

  final KlienApi _klien;

  /// Kegiatan kelas semua anak, terbaru dulu.
  Future<HalamanData<Kegiatan>> kegiatan(int halaman) =>
      _klien.daftar('/kegiatan', Kegiatan.fromJson, halaman: halaman);

  Future<Kegiatan> satuKegiatan(int id) => _klien.get(
    '/kegiatan/$id',
    (data) => Kegiatan.fromJson(data as Map<String, dynamic>),
  );

  /// Yang disematkan sekolah di atas, lalu terbaru dulu.
  Future<HalamanData<Pengumuman>> pengumuman(int halaman) =>
      _klien.daftar('/pengumuman', Pengumuman.fromJson, halaman: halaman);

  Future<Pengumuman> satuPengumuman(int id) => _klien.get(
    '/pengumuman/$id',
    (data) => Pengumuman.fromJson(data as Map<String, dynamic>),
  );

  /// Detailnya diambil ulang dulu, karena alamat lampiran hanya berlaku 30 menit.
  Future<List<int>> lampiran(int idPengumuman) async {
    final segar = await satuPengumuman(idPengumuman);
    return _klien.unduhTautan(segar.lampiran!.url);
  }

  Future<List<Agenda>> agenda(DateTime bulan) => _klien.get(
    '/agenda',
    (data) => [
      for (final a in data as List) Agenda.fromJson(a as Map<String, dynamic>),
    ],
    query: {'bulan': '${bulan.year}-${'${bulan.month}'.padLeft(2, '0')}'},
  );
}
