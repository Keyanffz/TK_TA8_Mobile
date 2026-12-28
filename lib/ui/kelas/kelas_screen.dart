import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_guru.dart';
import '../../domain/models/kelas.dart';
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
  const KelasScreen({required this.idKelas, required this.bagian, super.key});

  /// Null kalau halamannya dibuka dari menu.
  final int? idKelas;
  final BagianKelas? bagian;

  @override
  ConsumerState<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends ConsumerState<KelasScreen> {
  late int? _dipilih = widget.idKelas;
  late BagianKelas _bagian = widget.bagian ?? BagianKelas.absensi;

  @override
  void didUpdateWidget(KelasScreen lama) {
    super.didUpdateWidget(lama);
    // Null juga selama halaman detail murid terbuka di atasnya, jadi yang terakhir dipertahankan.
    _dipilih = widget.idKelas ?? _dipilih;
    _bagian = widget.bagian ?? _bagian;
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
            KotakKosong.sehalaman(
              'Anda belum mengampu kelas di tahun ajaran ini. Kepala Sekolah yang menentukan wali kelas dan guru pendamping.',
              ikon: Icons.groups_outlined,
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
    return HalamanBagian(
      judul: satu ? kelas.nama : 'Kelas',
      aksi: satu
          ? null
          : TombolPilih(
              pilihan: semua,
              aktif: kelas,
              tampil: _NamaKelas.new,
              tooltip: 'Ganti kelas',
              saatPilih: (k) => bukaKelas(context, ref, k.id, _bagian),
            ),
      // Urutannya sama dengan [BagianKelas]. Isinya dimulai lagi saat kelasnya diganti.
      bagian: {
        'Absensi': IsianAbsensi(kelas.id, key: ValueKey(kelas.id)),
        'Murid': _DaftarMurid(kelas.id, key: ValueKey(kelas.id)),
        'Rekap': RekapBulanan(
          (bulan) => rekapKelasProvider((kelas: kelas.id, bulan: bulan)),
          key: ValueKey(kelas.id),
          baris: (rekap) => rekap.hariTercatat == 0 ? const [] : rekap.murid,
          keterangan: (rekap) => '${rekap.hariTercatat} hari tercatat',
          tombolKosong: FilledButton(
            onPressed: () => context.go(Rute.kelasDiampu(kelas.id)),
            child: const Text('Catat Absensi Hari Ini'),
          ),
        ),
      },
      terbuka: _bagian.index,
      saatPindah: (i) =>
          context.go(Rute.kelasDiampu(kelas.id, BagianKelas.values[i])),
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
  const _DaftarMurid(this.idKelas, {super.key});

  final int idKelas;

  /// NIS sering ditanyakan wali, karena itu nama akunnya. Panggilan yang sudah ada di namanya tidak ditulis dua kali.
  static String _keterangan(MuridKelas m) => [
    if (!m.nama.toLowerCase().split(' ').contains(m.panggilan.toLowerCase()))
      m.panggilan,
    if (m.nis case final nis?) 'NIS $nis' else 'Belum ada NIS',
  ].join(', ');

  @override
  Widget build(BuildContext context, WidgetRef ref) => IsiDariBackend(
    nilai: ref.watch(muridKelasProvider(idKelas)),
    muatUlang: () => ref.refresh(muridKelasProvider(idKelas).future),
    lainnya: (murid) => [
      if (murid.isEmpty)
        const KotakKosong.sehalaman(
          kelasTanpaMurid,
          ikon: Icons.groups_outlined,
        )
      else
        Grup.menyatu([
          for (final m in murid)
            BarisTautan.orang(
              judul: m.nama,
              keterangan: _keterangan(m),
              saatDiketuk: () => context.go(Rute.muridKelas(m.id)),
            ),
        ]),
    ],
  );
}
