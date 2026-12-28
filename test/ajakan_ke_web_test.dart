import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../testing/tulisan_app.dart';

/// App tidak boleh menyuruh pengguna pindah ke web (permintaan Key 2026-12-28).
void main() {
  final ajakan = RegExp(
    r'\b(web|website|situs|browser|peramban|laptop|komputer)\b',
    caseSensitive: false,
  );

  test('tidak ada tulisan di app yang menyebut web', () {
    expect(temukanTulisan(ajakan), isEmpty);
  });

  test('alamat web hanya dipakai untuk memeriksa update', () {
    final pemakai = [
      for (final berkas in Directory('lib').listSync(recursive: true))
        if (berkas is File && berkas.readAsStringSync().contains('alamatWeb'))
          berkas.uri.pathSegments.last,
    ]..sort();
    expect(pemakai, ['konfigurasi.dart', 'pembaruan_repository.dart']);
  });

  test('penjaganya mengenali kalimat yang dilarang', () {
    expect(tulisan("const Text('Lengkapi di Web'),").single, matches(ajakan));
    expect(tulisan("  /// Tetap 'di web'."), isEmpty);
  });
}
