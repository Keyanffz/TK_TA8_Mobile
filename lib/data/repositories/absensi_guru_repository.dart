import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/absensi.dart';
import '../../domain/models/absensi_guru.dart';
import '../../utils/format.dart';
import '../services/klien_api.dart';

final absensiGuruRepositoryProvider = Provider<AbsensiGuruRepository>(
  (ref) => AbsensiGuruRepository(ref.watch(klienApiProvider)),
);

/// Absensi semua guru, untuk Kepala Sekolah. Hasil tiap perubahan adalah kalimat dari backend.
class AbsensiGuruRepository {
  const AbsensiGuruRepository(this._klien);

  final KlienApi _klien;

  Future<AbsensiHarian> harian(DateTime tanggal) => _klien.get(
    '/absensi/harian',
    (data) => AbsensiHarian.fromJson(data as Map<String, dynamic>),
    query: {'tanggal': tanggalApi(tanggal)},
  );

  Future<List<RekapGuru>> rekap(DateTime bulan) => _klien.get(
    '/absensi/rekap',
    (data) => [
      for (final satu in data as List)
        rekapGuruDariJson(satu as Map<String, dynamic>),
    ],
    query: {'bulan': tanggalApi(bulan).substring(0, 7)},
  );

  /// Satu orang dalam satu bulan, terbaru dulu.
  Future<List<HariAbsensi>> riwayat(int idAkun, DateTime bulan) => _klien.get(
    '/absensi',
    (data) => kelompokkanPerHari([
      for (final satu in data as List)
        Absensi.fromJson(satu as Map<String, dynamic>),
    ]),
    query: {'user_id': idAkun, 'bulan': tanggalApi(bulan).substring(0, 7)},
  );

  /// Nomor HP guru, kuncinya id akun. Yang nomornya kosong tidak ada di sini.
  Future<Map<int, String>> nomorHp() => _klien.get(
    '/guru',
    (data) => {
      for (final guru in (data as List).cast<Map<String, dynamic>>())
        if (guru['user'] case {'id': final int id, 'no_hp': final String noHp})
          id: noHp,
    },
    query: {'per_page': 100},
  );

  Future<List<int>> foto(int idAbsensi) =>
      _klien.unduh('/absensi/$idAbsensi/foto');

  Future<List<int>> lampiran(String url) => _klien.unduhTautan(url);

  Future<String> koreksi(
    int idAbsensi, {
    required StatusAbsensi status,
    required String catatan,
    Uint8List? lampiran,
  }) => _simpan('PATCH', '/absensi/$idAbsensi/koreksi', {
    'status': status.nilaiApi,
    'catatan': catatan,
  }, lampiran);

  /// Absen yang terlupa. [status] hanya untuk absen masuk.
  Future<String> catat({
    required int idGuru,
    required DateTime tanggal,
    required JenisAbsen jenis,
    required String catatan,
    StatusAbsensi? status,
    Uint8List? lampiran,
  }) => _simpan('POST', '/absensi/koreksi', {
    'user_id': idGuru,
    'tanggal': tanggalApi(tanggal),
    'jenis': jenis.name,
    'status': ?status?.nilaiApi,
    'catatan': catatan,
  }, lampiran);

  Future<String> beriSusulan({
    required int idGuru,
    required DateTime tanggal,
    required JenisAbsen jenis,
    required String catatan,
  }) => _klien.perintah(
    'POST',
    '/absensi/susulan',
    isi: {
      'user_id': idGuru,
      'tanggal': tanggalApi(tanggal),
      'jenis': jenis.name,
      'catatan': catatan,
    },
  );

  Future<String> cabutSusulan(int idAkses) =>
      _klien.perintah('DELETE', '/absensi/susulan/$idAkses');

  Future<String> _simpan(
    String metode,
    String path,
    Map<String, dynamic> isi,
    Uint8List? lampiran,
  ) => lampiran == null
      ? _klien.perintah(metode, path, isi: isi)
      : _klien.kirimFoto(
          path,
          lampiran,
          metode: metode,
          bidang: 'lampiran',
          isi: isi,
        );
}
