import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/tampilan_galat.dart';
import '../core/tema/ukuran.dart';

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

  /// Kotak sendiri di bawah jumlahnya. Tetap ada selama memuat dan saat galat.
  final Widget? tautan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      JudulBagian('Absensi ${formatBulan(bulan)}'),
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
              padding: const EdgeInsets.symmetric(
                horizontal: Ukuran.isi,
                vertical: 8,
              ),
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
      ]),
      if (tautan case final tautan?) ...[
        const SizedBox(height: Ukuran.antarKotak),
        Grup([tautan]),
      ],
    ],
  );
}
