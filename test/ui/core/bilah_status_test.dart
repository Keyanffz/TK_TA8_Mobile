import 'package:app/ui/core/bilah_status.dart';
import 'package:app/ui/core/halaman.dart';
import 'package:app/ui/core/kerangka_lembar.dart';
import 'package:app/ui/core/tema/tema.dart';
import 'package:app/ui/core/tema/warna.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tinggi bagian jam, lebih besar di HP dengan kamera berlubang.
const _tinggi = 44.0;

void main() {
  Future<void> tampilkan(WidgetTester tester, Widget layar) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: _tinggi);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(MaterialApp(theme: temaTk, home: layar));
  }

  void periksa(WidgetTester tester, Brightness temaHp) {
    final gelap = temaHp == Brightness.dark;
    final bilah = find
        .descendant(
          of: find.byType(BilahStatus),
          matching: find.byType(ColoredBox),
        )
        .first;
    expect(tester.getRect(bilah), const Rect.fromLTWH(0, 0, 360, _tinggi));
    expect(
      tester.widget<ColoredBox>(bilah).color,
      gelap ? Colors.black : Colors.white,
    );
    final gaya = SystemChrome.latestStyle!;
    expect(
      gaya.statusBarIconBrightness,
      gelap ? Brightness.light : Brightness.dark,
    );
    // Tanpa ini Android di bawah 15 menggelapkan latarnya.
    expect(gaya.statusBarColor, Colors.transparent);
  }

  final layar = <String, Widget>{
    'halaman menu': const Halaman(judul: 'Kelas', isi: SizedBox.expand()),
    'halaman sebelum beranda': const KerangkaLembar(
      denganMerek: true,
      judul: 'Masuk',
      isi: SizedBox(height: 200),
    ),
  };
  for (final MapEntry(key: nama, value: isi) in layar.entries) {
    testWidgets('$nama: jam dan baterai mengikuti tema HP, juga saat diganti', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tampilkan(tester, isi);
      periksa(tester, Brightness.light);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pump();
      periksa(tester, Brightness.dark);
    });
  }

  testWidgets('blok hijau mulai tepat di bawahnya, isinya tetap terang', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tampilkan(tester, layar['halaman menu']!);
    final hijau = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == Warna.hijau,
    );
    expect(tester.getTopLeft(hijau.first).dy, _tinggi);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Warna.latarMenu,
    );
  });
}
