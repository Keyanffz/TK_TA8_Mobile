import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../data/services/pembuka_berkas.dart';
import 'tema/warna.dart';

/// Mengunduh PDF lalu membukanya di aplikasi PDF milik HP.
class TombolBukaPdf extends ConsumerStatefulWidget {
  const TombolBukaPdf({
    required this.label,
    required this.labelPembacaLayar,
    required this.namaBerkas,
    required this.ambil,
    super.key,
  });

  final String label;
  final String labelPembacaLayar;
  final String namaBerkas;
  final Future<List<int>> Function() ambil;

  @override
  ConsumerState<TombolBukaPdf> createState() => _TombolBukaPdfState();
}

class _TombolBukaPdfState extends ConsumerState<TombolBukaPdf> {
  bool _menyiapkan = false;

  Future<void> _buka() async {
    final papan = ScaffoldMessenger.of(context);
    void beriTahu(String pesan) =>
        papan.showSnackBar(SnackBar(content: Text(pesan)));

    setState(() => _menyiapkan = true);
    try {
      final isi = await widget.ambil();
      final terbuka = await ref
          .read(pembukaBerkasProvider)
          .bukaPdf(widget.namaBerkas, isi);
      if (!terbuka) {
        beriTahu(
          'HP ini belum punya aplikasi pembaca PDF. Pasang satu dari Play Store, lalu coba lagi.',
        );
      }
    } on GalatApi catch (galat) {
      beriTahu(galat.pesan);
    } on Exception catch (_) {
      // Misalnya penyimpanan HP penuh.
      beriTahu('Berkas gagal dibuka di HP ini. Coba lagi.');
    } finally {
      if (mounted) setState(() => _menyiapkan = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    style: FilledButton.styleFrom(
      backgroundColor: Warna.hijauLembut,
      foregroundColor: Warna.hijauTua,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // Area sentuhnya tetap 48.
      minimumSize: const Size(64, 40),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
    onPressed: _menyiapkan ? null : _buka,
    child: Text(
      _menyiapkan ? 'Menyiapkan...' : widget.label,
      semanticsLabel: _menyiapkan ? null : widget.labelPembacaLayar,
    ),
  );
}
