import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'gerak.dart';
import 'tema/warna.dart';

/// Foto dari HP yang akan ikut dikirim.
class PratinjauFoto extends StatelessWidget {
  const PratinjauFoto(this.foto, {super.key});

  static const _tinggi = 200.0;

  final File foto;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _tinggi,
    child: Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          foto,
          semanticLabel: 'Foto yang akan dikirim',
          frameBuilder: (_, gambar, bingkai, _) => AnimatedOpacity(
            opacity: bingkai == null ? 0 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : lamaGerak,
            alwaysIncludeSemantics: true,
            child: gambar,
          ),
          cacheHeight: (_tinggi * MediaQuery.devicePixelRatioOf(context))
              .round(),
          errorBuilder: (_, _, _) => Text(
            'Foto ini tidak bisa ditampilkan. Ganti fotonya.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Warna.bahaya),
          ),
        ),
      ),
    ),
  );
}
