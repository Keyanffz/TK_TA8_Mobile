import 'package:material_ui/material_ui.dart';

import '../../domain/models/agenda.dart';
import '../../utils/format.dart';
import '../core/petak_tanggal.dart';
import '../core/tema/warna.dart';

/// Satu agenda sekolah di dalam `Grup`.
class BarisAgenda extends StatelessWidget {
  const BarisAgenda(this.agenda, {this.denganDeskripsi = false, super.key});

  final Agenda agenda;
  final bool denganDeskripsi;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final a = agenda;
    final deskripsi = a.deskripsi;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            PetakTanggal(hari: a.mulai.day, keterangan: singkatBulan(a.mulai)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.judul, style: huruf.labelLarge),
                  Text(
                    a.mulai == a.selesai
                        ? formatHari(a.mulai)
                        : 'Sampai ${formatHari(a.selesai)}, ${formatTanggal(a.selesai)}',
                    semanticsLabel: formatRentang(a.mulai, a.selesai),
                    style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                  ),
                  if (denganDeskripsi && deskripsi != null)
                    Text(deskripsi, style: huruf.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
