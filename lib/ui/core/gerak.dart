import 'package:flutter/widgets.dart';

/// Lama semua pergantian di app.
const lamaGerak = Duration(milliseconds: 200);

/// Yang lama memudar keluar, yang baru masuk, dan tingginya menyusul, hanya saat jenis atau kunci [child] berganti.
/// Di dalam `KerangkaLembar` wajib [tinggiTetap], karena tinggi lembarnya dihitung dari isi yang baru saja.
class GantiHalus extends StatelessWidget {
  const GantiHalus({required this.child, this.tinggiTetap = false, super.key});

  final Widget child;

  /// Untuk isi yang mengisi tempatnya, atau yang semua keadaannya sama tinggi.
  final bool tinggiTetap;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final ganti = AnimatedSwitcher(
      duration: lamaGerak,
      transitionBuilder: (isi, animasi) => FadeTransition(
        opacity: animasi,
        alwaysIncludeSemantics: true,
        child: isi,
      ),
      layoutBuilder: (kini, lama) => Stack(
        fit: StackFit.passthrough,
        children: [
          for (final isi in [...lama, ?kini]) _lapis(isi, keluar: isi != kini),
        ],
      ),
      child: child,
    );
    return tinggiTetap
        ? ganti
        : AnimatedSize(
            duration: lamaGerak,
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: ganti,
          );
  }

  /// Yang keluar tidak ikut menentukan tinggi, tidak bisa disentuh, dan tidak dibacakan lagi.
  Widget _lapis(Widget isi, {required bool keluar}) => Positioned(
    key: isi.key,
    top: keluar ? 0 : null,
    left: keluar ? 0 : null,
    right: keluar ? 0 : null,
    bottom: keluar && tinggiTetap ? 0 : null,
    child: IgnorePointer(
      ignoring: keluar,
      child: ExcludeSemantics(excluding: keluar, child: isi),
    ),
  );
}
