import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_guru.dart';
import '../../domain/models/pengguna.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';

class BerandaGuruScreen extends ConsumerWidget {
  const BerandaGuruScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    sapaan: 'Halo,',
    judul: staf.nama,
    isi: IsiDariBackend(
      nilai: ref.watch(berandaGuruProvider),
      muatUlang: () => ref.refresh(berandaGuruProvider.future),
      utama: (beranda) => _KelasSaya(beranda.kelas),
      lainnya: (beranda) => [
        const BarisBelumDibaca(),
        ...bagianKabar(
          context,
          kegiatan: beranda.kegiatan,
          pengumuman: beranda.pengumuman,
          agenda: beranda.agenda,
        ),
      ],
    ),
  );
}

class _KelasSaya extends StatelessWidget {
  const _KelasSaya(this.kelas);

  final List<KelasDiampu> kelas;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    if (kelas.isEmpty) {
      return KartuUtama(
        child: Text(
          'Anda belum mengampu kelas di tahun ajaran ini. Kepala Sekolah yang menentukan wali kelas dan guru pendamping.',
          style: huruf.bodyLarge,
        ),
      );
    }
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kelas yang Anda ampu',
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          ),
          for (final k in kelas) ...[
            const SizedBox(height: 8),
            MergeSemantics(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(k.nama, style: huruf.headlineMedium),
                  Text('${k.jumlahMurid} murid', style: huruf.bodyLarge),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
