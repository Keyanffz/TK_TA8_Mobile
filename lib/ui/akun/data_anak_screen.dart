import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/konfigurasi.dart';
import '../../data/repositories/anak_repository.dart';
import '../../data/services/pembuka_tautan.dart';
import '../../domain/models/data_anak.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import 'rincian_anak.dart';

final dataAnakProvider = FutureProvider.autoDispose.family<DataAnak, int>(
  (ref, id) => ref.watch(anakRepositoryProvider).detail(id),
);

class DataAnakScreen extends ConsumerWidget {
  const DataAnakScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    judul: 'Data Anak',
    bisaKembali: true,
    isi: IsiDariBackend(
      nilai: ref.watch(dataAnakProvider(id)),
      muatUlang: () => ref.refresh(dataAnakProvider(id).future),
      utama: (a) => _utama(context, ref, a),
      lainnya: (a) => _lainnya(context, a),
    ),
  );

  Widget _utama(BuildContext context, WidgetRef ref, DataAnak a) {
    final huruf = Theme.of(context).textTheme;
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KepalaNama(a.namaLengkap, keterangan: a.keterangan),
          if (!a.lengkap) ...[
            const SizedBox(height: 16),
            Text(
              'Masih ada data yang perlu diisi. Formulirnya panjang, jadi diisi lewat web sekolah dengan NIS dan password yang sama.',
              style: huruf.bodyMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _bukaWeb(context, ref, a.id),
              child: const Text('Lengkapi di Web'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _bukaWeb(BuildContext context, WidgetRef ref, int id) async {
    final papan = ScaffoldMessenger.of(context);
    final uri = Uri.parse('$alamatWeb/dashboard/anak/$id');
    if (await ref.read(pembukaTautanProvider).buka(uri)) return;
    papan.showSnackBar(
      SnackBar(content: Text('Browser tidak bisa dibuka. Alamatnya $uri')),
    );
  }

  List<Widget> _lainnya(BuildContext context, DataAnak a) {
    final huruf = Theme.of(context).textTheme;
    return [
      RincianAnak(a),
      if (a.ayah != null || a.ibu != null) ...[
        const SizedBox(height: 24),
        Text('Orang tua', style: huruf.titleLarge),
        const SizedBox(height: 8),
        Grup.menyatu([
          for (final (sebutan, orang) in [('Ayah', a.ayah), ('Ibu', a.ibu)])
            if (orang != null)
              BarisRincian(sebutan, [orang.nama, ?orang.noHp].join('\n')),
        ]),
      ],
      const SizedBox(height: 16),
      Text(
        'Ada data yang salah? Hubungi sekolah untuk mengubahnya.',
        style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
      ),
    ];
  }
}
