import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/kerangka_lembar.dart';
import '../core/tampilan_galat.dart';
import '../sesi/sesi_view_model.dart';

/// Tampil selama sesi yang tersimpan diperiksa ke backend. Router yang memindahkan ke halaman berikutnya.
class PembukaScreen extends ConsumerWidget {
  const PembukaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider);
    if (sesi case AsyncError(:final error, isLoading: false)) {
      return KerangkaLembar(
        denganMerek: true,
        judul: 'Belum terhubung',
        isi: TampilanGalat(
          galat: error,
          cobaLagi: () => ref.invalidate(sesiProvider),
        ),
      );
    }
    return const KerangkaLembar(
      denganMerek: true,
      judul: 'Sebentar, ya',
      isi: _Memuat(),
    );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            'Menghubungkan ke server sekolah',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
