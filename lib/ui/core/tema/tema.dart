import 'package:material_ui/material_ui.dart';

import 'warna.dart';

const _hurufJudul = 'Baloo2';

OutlineInputBorder _garisIsian(Color warna, [double tebal = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: warna, width: tebal),
    );

final temaTk = ThemeData(
  // Skema ditulis langsung: ColorScheme.fromSeed menggeser hijau logo.
  colorScheme: const ColorScheme.light(
    primary: Warna.hijau,
    onPrimary: Colors.white,
    primaryContainer: Warna.hijauLembut,
    onPrimaryContainer: Warna.hijauTua,
    secondary: Warna.hijauTua,
    onSecondary: Colors.white,
    surface: Warna.latar,
    onSurface: Warna.teks,
    onSurfaceVariant: Warna.teksRedup,
    outline: Warna.garis,
    error: Warna.bahaya,
    onError: Colors.white,
  ),
  scaffoldBackgroundColor: Warna.latar,
  fontFamily: 'Andika',
  // Bawaan Material merenggangkan huruf sampai 0,5; Andika sudah lebar dari asalnya.
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      fontFamily: _hurufJudul,
      fontSize: 28,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w800,
    ),
    titleLarge: TextStyle(
      fontFamily: _hurufJudul,
      fontSize: 20,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.4, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 14, height: 1.4, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 14, height: 1.3, letterSpacing: 0),
    labelLarge: TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Warna.kartu,
    helperMaxLines: 3,
    errorMaxLines: 3,
    helperStyle: const TextStyle(fontSize: 14, color: Warna.teksRedup),
    errorStyle: const TextStyle(fontSize: 14, color: Warna.bahaya),
    border: _garisIsian(Warna.garisIsian),
    enabledBorder: _garisIsian(Warna.garisIsian),
    focusedBorder: _garisIsian(Warna.hijauTua, 2),
    errorBorder: _garisIsian(Warna.bahaya),
    focusedErrorBorder: _garisIsian(Warna.bahaya, 2),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Warna.hijauTua,
      minimumSize: const Size(48, 48),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
);
