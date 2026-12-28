import 'dart:io';

import 'package:app/data/services/pembuka_berkas.dart';

class PembukaPalsu implements PembukaBerkas {
  PembukaPalsu({this.buka = _berhasil, this.apkAsli = true});

  final Future<bool> Function() buka;
  final List<String> dibuka = [];
  final List<File> dipasang = [];

  /// Jawaban pemeriksaan tanda tangan oleh Android.
  bool apkAsli;
  int dibersihkan = 0;
  final List<String> dihapus = [];

  static Future<bool> _berhasil() async => true;

  @override
  Future<Directory> Function() get folderSementara =>
      () async => Directory.systemTemp;

  @override
  Future<File> tempat(String nama) async =>
      File('${Directory.systemTemp.path}/uji-$nama');

  @override
  Future<void> hapus(String nama) async {
    dihapus.add(nama);
    final berkas = await tempat(nama);
    if (berkas.existsSync()) await berkas.delete();
  }

  @override
  Future<bool> bukaPdf(String nama, List<int> isi) {
    dibuka.add(nama);
    return buka();
  }

  @override
  Future<bool> pasang(File apk) async {
    if (apkAsli) dipasang.add(apk);
    return apkAsli;
  }

  @override
  Future<void> bersihkan() async => dibersihkan++;
}
