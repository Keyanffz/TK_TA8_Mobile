import 'package:app/ui/core/form/kolom_ketuk.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/ui/core/tema/tema.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/gerak_uji.dart';

void main() {
  const pilihan = {'sd': 'SD', 'smp': 'SMP'};
  final kolom = find.widgetWithText(InputDecorator, 'Pendidikan');
  final teks = find.widgetWithText(KolomTeks, 'Nama');

  Future<List<String?>> pasang(
    WidgetTester tester, {
    String? nilai,
    GlobalKey<FormState>? form,
  }) async {
    final dipilih = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTk,
        home: Scaffold(
          body: Form(
            key: form,
            child: Column(
              children: [
                KolomTeks(decoration: const InputDecoration(labelText: 'Nama')),
                KolomPilihan(
                  label: 'Pendidikan',
                  pilihan: pilihan,
                  nilai: nilai,
                  bisaDikosongkan: true,
                  validator: (isi) =>
                      isi == null || isi.isEmpty ? 'Wajib.' : null,
                  saatDipilih: dipilih.add,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return dipilih;
  }

  testWidgets('setinggi isian teks, kosong maupun terisi', (tester) async {
    await pasang(tester);
    expect(tester.getSize(kolom).height, tester.getSize(teks).height);
    await pasang(tester, nilai: 'sd');
    expect(tester.getSize(kolom).height, tester.getSize(teks).height);
  });

  testWidgets('bisa dibuka dan dipilih dengan keyboard', (tester) async {
    final dipilih = await pasang(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.widget<InputDecorator>(kolom).isFocused, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('SMP'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('SMP'), findsNothing);
    expect(dipilih, isEmpty);
  });

  testWidgets('papan ketik isian sebelumnya tidak muncul lagi', (tester) async {
    await pasang(tester);
    await tester.showKeyboard(teks);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(kolom);
    await tester.pumpAndSettle();
    await tester.tap(find.text('SD'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.widget<InputDecorator>(kolom).isFocused, isTrue);
  });

  testWidgets('terbaca sebagai tombol dengan label dan pilihannya', (
    tester,
  ) async {
    final semantik = tester.ensureSemantics();
    await pasang(tester, nilai: 'smp');
    expect(
      tester.getSemantics(kolom),
      isSemantics(
        label: 'Pendidikan\nSMP',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
      ),
    );
    semantik.dispose();
  });

  testWidgets('galat hilang begitu dipilih, dan bergetar pendek', (
    tester,
  ) async {
    final getar = catatGetar(tester);
    final form = GlobalKey<FormState>();
    final dipilih = await pasang(tester, form: form);
    form.currentState!.validate();
    await tester.pumpAndSettle();
    expect(find.text('Wajib.'), findsOneWidget);
    await tester.tap(kolom);
    await tester.pumpAndSettle();
    await tester.tap(find.text('SD'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib.'), findsNothing);
    expect(find.text('SD'), findsOneWidget);
    expect(dipilih, ['sd']);
    expect(getar, [getarPilihan]);
  });
}
