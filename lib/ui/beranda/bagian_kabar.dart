import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/agenda.dart';
import '../../domain/models/kegiatan.dart';
import '../../domain/models/pengumuman.dart';
import '../../routing/rute.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/tema/ukuran.dart';
import '../kabar/baris_agenda.dart';
import '../kabar/baris_pengumuman.dart';
import '../kabar/kartu_kegiatan.dart';
import '../notifikasi/notifikasi_view_model.dart';

/// Tidak tampil kalau semua notifikasi sudah dibaca.
class BarisBelumDibaca extends ConsumerWidget {
  const BarisBelumDibaca({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jumlah = ref.watch(jumlahBelumDibacaProvider).value ?? 0;
    if (jumlah == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Ukuran.antarBagian),
      child: Grup([
        BarisTautan(
          judul: '$jumlah notifikasi belum dibaca',
          saatDiketuk: () => context.go(Rute.notifikasi),
        ),
      ]),
    );
  }
}

/// Bagian bawah beranda wali dan guru: kegiatan terakhir, pengumuman, dan agenda.
List<Widget> bagianKabar(
  BuildContext context, {
  required List<Kegiatan> kegiatan,
  required List<Pengumuman> pengumuman,
  required List<Agenda> agenda,
}) {
  final terbaru = kegiatan.firstOrNull;
  return [
    if (terbaru != null) ...[
      JudulBagian(
        'Kegiatan kelas',
        saatSemua: () => context.go(Rute.semuaKegiatan),
      ),
      KartuKegiatan(
        terbaru,
        saatDiketuk: () => context.go(Rute.detailKegiatan(terbaru.id)),
      ),
      const SizedBox(height: Ukuran.antarBagian),
    ],
    if (pengumuman.isNotEmpty) ...[
      JudulBagian(
        'Pengumuman',
        saatSemua: () => context.go(Rute.semuaPengumuman),
      ),
      Grup([
        for (final p in pengumuman.take(2))
          BarisPengumuman(
            p,
            saatDiketuk: () => context.go(Rute.detailPengumuman(p.id)),
          ),
      ]),
      const SizedBox(height: Ukuran.antarBagian),
    ],
    JudulBagian(
      'Agenda sekolah',
      saatSemua: () => context.go(Rute.semuaAgenda),
    ),
    if (agenda.isEmpty)
      const KotakKosong('Belum ada agenda dalam waktu dekat.')
    else
      Grup([for (final a in agenda.take(3)) BarisAgenda(a)]),
  ];
}
