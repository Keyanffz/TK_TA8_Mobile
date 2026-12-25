import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';
import 'pemilih_anak.dart';

/// Isi sementara Fase 1: memastikan sesi dan pilihan anak bekerja. Diganti beranda lengkap di Fase 2.
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();

    return KerangkaLembar(
      judul: 'Halo, ${sesi.pengguna.nama}',
      lembarPenuh: true,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PemilihAnak(sesi),
          const SizedBox(height: 16),
          Text(
            'Tagihan, kegiatan, dan pengumuman segera hadir di halaman ini.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: TombolKeluar()),
        ],
      ),
    );
  }
}
