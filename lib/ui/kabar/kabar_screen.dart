import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/daftar_bertahap.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/pemilih_bulan.dart';
import '../core/pil_bagian.dart';
import '../core/tema/ukuran.dart';
import '../notifikasi/lonceng.dart';
import '../sesi/sesi_view_model.dart';
import 'baris_agenda.dart';
import 'baris_pengumuman.dart';
import 'isian_kegiatan_view_model.dart';
import 'kabar_view_model.dart';
import 'kartu_kegiatan.dart';

enum BagianKabar {
  kegiatan('Kegiatan', Rute.semuaKegiatan),
  pengumuman('Pengumuman', Rute.semuaPengumuman),
  agenda('Agenda', Rute.semuaAgenda);

  const BagianKabar(this.label, this.rute);

  final String label;
  final String rute;
}

class KabarScreen extends StatelessWidget {
  const KabarScreen({required this.bagian, super.key});

  /// Bagian yang dibuka lewat tautan. Null kalau halamannya dibuka dari menu.
  final BagianKabar? bagian;

  @override
  Widget build(BuildContext context) => HalamanBagian(
    judul: 'Kabar',
    aksi: const Lonceng(),
    bagian: {
      BagianKabar.kegiatan.label: const _Kegiatan(),
      BagianKabar.pengumuman.label: const _Pengumuman(),
      BagianKabar.agenda.label: const _Agenda(),
    },
    terbuka: bagian?.index,
    saatPindah: (i) => context.go(BagianKabar.values[i].rute),
  );
}

class _Kegiatan extends ConsumerWidget {
  const _Kegiatan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staf = ref.watch(sesiProvider).value is StafMasuk;
    // Selama kelasnya belum diketahui tombolnya tetap ada, supaya daftarnya tidak melompat turun.
    final bisaMencatat =
        staf && !(ref.watch(kelasKegiatanProvider).value?.isEmpty ?? false);
    return IsiDariBackend(
      nilai: ref.watch(daftarKegiatanProvider),
      muatUlang: () => ref.refresh(daftarKegiatanProvider.future),
      lainnya: (data) => [
        if (bisaMencatat) ...[
          FilledButton(
            onPressed: () => context.go(Rute.tambahKegiatan),
            child: const Text('Tambah Kegiatan'),
          ),
          const SizedBox(height: Ukuran.keIsi),
        ],
        if (data.isi.isEmpty)
          KotakKosong.sehalaman(
            staf ? 'Belum ada kegiatan kelas.' : 'Belum ada kegiatan. Foto dan cerita kegiatan kelas dari guru akan muncul di sini.',
            ikon: Icons.photo_library_outlined,
          ),
        for (final k in data.isi)
          Padding(
            padding: const EdgeInsets.only(bottom: Ukuran.antarKotak),
            child: KartuKegiatan(
              k,
              saatDiketuk: () => context.go(Rute.detailKegiatan(k.id)),
            ),
          ),
        if (data.masihAda)
          TombolMuatLagi(ref.read(daftarKegiatanProvider.notifier).muatLagi),
      ],
    );
  }
}

class _Pengumuman extends ConsumerWidget {
  const _Pengumuman();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IsiDariBackend(
    nilai: ref.watch(daftarPengumumanProvider),
    muatUlang: () => ref.refresh(daftarPengumumanProvider.future),
    lainnya: (data) => [
      if (data.isi.isEmpty)
        const KotakKosong.sehalaman(
          'Belum ada pengumuman dari sekolah.',
          ikon: Icons.campaign_outlined,
        )
      else
        Grup([
          for (final p in data.isi)
            BarisPengumuman(
              p,
              saatDiketuk: () => context.go(Rute.detailPengumuman(p.id)),
            ),
        ]),
      if (data.masihAda) ...[
        const SizedBox(height: Ukuran.keIsi),
        TombolMuatLagi(ref.read(daftarPengumumanProvider.notifier).muatLagi),
      ],
    ],
  );
}

class _Agenda extends ConsumerStatefulWidget {
  const _Agenda();

  @override
  ConsumerState<_Agenda> createState() => _AgendaState();
}

class _AgendaState extends ConsumerState<_Agenda> {
  late DateTime _bulan;

  @override
  void initState() {
    super.initState();
    final kini = sekarangDiSekolah();
    _bulan = DateTime(kini.year, kini.month);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PemilihBulan(_bulan, saatPilih: (b) => setState(() => _bulan = b)),
      Expanded(
        child: IsiDariBackend(
          nilai: ref.watch(agendaProvider(_bulan)),
          muatUlang: () => ref.refresh(agendaProvider(_bulan).future),
          jarakAtas: 12,
          lainnya: (agenda) => [
            if (agenda.isEmpty)
              const KotakKosong.sehalaman(
                'Tidak ada agenda sekolah di bulan ini.',
                ikon: Icons.event_note_outlined,
              )
            else
              Grup([
                for (final a in agenda) BarisAgenda(a, denganDeskripsi: true),
              ]),
          ],
        ),
      ),
    ],
  );
}
