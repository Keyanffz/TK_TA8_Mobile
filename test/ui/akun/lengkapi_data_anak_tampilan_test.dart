import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/data_contoh.dart';
import '../../../testing/formulir_palsu.dart';
import '../../../testing/gerak_uji.dart';
import '../../../testing/layar_uji.dart';

void main() {
  /// Tiap bagian, dengan isian yang bergantung pada jawaban lain ikut terbuka.
  final bagian = <String, (int, Future<void> Function(WidgetTester))>{
    'Data anak': (0, (_) async {}),
    'Alamat anak': (1, (_) async {}),
    'Ayah': (2, (_) async {}),
    'Pekerjaan dan alamat ayah': (
      3,
      (tester) async {
        await ketuk(tester, 'Keduanya masih hidup');
        await pilih(tester, 'Pekerjaan', 'Lainnya');
        await ketuk(tester, 'Alamat lain');
      },
    ),
    'Kontak utama': (
      6,
      (tester) async {
        await ketuk(tester, 'Keduanya masih hidup');
        await ketuk(tester, 'Wali lain, misalnya kakek atau nenek');
        await pilih(tester, 'Hubungan dengan anak', 'Lainnya');
        await ketuk(tester, 'Ibu');
      },
    ),
    'Kesehatan': (7, (tester) => ketuk(tester, 'Polio')),
  };
  for (final MapEntry(key: judul, value: (lewat, isi)) in bagian.entries) {
    testWidgets('$judul: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await bukaLengkapiData(
        tester,
        dataAnakKosongContoh(),
        ukuran: const Size(360, 2000),
      );
      for (var i = 0; i < lewat; i++) {
        await ketuk(tester, 'Isi Nanti');
      }
      expect(find.text(judul), findsOneWidget);
      await isi(tester);
      await simpan(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });

    for (final animasi in [true, false]) {
      testWidgets(
        '$judul: muat di HP kecil dengan huruf dua kali lipat, animasi $animasi',
        (tester) async {
          if (!animasi) matikanAnimasi(tester);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await bukaLengkapiData(
            tester,
            dataAnakKosongContoh(),
            ukuran: const Size(320, 568),
          );
          for (var i = 0; i < lewat; i++) {
            await ketuk(tester, 'Isi Nanti');
          }
          await isi(tester);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('daftar pilihan: kontras, ukuran sentuh, dan label', (
    tester,
  ) async {
    final semantik = tester.ensureSemantics();
    await bukaLengkapiData(tester, dataTinggal(['ayah.pekerjaan']));
    await pilih(tester, 'Pekerjaan', 'Buruh');
    await tester.tap(isian('Pekerjaan'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantik.dispose();
  });
}
