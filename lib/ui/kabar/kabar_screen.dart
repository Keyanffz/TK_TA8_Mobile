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
import '../notifikasi/lonceng.dart';
import '../sesi/sesi_view_model.dart';
import 'baris_agenda.dart';
import 'baris_pengumuman.dart';
import 'kabar_view_model.dart';
import 'kartu_kegiatan.dart';

enum BagianKabar {
  kegiatan('Kegiatan'),
  pengumuman('Pengumuman'),
  agenda('Agenda');

  const BagianKabar(this.label);

  final String label;
}

class KabarScreen extends StatefulWidget {
  const KabarScreen({required this.bagian, super.key});

  /// Bagian yang dibuka lewat tautan. Null kalau halamannya dibuka dari menu.
  final BagianKabar? bagian;

  @override
  State<KabarScreen> createState() => _KabarScreenState();
}

class _KabarScreenState extends State<KabarScreen>
    with SingleTickerProviderStateMixin {
  late final _pengendali = TabController(
    length: BagianKabar.values.length,
    initialIndex: widget.bagian?.index ?? 0,
    animationDuration: lamaGeserBagian,
    vsync: this,
  );

  @override
  void didUpdateWidget(KabarScreen lama) {
    super.didUpdateWidget(lama);
    final bagian = widget.bagian;
    if (bagian != null && bagian != lama.bagian) {
      _pengendali.index = bagian.index;
    }
  }

  @override
  void dispose() {
    _pengendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Kabar',
      aksi: const Lonceng(),
      bawah: PilBagian(_pengendali, [
        for (final b in BagianKabar.values) b.label,
      ]),
      isi: TabBarView(
        controller: _pengendali,
        children: const [
          BagianTetap(child: _Kegiatan()),
          BagianTetap(child: _Pengumuman()),
          BagianTetap(child: _Agenda()),
        ],
      ),
    );
  }
}

class _Kegiatan extends ConsumerWidget {
  const _Kegiatan();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IsiDariBackend(
    nilai: ref.watch(daftarKegiatanProvider),
    muatUlang: () => ref.refresh(daftarKegiatanProvider.future),
    lainnya: (data) => [
      if (data.isi.isEmpty)
        KotakKosong(
          ref.watch(sesiProvider).value is StafMasuk
              ? 'Belum ada kegiatan kelas.'
              : 'Belum ada kegiatan. Foto dan cerita kegiatan kelas dari guru akan muncul di sini.',
        ),
      for (final k in data.isi)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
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

class _Pengumuman extends ConsumerWidget {
  const _Pengumuman();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IsiDariBackend(
    nilai: ref.watch(daftarPengumumanProvider),
    muatUlang: () => ref.refresh(daftarPengumumanProvider.future),
    lainnya: (data) => [
      if (data.isi.isEmpty)
        const KotakKosong('Belum ada pengumuman dari sekolah.')
      else
        Grup([
          for (final p in data.isi)
            BarisPengumuman(
              p,
              saatDiketuk: () => context.go(Rute.detailPengumuman(p.id)),
            ),
        ]),
      if (data.masihAda) ...[
        const SizedBox(height: 16),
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
              const KotakKosong('Tidak ada agenda sekolah di bulan ini.')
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
