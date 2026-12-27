import 'dart:io';

import 'package:app/data/services/pembuka_berkas.dart';
import 'package:flutter/services.dart';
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

  test('APK yang ditolak pemeriksaan tanda tangan dibuang', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('pembaruan'),
          (_) async => false,
        );
    final sementara = await Directory.systemTemp.createTemp('uji_berkas');
    addTearDown(() => sementara.delete(recursive: true));
    final apk = File('${sementara.path}/palsu.apk')..createSync();

    expect(await const PembukaBerkas().pasang(apk), isFalse);
    expect(apk.existsSync(), isFalse);
  });

  test('gagal membersihkan tidak melempar galat', () {
    final pembuka = PembukaBerkas(
      folderSementara: () async => throw const FileSystemException('rusak'),
    );
    expect(pembuka.bersihkan(), completes);
  });
}
