import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'halaman.dart';
import 'tema/warna.dart';

const _lamaGeser = Duration(milliseconds: 250);
const _sudut = BorderRadius.all(Radius.circular(24));

/// Pilihan bagian halaman tepat di bawah bar hijau, lewat `Halaman.bawah`. Yang terbuka berupa pil hijau.
class PilBagian extends StatelessWidget {
  const PilBagian(this.pengendali, this.label, {super.key});

  final TabController pengendali;
  final List<String> label;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, batas) => _pil(context, batas.maxWidth));

  Widget _pil(BuildContext context, double lebar) {
    final huruf = Theme.of(context).textTheme.labelLarge;
    final lebarTulisan = [
      for (final l in label)
        TextPainter.computeMaxIntrinsicWidth(
          text: TextSpan(text: l, style: huruf),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        ).ceil(),
    ].reduce((a, b) => a + b);
    return Material(
      color: Warna.kartu,
      borderRadius: _sudut,
      clipBehavior: Clip.antiAlias,
      child: TabBar(
        controller: pengendali,
        onTap: (_) {
          if (pengendali.indexIsChanging) HapticFeedback.selectionClick();
        },
        // Sisa lebarnya dibagi rata di kiri dan kanan tulisan, supaya yang panjang tidak terpotong di layar kecil.
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelPadding: EdgeInsets.symmetric(
          horizontal: max(10, (lebar - lebarTulisan) / (2 * label.length)),
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BoxDecoration(
          color: Warna.hijau,
          borderRadius: _sudut,
        ),
        splashBorderRadius: _sudut,
        labelColor: Colors.white,
        unselectedLabelColor: Warna.teks,
        labelStyle: huruf,
        unselectedLabelStyle: huruf,
        tabs: [for (final l in label) Tab(text: l)],
      ),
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
    animationDuration: _lamaGeser,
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
        for (final isi in widget.bagian.values) _BagianTetap(child: isi),
      ],
    ),
  );
}

/// Bagian yang sudah dibuka tidak dimuat ulang saat digeser kembali.
class _BagianTetap extends StatefulWidget {
  const _BagianTetap({required this.child});

  final Widget child;

  @override
  State<_BagianTetap> createState() => _BagianTetapState();
}

class _BagianTetapState extends State<_BagianTetap>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
