import 'package:app/ui/core/pil_bagian.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/data_contoh.dart';
import '../../../testing/layar_uji.dart';
import '../../../testing/muat_font.dart';

void main() {
  setUpAll(muatFontSekolah);

  Future<void> bukaKabar(WidgetTester tester, double lebar) async {
    await LayarUji.buka(tester, {
      '/auth/me': userContoh(),
      '/dashboard': berandaContoh(),
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      '/kegiatan': <Object>[],
      '/pengumuman': <Object>[],
    }, ukuran: Size(lebar, 700));
    await ketuk(tester, 'Kabar');
  }

  Rect pil(WidgetTester tester, String label) => tester.getRect(
    find.descendant(of: find.byType(PilBagian), matching: find.text(label)),
  );

  for (final lebar in [320.0, 360.0, 411.0]) {
    testWidgets('lebar $lebar: semua pil terbaca utuh dan terlihat', (
      tester,
    ) async {
      await bukaKabar(tester, lebar);
      for (final label in ['Kegiatan', 'Pengumuman', 'Agenda']) {
        final tulisan = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.descendant(
              of: find.byType(PilBagian),
              matching: find.text(label),
            ),
            matching: find.byType(RichText),
          ),
        );
        expect(
          tulisan.size.width,
          greaterThanOrEqualTo(
            tulisan.getMaxIntrinsicWidth(double.infinity) - 0.5,
          ),
          reason: label,
        );
        expect(pil(tester, label).left, greaterThanOrEqualTo(20));
        expect(pil(tester, label).right, lessThanOrEqualTo(lebar - 20));
      }
    });
  }

  testWidgets('huruf besar: lonceng tetap di samping judul kalau muat', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await bukaKabar(tester, 360);
    final judul = tester.getRect(find.text('Kabar').first);
    final lonceng = tester.getRect(find.byTooltip('Notifikasi'));
    expect(lonceng.left, greaterThan(judul.right));
    expect(
      lonceng.overlaps(judul.translate(lonceng.left - judul.left, 0)),
      isTrue,
    );
  });
}
