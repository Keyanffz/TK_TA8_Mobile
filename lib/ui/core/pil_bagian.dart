import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'halaman.dart';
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

/// Halaman tab yang isinya beberapa bagian sejajar. Bagian yang terbuka tercatat di alamat halaman lewat [saatPindah],
/// supaya tautan ke suatu bagian selalu membukanya, juga sesudah pilnya digeser.
class HalamanBagian extends StatefulWidget {
  const HalamanBagian({
    required this.judul,
    required this.bagian,
    required this.terbuka,
    required this.saatPindah,
    this.aksi,
    super.key,
  });

  final String judul;
  final Widget? aksi;

  /// Tulisan di pil dan isinya.
  final Map<String, Widget> bagian;

  /// Urutan bagian di alamat halaman. Null kalau tidak disebut, dan yang terakhir dibuka dipertahankan.
  final int? terbuka;
  final ValueChanged<int> saatPindah;

  @override
  State<HalamanBagian> createState() => _HalamanBagianState();
}

class _HalamanBagianState extends State<HalamanBagian>
    with SingleTickerProviderStateMixin {
  late final _pengendali = TabController(
    length: widget.bagian.length,
    initialIndex: widget.terbuka ?? 0,
    animationDuration: lamaGeserBagian,
    vsync: this,
  )..addListener(_catat);

  void _catat() {
    if (_pengendali.index != widget.terbuka) {
      widget.saatPindah(_pengendali.index);
    }
  }

  @override
  void didUpdateWidget(HalamanBagian lama) {
    super.didUpdateWidget(lama);
    if (widget.terbuka case final terbuka?) _pengendali.index = terbuka;
  }

  @override
  void dispose() {
    _pengendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Halaman(
    judul: widget.judul,
    aksi: widget.aksi,
    bawah: PilBagian(_pengendali, [...widget.bagian.keys]),
    isi: TabBarView(
      controller: _pengendali,
      children: [
        for (final isi in widget.bagian.values) BagianTetap(child: isi),
      ],
    ),
  );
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
