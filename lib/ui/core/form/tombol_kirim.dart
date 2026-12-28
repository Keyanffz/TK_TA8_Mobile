import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../gerak.dart';
import '../tema/warna.dart';
import 'form_view_model.dart';

/// Putaran selama mengirim, lalu centang sebentar kalau berhasil.
/// Selama `bolehLagiPada` belum lewat, tombol mati dan menghitung mundur.
class TombolKirim extends StatefulWidget {
  const TombolKirim({
    required this.label,
    required this.labelMengirim,
    required this.keadaan,
    required this.saatDitekan,
    super.key,
  });

  final String label;
  final String labelMengirim;
  final KeadaanForm keadaan;

  /// Null kalau formnya belum bisa dikirim.
  final VoidCallback? saatDitekan;

  @override
  State<TombolKirim> createState() => _TombolKirimState();
}

class _TombolKirimState extends State<TombolKirim>
    with SingleTickerProviderStateMixin {
  Timer? _detak;

  /// Bertahan sampai halamannya selesai menutup, supaya centangnya tidak kembali jadi label.
  bool _terkirim = false;
  late final _galatTerbuka = AnimationController(
    vsync: this,
    duration: lamaGerak,
  )..addListener(_tetapTerlihat);

  Duration get _sisa {
    final sampai = widget.keadaan.bolehLagiPada;
    if (sampai == null) return Duration.zero;
    final sisa = sampai.difference(DateTime.now());
    return sisa.isNegative ? Duration.zero : sisa;
  }

  @override
  void didUpdateWidget(TombolKirim lama) {
    super.didUpdateWidget(lama);
    if (widget.keadaan.bolehLagiPada != lama.keadaan.bolehLagiPada) {
      _detak?.cancel();
      if (_sisa > Duration.zero) {
        _detak = Timer.periodic(const Duration(seconds: 1), (detak) {
          if (_sisa == Duration.zero) detak.cancel();
          setState(() {});
        });
      }
    }
    final KeadaanForm(:mengirim, :berhasil, :galat) = widget.keadaan;
    _terkirim = berhasil || (_terkirim && !mengirim && galat == null);
    if (galat != null && !identical(widget.keadaan, lama.keadaan)) {
      _galatTerbuka.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _detak?.cancel();
    _galatTerbuka.dispose();
    super.dispose();
  }

  /// Pesan galat terbuka tepat di atas tombol ini dan bisa mendorongnya ke luar layar.
  void _tetapTerlihat() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  });

  static String _tulis(Duration sisa) {
    final detik = (sisa.inMilliseconds / 1000).ceil();
    if (detik < 60) return '$detik detik';
    final menit = detik ~/ 60;
    // Batas harian tidak perlu dihitung sampai detiknya.
    if (menit >= 60) return '${menit ~/ 60} jam ${menit % 60} menit';
    return '$menit menit ${detik % 60} detik';
  }

  @override
  Widget build(BuildContext context) {
    final mengirim = widget.keadaan.mengirim;
    final menunggu = _sisa > Duration.zero;
    final tampil = _terkirim
        ? 2
        : mengirim
        ? 1
        : 0;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: mengirim || menunggu ? null : widget.saatDitekan,
        // Tetap hijau selama mengirim: tombolnya sedang bekerja, bukan tidak bisa dipakai.
        style: mengirim
            ? FilledButton.styleFrom(
                disabledBackgroundColor: Warna.hijau,
                disabledForegroundColor: Colors.white,
              )
            : null,
        child: GantiHalus(
          tinggiTetap: true,
          // Setinggi keadaan yang paling tinggi, supaya tombolnya tidak melompat saat berganti.
          child: IndexedStack(
            key: ValueKey((tampil, menunggu, widget.label)),
            index: tampil,
            alignment: Alignment.center,
            children: [
              Text(
                menunggu ? 'Coba lagi dalam ${_tulis(_sisa)}' : widget.label,
                textAlign: TextAlign.center,
              ),
              _Mengirim(widget.labelMengirim, berputar: tampil == 1),
              const Icon(Icons.check_rounded, semanticLabel: 'Berhasil'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mengirim extends StatelessWidget {
  const _Mengirim(this.label, {required this.berputar});

  final String label;
  final bool berputar;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!MediaQuery.disableAnimationsOf(context)) ...[
        SizedBox.square(
          dimension: 18,
          child: berputar
              ? const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                )
              : null,
        ),
        const SizedBox(width: 10),
      ],
      Flexible(child: Text(label, textAlign: TextAlign.center)),
    ],
  );
}
