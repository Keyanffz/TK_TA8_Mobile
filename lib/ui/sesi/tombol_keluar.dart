import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tema/tema.dart';
import '../core/tema/ukuran.dart';
import '../kelas/tinggalkan_isian.dart';
import 'sesi_view_model.dart';

class TombolKeluar extends ConsumerStatefulWidget {
  const TombolKeluar({this.baris = false, super.key});

  /// Satu baris di dalam `Grup`, setinggi baris menu lainnya.
  final bool baris;

  @override
  ConsumerState<TombolKeluar> createState() => _TombolKeluarState();
}

class _TombolKeluarState extends ConsumerState<TombolKeluar> {
  bool _keluar = false;

  Future<void> _konfirmasi() async {
    if (!await tinggalkanIsian(context, ref) || !mounted) return;
    final staf = ref.read(sesiProvider).value is StafMasuk;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (konteks) => AlertDialog(
        title: const Text('Keluar dari akun ini?'),
        content: Text(
          staf
              ? 'Untuk masuk kembali, gunakan akun yang sama seperti sebelumnya.'
              : 'Untuk masuk kembali, Anda memerlukan NIS anak dan password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(konteks, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(konteks, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    setState(() => _keluar = true);
    await ref.read(sesiProvider.notifier).keluar();
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: widget.baris
          ? TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: Ukuran.isi),
              alignment: Alignment.centerLeft,
              minimumSize: const Size.fromHeight(Ukuran.tinggiBaris),
              shape: const RoundedRectangleBorder(),
              textStyle: Theme.of(context).textTheme.titleMedium,
            )
          : tombolTeksRata,
      icon: const Icon(Icons.logout_rounded, size: 22),
      onPressed: _keluar ? null : _konfirmasi,
      label: Text(_keluar ? 'Sedang keluar...' : 'Keluar'),
    );
  }
}
