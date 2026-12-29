import 'package:app/data/services/penyimpanan.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/aplikasi_uji.dart';
import '../../testing/data_contoh.dart';
import '../../testing/penyimpanan_palsu.dart';

void main() {
  late AdaptorPalsu adaptor;

  Map<String, dynamic> tunggakan(int idAnak) {
    final tagihan = tagihanContoh(id: 500 + idAnak, status: 'terlambat');
    return {
      ...tagihan,
      'murid': {...tagihan['murid'] as Map<String, dynamic>, 'id': idAnak},
    };
  }

  bool untukPenanda(RequestOptions p) =>
      p.path == '/tagihan' && p.queryParameters['filter[status]'] != null;

  /// Asman (id 1) sedang tampil, Emin (id 31) tidak. [menunggak] null meniru permintaan yang gagal.
  Future<void> buka(
    WidgetTester tester,
    List<int>? Function() menunggak, {
    int jumlahAnak = 2,
  }) async {
    final biasa = backend({
      '/auth/me': userContoh(jumlahAnak: jumlahAnak),
      '/dashboard': berandaContoh(),
      '/tagihan': <Object>[],
    });
    adaptor = AdaptorPalsu((p) {
      if (!untukPenanda(p)) return biasa(p);
      final id = menunggak();
      return id == null
          ? backend({})(p)
          : backend({'/tagihan': id.map(tunggakan).toList()})(p);
    });
    await tester.pumpWidget(
      aplikasiUji(adaptor, PenyimpananPalsu({KunciSimpan.token: 'token'})),
    );
    await tester.pumpAndSettle();
  }

  Finder titik() => find.byWidgetPredicate(
    (w) => w is Badge && w.isLabelVisible && w.label == null,
  );

  Future<void> ketuk(WidgetTester tester, String teks) async {
    await tester.tap(find.text(teks).last);
    await tester.pumpAndSettle();
  }

  testWidgets('anak lain menunggak: titik di tombol, keterangan di menunya', (
    tester,
  ) async {
    final semantik = tester.ensureSemantics();
    await buka(tester, () => [31]);

    expect(titik(), findsOneWidget);
    expect(find.text('Tagihan terlambat'), findsNothing);
    expect(
      tester.getSemantics(find.text('Asman')).getSemanticsData().label,
      contains('Tagihan Emin terlambat'),
    );

    await ketuk(tester, 'Asman');
    expect(find.text('Tagihan terlambat'), findsOneWidget);
    expect(
      'Tagihan terlambat'.allMatches(
        tester.getSemantics(find.text('Emin')).label,
      ),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
    semantik.dispose();
  });

  testWidgets('hanya anak yang tampil menunggak: tombolnya tanpa titik', (
    tester,
  ) async {
    await buka(tester, () => [1]);
    expect(titik(), findsNothing);

    await ketuk(tester, 'Asman');
    expect(find.text('Tagihan terlambat'), findsOneWidget);
    await ketuk(tester, 'Emin');
    expect(titik(), findsOneWidget);
  });

  testWidgets('hilang sesudah dibayar dan halamannya ditarik', (tester) async {
    var menunggak = [31];
    await buka(tester, () => menunggak);
    for (final tab in ['Beranda', 'Tagihan']) {
      menunggak = [31];
      await ketuk(tester, tab);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(titik(), findsOneWidget, reason: tab);

      menunggak = [];
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(titik(), findsNothing, reason: tab);
    }
  });

  testWidgets('gagal memuatnya tidak mengganggu halaman', (tester) async {
    await buka(tester, () => null);

    expect(titik(), findsNothing);
    expect(find.text('Coba Lagi'), findsNothing);
    expect(find.text('Asman'), findsOneWidget);
  });

  testWidgets('satu anak: tidak ada permintaan tambahan', (tester) async {
    await buka(tester, () => [1], jumlahAnak: 1);

    expect(adaptor.permintaan.where(untukPenanda), isEmpty);
    expect(titik(), findsNothing);
  });

  testWidgets('huruf dua kali di HP kecil tidak meluber', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await buka(tester, () => [1, 31]);

    await ketuk(tester, 'Asman');
    expect(find.text('Tagihan terlambat'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
