import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_kepala_sekolah.dart';
import '../../domain/models/pengguna.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../tagihan/ringkasan_tagihan.dart';

class BerandaKepalaSekolahScreen extends ConsumerWidget {
  const BerandaKepalaSekolahScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    sapaan: 'Halo,',
    judul: staf.nama,
    isi: IsiDariBackend(
      nilai: ref.watch(berandaKepalaSekolahProvider),
      muatUlang: () => ref.refresh(berandaKepalaSekolahProvider.future),
      utama: (beranda) => beranda.perluTindakan.isEmpty
          ? const TagihanBeres(judul: 'Tidak ada yang menunggu tindakan Anda')
          : _PerluTindakan(beranda.perluTindakan),
      lainnya: (beranda) => [
        const BarisBelumDibaca(),
        Text('Sekolah', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Grup.menyatu([
          for (final h in beranda.sekolah) BarisRincian(h.label, '${h.jumlah}'),
        ]),
        const SizedBox(height: 24),
        ...bagianKabar(
          context,
          kegiatan: const [],
          pengumuman: beranda.pengumuman,
          agenda: beranda.agenda,
        ),
      ],
    ),
  );
}

class _PerluTindakan extends StatelessWidget {
  const _PerluTindakan(this.hitungan);

  final List<Hitungan> hitungan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Perlu tindakan Anda', style: huruf.titleLarge),
          for (final h in hitungan) ...[
            const SizedBox(height: 12),
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(h.label, style: huruf.bodyLarge)),
                  const SizedBox(width: 12),
                  Text('${h.jumlah}', style: huruf.titleLarge),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
