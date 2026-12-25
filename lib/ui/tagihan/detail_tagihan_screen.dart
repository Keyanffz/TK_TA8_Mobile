import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/tema.dart';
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
      Grup.menyatu([
        BarisRincian('Murid', [t.namaMurid, ?t.kelas].join(', ')),
        BarisRincian('Jatuh tempo', formatTanggal(t.jatuhTempo)),
        if (lunasPada != null) BarisRincian('Lunas', formatTanggal(lunasPada)),
        if (t.potongan > 0) ...[
          BarisRincian('Nominal', formatRupiah(t.nominal)),
          BarisRincian('Potongan', formatRupiah(-t.potongan)),
        ],
        if (catatan != null)
          BarisRincian(
            t.status == StatusTagihan.dibatalkan
                ? 'Alasan dibatalkan'
                : 'Catatan',
            catatan,
          ),
        BarisRincian('Nomor tagihan', t.kode, gaya: hurufKode),
      ]),
      if (t.pembayaran.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text('Pembayaran', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Grup([for (final p in t.pembayaran) BarisPembayaran(p)]),
      ],
    ];
  }
}
