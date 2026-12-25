import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Selama [bolehLagiPada] belum lewat, tombol mati dan menghitung mundur.
class TombolKirim extends StatefulWidget {
  const TombolKirim({
    required this.label,
    required this.labelMengirim,
    required this.mengirim,
    required this.saatDitekan,
    this.bolehLagiPada,
    super.key,
  });

  final String label;
  final String labelMengirim;
  final bool mengirim;
  final VoidCallback saatDitekan;
  final DateTime? bolehLagiPada;

  @override
  State<TombolKirim> createState() => _TombolKirimState();
}

class _TombolKirimState extends State<TombolKirim> {
  Timer? _detak;

  Duration get _sisa {
    final sampai = widget.bolehLagiPada;
    if (sampai == null) return Duration.zero;
    final sisa = sampai.difference(DateTime.now());
    return sisa.isNegative ? Duration.zero : sisa;
  }

  @override
  void didUpdateWidget(TombolKirim lama) {
    super.didUpdateWidget(lama);
    if (widget.bolehLagiPada != lama.bolehLagiPada) {
      _detak?.cancel();
      if (_sisa > Duration.zero) {
        _detak = Timer.periodic(const Duration(seconds: 1), (detak) {
          if (_sisa == Duration.zero) detak.cancel();
          setState(() {});
        });
      }
    }
  }

  @override
  void dispose() {
    _detak?.cancel();
    super.dispose();
  }

  static String _tulis(Duration sisa) {
    final detik = (sisa.inMilliseconds / 1000).ceil();
    if (detik < 60) return '$detik detik';
    return '${detik ~/ 60} menit ${detik % 60} detik';
  }

  @override
  Widget build(BuildContext context) {
    final sisa = _sisa;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: widget.mengirim || sisa > Duration.zero
            ? null
            : widget.saatDitekan,
        child: Text(
          widget.mengirim
              ? widget.labelMengirim
              : sisa > Duration.zero
              ? 'Coba lagi dalam ${_tulis(sisa)}'
              : widget.label,
        ),
      ),
    );
  }
}
