import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

final pembukaBerkasProvider = Provider<PembukaBerkas>(
  (ref) => const PembukaBerkas(),
);

class PembukaBerkas {
  const PembukaBerkas({this.folderSementara = getTemporaryDirectory});

  final Future<Directory> Function() folderSementara;

  /// Menyimpan di folder sementara app lalu membukanya dengan aplikasi lain. False kalau tidak ada yang bisa.
  Future<bool> bukaPdf(String nama, List<int> isi) async {
    final folder = await (await _folder()).create(recursive: true);
    final berkas = File('${folder.path}/$nama');
    await berkas.writeAsBytes(isi, flush: true);
    final hasil = await OpenFilex.open(berkas.path, type: 'application/pdf');
    return switch (hasil.type) {
      ResultType.done => true,
      ResultType.noAppToOpen => false,
      _ => throw FileSystemException(hasil.message, berkas.path),
    };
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
