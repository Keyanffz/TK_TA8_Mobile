import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../gerak.dart';
import '../tema/warna.dart';

/// Terbuka dan tertutup halus, dengan getar pendek saat galatnya muncul.
class PesanGalat extends StatefulWidget {
  const PesanGalat(this.pesan, {super.key});

  final String? pesan;

  @override
  State<PesanGalat> createState() => _PesanGalatState();
}

class _PesanGalatState extends State<PesanGalat> {
  @override
  void didUpdateWidget(PesanGalat lama) {
    super.didUpdateWidget(lama);
    if (lama.pesan == null && widget.pesan != null) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pesan = widget.pesan;
    final isi = pesan == null ? null : _kotak(context, pesan);
    if (MediaQuery.disableAnimationsOf(context)) {
      return isi ?? const SizedBox.shrink();
    }
    return AnimatedSwitcher(
      duration: lamaGerak,
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (isi, animasi) => SizeTransition(
        sizeFactor: animasi,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: animasi, child: isi),
      ),
      child: isi,
    );
  }

  Widget _kotak(BuildContext context, String pesan) => Container(
    key: ValueKey(pesan),
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Warna.bahayaLembut,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Semantics(
      liveRegion: true,
      child: Text(
        pesan,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: Warna.bahaya),
      ),
    ),
  );
}
