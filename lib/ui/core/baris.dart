import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';
import 'titik_penanda.dart';

/// Baris di dalam `Grup` yang membuka halaman lain.
class BarisTautan extends StatelessWidget {
  const BarisTautan({
    required this.judul,
    required this.saatDiketuk,
    this.kiri,
    this.keterangan,
    this.penanda,
    super.key,
  });

  final String judul;
  final String? keterangan;

  /// Arti titik merah di kanan baris. Tanpa titik kalau null.
  final String? penanda;
  final Widget? kiri;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final keterangan = this.keterangan;
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: saatDiketuk,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (kiri != null) ...[kiri!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: huruf.labelLarge?.copyWith(
                        // Hijau untuk tindakan, hitam untuk nama orang atau benda.
                        color: keterangan == null ? Warna.hijauTua : Warna.teks,
                      ),
                    ),
                    if (keterangan != null)
                      Text(
                        keterangan,
                        style: huruf.bodyMedium?.copyWith(
                          color: Warna.teksRedup,
                        ),
                      ),
                  ],
                ),
              ),
              if (penanda != null) ...[
                TitikPenanda(penanda),
                const SizedBox(width: 8),
              ],
              const Icon(Icons.chevron_right_rounded, color: Warna.hijauTua),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label dan nilainya, di dalam `Grup`.
class BarisRincian extends StatelessWidget {
  const BarisRincian(this.label, this.nilai, {this.gaya, super.key});

  final String label;
  final String nilai;
  final TextStyle? gaya;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Text(nilai, style: huruf.bodyLarge?.merge(gaya)),
            ),
          ],
        ),
      ),
    );
  }
}
