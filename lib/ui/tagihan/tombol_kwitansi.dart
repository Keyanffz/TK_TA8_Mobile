import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/tagihan_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/pembuka_berkas.dart';
import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/tema/warna.dart';

class TombolKwitansi extends ConsumerStatefulWidget {
  const TombolKwitansi(this.pembayaran, {super.key});

  final Pembayaran pembayaran;

  @override
  ConsumerState<TombolKwitansi> createState() => _TombolKwitansiState();
}

class _TombolKwitansiState extends ConsumerState<TombolKwitansi> {
  bool _menyiapkan = false;

  Future<void> _buka() async {
    final papan = ScaffoldMessenger.of(context);
    final bayar = widget.pembayaran;
    setState(() => _menyiapkan = true);
    try {
      final isi = await ref.read(tagihanRepositoryProvider).kwitansi(bayar.id);
      final terbuka = await ref
          .read(pembukaBerkasProvider)
          .bukaPdf('kwitansi-${bayar.kode}.pdf', isi);
      if (!terbuka) {
        papan.showSnackBar(
          const SnackBar(
            content: Text(
              'HP ini belum punya aplikasi pembaca PDF. Pasang satu dari Play Store, lalu coba lagi.',
            ),
          ),
        );
      }
    } on GalatApi catch (galat) {
      papan.showSnackBar(SnackBar(content: Text(galat.pesan)));
    } on Exception catch (_) {
      // Misalnya penyimpanan HP penuh.
      papan.showSnackBar(
        const SnackBar(
          content: Text('Kwitansi gagal dibuka di HP ini. Coba lagi.'),
        ),
      );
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
      _menyiapkan ? 'Menyiapkan...' : 'Kwitansi',
      semanticsLabel: _menyiapkan
          ? null
          : 'Buka kwitansi ${formatRupiah(widget.pembayaran.jumlah)}, ${formatTanggal(widget.pembayaran.tanggal)}',
    ),
  );
}
