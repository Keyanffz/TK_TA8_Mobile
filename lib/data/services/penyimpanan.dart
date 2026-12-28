import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final penyimpananProvider = Provider<Penyimpanan>(
  (ref) => const Penyimpanan(FlutterSecureStorage()),
);

enum KunciSimpan { token, anakTerpilih, pushDitawarkan, fotoDitunggu }

/// Terenkripsi dengan kunci dari Android Keystore.
///
/// Keystore bisa gagal, misalnya setelah HP dipulihkan dari cadangan. Kegagalannya tidak boleh menghentikan app:
/// sesi tetap jalan selama app terbuka, dan wali masuk lagi saat membukanya berikutnya.
class Penyimpanan {
  const Penyimpanan(this._simpanan);

  final FlutterSecureStorage _simpanan;

  Future<String?> baca(KunciSimpan kunci) =>
      _coba(() => _simpanan.read(key: kunci.name));

  Future<void> tulis(KunciSimpan kunci, String nilai) =>
      _coba(() => _simpanan.write(key: kunci.name, value: nilai));

  Future<void> hapus(KunciSimpan kunci) =>
      _coba(() => _simpanan.delete(key: kunci.name));

  Future<void> kosongkan() => _coba(_simpanan.deleteAll);

  Future<T?> _coba<T>(Future<T?> Function() aksi) async {
    try {
      return await aksi();
    } on PlatformException {
      return null;
    }
  }
}
