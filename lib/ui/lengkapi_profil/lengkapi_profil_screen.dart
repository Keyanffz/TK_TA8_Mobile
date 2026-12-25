import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../akun/form_profil.dart';
import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';

class LengkapiProfilScreen extends ConsumerWidget {
  const LengkapiProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();
    return KerangkaLembar(
      langkah: 'Langkah terakhir',
      judul: 'Lengkapi profil Anda',
      keterangan: 'Data ini dipakai guru dan sekolah untuk menghubungi Anda.',
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormProfil(sesi.pengguna, labelSimpan: 'Simpan dan Lanjutkan'),
          const SizedBox(height: 8),
          const TombolKeluar(),
        ],
      ),
    );
  }
}
