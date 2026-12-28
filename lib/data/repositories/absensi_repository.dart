import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/absensi.dart';
import '../services/klien_api.dart';

final absensiRepositoryProvider = Provider<AbsensiRepository>(
  (ref) => AbsensiRepository(ref.watch(klienApiProvider)),
);

/// Absensi milik guru atau Kepala Sekolah yang sedang masuk.
class AbsensiRepository {
  const AbsensiRepository(this._klien);

  final KlienApi _klien;

  Future<AbsensiHariIni> hariIni() => _klien.get(
    '/absensi/hari-ini',
    (data) => AbsensiHariIni.fromJson(data as Map<String, dynamic>),
  );

  /// Satu bulan, terbaru dulu.
  Future<List<HariAbsensi>> riwayat(DateTime bulan) => _klien.get(
    '/absensi',
    (data) => kelompokkanPerHari([
      for (final satu in data as List)
        Absensi.fromJson(satu as Map<String, dynamic>),
    ]),
    query: {'bulan': '${bulan.year}-${'${bulan.month}'.padLeft(2, '0')}'},
  );

  /// [posisi] null untuk izin dan sakit. Hasilnya kalimat dari backend.
  Future<String> absen({
    required JenisAbsen jenis,
    required Uint8List foto,
    Posisi? posisi,
    StatusAbsensi? berhalangan,
    String keterangan = '',
  }) => _klien.kirimFoto(
    '/absensi',
    foto,
    isi: {
      'jenis': jenis.name,
      'status': ?berhalangan?.nilaiApi,
      if (keterangan.isNotEmpty) 'keterangan': keterangan,
      if (posisi != null) ...{
        'latitude': posisi.latitude,
        'longitude': posisi.longitude,
        'akurasi': posisi.akurasi,
      },
    },
  );

  Future<String> susulan(int idAkses, Uint8List foto) =>
      _klien.kirimFoto('/absensi/susulan/$idAkses/absen', foto);
}
