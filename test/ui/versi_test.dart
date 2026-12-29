import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/layar_uji.dart';

void main() {
  // PembukaPalsu menaruh berkas di folder sementara yang dipakai semua test.
  void buangApk() {
    final apk = File('${Directory.systemTemp.path}/uji-tk-ta8-2.apk');
    if (apk.existsSync()) apk.deleteSync();
  }

  setUp(buangApk);
  tearDown(buangApk);

  final data = {
    '/auth/me': userContoh(),
    '/dashboard': berandaContoh(),
    '/notifikasi/belum-dibaca': {'jumlah': 0},
  };
  final api = backend(data);

  /// Versi yang terpasang di test 1.0.0 dengan kode 1, lihat `aplikasiUji`.
  ResponseBody Function(RequestOptions) situs({
    int kode = 2,
    ResponseBody Function(RequestOptions)? apk,
  }) =>
      (p) => switch (p.uri.path) {
        '/aplikasi/versi.json' => balasanJson({
          'versi': '1.0.$kode',
          'kode': kode,
          'ukuran': 3 * 1024 * 1024,
        }),
        '/aplikasi/tk-ta8.apk' => (apk ?? koneksiPutus)(p),
        _ => api(p),
      };

  Future<LayarUji> bukaVersi(
    WidgetTester tester,
    ResponseBody Function(RequestOptions) balas, {
    Size ukuran = const Size(360, 1300),
  }) async {
    final layar = await LayarUji.buka(tester, data, ukuran: ukuran);
    layar.adaptor.balas = balas;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    await ketuk(tester, 'Akun');
    await ketuk(tester, 'Versi Aplikasi');
    return layar;
  }

  /// Unduhan menulis file sungguhan, jadi butuh waktu di luar jam tiruan test.
  Future<void> tekanUpdate(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Update Aplikasi'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Update Aplikasi'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('file update versi yang terpasang dibuang saat app dibuka', (
    tester,
  ) async {
    final layar = await LayarUji.buka(tester, data);
    expect(layar.pembuka.dihapus, ['tk-ta8-1.apk']);
  });

  testWidgets('titik penanda di tab dan menu hanya saat ada update', (
    tester,
  ) async {
    final semantik = tester.ensureSemantics();
    final titik = find.bySemanticsLabel(RegExp('Ada update'));
    final layar = await bukaVersi(tester, situs(kode: 1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(titik, findsNothing);

    layar.adaptor.balas = situs();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(titik, findsNWidgets(2));
    semantik.dispose();
  });

  testWidgets('unduhan berlanjut saat wali membuka halaman lain', (
    tester,
  ) async {
    final aliran = StreamController<Uint8List>();
    Future<void> kirim(int byte) => tester.runAsync(() async {
      aliran.add(Uint8List(byte));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });

    final layar = await bukaVersi(
      tester,
      situs(apk: (_) => ResponseBody(aliran.stream, 200)),
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('Update Aplikasi'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await kirim(3 * 1024 * 512);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mengunduh 50%'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await ketuk(tester, 'Versi Aplikasi');
    expect(find.textContaining('Mengunduh 50%'), findsOneWidget);
    expect(find.text('Update Aplikasi'), findsNothing);

    await kirim(3 * 1024 * 512);
    await tester.runAsync(() async {
      await aliran.close();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(layar.pembuka.dipasang, hasLength(1));
    expect(layar.jumlah('http://localhost:3000/aplikasi/tk-ta8.apk'), 1);
  });

  testWidgets('versi yang sama atau lebih lama tidak menawarkan update', (
    tester,
  ) async {
    await bukaVersi(tester, situs(kode: 1));
    expect(find.text('1.0.0'), findsOneWidget);
    expect(
      find.text('Aplikasi ini sudah menggunakan versi terbaru.'),
      findsOneWidget,
    );
    expect(find.text('Update Aplikasi'), findsNothing);
  });

  testWidgets('versi baru diunduh lalu dibuka di layar Android', (
    tester,
  ) async {
    final layar = await bukaVersi(
      tester,
      situs(
        apk: (_) =>
            ResponseBody.fromBytes(List.filled(3 * 1024 * 1024, 7), 200),
      ),
    );
    expect(find.text('Versi 1.0.2 sudah tersedia (3,0 MB).'), findsOneWidget);

    await tekanUpdate(tester);
    expect(layar.pembuka.dipasang.single.path, endsWith('tk-ta8-2.apk'));
    expect(find.textContaining('Lanjutkan di layar'), findsOneWidget);
    expect(find.text('Update Aplikasi'), findsOneWidget);
  });

  testWidgets('APK yang bukan app ini tidak dipasang', (tester) async {
    final layar = await bukaVersi(
      tester,
      situs(
        apk: (_) =>
            ResponseBody.fromBytes(List.filled(3 * 1024 * 1024, 7), 200),
      ),
    );
    layar.pembuka.apkAsli = false;
    await tekanUpdate(tester);
    expect(layar.pembuka.dipasang, isEmpty);
    expect(find.textContaining('tidak cocok'), findsOneWidget);
    expect(find.textContaining('Lanjutkan di layar'), findsNothing);
  });

  testWidgets('unduhan putus: pesannya terlihat dan bisa dicoba lagi', (
    tester,
  ) async {
    final layar = await bukaVersi(tester, situs());
    await tekanUpdate(tester);
    expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
    expect(find.text('Update Aplikasi'), findsOneWidget);
    expect(layar.pembuka.dipasang, isEmpty);
  });

  testWidgets('gagal memeriksa versi, lalu dicoba lagi', (tester) async {
    final layar = await bukaVersi(tester, api);
    expect(find.text('1.0.0'), findsOneWidget);

    layar.adaptor.balas = situs();
    await ketuk(tester, 'Coba Lagi');
    expect(find.text('Update Aplikasi'), findsOneWidget);
  });

  testWidgets('kontras, ukuran sentuh, dan label', (tester) async {
    final semantik = tester.ensureSemantics();
    await bukaVersi(tester, situs());
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
      containsAllInOrder([
        'Versi di HP ini\n1.0.0',
        'Versi 1.0.2 sudah tersedia (3,0 MB).',
        'Update Aplikasi',
      ]),
    );
    semantik.dispose();
  });

  testWidgets('muat di HP kecil dengan huruf dua kali lipat', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await bukaVersi(tester, situs(), ukuran: const Size(320, 568));
    expect(tester.takeException(), isNull);
  });
}
