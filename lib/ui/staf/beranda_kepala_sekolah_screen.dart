import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi_guru.dart';
import '../../domain/models/beranda_kepala_sekolah.dart';
import '../../domain/models/pengguna.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../guru/guru_view_model.dart';
import 'beranda_staf.dart';

class BerandaKepalaSekolahScreen extends ConsumerWidget {
  const BerandaKepalaSekolahScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BerandaStaf(
    staf,
    ringkasan: berandaKepalaSekolahProvider,
    saatDitarik: () => ref.invalidate(absensiHarianProvider),
    bagian: (beranda) => [
      Grup([_BarisAbsensiGuru(staf.id)]),
      const SizedBox(height: 24),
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

class _BarisAbsensiGuru extends ConsumerWidget {
  const _BarisAbsensiGuru(this.idSendiri);

  final int idSendiri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Daftar yang sama dengan tab Guru, jadi membukanya dari sini tidak memuat lagi.
    final harian = ref.watch(absensiHarianProvider(hariIniDiSekolah()));
    return BarisTautan(
      judul: 'Absensi guru hari ini',
      keterangan: switch (harian) {
        AsyncValue(:final value?) => switch (value.guru(idSendiri)) {
          _ when value.alasan != null => 'Tidak ada absensi hari ini',
          [] => 'Belum ada guru yang akunnya aktif',
          final guru => sebutBelumAbsen(guru),
        },
        AsyncError(isLoading: false) => 'Belum bisa dimuat',
        _ => 'Memuat...',
      },
      saatDiketuk: () => context.go(Rute.absensiGuru()),
    );
  }
}
