import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';

class TampilanGalat extends StatelessWidget {
  const TampilanGalat({required this.galat, required this.cobaLagi, super.key});

  final Object galat;
  final VoidCallback cobaLagi;

  @override
  Widget build(BuildContext context) {
    final galat = this.galat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            galat is GalatApi ? galat.pesan : const GalatApi.server().pesan,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: cobaLagi, child: const Text('Coba Lagi')),
      ],
    );
  }
}
