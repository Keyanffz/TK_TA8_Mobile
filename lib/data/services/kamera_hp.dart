import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'penyimpanan.dart';

final kameraHpProvider = Provider<KameraHp>(
  (ref) => KameraHp(ref.watch(penyimpananProvider)),
);

/// Foto dari aplikasi kamera atau galeri HP, dikecilkan supaya di bawah batas 2 MB dari backend.
class KameraHp {
  KameraHp(
    this._penyimpanan, {
    ImagePicker? pemilih,
    this.folderSementara = getTemporaryDirectory,
    this.jedaPeriksa = const Duration(milliseconds: 400),
  }) : _pemilih = pemilih ?? ImagePicker();

  final Penyimpanan _penyimpanan;
  final ImagePicker _pemilih;
  final Future<Directory> Function() folderSementara;
  final Duration jedaPeriksa;

  /// Null kalau batal. [untuk] dikembalikan [tertinggal] kalau Android mematikan app selama kamera terbuka.
  Future<File?> ambil({required String untuk, bool galeri = false}) async {
    await _penyimpanan.tulis(KunciSimpan.fotoDitunggu, untuk);
    try {
      final foto = await _pemilih.pickImage(
        source: galeri ? ImageSource.gallery : ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (foto == null) return null;
      final berkas = File(foto.path);
      await buang(kecuali: berkas);
      return berkas;
    } finally {
      await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
    }
  }

  /// Foto yang diambil sesaat sebelum app dimatikan Android, atau null.
  /// Diperiksa saat app dibuka dan saat tampil lagi, karena hasil kamera bisa tertahan di balik layar aplikasi lain.
  Future<({String untuk, File foto})?> tertinggal() async {
    // image_picker menyimpan hasilnya sesaat setelah app tampil.
    for (var ke = 0; ke < 3; ke++) {
      if (ke > 0) await Future<void>.delayed(jedaPeriksa);
      final untuk = await _penyimpanan.baca(KunciSimpan.fotoDitunggu);
      if (untuk == null) return null;
      final foto = (await _pemilih.retrieveLostData()).file;
      final berkas = foto == null ? null : File(foto.path);
      // Yang disebut bisa foto lama yang sudah dibuang saat akun sebelumnya keluar.
      if (berkas != null && berkas.existsSync()) {
        await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
        await buang(kecuali: berkas);
        return (untuk: untuk, foto: berkas);
      }
    }
    return null;
  }

  /// Membuang foto dari alur yang tidak sempat ditutup, kecuali hasil kameranya masih ditunggu.
  Future<void> bersihkanSisa() async {
    if (await _penyimpanan.baca(KunciSimpan.fotoDitunggu) == null) {
      await buang();
    }
  }

  static final _hasilPemilih = RegExp(r'^(scaled_|[0-9a-f]{8}-[0-9a-f]{4}-)');

  /// image_picker menaruh hasil dan file antaranya di folder sementara app, dan tidak menghapusnya.
  Future<void> buang({File? kecuali}) async {
    try {
      await for (final isi in (await folderSementara()).list()) {
        if (_hasilPemilih.hasMatch(
              isi.uri.pathSegments.lastWhere((s) => s.isNotEmpty),
            ) &&
            !(kecuali?.path.startsWith(isi.path) ?? false)) {
          await isi.delete(recursive: true);
        }
      }
    } on Exception catch (_) {
      // Sisa foto dibuang lagi di absen berikutnya dan saat keluar.
    }
  }
}
