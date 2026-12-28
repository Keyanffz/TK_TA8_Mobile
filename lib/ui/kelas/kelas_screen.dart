import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_guru.dart';
import '../../routing/rute.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/pil_bagian.dart';
import '../core/rekap_bulanan.dart';
import '../core/tema/warna.dart';
import '../core/tombol_pilih.dart';
import 'isian_absensi.dart';
import 'kelas_view_model.dart';
import 'tinggalkan_isian.dart';

/// Kelas yang diampu guru: absensi hari ini, muridnya, dan rekap bulanan.
class KelasScreen extends ConsumerStatefulWidget {
  const KelasScreen({required this.idKelas, super.key});

  /// Null kalau halamannya dibuka dari menu.
  final int? idKelas;

  @override
  ConsumerState<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends ConsumerState<KelasScreen>
    with SingleTickerProviderStateMixin {
  late final _pengendali = TabController(
    length: 3,
    animationDuration: lamaGeserBagian,
    vsync: this,
  );
  late int? _dipilih = widget.idKelas;

  @override
  void didUpdateWidget(KelasScreen lama) {
    super.didUpdateWidget(lama);
    // Null juga selama halaman detail murid terbuka di atasnya, jadi yang terakhir dipertahankan.
    _dipilih = widget.idKelas ?? _dipilih;
  }

  @override
  void dispose() {
    _pengendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final beranda = ref.watch(berandaGuruProvider);
    final semua = beranda.value?.kelas ?? const <KelasDiampu>[];
    if (semua.isEmpty) {
      return Halaman(
        judul: 'Kelas',
        isi: IsiDariBackend(
          nilai: beranda,
          muatUlang: () => ref.refresh(berandaGuruProvider.future),
          lainnya: (_) => const [
            KotakKosong(
              'Anda belum mengampu kelas di tahun ajaran ini. Kepala Sekolah yang menentukan wali kelas dan guru pendamping.',
            ),
          ],
        ),
      );
    }
    final kelas = semua.firstWhere(
      (k) => k.id == _dipilih,
      orElse: () => semua.first,
    );
    final satu = semua.length == 1;
    return Halaman(
      judul: satu ? kelas.nama : 'Kelas',
      aksi: satu
          ? null
          : TombolPilih(
              pilihan: semua,
              aktif: kelas,
              tampil: _NamaKelas.new,
              tooltip: 'Ganti kelas',
              saatPilih: (k) => bukaKelas(context, ref, k.id),
            ),
      bawah: PilBagian(_pengendali, const ['Absensi', 'Murid', 'Rekap']),
      isi: TabBarView(
        controller: _pengendali,
        children: [
          BagianTetap(
            key: ValueKey(('absensi', kelas.id)),
            child: IsianAbsensi(kelas.id),
          ),
          BagianTetap(
            key: ValueKey(('murid', kelas.id)),
            child: _DaftarMurid(kelas.id),
          ),
          BagianTetap(
            key: ValueKey(('rekap', kelas.id)),
            child: RekapBulanan(
              (bulan) => rekapKelasProvider((kelas: kelas.id, bulan: bulan)),
              baris: (rekap) =>
                  rekap.hariTercatat == 0 ? const [] : rekap.murid,
              keterangan: (rekap) => '${rekap.hariTercatat} hari tercatat',
            ),
          ),
        ],
      ),
    );
  }
}

class _NamaKelas extends StatelessWidget {
  const _NamaKelas(this.kelas, {required this.satuBaris});

  final KelasDiampu kelas;
  final bool satuBaris;

  @override
  Widget build(BuildContext context) => Text(
    kelas.nama,
    maxLines: satuBaris ? 1 : null,
    overflow: satuBaris ? TextOverflow.ellipsis : null,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Warna.teks),
  );
}

class _DaftarMurid extends ConsumerWidget {
  const _DaftarMurid(this.idKelas);

  final int idKelas;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IsiDariBackend(
    nilai: ref.watch(muridKelasProvider(idKelas)),
    muatUlang: () => ref.refresh(muridKelasProvider(idKelas).future),
    lainnya: (murid) => [
      if (murid.isEmpty)
        const KotakKosong(kelasTanpaMurid)
      else
        Grup.menyatu([
          for (final m in murid)
            BarisTautan(
              judul: m.nama,
              keterangan: m.panggilan,
              saatDiketuk: () => context.go(Rute.muridKelas(m.id)),
            ),
        ]),
    ],
  );
}
