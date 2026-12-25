import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import 'baris_pembayaran.dart';
import 'tagihan_view_model.dart';

class RiwayatPembayaranScreen extends ConsumerWidget {
  const RiwayatPembayaranScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Halaman(
      judul: 'Riwayat Pembayaran',
      bisaKembali: true,
      isi: IsiDariBackend(
        nilai: ref.watch(riwayatPembayaranProvider),
        muatUlang: () => ref.refresh(riwayatPembayaranProvider.future),
        lainnya: (semua) => _perBulan(Theme.of(context).textTheme, semua),
      ),
    );
  }

  List<Widget> _perBulan(TextTheme huruf, List<Pembayaran> semua) {
    if (semua.isEmpty) {
      return [
        Grup([
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Belum ada pembayaran. Setelah sekolah mencatat pembayaran Anda, kwitansinya muncul di sini.',
              style: huruf.bodyLarge,
            ),
          ),
        ]),
      ];
    }
    final perBulan = <String, List<Pembayaran>>{};
    for (final p in semua) {
      (perBulan[formatBulan(p.tanggal)] ??= []).add(p);
    }
    return [
      for (final MapEntry(key: bulan, value: isi) in perBulan.entries) ...[
        Text(bulan, style: huruf.titleLarge),
        const SizedBox(height: 8),
        Grup([for (final p in isi) BarisPembayaran(p)]),
        const SizedBox(height: 20),
      ],
    ];
  }
}
