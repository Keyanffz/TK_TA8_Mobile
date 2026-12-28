import 'package:flutter_test/flutter_test.dart';

import '../testing/tulisan_app.dart';

/// Bahasa di app resmi dan baku (permintaan Key 2026-12-28). Padanannya di bagian Voice & Content DESIGN.md.
void main() {
  // "bisa" sudah mencakup "tidak bisa". "jadi", "lewat", dan "dulu" tidak ikut, karena ada pemakaian yang baku.
  final takFormal = RegExp(
    r'\b(kalau|pakai|dipakai|memakai|bisa|supaya|tadi|punya|halo)\b',
    caseSensitive: false,
  );

  test('tulisan di app memakai bahasa formal', () {
    expect(temukanTulisan(takFormal), isEmpty);
  });

  test('penjaganya mengenali kata yang tidak formal', () {
    for (final kalimat in [
      'Hubungi sekolah kalau perlu.',
      'Pakai nomor yang aktif.',
      'Foto ini tidak bisa dibuka.',
    ]) {
      expect(tulisan("Text('$kalimat')").single, matches(takFormal));
    }
    expect(
      tulisan("final bisaKembali = json['dipakai_at'];").single,
      isNot(matches(takFormal)),
    );
  });
}
