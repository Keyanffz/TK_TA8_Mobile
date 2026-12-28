import 'package:app/ui/core/form/pilihan_radio.dart';
import 'package:app/ui/core/gerak.dart';
import 'package:app/ui/core/halaman.dart';
import 'package:app/ui/core/tema/tema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/gerak_uji.dart';

void main() {
  Future<void> pasang(WidgetTester tester, Widget isi) => tester.pumpWidget(
    MaterialApp(
      theme: temaTk,
      home: Scaffold(body: isi),
    ),
  );

  /// Pudar yang sedang berlaku pada [teks]. 1 berarti tampil penuh.
  double tampak(WidgetTester tester, String teks) => tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text(teks),
          matching: find.descendant(
            of: find.byType(GantiHalus),
            matching: find.byType(FadeTransition),
          ),
        ),
      )
      .fold(1, (pudar, w) => pudar * w.opacity.value);

  group('IsiDariBackend', () {
    Future<void> tampilkan(WidgetTester tester, AsyncValue<String> nilai) =>
        pasang(
          tester,
          IsiDariBackend(
            nilai: nilai,
            muatUlang: () async {},
            lainnya: (teks) => [Text(teks)],
          ),
        );

    testWidgets('isi muncul halus sesudah dimuat pertama kali', (tester) async {
      await tampilkan(tester, const AsyncLoading());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tampilkan(tester, const AsyncData('Kegiatan'));
      expect(tampak(tester, 'Kegiatan'), 0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tampak(tester, 'Kegiatan'), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(tampak(tester, 'Kegiatan'), 1);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('tidak berkedip saat dimuat ulang', (tester) async {
      const lama = AsyncData('Kegiatan');
      await tampilkan(tester, lama);
      expect(tampak(tester, 'Kegiatan'), 1);

      await tampilkan(
        tester,
        // Yang diberikan Riverpod selama provider dimuat ulang.
        // ignore: invalid_use_of_internal_member
        const AsyncLoading<String>().copyWithPrevious(lama),
      );
      expect(tampak(tester, 'Kegiatan'), 1);

      await tampilkan(tester, const AsyncData('Kegiatan baru'));
      expect(tampak(tester, 'Kegiatan baru'), 1);
      expect(find.text('Kegiatan'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('langsung tampil kalau animasi HP mati', (tester) async {
      matikanAnimasi(tester);
      await tampilkan(tester, const AsyncLoading());
      await tampilkan(tester, const AsyncData('Kegiatan'));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.descendant(
          of: find.byType(GantiHalus),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    });
  });

  testWidgets(
    'GantiHalus: yang keluar tidak dibacakan dan tidak bisa ditekan',
    (tester) async {
      final semantik = tester.ensureSemantics();
      var ditekan = 0;
      Widget isi(String teks) => Align(
        alignment: Alignment.topLeft,
        child: GantiHalus(
          child: TextButton(
            key: ValueKey(teks),
            onPressed: teks == 'Lama' ? () => ditekan++ : null,
            child: Text(teks),
          ),
        ),
      );
      await pasang(tester, isi('Lama'));
      await pasang(tester, isi('Baru'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Lama'), findsOneWidget);
      expect(find.semantics.byLabel('Lama'), findsNothing);
      expect(find.semantics.byLabel('Baru'), findsOneWidget);
      await tester.tap(find.text('Lama'), warnIfMissed: false);
      expect(ditekan, 0);
      semantik.dispose();
    },
  );

  testWidgets('memilih radio memberi getar pilihan', (tester) async {
    final getar = catatGetar(tester);
    await pasang(
      tester,
      PilihanRadio(
        label: 'Alasan',
        pilihan: const {1: 'Sakit', 2: 'Izin'},
        pesanKosong: 'Pilih dulu.',
        saatBerubah: (_) {},
      ),
    );
    await tester.tap(find.text('Izin'));
    await tester.pumpAndSettle();
    expect(getar, [getarPilihan]);
    await tester.tap(find.text('Izin'));
    await tester.pumpAndSettle();
    expect(getar, [getarPilihan]);
  });
}
