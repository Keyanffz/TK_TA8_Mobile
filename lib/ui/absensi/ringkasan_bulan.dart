import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/tampilan_galat.dart';

/// Jumlah tiap status absensi satu orang dalam satu bulan. Yang nol tetap ditulis: tidak pernah terlambat juga kabar.
class RingkasanBulan extends StatelessWidget {
  const RingkasanBulan(
    this.bulan, {
    required this.riwayat,
    required this.muatUlang,
    this.tautan,
    super.key,
  });

  final DateTime bulan;
  final AsyncValue<List<HariAbsensi>> riwayat;
  final VoidCallback muatUlang;

  /// Baris terakhir. Tetap ada selama memuat dan saat galat.
  final Widget? tautan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Absensi ${formatBulan(bulan)}',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      Grup.menyatu([
        ...switch (riwayat) {
          AsyncValue(:final value?) => [
            for (final s in StatusAbsensi.values)
              if (s != StatusAbsensi.lain)
                BarisJumlah(
                  s.label,
                  value.where((h) => h.masuk?.status == s).length,
                ),
          ],
          AsyncError(:final error, isLoading: false) => [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TampilanGalat(galat: error, cobaLagi: muatUlang),
            ),
          ],
          _ => const [
            SizedBox(
              height: 120,
              child: Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
            ),
          ],
        },
        ?tautan,
      ]),
    ],
  );
}
