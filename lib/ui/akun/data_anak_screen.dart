import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/data_anak.dart';
import '../../domain/models/formulir_anak.dart';
import '../../routing/rute.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/ukuran.dart';
import '../core/tema/warna.dart';
import 'isian_anak.dart';
import 'lengkapi_data_anak_view_model.dart';
import 'rincian_anak.dart';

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
      utama: (a) => _utama(context, a),
      lainnya: (a) => _lainnya(context, a),
    ),
  );

  Widget _utama(BuildContext context, DataAnak a) {
    final huruf = Theme.of(context).textTheme;
    final FormulirAnak(:kurang, :kurangDiSekolah) = a.formulir;
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KepalaNama(a.namaLengkap, keterangan: a.keterangan),
          if (a.aktif && kurangDiSekolah.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Belum diisi sekolah: ${_daftar(kurangDiSekolah.map(sebutanIsian))}. Hubungi sekolah untuk melengkapinya.',
              style: huruf.bodyLarge,
            ),
          ],
          if (a.aktif && kurang.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(_kurang(a.formulir), style: huruf.bodyLarge),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go(Rute.lengkapiAnak(a.id)),
              child: const Text('Lengkapi Data'),
            ),
          ],
        ],
      ),
    );
  }

  /// Sampai tiga isian disebut satu per satu, supaya wali tahu apa yang perlu disiapkan.
  static String _kurang(FormulirAnak formulir) {
    final yang = formulir.kurang.length <= 3
        ? formulir.kurang.map(sebutanIsian)
        : {
            for (final b in formulir.bagian)
              if (!b.opsional)
                switch (b) {
                  BagianFormulir.ayah ||
                  BagianFormulir.pekerjaanAyah => 'data ayah',
                  BagianFormulir.ibu ||
                  BagianFormulir.pekerjaanIbu => 'data ibu',
                  _ => b.judul.toLowerCase(),
                },
          };
    return 'Data yang masih kosong: ${_daftar(yang)}.';
  }

  static String _daftar(Iterable<String> isi) => switch (isi.toList()) {
    [final satu] => satu,
    [final a, final b] => '$a dan $b',
    [...final awal, final akhir] => '${awal.join(', ')}, dan $akhir',
    [] => '',
  };

  List<Widget> _lainnya(BuildContext context, DataAnak a) {
    final huruf = Theme.of(context).textTheme;
    return [
      RincianAnak(a),
      // Bagian ini tidak wajib, jadi tidak ikut ditagih di atas. Selama data wajibnya belum lengkap, ia ada di formulir.
      if (a.aktif &&
          a.lengkap &&
          a.formulir.adaYangKosong(BagianFormulir.kesehatan)) ...[
        const SizedBox(height: Ukuran.antarKotak),
        Grup([
          BarisTautan(
            judul: 'Tambah Data Kesehatan',
            saatDiketuk: () =>
                context.go(Rute.lengkapiAnak(a.id, BagianFormulir.kesehatan)),
          ),
        ]),
      ],
      if (a.ayah != null || a.ibu != null) ...[
        const SizedBox(height: Ukuran.antarBagian),
        const JudulBagian('Orang tua'),
        Grup.menyatu([
          for (final (sebutan, orang) in [('Ayah', a.ayah), ('Ibu', a.ibu)])
            if (orang != null)
              BarisRincian(sebutan, [orang.nama, ?orang.noHp].join('\n')),
        ]),
      ],
      const SizedBox(height: Ukuran.antarBagian),
      Text(
        'Ada data yang salah? Hubungi sekolah untuk mengubahnya.',
        style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
      ),
    ];
  }
}
