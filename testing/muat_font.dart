import 'package:flutter/services.dart';

/// Untuk test letak: huruf bawaan test jauh lebih lebar dari font sekolah.
/// Jangan dipakai di test kontras, karena `textContrastGuideline` salah membaca warna huruf yang tipis.
Future<void> muatFontSekolah() async {
  for (final (nama, berkas) in [
    ('Andika', ['Andika-Regular', 'Andika-Bold']),
    ('Baloo2', ['Baloo2']),
  ]) {
    final pemuat = FontLoader(nama);
    for (final b in berkas) {
      pemuat.addFont(rootBundle.load('assets/font/$b.ttf'));
    }
    await pemuat.load();
  }
}
