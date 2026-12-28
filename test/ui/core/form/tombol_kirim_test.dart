import 'package:app/data/services/galat_api.dart';
import 'package:app/ui/core/form/form_view_model.dart';
import 'package:app/ui/core/form/pesan_galat.dart';
import 'package:app/ui/core/form/tombol_kirim.dart';
import 'package:app/ui/core/tema/tema.dart';
import 'package:app/ui/masuk/tombol_google.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/gerak_uji.dart';

const _galat = GalatApi(KodeGalat.jaringan, 'Tidak dapat terhubung.');
const _mengirim = KeadaanForm(mengirim: true);
const _berhasil = KeadaanForm(mengirim: true, berhasil: true);

void main() {
  /// Pesan galat dan tombolnya, seperti di semua form.
  Future<void> pasang(
    WidgetTester tester,
    KeadaanForm keadaan, {
    double diAtas = 0,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: temaTk,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: diAtas),
              PesanGalat(keadaan.pesanUmum),
              TombolKirim(
                label: 'Kirim Keterangan',
                labelMengirim: 'Mengirim...',
                keadaan: keadaan,
                saatDitekan: () {},
              ),
            ],
          ),
        ),
      ),
    ),
  );

  final tombol = find.byType(FilledButton);
  final putaran = find.byType(CircularProgressIndicator);
  final centang = find.byIcon(Icons.check_rounded);

  bool bisaDitekan(WidgetTester tester) =>
      tester.widget<FilledButton>(tombol).enabled;

  testWidgets('tombol Google berputar selama memeriksa, kecuali animasi mati', (
    tester,
  ) async {
    Future<void> pasangGoogle({required bool memeriksa}) => tester.pumpWidget(
      MaterialApp(
        theme: temaTk,
        home: Scaffold(
          body: TombolGoogle(memeriksa: memeriksa, saatDitekan: () {}),
        ),
      ),
    );
    await pasangGoogle(memeriksa: false);
    expect(putaran, findsNothing);
    expect(find.byType(Image), findsOneWidget);

    await pasangGoogle(memeriksa: true);
    expect(putaran, findsOneWidget);
    expect(find.byType(Image), findsNothing);

    matikanAnimasi(tester);
    await tester.pump();
    expect(putaran, findsNothing);
    expect(find.text('Memeriksa...'), findsOneWidget);
  });

  group('TombolKirim', () {
    for (final huruf in [1.0, 2.0]) {
      testWidgets('ukurannya tetap di semua keadaan, huruf $huruf kali', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = huruf;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pasang(tester, const KeadaanForm());
        final awal = tester.getRect(tombol);
        for (final keadaan in [_mengirim, _berhasil, const KeadaanForm()]) {
          await pasang(tester, keadaan);
          for (var i = 0; i < 6; i++) {
            expect(tester.getRect(tombol), awal);
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
      });
    }

    testWidgets('mengirim: putaran dan teksnya, tidak bisa ditekan lagi', (
      tester,
    ) async {
      await pasang(tester, const KeadaanForm());
      expect(putaran, findsNothing);
      expect(bisaDitekan(tester), isTrue);

      await pasang(tester, _mengirim);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(putaran, findsOneWidget);
      expect(find.text('Mengirim...'), findsOneWidget);
      expect(find.text('Kirim Keterangan'), findsNothing);
      expect(bisaDitekan(tester), isFalse);
    });

    testWidgets('gagal: kembali bisa ditekan, tanpa putaran', (tester) async {
      await pasang(tester, _mengirim);
      await pasang(tester, const KeadaanForm(galat: _galat));
      await tester.pumpAndSettle();
      expect(putaran, findsNothing);
      expect(find.text('Kirim Keterangan'), findsOneWidget);
      expect(bisaDitekan(tester), isTrue);
    });

    testWidgets('centang bertahan sampai halamannya tertutup', (tester) async {
      await pasang(tester, _mengirim);
      await pasang(tester, _berhasil);
      await tester.pumpAndSettle();
      expect(centang, findsOneWidget);
      expect(putaran, findsNothing);
      expect(bisaDitekan(tester), isFalse);

      await pasang(tester, const KeadaanForm());
      await tester.pumpAndSettle();
      expect(centang, findsOneWidget);

      await pasang(tester, _mengirim);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(centang, findsNothing);
    });

    testWidgets('pembaca layar mendengar satu keadaan pada satu waktu', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await pasang(tester, const KeadaanForm());
      for (final (keadaan, label) in [
        (_mengirim, 'Mengirim...'),
        (_berhasil, 'Berhasil'),
      ]) {
        await pasang(tester, keadaan);
        for (var i = 0; i < 6; i++) {
          expect(
            tester.getSemantics(tombol),
            isSemantics(label: label, isButton: true, isEnabled: false),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }
      semantik.dispose();
    });

    testWidgets('animasi HP mati: teks tanpa putaran, berganti seketika', (
      tester,
    ) async {
      matikanAnimasi(tester);
      await pasang(tester, const KeadaanForm());
      await pasang(tester, _mengirim);
      expect(find.text('Mengirim...'), findsOneWidget);
      expect(find.text('Kirim Keterangan'), findsNothing);
      expect(putaran, findsNothing);
      await tester.pumpAndSettle();
    });
  });

  group('jeda centang', () {
    Future<bool> tertutup(WidgetTester tester, Duration sesudah) async {
      final wadah = ProviderContainer.test();
      final formProvider = NotifierProvider<FormViewModel, KeadaanForm>(
        FormViewModel.new,
      );
      var tutup = false;
      final form = wadah.read(formProvider.notifier);
      final kiriman = form.kirim(() async {
        await form.tandaiBerhasil();
        tutup = true;
      });
      await tester.pump(sesudah);
      final hasil = tutup;
      await tester.pump(FormViewModel.lamaCentang);
      await kiriman;
      expect(wadah.read(formProvider).mengirim, isFalse);
      return hasil;
    }

    testWidgets('paling lama 400 ms', (tester) async {
      expect(
        await tertutup(tester, const Duration(milliseconds: 390)),
        isFalse,
      );
      expect(await tertutup(tester, const Duration(milliseconds: 400)), isTrue);
    });

    testWidgets('tidak ada kalau animasi HP mati', (tester) async {
      matikanAnimasi(tester);
      expect(await tertutup(tester, Duration.zero), isTrue);
    });
  });

  group('PesanGalat', () {
    testWidgets('terbuka bertahap, bergetar sekali, lalu tertutup bertahap', (
      tester,
    ) async {
      final getar = catatGetar(tester);
      await pasang(tester, const KeadaanForm());
      final awal = tester.getTopLeft(tombol).dy;

      await pasang(tester, const KeadaanForm(galat: _galat));
      final turun = <double>[];
      for (var i = 0; i < 6; i++) {
        turun.add(tester.getTopLeft(tombol).dy);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(turun.first, awal);
      expect(turun, orderedEquals([...turun]..sort()));
      expect(turun.toSet().length, greaterThan(3));
      expect(find.text('Tidak dapat terhubung.'), findsOneWidget);
      expect(getar, [getarGalat]);

      await pasang(tester, const KeadaanForm());
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(tombol).dy, inExclusiveRange(awal, turun.last));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(tombol).dy, awal);
      expect(find.text('Tidak dapat terhubung.'), findsNothing);
      expect(getar, [getarGalat]);
    });

    testWidgets('yang sudah ada saat halaman dibuka tidak bergetar', (
      tester,
    ) async {
      final getar = catatGetar(tester);
      await pasang(tester, const KeadaanForm(galat: _galat));
      expect(find.text('Tidak dapat terhubung.'), findsOneWidget);
      expect(getar, isEmpty);
    });

    testWidgets('dibacakan pembaca layar', (tester) async {
      final semantik = tester.ensureSemantics();
      await pasang(tester, const KeadaanForm());
      await pasang(tester, const KeadaanForm(galat: _galat));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Tidak dapat terhubung.')),
        isSemantics(label: 'Tidak dapat terhubung.', isLiveRegion: true),
      );
      semantik.dispose();
    });

    for (final mati in [false, true]) {
      testWidgets(
        'tombol di bawahnya tetap di layar, animasi HP ${mati ? 'mati' : 'nyala'}',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          if (mati) matikanAnimasi(tester);

          // Bawah tombolnya tepat di tepi bawah layar.
          await pasang(tester, _mengirim, diAtas: 640 - 48 - 20);
          expect(tester.getBottomLeft(tombol).dy, 640);
          await pasang(
            tester,
            const KeadaanForm(galat: _galat),
            diAtas: 640 - 48 - 20,
          );
          await tester.pumpAndSettle();
          expect(tester.getBottomLeft(tombol).dy, moreOrLessEquals(640));
          expect(find.text('Tidak dapat terhubung.'), findsOneWidget);
        },
      );
    }
  });
}
