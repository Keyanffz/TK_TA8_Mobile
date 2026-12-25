import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';
import 'form_password.dart';

/// Wajib untuk wali yang masih memakai password awal. Backend menolak endpoint lain sampai ini selesai.
class GantiPasswordScreen extends ConsumerWidget {
  const GantiPasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();
    return KerangkaLembar(
      langkah: sesi.pengguna.profilLengkap ? null : 'Langkah 1 dari 2',
      judul: 'Ganti password awal',
      keterangan: 'Password awal di kartu akun juga diketahui sekolah. Buat password baru yang hanya Anda ketahui.',
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FormPassword(awal: true),
          const SizedBox(height: 16),
          Text(
            'Masuk dengan NIS ${sesi.pengguna.username}. Bukan akun Anda?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const TombolKeluar(),
        ],
      ),
    );
  }
}
