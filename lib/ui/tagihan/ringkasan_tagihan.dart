import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/warna.dart';

/// Kartu utama beranda dan tab Tagihan: berapa yang belum dibayar dan apa langkah berikutnya.
class RingkasanTagihan extends StatelessWidget {
  const RingkasanTagihan({
    required this.tagihan,
    required this.sisa,
    this.tombol,
    super.key,
  });

  /// Yang belum lunas, urut jatuh tempo, minimal satu.
  final List<Tagihan> tagihan;
  final int sisa;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final pertama = tagihan.first;
    final tunggal = tagihan.length == 1;
    final terlambat = tagihan
        .where((t) => t.status == StatusTagihan.terlambat)
        .length;
    final jatuhTempo = formatTanggal(pertama.jatuhTempo);
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KepalaNominal(
            label: 'Belum dibayar',
            nominal: sisa,
            lencana: terlambat > 0
                ? LencanaStatus.tagihan(
                    StatusTagihan.terlambat,
                    label: tunggal ? null : '$terlambat terlambat',
                  )
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            tunggal ? pertama.nama : '${tagihan.length} tagihan',
            style: huruf.labelLarge,
          ),
          Text(
            tunggal
                ? 'Jatuh tempo $jatuhTempo'
                : 'Jatuh tempo paling awal $jatuhTempo',
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          ),
          if (tunggal && pertama.dicicil) ...[
            const SizedBox(height: 16),
            BilahCicilan(pertama),
          ],
          const SizedBox(height: 16),
          const CaraBayar(),
          if (tombol != null) ...[const SizedBox(height: 12), ?tombol],
        ],
      ),
    );
  }
}

class KepalaNominal extends StatelessWidget {
  const KepalaNominal({
    required this.label,
    required this.nominal,
    this.lencana,
    super.key,
  });

  final String label;
  final int nominal;
  final Widget? lencana;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(
              label,
              style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
            ),
            ?lencana,
          ],
        ),
        Text(formatRupiah(nominal), style: huruf.displaySmall),
      ],
    );
  }
}

class BilahCicilan extends StatelessWidget {
  const BilahCicilan(this.tagihan, {super.key});

  final Tagihan tagihan;

  @override
  Widget build(BuildContext context) {
    final t = tagihan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Terisi sekali saat tampil, supaya wali melihat cicilannya sudah masuk.
        ExcludeSemantics(
          child: TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: t.terbayar / t.total),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, isi, _) => LinearProgressIndicator(
              value: isi,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              color: Warna.hijau,
              backgroundColor: Warna.hijauLembutTua,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Sudah dibayar ${formatRupiah(t.terbayar)} dari ${formatRupiah(t.total)}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class CaraBayar extends StatelessWidget {
  const CaraBayar({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Warna.latarMenu,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.payments_outlined, color: Warna.hijauTua),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Bayar tunai di sekolah, ke wali kelas atau petugas keuangan. Boleh dicicil.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Pengganti [RingkasanTagihan] saat tidak ada yang perlu dibayar.
class TagihanBeres extends StatelessWidget {
  const TagihanBeres({required this.judul, this.keterangan, super.key});

  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final keterangan = this.keterangan;
    return KartuUtama(
      child: Row(
        children: [
          const Bulatan(
            warna: Warna.hijauTua,
            latar: Warna.hijauLembut,
            child: Icon(Icons.check_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: huruf.titleLarge),
                if (keterangan != null)
                  Text(keterangan, style: huruf.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
