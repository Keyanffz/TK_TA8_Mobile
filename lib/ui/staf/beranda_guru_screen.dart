import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import 'beranda_staf.dart';

class BerandaGuruScreen extends StatelessWidget {
  const BerandaGuruScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return BerandaStaf(
      staf,
      ringkasan: berandaGuruProvider,
      bagian: (beranda) => [
        Text('Kelas yang Anda ampu', style: huruf.titleLarge),
        const SizedBox(height: 8),
        Grup.menyatu([
          if (beranda.kelas.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Belum ada di tahun ajaran ini. Kepala Sekolah yang menentukan wali kelas dan guru pendamping.',
                style: huruf.bodyLarge,
              ),
            ),
          for (final k in beranda.kelas)
            BarisRincian(k.nama, '${k.jumlahMurid} murid'),
        ]),
        const SizedBox(height: 24),
        ...bagianKabar(
          context,
          kegiatan: beranda.kegiatan,
          pengumuman: beranda.pengumuman,
          agenda: beranda.agenda,
        ),
      ],
    );
  }
}
