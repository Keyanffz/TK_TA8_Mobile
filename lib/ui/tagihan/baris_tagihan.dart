import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/lencana_status.dart';
import '../core/tema/warna.dart';

/// Satu tagihan di dalam `Grup`, membuka detailnya.
class BarisTagihan extends StatelessWidget {
  const BarisTagihan(this.tagihan, {required this.saatDiketuk, super.key});

  final Tagihan tagihan;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final redup = huruf.bodyMedium?.copyWith(color: Warna.teksRedup);
    final t = tagihan;
    final lunasPada = t.lunasPada;
    final terlambat = t.status == StatusTagihan.terlambat;
    // Kalimat tanggalnya sudah menjelaskan status tagihan yang terbuka dan lunas.
    final perluLencana = !t.terbuka && t.status != StatusTagihan.lunas;
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: saatDiketuk,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IkonStatus.tagihan(t.status),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(t.nama, style: huruf.labelLarge),
                        Text(
                          formatRupiah(t.terbuka ? t.sisa : t.total),
                          style: huruf.labelLarge,
                        ),
                      ],
                    ),
                    Text(
                      lunasPada != null
                          ? 'Dibayar ${formatTanggal(lunasPada)}'
                          : '${terlambat ? 'Lewat jatuh' : 'Jatuh'} tempo ${formatTanggal(t.jatuhTempo)}',
                      style: terlambat
                          ? redup?.copyWith(color: Warna.bahaya)
                          : redup,
                    ),
                    if (t.dicicil)
                      Text('Sisa dari ${formatRupiah(t.total)}', style: redup),
                    if (perluLencana) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: LencanaStatus.tagihan(t.status),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Baris di dalam `Grup` yang membuka halaman lain.
class BarisTautan extends StatelessWidget {
  const BarisTautan({
    required this.judul,
    required this.saatDiketuk,
    super.key,
  });

  final String judul;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: InkWell(
      onTap: saatDiketuk,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                judul,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: Warna.hijauTua),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Warna.hijauTua),
          ],
        ),
      ),
    ),
  );
}
