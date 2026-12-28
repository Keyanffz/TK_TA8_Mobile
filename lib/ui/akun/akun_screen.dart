import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../staf/akun_staf_screen.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';
import 'baris_versi.dart';

class AkunScreen extends ConsumerWidget {
  const AkunScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is StafMasuk) return AkunStafScreen(sesi.staf);
    if (sesi is! WaliMasuk) return const SizedBox.shrink();

    final pengguna = sesi.pengguna;
    return Halaman(
      judul: 'Akun',
      isi: GulirHalaman(
        utama: KartuUtama(
          child: KepalaNama(
            pengguna.nama,
            keterangan: 'Masuk dengan NIS ${pengguna.username}',
          ),
        ),
        lainnya: [
          Text('Anak', style: huruf.titleLarge),
          const SizedBox(height: 8),
          Grup.menyatu([
            for (final anak in pengguna.anak)
              BarisTautan(
                kiri: Bulatan.inisial(anak.namaPanggilan),
                judul: anak.namaPanggilan,
                keterangan: anak.keterangan,
                saatDiketuk: () => context.go(Rute.dataAnak(anak.id)),
              ),
            BarisTautan(
              judul: 'Tambah Anak',
              saatDiketuk: () => context.go(Rute.tambahAnak),
            ),
          ]),
          const SizedBox(height: 24),
          Grup.menyatu([
            BarisTautan(
              judul: 'Profil Saya',
              saatDiketuk: () => context.go(Rute.profil),
            ),
            BarisTautan(
              judul: 'Ganti Password',
              saatDiketuk: () => context.go(Rute.password),
            ),
            const BarisVersi(),
            const TombolKeluar(padding: EdgeInsets.all(16)),
          ]),
        ],
      ),
    );
  }
}
