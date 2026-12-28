import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/versi_app.dart';
import '../../utils/format.dart';
import '../core/form/pesan_galat.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tampilan_galat.dart';
import '../core/tema/warna.dart';
import 'versi_view_model.dart';

class VersiScreen extends ConsumerWidget {
  const VersiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final redup = huruf.bodyLarge?.copyWith(color: Warna.teksRedup);
    final terpasang = ref.watch(versiTerpasangProvider);
    return Halaman(
      judul: 'Versi Aplikasi',
      bisaKembali: true,
      isi: GulirHalaman(
        utama: KartuUtama(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Versi di HP ini', style: redup),
                    Text(terpasang.nama, style: huruf.headlineMedium),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Tanpa container, kalimatnya dibacakan sebelum versi di atasnya.
              Semantics(
                container: true,
                child: switch (ref.watch(versiTerbaruProvider)) {
                  AsyncValue(:final value?) when value.kode > terpasang.kode =>
                    _Update(value),
                  AsyncValue(hasValue: true) => Text(
                    'Aplikasi ini sudah menggunakan versi terbaru.',
                    style: huruf.bodyLarge,
                  ),
                  AsyncError(:final error, isLoading: false) => TampilanGalat(
                    galat: error,
                    cobaLagi: () => ref.invalidate(versiTerbaruProvider),
                  ),
                  _ => Text('Memeriksa versi terbaru...', style: redup),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Update extends ConsumerWidget {
  const _Update(this.versi);

  final VersiApp versi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final keadaan = ref.watch(updateProvider);
    final persen = keadaan.persen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            keadaan.dibuka
                ? 'Lanjutkan di layar yang ditampilkan Android. Jika layar itu tertutup, tekan Update Aplikasi lagi.'
                : 'Versi ${versi.nama} sudah tersedia (${formatUkuran(versi.ukuran)}).',
            style: huruf.bodyLarge,
          ),
        ),
        const SizedBox(height: 16),
        PesanGalat(keadaan.galat),
        if (persen == null)
          FilledButton(
            onPressed: () => ref.read(updateProvider.notifier).mulai(versi),
            child: const Text('Update Aplikasi'),
          )
        else ...[
          LinearProgressIndicator(
            value: persen / 100,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: Warna.hijau,
            backgroundColor: Warna.hijauLembutTua,
            semanticsLabel: 'Mengunduh update',
          ),
          const SizedBox(height: 6),
          Text(
            'Mengunduh $persen%. Biarkan aplikasi ini tetap terbuka.',
            style: huruf.bodyLarge,
          ),
        ],
      ],
    );
  }
}
