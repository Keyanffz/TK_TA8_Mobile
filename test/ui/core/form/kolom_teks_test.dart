import 'dart:io';

import 'package:app/ui/core/form/aturan_isian.dart';
import 'package:app/ui/core/form/kolom_password.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/ui/core/form/periksa_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('galat hilang begitu diisi, tanpa menekan kirim lagi', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final password = TextEditingController();
    addTearDown(password.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: form,
            child: Column(
              children: [
                KolomTeks(
                  validator: AturanIsian.wajib('Nama'),
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
                KolomPassword(
                  label: 'Password',
                  pengendali: password,
                  autofill: AutofillHints.password,
                  validator: AturanIsian.wajib('Password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final nama = find.widgetWithText(KolomTeks, 'Nama');

    // Sebelum dikirim, isian yang belum selesai tidak disalahkan.
    await tester.enterText(nama, 'S');
    await tester.enterText(nama, '');
    await tester.pump();
    expect(find.text('Nama wajib diisi.'), findsNothing);

    expect(periksaForm(form), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    await tester.enterText(nama, 'Sari');
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsNothing);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(KolomTeks, 'Password'),
      'rahasia1',
    );
    await tester.pumpAndSettle();
    expect(find.text('Password wajib diisi.'), findsNothing);
  });

  test('semua isian teks di app memakai KolomTeks', () {
    final pemakai = [
      for (final berkas in Directory('lib').listSync(recursive: true))
        if (berkas is File &&
            berkas.path.endsWith('.dart') &&
            berkas.readAsStringSync().contains('TextFormField'))
          berkas.uri.pathSegments.last,
    ];
    expect(pemakai, ['kolom_teks.dart']);
  });
}
