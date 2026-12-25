import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import 'baris_pembayaran.dart';
import 'ringkasan_tagihan.dart';
import 'tagihan_view_model.dart';

class DetailTagihanScreen extends ConsumerWidget {
  const DetailTagihanScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nilai = ref.watch(detailTagihanProvider(id));
    return Halaman(
      judul: nilai.value?.nama ?? 'Tagihan',
      bisaKembali: true,
      isi: IsiDariBackend(
        nilai: nilai,
        muatUlang: () => ref.refresh(detailTagihanProvider(id).future),
        utama: _utama,
        lainnya: (t) => _lainnya(context, t),
      ),
    );
  }

  Widget _utama(Tagihan t) => KartuUtama(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KepalaNominal(
          label: t.dicicil ? 'Sisa yang belum dibayar' : 'Total',
          nominal: t.dicicil ? t.sisa : t.total,
          lencana: LencanaStatus.tagihan(t.status),
        ),
        if (t.dicicil) ...[const SizedBox(height: 12), BilahCicilan(t)],
        if (t.terbuka) ...[const SizedBox(height: 16), const CaraBayar()],
      ],
    ),
  );

  List<Widget> _lainnya(BuildContext context, Tagihan t) {
    final lunasPada = t.lunasPada;
    final catatan = t.catatan;
    return [
      Grup([
        _Rincian('Murid', [t.namaMurid, ?t.kelas].join(', ')),
        _Rincian('Jatuh tempo', formatTanggal(t.jatuhTempo)),
        if (lunasPada != null) _Rincian('Lunas', formatTanggal(lunasPada)),
        if (t.potongan > 0) ...[
          _Rincian('Nominal', formatRupiah(t.nominal)),
          _Rincian('Potongan', formatRupiah(-t.potongan)),
        ],
        if (catatan != null)
          _Rincian(
            t.status == StatusTagihan.dibatalkan
                ? 'Alasan dibatalkan'
                : 'Catatan',
            catatan,
          ),
        _Rincian('Nomor tagihan', t.kode, gaya: hurufKode),
      ]),
      if (t.pembayaran.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text('Pembayaran', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Grup([for (final p in t.pembayaran) BarisPembayaran(p)]),
      ],
    ];
  }
}

class _Rincian extends StatelessWidget {
  const _Rincian(this.label, this.nilai, {this.gaya});

  final String label;
  final String nilai;
  final TextStyle? gaya;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Text(nilai, style: huruf.bodyLarge?.merge(gaya)),
            ),
          ],
        ),
      ),
    );
  }
}
