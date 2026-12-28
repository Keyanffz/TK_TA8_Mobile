import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

final pembukaBerkasProvider = Provider<PembukaBerkas>(
  (ref) => const PembukaBerkas(),
);

class PembukaBerkas {
  const PembukaBerkas({this.folderSementara = getTemporaryDirectory});

  static const _saluran = MethodChannel('pembaruan');

  final Future<Directory> Function() folderSementara;

  /// Menyimpan di folder sementara app lalu membukanya dengan aplikasi lain. False kalau tidak ada yang bisa.
  Future<bool> bukaPdf(String nama, List<int> isi) async {
    final berkas = await tempat(nama);
    await berkas.writeAsBytes(isi, flush: true);
    final hasil = await OpenFilex.open(berkas.path, type: 'application/pdf');
    return switch (hasil.type) {
      ResultType.done => true,
      ResultType.noAppToOpen => false,
      _ => throw FileSystemException(hasil.message, berkas.path),
    };
  }

  /// Membuka layar pembaruan milik Android. False kalau APK itu bukan app ini, lalu filenya dibuang.
  Future<bool> pasang(File apk) async {
    final sama = await _saluran.invokeMethod<bool>(
      'samaDenganAppIni',
      apk.path,
    );
    if (sama != true) {
      await apk.delete();
      return false;
    }
    final hasil = await OpenFilex.open(
      apk.path,
      type: 'application/vnd.android.package-archive',
    );
    if (hasil.type != ResultType.done) {
      throw FileSystemException(hasil.message, apk.path);
    }
    return true;
  }

  /// Berkas bernama [nama] di folder yang dihapus saat keluar. Belum tentu sudah ada.
  Future<File> tempat(String nama) async {
    final folder = await (await _folder()).create(recursive: true);
    return File('${folder.path}/$nama');
  }

  Future<void> hapus(String nama) async {
    final berkas = await tempat(nama);
    if (berkas.existsSync()) await berkas.delete();
  }

  /// Dipanggil saat keluar, supaya berkas satu keluarga tidak tertinggal untuk pemakai HP berikutnya.
  Future<void> bersihkan() async {
    try {
      final folder = await _folder();
      if (folder.existsSync()) await folder.delete(recursive: true);
    } on Exception catch (_) {
      // Gagal menghapus tidak boleh menahan proses keluar.
    }
  }

  Future<Directory> _folder() async =>
      Directory('${(await folderSementara()).path}/berkas');
}
