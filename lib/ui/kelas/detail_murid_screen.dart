import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/pembuka_tautan.dart';
import '../../domain/models/data_anak.dart';
import '../../utils/format.dart';
import '../akun/lengkapi_data_anak_view_model.dart';
import '../akun/rincian_anak.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';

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

class _Kontak extends ConsumerWidget {
  const _Kontak(this.kontak);

  final KontakWali kontak;

  Future<void> _buka(
    BuildContext context,
    WidgetRef ref,
    Uri alamat,
    String aplikasi,
  ) async {
    final papan = ScaffoldMessenger.of(context);
    if (await ref.read(pembukaTautanProvider).buka(alamat)) return;
    papan.showSnackBar(
      SnackBar(content: Text('$aplikasi tidak bisa dibuka di HP ini.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final KontakWali(:nama, :hubungan, :noHp) = kontak;
    final nomorWa = nomorWhatsApp(noHp);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nama, style: huruf.labelLarge),
              Text(
                '${hubungan.label}, $noHp',
                style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (nomorWa != null)
              FilledButton.tonalIcon(
                onPressed: () => _buka(
                  context,
                  ref,
                  Uri.https('wa.me', '/$nomorWa'),
                  'WhatsApp',
                ),
                icon: const Icon(Icons.chat_outlined, size: 20),
                label: Text('WhatsApp', semanticsLabel: 'WhatsApp $nama'),
              ),
            TextButton.icon(
              onPressed: () => _buka(
                context,
                ref,
                Uri(
                  scheme: 'tel',
                  path: noHp.replaceAll(RegExp(r'[^\d+]'), ''),
                ),
                'Aplikasi telepon',
              ),
              icon: const Icon(Icons.call_outlined, size: 20),
              label: Text('Telepon', semanticsLabel: 'Telepon $nama'),
            ),
          ],
        ),
      ],
    );
  }
}
