import 'package:app/ui/core/form/tombol_kirim.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptor_palsu.dart';
import 'data_contoh.dart';
import 'layar_uji.dart';

/// `GET /murid/1` dan `PATCH /wali/anak/1` tiruan yang menyimpan kirimannya, dengan aturan wajib seperti `KelengkapanFormulir`
/// di BE sejauh yang dibutuhkan test.
class FormulirPalsu {
  FormulirPalsu(this.murid);

  Map<String, dynamic> murid;

  /// Dipasang untuk menolak kiriman berikutnya, misalnya `koneksiPutus`.
  ResponseBody Function(RequestOptions)? tolak;
  final List<Map<String, dynamic>> kiriman = [];

  bool melayani(RequestOptions p) =>
      p.path == '/murid/1' || p.path == '/wali/anak/1';

  ResponseBody balas(RequestOptions p) {
    if (p.method == 'PATCH') {
      final isi = p.data as Map<String, dynamic>;
      kiriman.add(isi);
      if (tolak case final tolak?) return tolak(p);
      isi.forEach(isikan);
    }
    return balasanJson(sukses(murid));
  }

  /// Seperti diisi dari HP lain atau oleh sekolah.
  void isikan(String isian, Object? nilai) {
    final orangTua = {...murid['orang_tua'] as Map<String, dynamic>};
    final orang = orangTua.containsKey(isian);
    if (orang) {
      orangTua[isian] = {
        'nama': null,
        'no_hp': null,
        ...?orangTua[isian] as Map<String, dynamic>?,
        ...nilai as Map<String, dynamic>,
      };
    }
    murid = {...murid, 'orang_tua': orangTua, if (!orang) isian: nilai};
    final kurang = [
      for (final k in (murid['data_kurang'] as List).cast<String>())
        if (_masihKurang(k)) k,
    ];
    murid = {...murid, 'data_kurang': kurang, 'data_lengkap': kurang.isEmpty};
  }

  Object? _nilai(String isian) => switch (isian.split('.')) {
    [final orang, final kolom] =>
      ((murid['orang_tua'] as Map)[orang] as Map?)?[kolom],
    _ => murid[isian],
  };

  bool _masihKurang(String isian) {
    final orang = isian.split('.').first;
    final meninggal = switch (murid['status_yatim_piatu']) {
      'yatim' => ['ayah'],
      'piatu' => ['ibu'],
      'yatim_piatu' => ['ayah', 'ibu'],
      _ => const <String>[],
    };
    if (isian.endsWith('.no_hp')) {
      return ['ayah', 'ibu', 'wali'].every((o) => _nilai('$o.no_hp') == null);
    }
    if (meninggal.contains(orang) && !isian.endsWith('.nama')) return false;
    if (isian.endsWith('.alamat_rumah') &&
        _nilai('$orang.alamat_sama_dengan_anak') == true) {
      return false;
    }
    return _nilai(isian) == null;
  }
}

/// Formulir Asman yang terbuka dari Akun, dengan [murid] sebagai data tersimpannya.
Future<(LayarUji, FormulirPalsu)> bukaLengkapiData(
  WidgetTester tester,
  Map<String, dynamic> murid, {
  Size ukuran = const Size(360, 1300),
  bool keFormulir = true,
  Map<String, dynamic>? akun,
}) async {
  final palsu = FormulirPalsu(murid);
  Map<String, Object?> data() => {
    '/auth/me': akun ?? userContoh(),
    '/dashboard': berandaContoh(
      dataLengkap: palsu.murid['data_lengkap'] as bool,
    ),
    '/notifikasi/belum-dibaca': {'jumlah': 0},
    '/murid/31': dataAnakKosongContoh(isian: {'id': 31}),
  };
  final layar = await LayarUji.buka(tester, data(), ukuran: ukuran);
  layar.adaptor.balas = (p) =>
      palsu.melayani(p) ? palsu.balas(p) : backend(data())(p);
  await ketuk(tester, 'Akun');
  await ketuk(tester, 'Asman');
  if (keFormulir) await ketuk(tester, 'Lengkapi Data');
  return (layar, palsu);
}

Finder isian(String label) => find.widgetWithText(InputDecorator, label);

Future<void> tulis(WidgetTester tester, String label, String nilai) async {
  await tester.ensureVisible(isian(label));
  await tester.enterText(isian(label), nilai);
  await tester.pumpAndSettle();
}

/// Memilih dari daftar yang terbuka dari bawah layar.
Future<void> pilih(WidgetTester tester, String label, String nilai) async {
  await tester.ensureVisible(isian(label));
  await tester.pumpAndSettle();
  await tester.tap(isian(label));
  await tester.pumpAndSettle();
  final baris = find.widgetWithText(ListTile, nilai);
  if (baris.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      baris,
      80,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(baris);
  await tester.pumpAndSettle();
  await tester.tap(baris);
  await tester.pumpAndSettle();
}

Future<void> simpan(WidgetTester tester) =>
    ketuk(tester, tester.widget<TombolKirim>(find.byType(TombolKirim)).label);

Future<void> isiDataAnak(WidgetTester tester) async {
  await tulis(tester, 'NIK anak', '3374010101200001');
  await ketuk(tester, 'WNI');
  await tulis(tester, 'Anak ke-', '1');
}

/// Hanya [kurang] yang kosong.
Map<String, dynamic> dataTinggal(
  List<String> kurang, {
  Map<String, dynamic> isian = const {},
  Map<String, dynamic>? orangTua,
}) => dataAnakContoh(
  kurang: kurang,
  isian: {
    'golongan_darah': 'O',
    'status_yatim_piatu': 'tidak',
    if (kurang.contains('nik')) 'nik': null,
    ...isian,
  },
  orangTua: orangTua,
);
