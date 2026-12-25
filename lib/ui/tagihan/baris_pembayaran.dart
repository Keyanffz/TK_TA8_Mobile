import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/lencana_status.dart';
import '../core/petak_tanggal.dart';
import '../core/tema/warna.dart';
import 'tombol_kwitansi.dart';

/// Satu pembayaran di dalam `Grup`. Di riwayat, tanggalnya di petak karena bulannya sudah jadi judul.
class BarisPembayaran extends StatelessWidget {
  const BarisPembayaran(this.pembayaran, {super.key});

  final Pembayaran pembayaran;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final p = pembayaran;
    final tagihan = p.tagihan;
    final alasan = p.alasan;
    final tanggal = formatTanggal(p.tanggal);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (tagihan == null)
            IkonStatus.pembayaran(p.status)
          else
            PetakTanggal(
              hari: p.tanggal.day,
              keterangan: singkatHari(p.tanggal),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (tagihan != null)
                  Text(
                    '${tagihan.nama}, ${tagihan.namaMurid}',
                    style: huruf.bodyLarge,
                  ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(formatRupiah(p.jumlah), style: huruf.titleLarge),
                        Text(
                          tagihan == null ? '${p.cara}, $tanggal' : p.cara,
                          semanticsLabel: '${p.cara}, $tanggal',
                          style: huruf.bodyMedium?.copyWith(
                            color: Warna.teksRedup,
                          ),
                        ),
                      ],
                    ),
                    if (p.status == StatusPembayaran.diterima)
                      TombolKwitansi(p)
                    else
                      LencanaStatus.pembayaran(p.status),
                  ],
                ),
                if (alasan != null)
                  Text('Alasan: $alasan', style: huruf.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
