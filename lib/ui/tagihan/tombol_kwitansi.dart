import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/tagihan_repository.dart';
import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/buka_pdf.dart';

class TombolKwitansi extends ConsumerWidget {
  const TombolKwitansi(this.pembayaran, {super.key});

  final Pembayaran pembayaran;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TombolBukaPdf(
    label: 'Kwitansi',
    labelPembacaLayar:
        'Buka kwitansi ${formatRupiah(pembayaran.jumlah)}, ${formatTanggal(pembayaran.tanggal)}',
    namaBerkas: 'kwitansi-${pembayaran.kode}.pdf',
    ambil: () => ref.read(tagihanRepositoryProvider).kwitansi(pembayaran.id),
  );
}
