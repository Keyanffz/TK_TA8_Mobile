import 'package:material_ui/material_ui.dart';

import '../core/tema/warna.dart';

/// Mengikuti pedoman merek Google: latar putih, logo berwarna asli, dan kalimat yang tidak diubah.
class TombolGoogle extends StatelessWidget {
  const TombolGoogle({
    required this.memeriksa,
    required this.saatDitekan,
    super.key,
  });

  final bool memeriksa;
  final VoidCallback saatDitekan;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: memeriksa ? null : saatDitekan,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(64, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      backgroundColor: Warna.kartu,
      foregroundColor: Warna.teks,
      side: const BorderSide(color: Warna.garisIsian),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!memeriksa) ...[
          Image.asset(
            'assets/gambar/google.png',
            width: 20,
            height: 20,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
        ],
        Flexible(
          child: Text(memeriksa ? 'Memeriksa...' : 'Masuk dengan Google'),
        ),
      ],
    ),
  );
}
