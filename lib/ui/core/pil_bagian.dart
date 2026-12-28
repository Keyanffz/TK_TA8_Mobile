import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Lama geser antarbagian, untuk `animationDuration` di [TabController]-nya.
const lamaGeserBagian = Duration(milliseconds: 250);

/// Pil putih di blok hijau untuk memilih bagian halaman, lewat `Halaman.bawah`.
class PilBagian extends StatelessWidget {
  const PilBagian(this.pengendali, this.label, {super.key});

  final TabController pengendali;
  final List<String> label;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final hurufBesar = MediaQuery.textScalerOf(context).scale(10) > 11;
    return TabBar(
      controller: pengendali,
      onTap: (_) {
        if (pengendali.indexIsChanging) HapticFeedback.selectionClick();
      },
      isScrollable: hurufBesar,
      tabAlignment: hurufBesar ? TabAlignment.start : TabAlignment.fill,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(24),
      ),
      splashBorderRadius: BorderRadius.circular(24),
      labelPadding: EdgeInsets.symmetric(horizontal: hurufBesar ? 16 : 4),
      labelColor: Warna.hijauTua,
      unselectedLabelColor: Colors.white,
      labelStyle: huruf.labelLarge,
      unselectedLabelStyle: huruf.labelLarge,
      tabs: [for (final l in label) Tab(text: l)],
    );
  }
}

/// Bagian yang sudah dibuka tidak dimuat ulang saat digeser kembali.
class BagianTetap extends StatefulWidget {
  const BagianTetap({required this.child, super.key});

  final Widget child;

  @override
  State<BagianTetap> createState() => _BagianTetapState();
}

class _BagianTetapState extends State<BagianTetap>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
