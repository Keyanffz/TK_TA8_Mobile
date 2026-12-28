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
      if (beranda.belumSelesai.isNotEmpty) ...[
        ..._hitungan(context, 'Belum selesai', beranda.belumSelesai),
        const SizedBox(height: 24),
      ],
      ...bagianKabar(
        context,
        kegiatan: const [],
        pengumuman: beranda.pengumuman,
        agenda: beranda.agenda,
      ),
      const SizedBox(height: 24),
      // Jarang berubah, jadi paling bawah.
      ..._hitungan(context, 'Sekolah', beranda.sekolah),
    ],
  );

  static List<Widget> _hitungan(
    BuildContext context,
    String judul,
    List<Hitungan> isi,
  ) => [
    Text(judul, style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 8),
    Grup.menyatu([for (final h in isi) BarisJumlah(h.label, h.jumlah)]),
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
      judul: switch (harian) {
        AsyncValue(:final value?) => switch (value.guru(idSendiri)) {
          _ when value.alasan != null => 'Tidak ada absensi hari ini',
          [] => 'Belum ada guru yang akunnya aktif',
          final guru => sebutBelumAbsen(guru),
        },
        AsyncError(isLoading: false) => 'Belum bisa dimuat',
        _ => 'Memuat...',
      },
      keterangan: 'Absensi guru hari ini',
      saatDiketuk: () => context.go(Rute.absensiGuru()),
    );
  }
}
