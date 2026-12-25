import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';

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
          child: _Orang(
            nama: pengguna.nama,
            keterangan: 'Masuk dengan NIS ${pengguna.username}',
          ),
        ),
        lainnya: [
          if (pengguna.anak.isNotEmpty) ...[
            Text('Anak', style: huruf.titleLarge),
            const SizedBox(height: 8),
            Grup([
              for (final anak in pengguna.anak)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _Orang(
                    nama: anak.namaPanggilan,
                    keterangan: anak.keterangan,
                  ),
                ),
            ]),
            const SizedBox(height: 20),
          ],
          const Grup([TombolKeluar(padding: EdgeInsets.all(16))]),
        ],
      ),
    );
  }
}

class _Orang extends StatelessWidget {
  const _Orang({required this.nama, required this.keterangan});

  final String nama;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          Bulatan.inisial(nama),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: huruf.titleLarge),
                Text(
                  keterangan,
                  style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
