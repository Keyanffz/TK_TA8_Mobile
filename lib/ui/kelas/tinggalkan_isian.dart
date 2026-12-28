import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/form/tanya_buang.dart';
import 'kelas_view_model.dart';

/// Menanyakan dulu kalau ada absensi murid yang belum disimpan, lalu membuangnya. False kalau pengguna tetap di sana.
Future<bool> tinggalkanIsian(BuildContext context, WidgetRef ref) async {
  if (ref.read(simpanAbsensiProvider).mengirim) return false;
  final lembar = ref.read(belumDisimpanProvider);
  if (lembar != null) {
    final buang = await tanyaBuang(
      context,
      judul: 'Buang perubahan absensi?',
      isi:
          'Absensi murid ${formatTanggal(lembar.tanggal)} sudah diubah, tetapi belum disimpan.',
    );
    if (!buang || !context.mounted) return false;
    ref.read(absensiKelasProvider(lembar).notifier).buangPerubahan();
  }
  ref.read(simpanAbsensiProvider.notifier).hapusGalat();
  return true;
}

Future<void> bukaKelas(
  BuildContext context,
  WidgetRef ref,
  int id, [
  BagianKelas bagian = BagianKelas.absensi,
]) async {
  if (ref.read(belumDisimpanProvider)?.kelas != id &&
      !await tinggalkanIsian(context, ref)) {
    return;
  }
  if (context.mounted) context.go(Rute.kelasDiampu(id, bagian));
}
