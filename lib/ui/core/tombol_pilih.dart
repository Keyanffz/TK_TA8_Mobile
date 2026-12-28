import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';
import 'titik_penanda.dart';

/// Yang datanya sedang ditampilkan, di pojok kanan atas halaman. Menunya hanya ada kalau pilihannya lebih dari satu.
class TombolPilih<T extends Object> extends StatelessWidget {
  const TombolPilih({
    required this.pilihan,
    required this.aktif,
    required this.tampil,
    required this.tooltip,
    required this.saatPilih,
    this.jarakKiri = 18,
    this.penanda,
    super.key,
  });

  final List<T> pilihan;
  final T aktif;

  /// `satuBaris` untuk yang di tombol, supaya nama panjang terpotong di sana dan utuh di menunya.
  final Widget Function(T satu, {required bool satuBaris}) tampil;
  final String tooltip;
  final ValueChanged<T> saatPilih;
  final double jarakKiri;

  /// Hal yang menunggu di pilihan yang sedang tidak ditampilkan, untuk titik di panah menunya.
  final String? penanda;

  @override
  Widget build(BuildContext context) {
    final bisaGanti = pilihan.length > 1;
    final isi = Padding(
      padding: EdgeInsets.fromLTRB(jarakKiri, 6, bisaGanti ? 10 : 18, 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: tampil(aktif, satuBaris: true)),
            if (bisaGanti) ...[
              const SizedBox(width: 4),
              TitikPenanda(
                penanda,
                // Tanpa jarak ini titiknya menutupi panahnya.
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Icon(Icons.expand_more_rounded, color: Warna.hijauTua),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Material(
      color: Warna.kartu,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: bisaGanti
          ? Semantics(
              container: true,
              button: true,
              child: PopupMenuButton<T>(
                tooltip: tooltip,
                position: PopupMenuPosition.under,
                offset: const Offset(0, 8),
                constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
                onSelected: (satu) {
                  HapticFeedback.selectionClick();
                  saatPilih(satu);
                },
                itemBuilder: (_) => [
                  for (final satu in pilihan)
                    PopupMenuItem(
                      value: satu,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Semantics(
                        selected: satu == aktif,
                        child: Row(
                          children: [
                            Expanded(child: tampil(satu, satuBaris: false)),
                            if (satu == aktif)
                              const Icon(
                                Icons.check_rounded,
                                color: Warna.hijauTua,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
                child: isi,
              ),
            )
          : MergeSemantics(child: isi),
    );
  }
}
