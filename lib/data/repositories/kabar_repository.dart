import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/agenda.dart';
import '../../domain/models/kegiatan.dart';
import '../../domain/models/pengumuman.dart';
import '../services/galat_api.dart';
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

  /// Hasilnya id kegiatan yang baru.
  Future<int> tambahKegiatan(
    int kelas,
    IsianKegiatan isian,
    List<Uint8List> foto, {
    required void Function(double terkirim) saatMaju,
  }) => _klien.kirimBanyakFoto(
    '/kegiatan',
    foto,
    _id,
    isi: {'kelas_id': kelas, ...kirimanKegiatan(isian)},
    saatMaju: saatMaju,
  );

  /// Id kegiatan yang sama persis dengan [isian], kalau baru saja tersimpan. Untuk kiriman yang balasannya hilang di jalan.
  Future<int?> cariKegiatan(
    int kelas,
    IsianKegiatan isian, {
    required int? idGuru,
    required int jumlahFoto,
  }) async {
    final terbaru = await _klien.get(
      '/kegiatan',
      (data) => [
        for (final k in data as List)
          Kegiatan.fromJson(k as Map<String, dynamic>),
      ],
      query: {'filter[kelas_id]': kelas, 'sort': '-created_at', 'per_page': 5},
    );
    return terbaru
        .where(
          (k) =>
              k.idGuru == idGuru &&
              k.foto.length == jumlahFoto &&
              k.isian == isian,
        )
        .firstOrNull
        ?.id;
  }

  Future<void> ubahKegiatan(int id, IsianKegiatan isian) =>
      _klien.put('/kegiatan/$id', (_) {}, isi: kirimanKegiatan(isian));

  Future<void> hapusKegiatan(int id) =>
      _klien.perintah('DELETE', '/kegiatan/$id');

  Future<void> tambahFotoKegiatan(
    int id,
    List<Uint8List> foto, {
    required void Function(double terkirim) saatMaju,
  }) => _klien.kirimBanyakFoto(
    '/kegiatan/$id/foto',
    foto,
    (_) {},
    saatMaju: saatMaju,
  );

  /// Yang sudah tidak ada dianggap berhasil, misalnya karena balasan sebelumnya hilang di jalan.
  Future<void> hapusFotoKegiatan(int idFoto) async {
    try {
      await _klien.perintah('DELETE', '/kegiatan-foto/$idFoto');
    } on GalatApi catch (galat) {
      if (galat.kode != KodeGalat.tidakDitemukan) rethrow;
    }
  }

  static int _id(dynamic data) => (data as Map<String, dynamic>)['id'] as int;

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
