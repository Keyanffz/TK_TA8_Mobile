import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/ukuran.dart';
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
        lainnya: _perBulan,
      ),
    );
  }

  List<Widget> _perBulan(List<Pembayaran> semua) {
    if (semua.isEmpty) {
      return const [
        KotakKosong.sehalaman(
          'Belum ada pembayaran. Setelah sekolah mencatat pembayaran Anda, kwitansinya akan muncul di sini.',
          ikon: Icons.receipt_long_outlined,
        ),
      ];
    }
    final perBulan = <String, List<Pembayaran>>{};
    for (final p in semua) {
      (perBulan[formatBulan(p.tanggal)] ??= []).add(p);
    }
    return [
      for (final MapEntry(key: bulan, value: isi) in perBulan.entries) ...[
        JudulBagian(bulan),
        Grup([for (final p in isi) BarisPembayaran(p)]),
        const SizedBox(height: Ukuran.antarBagian),
      ],
    ];
  }
}
