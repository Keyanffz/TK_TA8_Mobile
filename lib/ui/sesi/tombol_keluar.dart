import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'sesi_view_model.dart';

class TombolKeluar extends ConsumerStatefulWidget {
  const TombolKeluar({super.key});

  @override
  ConsumerState<TombolKeluar> createState() => _TombolKeluarState();
}

class _TombolKeluarState extends ConsumerState<TombolKeluar> {
  bool _keluar = false;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
        minimumSize: const Size(72, 48),
      ),
      onPressed: _keluar
          ? null
          : () {
              setState(() => _keluar = true);
              ref.read(sesiProvider.notifier).keluar();
            },
      child: Text(_keluar ? 'Sedang keluar...' : 'Keluar'),
    );
  }
}
