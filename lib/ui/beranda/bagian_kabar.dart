import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/agenda.dart';
import '../../domain/models/kegiatan.dart';
import '../../domain/models/pengumuman.dart';
import '../../routing/rute.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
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
      padding: const EdgeInsets.only(bottom: 24),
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
      _Judul('Kegiatan kelas', saatSemua: () => context.go(Rute.semuaKegiatan)),
      KartuKegiatan(
        terbaru,
        saatDiketuk: () => context.go(Rute.detailKegiatan(terbaru.id)),
      ),
      const SizedBox(height: 24),
    ],
    if (pengumuman.isNotEmpty) ...[
      _Judul('Pengumuman', saatSemua: () => context.go(Rute.semuaPengumuman)),
      Grup([
        for (final p in pengumuman.take(2))
          BarisPengumuman(
            p,
            saatDiketuk: () => context.go(Rute.detailPengumuman(p.id)),
          ),
      ]),
      const SizedBox(height: 24),
    ],
    _Judul('Agenda sekolah', saatSemua: () => context.go(Rute.semuaAgenda)),
    Grup([
      if (agenda.isEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Belum ada agenda dalam waktu dekat.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      for (final a in agenda.take(3)) BarisAgenda(a),
    ]),
  ];
}

/// Judul bagian dengan tautan ke daftar lengkapnya.
class _Judul extends StatelessWidget {
  const _Judul(this.judul, {required this.saatSemua});

  final String judul;
  final VoidCallback saatSemua;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(judul, style: Theme.of(context).textTheme.titleLarge),
      TextButton(
        onPressed: saatSemua,
        // Rata dengan tepi kanan kartu di bawahnya.
        style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 12)),
        child: Text('Lihat Semua', semanticsLabel: 'Lihat semua $judul'),
      ),
    ],
  );
}
