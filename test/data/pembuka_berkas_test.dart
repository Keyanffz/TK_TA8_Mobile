import 'dart:io';

import 'package:app/data/services/pembuka_berkas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bersihkan hanya menghapus folder berkas milik app', () async {
    final sementara = await Directory.systemTemp.createTemp('uji_berkas');
    addTearDown(() => sementara.delete(recursive: true));
    final kwitansi = File('${sementara.path}/berkas/kwitansi.pdf')
      ..createSync(recursive: true);
    final lain = File('${sementara.path}/lain.txt')..createSync();

    final pembuka = PembukaBerkas(folderSementara: () async => sementara);
    await pembuka.bersihkan();
    await pembuka.bersihkan();

    expect(kwitansi.existsSync(), isFalse);
    expect(lain.existsSync(), isTrue);
  });

  test('gagal membersihkan tidak melempar galat', () {
    final pembuka = PembukaBerkas(
      folderSementara: () async => throw const FileSystemException('rusak'),
    );
    expect(pembuka.bersihkan(), completes);
  });
}
