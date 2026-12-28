import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../../utils/format.dart';
import 'kelas_view_model.dart';

/// Menanyakan dulu kalau ada absensi murid yang belum disimpan, lalu membuangnya. False kalau pengguna tetap di sana.
Future<bool> tinggalkanIsian(BuildContext context, WidgetRef ref) async {
  if (ref.read(simpanAbsensiProvider).mengirim) return false;
  final lembar = ref.read(belumDisimpanProvider);
  if (lembar != null) {
    final buang = await showDialog<bool>(
      context: context,
      builder: (konteks) => AlertDialog(
        title: const Text('Buang perubahan absensi?'),
        content: Text(
          'Absensi murid ${formatTanggal(lembar.tanggal)} sudah diubah, tetapi belum disimpan.',
        ),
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
    );
    if (buang != true || !context.mounted) return false;
    ref.read(absensiKelasProvider(lembar).notifier).buangPerubahan();
  }
  ref.read(simpanAbsensiProvider.notifier).hapusGalat();
  return true;
}

Future<void> bukaKelas(BuildContext context, WidgetRef ref, int id) async {
  if (ref.read(belumDisimpanProvider)?.kelas != id &&
      !await tinggalkanIsian(context, ref)) {
    return;
  }
  if (context.mounted) context.go(Rute.kelasDiampu(id));
}
