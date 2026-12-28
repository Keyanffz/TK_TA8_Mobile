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
import '../kelas/kelas_view_model.dart';
import '../kelas/tinggalkan_isian.dart';
import 'beranda_staf.dart';

class BerandaGuruScreen extends StatelessWidget {
  const BerandaGuruScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return BerandaStaf(
      staf,
      ringkasan: berandaGuruProvider,
      bagian: (beranda) => [
        Text('Kelas yang Anda ampu', style: huruf.titleLarge),
        const SizedBox(height: 8),
        Grup.menyatu([
          if (beranda.kelas.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Belum ada di tahun ajaran ini. Kepala Sekolah yang menentukan wali kelas dan guru pendamping.',
                style: huruf.bodyLarge,
              ),
            ),
          for (final k in beranda.kelas) _BarisKelas(k),
        ]),
        const SizedBox(height: 24),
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
