import 'package:material_ui/material_ui.dart';

import 'warna.dart';

const _huruf = 'Gabarito';

/// Untuk NIS, password, dan nomor tagihan: 0 dan O, juga l, I, dan 1, tidak bisa tertukar.
const hurufKode = TextStyle(fontFamily: 'AtkinsonNext');

/// Untuk tombol teks yang rata kiri dengan teks atau isian di atasnya.
final tombolTeksRata = TextButton.styleFrom(
  padding: EdgeInsets.zero,
  alignment: Alignment.centerLeft,
);

OutlineInputBorder _garisIsian(Color warna, [double tebal = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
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
    // Dipakai FilledButton.tonal.
    secondaryContainer: Warna.hijauLembut,
    onSecondaryContainer: Warna.hijauTua,
    surface: Warna.latar,
    onSurface: Warna.teks,
    onSurfaceVariant: Warna.teksRedup,
    outline: Warna.garis,
    outlineVariant: Warna.garis,
    error: Warna.bahaya,
    onError: Colors.white,
  ),
  scaffoldBackgroundColor: Warna.latar,
  fontFamily: _huruf,
  // Bawaan Material merenggangkan huruf sampai 0,5 dan membuat baris pendek terlihat renggang.
  textTheme: const TextTheme(
    displaySmall: TextStyle(
      fontSize: 36,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w800,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w800,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      height: 1.25,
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
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Warna.kartu,
    indicatorColor: Warna.hijau,
    iconTheme: WidgetStateProperty.resolveWith(
      (keadaan) => IconThemeData(
        color: keadaan.contains(WidgetState.selected)
            ? Colors.white
            : Warna.teksRedup,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (keadaan) => TextStyle(
        fontFamily: _huruf,
        fontSize: 14,
        letterSpacing: 0,
        color: keadaan.contains(WidgetState.selected)
            ? Warna.hijauTua
            : Warna.teksRedup,
        fontWeight: keadaan.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w400,
      ),
    ),
  ),
  dividerTheme: const DividerThemeData(color: Warna.garis),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: Warna.kartu,
    surfaceTintColor: Colors.transparent,
    elevation: 6,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Warna.kartu,
    titleTextStyle: TextStyle(
      fontFamily: _huruf,
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: Warna.teks,
    ),
    contentTextStyle: TextStyle(
      fontFamily: _huruf,
      fontSize: 16,
      height: 1.4,
      color: Warna.teks,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Warna.hijauTua,
      minimumSize: const Size(48, 48),
    ),
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: SegmentedButton.styleFrom(
      foregroundColor: Warna.teks,
      selectedForegroundColor: Colors.white,
      selectedBackgroundColor: Warna.hijau,
      side: const BorderSide(color: Warna.garisIsian),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      minimumSize: const Size(48, 48),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);
