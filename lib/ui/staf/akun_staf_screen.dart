import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../absensi/absensi_view_model.dart';
import '../absensi/ringkasan_bulan.dart';
import '../akun/baris_versi.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../sesi/tombol_keluar.dart';

class AkunStafScreen extends ConsumerWidget {
  const AkunStafScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kini = hariIniDiSekolah();
    final bulan = DateTime(kini.year, kini.month);
    final riwayat = riwayatAbsensiProvider(bulan);
    return Halaman(
      judul: 'Akun',
      isi: GulirHalaman(
        utama: KartuUtama(
          child: KepalaNama(
            staf.nama,
            keterangan: '${staf.jabatan}, ${staf.email}',
          ),
        ),
        lainnya: [
          RingkasanBulan(
            bulan,
            riwayat: ref.watch(riwayat),
            muatUlang: () => ref.invalidate(riwayat),
            tautan: BarisTautan(
              judul: 'Riwayat Absensi',
              saatDiketuk: () => context.go(Rute.riwayatAbsensi),
            ),
          ),
          const SizedBox(height: 24),
          Grup.menyatu(const [
            BarisVersi(),
            TombolKeluar(padding: EdgeInsets.all(16)),
          ]),
        ],
      ),
    );
  }
}
