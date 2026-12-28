import 'package:material_ui/material_ui.dart';

import '../../utils/format.dart';

/// Bulan yang sedang dilihat, dengan tombol ke bulan sebelum dan sesudahnya. Nilainya tanggal 1 bulan itu.
class PemilihBulan extends StatelessWidget {
  const PemilihBulan(
    this.bulan, {
    required this.saatPilih,
    this.terakhir,
    super.key,
  });

  final DateTime bulan;
  final ValueChanged<DateTime> saatPilih;

  /// Bulan paling akhir yang bisa dipilih.
  final DateTime? terakhir;

  void _geser(int langkah) =>
      saatPilih(DateTime(bulan.year, bulan.month + langkah));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => _geser(-1),
          tooltip: 'Bulan sebelumnya',
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              formatBulan(bulan),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        IconButton(
          onPressed: bulan == terakhir ? null : () => _geser(1),
          tooltip: 'Bulan berikutnya',
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}
