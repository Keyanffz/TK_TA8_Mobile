import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'gerak.dart';
import 'tema/warna.dart';

/// Foto dari HP yang akan ikut dikirim.
class PratinjauFoto extends StatelessWidget {
  const PratinjauFoto(this.foto, {this.tinggi = 200, super.key});

  final File foto;
  final double tinggi;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: tinggi,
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
          cacheHeight: (tinggi * MediaQuery.devicePixelRatioOf(context))
              .round(),
          errorBuilder: (_, _, _) => Text(
            'Foto ini tidak dapat ditampilkan. Pilih foto lain.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Warna.bahaya),
          ),
        ),
      ),
    ),
  );
}

/// Tempat fotonya nanti, setinggi [PratinjauFoto]-nya, dengan tombol untuk mengambilnya.
class BingkaiFoto extends StatelessWidget {
  const BingkaiFoto({required this.tinggi, required this.isi, super.key});

  final double tinggi;
  final List<Widget> isi;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: tinggi),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Warna.latarMenu,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.photo_camera_outlined,
          size: 48,
          color: Warna.teksRedup,
        ),
        const SizedBox(height: 12),
        ...isi,
      ],
    ),
  );
}
