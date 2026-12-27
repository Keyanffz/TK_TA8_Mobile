import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';
import 'versi_view_model.dart';

class AkunScreen extends ConsumerWidget {
  const AkunScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();

    final pengguna = sesi.pengguna;
    return Halaman(
      judul: 'Akun',
      isi: GulirHalaman(
        utama: KartuUtama(
          child: MergeSemantics(
            child: Row(
              children: [
                Bulatan.inisial(pengguna.nama),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pengguna.nama, style: huruf.titleLarge),
                      Text(
                        'Masuk dengan NIS ${pengguna.username}',
                        style: huruf.bodyMedium?.copyWith(
                          color: Warna.teksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
            BarisTautan(
              judul: 'Versi Aplikasi',
              penanda: ref.watch(adaUpdateProvider) ? 'Ada update' : null,
              saatDiketuk: () => context.go(Rute.versi),
            ),
            const TombolKeluar(padding: EdgeInsets.all(16)),
          ]),
        ],
      ),
    );
  }
}
