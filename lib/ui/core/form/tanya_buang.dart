import 'package:material_ui/material_ui.dart';

/// Menanyakan dulu sebelum isian yang belum disimpan hilang. False kalau pengguna memilih kembali.
Future<bool> tanyaBuang(
  BuildContext context, {
  required String judul,
  required String isi,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (konteks) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(konteks, false),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(konteks, true),
            child: const Text('Buang'),
          ),
        ],
      ),
    ) ??
    false;
