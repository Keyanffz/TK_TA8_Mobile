import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema/ukuran.dart';
import 'tema/warna.dart';
import 'titik_penanda.dart';

/// Yang datanya sedang ditampilkan, di pojok kanan atas halaman. Menunya hanya ada kalau pilihannya lebih dari satu.
class TombolPilih<T extends Object> extends StatefulWidget {
  const TombolPilih({
    required this.pilihan,
    required this.aktif,
    required this.tampil,
    required this.tooltip,
    required this.saatPilih,
    this.jarakKiri = 16,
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
  State<TombolPilih<T>> createState() => _TombolPilihState<T>();
}

class _TombolPilihState<T extends Object> extends State<TombolPilih<T>> {
  final _menu = GlobalKey<PopupMenuButtonState<T>>();

  @override
  Widget build(BuildContext context) {
    final TombolPilih(:pilihan, :aktif, :tampil) = widget;
    final bisaGanti = pilihan.length > 1;
    final isi = Padding(
      padding: EdgeInsets.only(
        left: widget.jarakKiri,
        right: bisaGanti ? 8 : 16,
      ),
      child: SizedBox(
        height: Ukuran.tombolBar,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: tampil(aktif, satuBaris: true)),
            if (bisaGanti) ...[
              const SizedBox(width: 2),
              TitikPenanda(
                widget.penanda,
                // Tanpa jarak ini titiknya menutupi panahnya.
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 3),
                  child: Icon(
                    Icons.expand_more_rounded,
                    size: 22,
                    color: Warna.hijauTua,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final tombol = Padding(
      padding: const EdgeInsets.all(Ukuran.tepiSentuh),
      child: Material(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(Ukuran.tombolBar / 2),
        clipBehavior: Clip.antiAlias,
        child: bisaGanti
            ? PopupMenuButton<T>(
                key: _menu,
                tooltip: widget.tooltip,
                position: PopupMenuPosition.under,
                offset: const Offset(0, 8),
                constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
                onSelected: (satu) {
                  HapticFeedback.selectionClick();
                  widget.saatPilih(satu);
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
              )
            : isi,
      ),
    );
    // Digabung supaya pembaca layar juga memakai area sentuh yang 48, bukan pilnya.
    return MergeSemantics(
      child: bisaGanti
          ? Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => _menu.currentState?.showButtonMenu(),
                child: tombol,
              ),
            )
          : tombol,
    );
  }
}
