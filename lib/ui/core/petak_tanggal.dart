import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Tanggal seperti sobekan kalender. Tidak dibacakan: teks di sebelahnya wajib menyebut tanggal lengkapnya.
class PetakTanggal extends StatelessWidget {
  const PetakTanggal({required this.hari, required this.keterangan, super.key});

  final int hari;

  /// "Des" atau "Jum".
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 52),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Warna.hijauLembut,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$hari',
              style: huruf.titleLarge?.copyWith(color: Warna.hijauTua),
            ),
            Text(
              keterangan,
              style: huruf.bodySmall?.copyWith(
                color: Warna.hijauTua,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
