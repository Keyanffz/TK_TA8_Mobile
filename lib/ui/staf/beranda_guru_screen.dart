import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_guru.dart';
import '../../domain/models/pengguna.dart';
import '../../utils/format.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/beranda_view_model.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/ukuran.dart';
import '../kelas/kelas_view_model.dart';
import '../kelas/tinggalkan_isian.dart';
import 'beranda_staf.dart';

class BerandaGuruScreen extends StatelessWidget {
  const BerandaGuruScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) {
    return BerandaStaf(
      staf,
      ringkasan: berandaGuruProvider,
      bagian: (beranda) => [
        const JudulBagian('Kelas yang Anda ampu'),
        if (beranda.kelas.isEmpty)
          const KotakKosong(
            'Belum ada kelas untuk Anda di tahun ajaran ini. Wali kelas dan guru pendamping ditentukan oleh Kepala Sekolah.',
          )
        else
          Grup([for (final k in beranda.kelas) _BarisKelas(k)]),
        const SizedBox(height: Ukuran.antarBagian),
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

class _BarisKelas extends ConsumerWidget {
  const _BarisKelas(this.kelas);

  final KelasDiampu kelas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lembar yang sama dengan tab Kelas, jadi membukanya dari sini tidak memuat lagi. Kalau gagal, cukup jumlah muridnya.
    final absensi = ref
        .watch(
          absensiKelasProvider((kelas: kelas.id, tanggal: hariIniDiSekolah())),
        )
        .value;
    final perluDicatat =
        absensi != null && absensi.alasan == null && absensi.murid.isNotEmpty;
    return BarisTautan(
      judul: kelas.nama,
      keterangan: '${perluDicatat ? 'Absensi ' : ''}${kelas.jumlahMurid} murid',
      lencana: perluDicatat
          ? LencanaStatus.tercatat(sudah: absensi.tercatat)
          : null,
      saatDiketuk: () => bukaKelas(context, ref, kelas.id),
    );
  }
}
