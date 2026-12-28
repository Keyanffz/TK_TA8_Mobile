import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/pembuka_tautan.dart';
import '../../utils/format.dart';

/// WhatsApp dan telepon ke satu orang. WhatsApp hanya ada untuk nomor HP Indonesia.
class TombolHubungi extends ConsumerWidget {
  const TombolHubungi(this.nama, this.noHp, {super.key});

  final String nama;
  final String noHp;

  Future<void> _buka(
    BuildContext context,
    WidgetRef ref,
    Uri alamat,
    String aplikasi,
  ) async {
    final papan = ScaffoldMessenger.of(context);
    if (await ref.read(pembukaTautanProvider).buka(alamat)) return;
    papan.showSnackBar(
      SnackBar(content: Text('$aplikasi tidak dapat dibuka di HP ini.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nomorWa = nomorWhatsApp(noHp);
    return Wrap(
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
            Uri(scheme: 'tel', path: noHp.replaceAll(RegExp(r'[^\d+]'), '')),
            'Aplikasi telepon',
          ),
          icon: const Icon(Icons.call_outlined, size: 20),
          label: Text('Telepon', semanticsLabel: 'Telepon $nama'),
        ),
      ],
    );
  }
}
