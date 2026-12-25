import 'package:app/data/services/pembuka_tautan.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptor_palsu.dart';
import 'aplikasi_uji.dart';
import 'pembuka_palsu.dart';
import 'penyimpanan_palsu.dart';

class TautanPalsu extends PembukaTautan {
  final List<Uri> dibuka = [];

  @override
  Future<bool> buka(Uri uri) async {
    dibuka.add(uri);
    return true;
  }
}

/// Aplikasi utuh yang sudah masuk, dengan backend tiruan yang isinya bisa diganti di tengah test.
class LayarUji {
  LayarUji._(this.adaptor, this.pembuka, this.tautan);

  final AdaptorPalsu adaptor;
  final PembukaPalsu pembuka;
  final TautanPalsu tautan;

  static Future<LayarUji> buka(
    WidgetTester tester,
    Map<String, Object?> data, {
    Size ukuran = const Size(360, 1300),
  }) async {
    tester.view.physicalSize = ukuran;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final layar = LayarUji._(
      AdaptorPalsu(backend(data)),
      PembukaPalsu(),
      TautanPalsu(),
    );
    await tester.pumpWidget(
      aplikasiUji(
        layar.adaptor,
        PenyimpananPalsu({KunciSimpan.token: 'token'}),
        pembuka: layar.pembuka,
        tautan: layar.tautan,
      ),
    );
    await tester.pumpAndSettle();
    return layar;
  }

  RequestOptions terakhir(String path) =>
      adaptor.permintaan.lastWhere((p) => p.path == path);

  int jumlah(String path) =>
      adaptor.permintaan.where((p) => p.path == path).length;
}

Future<void> ketuk(WidgetTester tester, String teks) async {
  if (find.text(teks).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.text(teks),
      150,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(find.text(teks).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(teks).last);
  await tester.pumpAndSettle();
}
