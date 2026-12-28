import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/data_anak.dart';
import '../akun/lengkapi_data_anak_view_model.dart';
import '../akun/rincian_anak.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../core/tombol_hubungi.dart';

/// Kontak wali dan data diri satu murid, untuk gurunya.
class DetailMuridScreen extends ConsumerWidget {
  const DetailMuridScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    judul: 'Data Murid',
    bisaKembali: true,
    isi: IsiDariBackend(
      nilai: ref.watch(dataAnakProvider(id)),
      muatUlang: () => ref.refresh(dataAnakProvider(id).future),
      utama: (a) => KartuUtama(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KepalaNama(a.namaLengkap, keterangan: a.keterangan),
            if (a.kontak.isEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Belum ada nomor HP wali. Minta Kepala Sekolah melengkapinya.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            for (final k in a.kontak) ...[
              const SizedBox(height: 16),
              _Kontak(k),
            ],
          ],
        ),
      ),
      lainnya: (a) => [RincianAnak(a)],
    ),
  );
}

class _Kontak extends StatelessWidget {
  const _Kontak(this.kontak);

  final KontakWali kontak;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final KontakWali(:nama, :hubungan, :noHp) = kontak;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nama, style: huruf.titleMedium),
              Text(
                '${hubungan.label}, $noHp',
                style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TombolHubungi(nama, noHp),
      ],
    );
  }
}
