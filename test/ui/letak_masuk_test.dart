import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/aplikasi_uji.dart';
import '../../testing/muat_font.dart';
import '../../testing/penyimpanan_palsu.dart';

void main() {
  setUpAll(muatFontSekolah);

  for (final (hp, ukuran, keyboard) in [
    ('Pixel 7', const Size(411, 914), 337.0),
    ('HP kecil', const Size(360, 760), 280.0),
  ]) {
    testWidgets('$hp: isian menempel di bawah dan naik bersama keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        aplikasiUji(AdaptorPalsu(koneksiPutus), PenyimpananPalsu()),
      );
      await tester.pumpAndSettle();
      final masuk = find.widgetWithText(FilledButton, 'Masuk');
      final google = find.widgetWithText(OutlinedButton, 'Masuk dengan Google');
      double sisaDiBawah(Finder tombol) =>
          ukuran.height - tester.getBottomLeft(tombol).dy;

      expect(sisaDiBawah(google), 20);

      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      // Tombol Google hilang selama mengetik, supaya Masuk tetap tepat di atas keyboard.
      expect(google, findsNothing);
      expect(sisaDiBawah(masuk) - keyboard, 20);
      expect(find.text('TK Tarbiyatul Athfal 8').hitTestable(), findsOneWidget);
      expect(find.text('Masuk ke akun Anda').hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(find.byType(Image)).dy, greaterThan(24));

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(sisaDiBawah(google), 20);
    });
  }
}
