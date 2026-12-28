import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_kepala_sekolah.dart';
import '../../domain/models/pengguna.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import 'beranda_staf.dart';

class BerandaKepalaSekolahScreen extends StatelessWidget {
  const BerandaKepalaSekolahScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) => BerandaStaf(
    staf,
    ringkasan: berandaKepalaSekolahProvider,
    bagian: (beranda) => [
      if (beranda.perluTindakan.isNotEmpty)
        ..._hitungan(context, 'Perlu tindakan Anda', beranda.perluTindakan),
      ..._hitungan(context, 'Sekolah', beranda.sekolah),
      ...bagianKabar(
        context,
        kegiatan: const [],
        pengumuman: beranda.pengumuman,
        agenda: beranda.agenda,
      ),
    ],
  );

  static List<Widget> _hitungan(
    BuildContext context,
    String judul,
    List<Hitungan> isi,
  ) => [
    Text(judul, style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 8),
    Grup.menyatu([for (final h in isi) BarisRincian(h.label, '${h.jumlah}')]),
    const SizedBox(height: 24),
  ];
}
