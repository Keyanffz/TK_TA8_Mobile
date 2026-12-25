import 'dart:io';

import 'package:app/data/services/pembuka_berkas.dart';

class PembukaPalsu implements PembukaBerkas {
  PembukaPalsu({this.buka = _berhasil});

  final Future<bool> Function() buka;
  final List<String> dibuka = [];
  int dibersihkan = 0;

  static Future<bool> _berhasil() async => true;

  @override
  Future<Directory> Function() get folderSementara =>
      () async => Directory.systemTemp;

  @override
  Future<File> tempat(String nama) async =>
      File('${Directory.systemTemp.path}/uji-$nama');

  @override
  Future<bool> bukaPdf(String nama, List<int> isi) {
    dibuka.add(nama);
    return buka();
  }

  @override
  Future<void> bersihkan() async => dibersihkan++;
}
