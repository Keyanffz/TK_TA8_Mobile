import 'package:material_ui/material_ui.dart';

/// Nilainya sama dengan token di `src/app/globals.css` repo TK_TA8_FE.
abstract final class Warna {
  static const latar = Color(0xFFFBF8F1);
  static const teks = Color(0xFF1F2A24);
  static const teksRedup = Color(0xFF5F6B63);
  static const kartu = Color(0xFFFFFFFF);
  static const garis = Color(0xFFE4DFD3);

  /// Lebih gelap dari `--input` web supaya batas isian mencapai kontras 3:1.
  static const garisIsian = Color(0xFF8F8875);

  static const hijau = Color(0xFF0D8905);
  static const hijauTua = Color(0xFF0A6E04);
  static const hijauLembut = Color(0xFFE6F4E1);
  static const bintang = Color(0xFFFFF001);

  static const bahaya = Color(0xFFB42318);
  static const bahayaLembut = Color(0xFFFDE8E6);
}
