import 'package:material_ui/material_ui.dart';

import '../tema/warna.dart';

class PesanGalat extends StatelessWidget {
  const PesanGalat(this.pesan, {super.key});

  final String? pesan;

  @override
  Widget build(BuildContext context) {
    final pesan = this.pesan;
    if (pesan == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Warna.bahayaLembut,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              pesan,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: Warna.bahaya),
            ),
          ),
        ),
      ),
    );
  }
}
