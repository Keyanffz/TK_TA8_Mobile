import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Latar jam dan baterai mengikuti tema HP, bukan warna app: putih dengan ikon gelap, atau hitam dengan ikon putih.
/// Sejak Android 15 bagian itu tidak punya warna sendiri, jadi app yang menggambarnya. [child] mulai tepat di bawahnya.
class BilahStatus extends StatelessWidget {
  const BilahStatus({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gelap = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return AnnotatedRegion(
      value: (gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            // Sebelum Android 15, Flutter menutupnya dengan hitam tembus pandang kalau tidak disebut.
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Warna.kartu,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: gelap ? Colors.black : Colors.white,
            child: SizedBox(height: MediaQuery.paddingOf(context).top),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
