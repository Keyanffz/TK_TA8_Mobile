import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Titik merah untuk hal yang menunggu wali, di sudut [child] atau berdiri sendiri di baris menu.
class TitikPenanda extends StatelessWidget {
  const TitikPenanda(this.arti, {this.child, super.key});

  /// Dibacakan pembaca layar. Titiknya tidak tampil kalau null.
  final String? arti;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: arti,
    child: Badge(
      isLabelVisible: arti != null,
      backgroundColor: Warna.bahaya,
      smallSize: 10,
      child: child,
    ),
  );
}
