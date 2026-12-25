import 'package:material_ui/material_ui.dart';

/// Memeriksa semua isian. Kalau benar keyboard ditutup, kalau salah halaman bergulir ke isian salah yang pertama.
bool periksaForm(GlobalKey<FormState> form) {
  final salah = form.currentState!.validateGranularly();
  if (salah.isEmpty) {
    FocusManager.instance.primaryFocus?.unfocus();
    return true;
  }
  Scrollable.ensureVisible(
    salah.first.context,
    alignment: 0.2,
    duration: const Duration(milliseconds: 200),
  );
  return false;
}
