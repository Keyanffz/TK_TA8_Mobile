import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/konfigurasi.dart';
import '../../domain/models/versi_app.dart';
import '../services/galat_api.dart';
import '../services/klien_api.dart';
import '../services/pembuka_berkas.dart';

final pembaruanRepositoryProvider = Provider<PembaruanRepository>(
  (ref) => PembaruanRepository(
    ref.watch(klienApiProvider),
    ref.watch(pembukaBerkasProvider),
  ),
);

/// Versi app yang terakhir dirilis. Cara merilisnya di `docs/rilis.md`.
class PembaruanRepository {
  const PembaruanRepository(this._klien, this._berkas);

  final KlienApi _klien;
  final PembukaBerkas _berkas;

  Future<VersiApp> terbaru() async {
    final isi = await _klien.unduhTautan('$alamatWeb/aplikasi/versi.json');
    try {
      return VersiApp.fromJson(
        jsonDecode(utf8.decode(isi)) as Map<String, dynamic>,
      );
    } on FormatException {
      // Wi-Fi yang minta login dulu membalas 200 berisi halaman HTML.
      throw const GalatApi.jaringan();
    }
  }

  /// APK yang sudah utuh di HP dipakai lagi, karena wali bisa kembali dari layar izin Android tanpa memasangnya.
  Future<File> unduh(
    VersiApp versi, {
    required void Function(double bagian) saatMaju,
  }) async {
    final apk = await _berkas.tempat(_nama(versi.kode));
    bool utuh() => apk.existsSync() && apk.lengthSync() == versi.ukuran;
    if (utuh()) return apk;

    // Membuang APK versi sebelumnya. Foto yang ikut terhapus akan diunduh lagi saat dibuka.
    await _berkas.bersihkan();
    await _klien.unduhKeFile(
      '$alamatWeb/aplikasi/tk-ta8.apk',
      apk.path,
      saatMaju: (diterima) => saatMaju(diterima / versi.ukuran),
    );
    if (!utuh()) throw const GalatApi.jaringan();
    return apk;
  }

  /// APK versi yang sudah terpasang tidak dipakai lagi, dan ukurannya puluhan MB.
  Future<void> buangTerpasang(int kode) => _berkas.hapus(_nama(kode));

  static String _nama(int kode) => 'tk-ta8-$kode.apk';
}
