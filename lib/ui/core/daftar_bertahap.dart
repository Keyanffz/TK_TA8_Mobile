import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../data/services/klien_api.dart';

/// Daftar yang dimuat sehalaman demi sehalaman.
abstract class DaftarBertahap<T> extends AsyncNotifier<HalamanData<T>> {
  Future<HalamanData<T>> ambil(int halaman);

  @override
  Future<HalamanData<T>> build() => ambil(1);

  Future<void> muatLagi() async {
    final sekarang = state.value;
    if (sekarang == null || !sekarang.masihAda) return;
    final berikut = await ambil(sekarang.halaman + 1);
    // Daftarnya bisa sudah dimuat ulang dari awal selama menunggu.
    if (!ref.mounted || !identical(state.value, sekarang)) return;
    state = AsyncData(
      HalamanData(
        isi: [...sekarang.isi, ...berikut.isi],
        halaman: berikut.halaman,
        masihAda: berikut.masihAda,
      ),
    );
  }
}

class TombolMuatLagi extends StatefulWidget {
  const TombolMuatLagi(this.muat, {super.key});

  final Future<void> Function() muat;

  @override
  State<TombolMuatLagi> createState() => _TombolMuatLagiState();
}

class _TombolMuatLagiState extends State<TombolMuatLagi> {
  bool _memuat = false;

  Future<void> _tekan() async {
    final papan = ScaffoldMessenger.of(context);
    setState(() => _memuat = true);
    try {
      await widget.muat();
    } on GalatApi catch (galat) {
      papan.showSnackBar(SnackBar(content: Text(galat.pesan)));
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    onPressed: _memuat ? null : _tekan,
    child: Text(_memuat ? 'Memuat...' : 'Tampilkan Lebih Banyak'),
  );
}
