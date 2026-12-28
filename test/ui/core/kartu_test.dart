import 'package:app/domain/models/agenda.dart';
import 'package:app/ui/core/baris.dart';
import 'package:app/ui/core/kartu.dart';
import 'package:app/ui/core/tema/tema.dart';
import 'package:app/ui/core/tema/ukuran.dart';
import 'package:app/ui/kabar/baris_agenda.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/muat_font.dart';

void main() {
  setUpAll(muatFontSekolah);

  Future<void> tampilkan(WidgetTester tester, Widget isi) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTk,
        home: Scaffold(body: SingleChildScrollView(child: isi)),
      ),
    );
  }

  Finder kotak() => find.descendant(
    of: find.byType(Grup),
    matching: find.byWidgetPredicate(
      (w) => w is Material && w.color == Colors.white,
    ),
  );

  testWidgets('tiap baris punya kotaknya sendiri, ukurannya sama', (
    tester,
  ) async {
    await tampilkan(
      tester,
      Grup([
        BarisTautan(
          judul: 'TK A1',
          keterangan: 'Absensi 15 murid',
          saatDiketuk: () {},
        ),
        BarisTautan.orang(
          judul: 'Cayadi Pangestu',
          keterangan: 'NIS TA20250013',
          saatDiketuk: () {},
        ),
        BarisTautan(judul: 'Versi Aplikasi', saatDiketuk: () {}),
        BarisAgenda(
          Agenda(
            judul: 'Libur semester 1',
            mulai: DateTime(2026, 12, 21),
            selesai: DateTime(2026, 12, 21),
            deskripsi: null,
          ),
        ),
      ]),
    );
    final letak = [
      for (final e in kotak().evaluate())
        tester.getRect(find.byWidget(e.widget)),
    ];
    expect(letak, hasLength(4));
    for (final (i, r) in letak.indexed) {
      expect(r.height, Ukuran.tinggiBaris, reason: 'baris ke-$i');
      if (i > 0) expect(r.top - letak[i - 1].bottom, Ukuran.antarKotak);
    }
    expect(tester.getTopLeft(find.text('TK A1')).dx, Ukuran.isi);
    expect(tester.getTopLeft(find.text('Versi Aplikasi')).dx, Ukuran.isi);
  });

  testWidgets('rincian satu benda tetap satu kotak, tanpa garis', (
    tester,
  ) async {
    await tampilkan(
      tester,
      const Grup.menyatu([
        BarisRincian('Murid', 'Nardi, TK A1'),
        BarisRincian('Jatuh tempo', '10 September 2026'),
        BarisJumlah('Hadir', 6),
      ]),
    );
    expect(kotak(), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
    expect(tester.getTopLeft(find.text('Murid')), const Offset(18, 18));
  });

  testWidgets('jarak judul bagian ke isinya sama dengan atau tanpa tautan', (
    tester,
  ) async {
    await tampilkan(
      tester,
      Column(
        children: [
          const JudulBagian('Sekolah'),
          JudulBagian('Agenda sekolah', saatSemua: () {}),
        ],
      ),
    );
    final judul = [
      for (final (i, t) in ['Sekolah', 'Agenda sekolah'].indexed)
        tester.getBottomLeft(find.byType(JudulBagian).at(i)).dy -
            tester.getBottomLeft(find.text(t)).dy,
    ];
    expect(judul, [Ukuran.keIsi, Ukuran.keIsi]);
  });

  testWidgets('tautan yang turun ke bawah judul rata kiri dengannya', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tampilkan(tester, JudulBagian('Kegiatan kelas', saatSemua: () {}));
    final judul = tester.getRect(find.text('Kegiatan kelas'));
    final tautan = tester.getRect(find.text('Lihat Semua'));
    expect(tautan.top, greaterThanOrEqualTo(judul.bottom));
    expect(tautan.left, judul.left);
  });
}
