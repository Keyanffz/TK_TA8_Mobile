import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/layar_uji.dart';

void main() {
  Map<String, Object?> isi({bool lengkap = false}) => {
    '/auth/me': userContoh(),
    '/dashboard': berandaContoh(),
    '/notifikasi/belum-dibaca': {'jumlah': 0},
    '/murid/1': dataAnakContoh(lengkap: lengkap),
    '/wali/profil': userContoh(),
    '/auth/password': null,
    '/wali/tambah-anak': {'id': 31},
  };

  Future<LayarUji> bukaAkun(
    WidgetTester tester,
    String halaman, {
    Map<String, Object?>? data,
    Size ukuran = const Size(360, 1300),
  }) async {
    final layar = await LayarUji.buka(tester, data ?? isi(), ukuran: ukuran);
    await ketuk(tester, 'Akun');
    await ketuk(tester, halaman);
    return layar;
  }

  Future<void> tulis(WidgetTester tester, String label, String nilai) async {
    await tester.enterText(find.widgetWithText(TextFormField, label), nilai);
  }

  testWidgets('profil terisi, disimpan, lalu kembali ke Akun', (tester) async {
    final layar = await bukaAkun(tester, 'Profil Saya');
    expect(find.text('Adiarja Astuti'), findsWidgets);
    expect(find.text('081200000001'), findsOneWidget);

    await tulis(tester, 'Alamat rumah', 'Jl. Baru 2');
    await tulis(tester, 'Pekerjaan', 'Guru');
    await ketuk(tester, 'Simpan Profil');

    expect(layar.terakhir('/wali/profil').data, containsPair('nik', null));
    expect(find.text('Profil sudah disimpan.'), findsOneWidget);
    expect(find.text('Masuk dengan NIS TA20260001'), findsOneWidget);
  });

  testWidgets('ganti password dari Akun', (tester) async {
    final layar = await bukaAkun(tester, 'Ganti Password');
    expect(find.textContaining('kartu akun'), findsNothing);

    await tulis(tester, 'Password sekarang', 'lama12345');
    await tulis(tester, 'Password baru', 'lama12345');
    await tulis(tester, 'Ulangi password baru', 'lama12345');
    await ketuk(tester, 'Simpan Password Baru');
    expect(
      find.text('Password baru harus berbeda dari password sekarang.'),
      findsOneWidget,
    );

    await tulis(tester, 'Password baru', 'baru12345');
    await tulis(tester, 'Ulangi password baru', 'baru12345');
    await ketuk(tester, 'Simpan Password Baru');
    expect(layar.jumlah('/auth/password'), 1);
    expect(find.text('Password sudah diganti.'), findsOneWidget);
  });

  testWidgets('data anak: rincian tanpa NIK, sisanya dilengkapi di web', (
    tester,
  ) async {
    final layar = await bukaAkun(tester, 'Asman');
    expect(find.text('Asman Contoh'), findsOneWidget);
    expect(find.text('Semarang, 14 Maret 2021'), findsOneWidget);
    expect(find.text('Budi\n081200000001'), findsOneWidget);
    expect(find.text('Sri'), findsOneWidget);
    expect(find.textContaining('3374'), findsNothing);

    await ketuk(tester, 'Lengkapi di Web');
    expect(layar.tautan.dibuka.single.path, '/dashboard/anak/1');
  });

  testWidgets('data anak yang lengkap tidak diminta ke web', (tester) async {
    await bukaAkun(tester, 'Asman', data: isi(lengkap: true));
    expect(find.text('Lengkapi di Web'), findsNothing);
  });

  group('tambah anak', () {
    Future<void> isiForm(WidgetTester tester) async {
      await tulis(tester, 'NIS anak', 'ta 20260031');
      await tester.tap(
        find.widgetWithText(TextFormField, 'Tanggal lahir anak'),
      );
      await tester.pumpAndSettle();
      await ketuk(tester, '${DateTime.now().year - 6}');
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'OKE');
      await ketuk(tester, 'Ibu');
    }

    testWidgets('isian kosong ditandai', (tester) async {
      final layar = await bukaAkun(tester, 'Tambah Anak');
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah Anak'));
      await tester.pumpAndSettle();
      expect(find.text('NIS anak wajib diisi.'), findsOneWidget);
      expect(find.text('Tanggal lahir anak wajib diisi.'), findsOneWidget);
      expect(find.text('Pilih hubungan Anda dengan anak.'), findsOneWidget);
      expect(layar.jumlah('/wali/tambah-anak'), 0);
    });

    testWidgets('berhasil: anak baru langsung dipilih', (tester) async {
      final layar = await bukaAkun(tester, 'Tambah Anak');
      await isiForm(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah Anak'));
      await tester.pumpAndSettle();

      final data = layar.terakhir('/wali/tambah-anak').data as Map;
      expect(data['nis'], 'TA20260031');
      expect(data['tanggal_lahir'], endsWith('-15'));
      expect(data['hubungan'], 'ibu');
      expect(find.text('Emin sudah ditambahkan ke akun Anda.'), findsOneWidget);

      await ketuk(tester, 'Beranda');
      expect(layar.terakhir('/dashboard').queryParameters, {'murid_id': 31});
    });

    testWidgets('NIS ditolak: pesannya di isian NIS', (tester) async {
      final layar = await bukaAkun(tester, 'Tambah Anak');
      await isiForm(tester);
      layar.adaptor.balas = (_) => balasanJson(
        gagal(
          'VALIDATION_ERROR',
          errors: {
            'nis': ['NIS atau tanggal lahir anak tidak cocok.'],
          },
        ),
        status: 422,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah Anak'));
      await tester.pumpAndSettle();
      expect(
        find.text('NIS atau tanggal lahir anak tidak cocok.'),
        findsOneWidget,
      );
    });
  });

  for (final halaman in [
    'Profil Saya',
    'Ganti Password',
    'Asman',
    'Tambah Anak',
  ]) {
    testWidgets('$halaman: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await bukaAkun(tester, halaman);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });

    testWidgets('$halaman: muat di HP kecil dengan huruf dua kali lipat', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await bukaAkun(tester, halaman, ukuran: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
