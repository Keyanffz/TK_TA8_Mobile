import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:app/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/penyimpanan_palsu.dart';

void main() {
  late AdaptorPalsu adaptor;
  late PenyimpananPalsu simpanan;

  Future<void> buka(
    WidgetTester tester, {
    bool adaToken = true,
    ResponseBody Function(RequestOptions)? balas,
  }) async {
    adaptor = AdaptorPalsu(balas ?? (_) => balasanJson(sukses(userContoh())));
    simpanan = PenyimpananPalsu({
      if (adaToken) KunciSimpan.token: 'token-lama',
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: jedaCobaUlang,
        overrides: [
          klienApiProvider.overrideWithValue(
            KlienApi(
              Dio(BaseOptions(baseUrl: 'http://uji'))
                ..httpClientAdapter = adaptor,
            ),
          ),
          penyimpananProvider.overrideWithValue(simpanan),
        ],
        child: const AplikasiTk(),
      ),
    );
  }

  Future<void> isi(WidgetTester tester, String label, String nilai) async {
    final kolom = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(kolom);
    await tester.enterText(kolom, nilai);
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    // Kolom yang baru diisi menggulir halaman ke dirinya; tunggu selesai dulu.
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(teks));
    await tester.pumpAndSettle();
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> badan(int urutan) =>
      adaptor.permintaan[urutan].data as Map<String, dynamic>;

  group('pembuka', () {
    testWidgets('memuat dulu, lalu langsung ke beranda', (tester) async {
      await buka(tester);
      await tester.pump();
      expect(find.text('Menghubungkan ke server sekolah'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Halo, Adiarja Astuti'), findsOneWidget);
    });

    testWidgets('koneksi putus tampil dalam dua detik dan bisa dicoba lagi', (
      tester,
    ) async {
      await buka(tester, balas: koneksiPutus);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.textContaining('Tidak bisa terhubung'), findsOneWidget);

      adaptor.balas = (_) => balasanJson(sukses(userContoh()));
      await ketuk(tester, 'Coba Lagi');
      expect(find.text('Halo, Adiarja Astuti'), findsOneWidget);
    });
  });

  group('masuk', () {
    testWidgets('isian kosong tidak dikirim', (tester) async {
      await buka(tester, adaToken: false);
      await tester.pumpAndSettle();
      await ketuk(tester, 'Masuk');

      expect(find.text('NIS anak wajib diisi.'), findsOneWidget);
      expect(find.text('Password wajib diisi.'), findsOneWidget);
      expect(adaptor.permintaan, isEmpty);
    });

    testWidgets('password salah, lalu berhasil', (tester) async {
      await buka(
        tester,
        adaToken: false,
        balas: (_) => balasanJson(
          gagal(
            'VALIDATION_ERROR',
            errors: {
              'username': ['NIS atau password salah.'],
            },
          ),
          status: 422,
        ),
      );
      await tester.pumpAndSettle();
      await isi(tester, 'NIS anak', 'ta2026 0001');
      await isi(tester, 'Password', 'salah');
      await ketuk(tester, 'Masuk');

      expect(
        find.textContaining('NIS anak atau password salah'),
        findsOneWidget,
      );
      expect(badan(0)['username'], 'TA20260001');

      adaptor.balas = (_) =>
          balasanJson(sukses({'token': 'token-baru', 'user': userContoh()}));
      await isi(tester, 'Password', 'wali2026');
      await tester.pump();
      expect(find.textContaining('NIS anak atau password salah'), findsNothing);
      await ketuk(tester, 'Masuk');

      expect(find.text('Halo, Adiarja Astuti'), findsOneWidget);
      expect(simpanan.isi[KunciSimpan.token], 'token-baru');
    });

    testWidgets('terlalu sering mencoba mematikan tombol sampai boleh lagi', (
      tester,
    ) async {
      await buka(
        tester,
        adaToken: false,
        balas: (_) => balasanJson(
          gagal('TOO_MANY_REQUESTS', pesan: 'Terlalu banyak percobaan.'),
          status: 429,
          header: {
            'retry-after': ['90'],
          },
        ),
      );
      await tester.pumpAndSettle();
      await isi(tester, 'NIS anak', 'TA20260001');
      await isi(tester, 'Password', 'salah');
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Terlalu banyak percobaan.'), findsOneWidget);
      final tombol = find.textContaining('Coba lagi dalam 1 menit');
      expect(tombol, findsOneWidget);
      await tester.tap(tombol);
      await tester.pump();
      expect(adaptor.permintaan, hasLength(1));
    });

    testWidgets('sebab sesi berakhir tampil di halaman masuk', (tester) async {
      await buka(
        tester,
        balas: (_) => balasanJson(gagal('UNAUTHENTICATED'), status: 401),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Sesi Anda sudah berakhir. Silakan masuk lagi.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('wali baru: ganti password awal, lengkapi profil, beranda', (
    tester,
  ) async {
    await buka(
      tester,
      balas: (_) => balasanJson(
        sukses(userContoh(wajibGantiPassword: true, profilLengkap: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);

    await isi(tester, 'Password awal', 'awal1234');
    await isi(tester, 'Password baru', 'awal1234');
    await isi(tester, 'Ulangi password baru', 'lain1234');
    await ketuk(tester, 'Simpan Password Baru');
    expect(find.textContaining('harus berbeda'), findsOneWidget);
    expect(find.text('Password baru tidak sama.'), findsOneWidget);
    expect(adaptor.permintaan, hasLength(1));

    adaptor.balas = (_) => balasanJson(
      gagal(
        'VALIDATION_ERROR',
        errors: {
          'current_password': ['Password lama salah.'],
        },
      ),
      status: 422,
    );
    await isi(tester, 'Password baru', 'baru1234');
    await isi(tester, 'Ulangi password baru', 'baru1234');
    await ketuk(tester, 'Simpan Password Baru');
    expect(find.text('Password lama salah.'), findsOneWidget);

    adaptor.balas = (_) => balasanJson(sukses(null));
    await isi(tester, 'Password awal', 'awal5678');
    await ketuk(tester, 'Simpan Password Baru');
    expect(find.text('Langkah terakhir'), findsOneWidget);

    adaptor.balas = (_) => balasanJson(sukses(userContoh()));
    await isi(tester, 'Alamat rumah', ' Jl. Contoh 1 ');
    await isi(tester, 'Pekerjaan', 'Guru');
    await ketuk(tester, 'Simpan dan Lanjutkan');

    expect(badan(adaptor.permintaan.length - 1), {
      'nama': 'Adiarja Astuti',
      'no_hp': '081200000001',
      'alamat': 'Jl. Contoh 1',
      'pekerjaan': 'Guru',
      'nik': null,
    });
    expect(find.text('Halo, Adiarja Astuti'), findsOneWidget);
  });

  testWidgets('HP kecil: isian salah pertama digulir ke layar', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await buka(
      tester,
      balas: (_) => balasanJson(sukses(userContoh(profilLengkap: false))),
    );
    await tester.pumpAndSettle();
    await isi(tester, 'Nama Anda', '');
    await ketuk(tester, 'Simpan dan Lanjutkan');

    expect(find.text('Nama wajib diisi.').hitTestable(), findsOneWidget);
  });

  testWidgets('keyboard muncul dan hilang tanpa menggeser halaman masuk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await buka(tester, adaToken: false);
    await tester.pumpAndSettle();
    List<double> letak() => [
      for (final teks in ['Masuk sebagai Wali Murid', 'NIS anak', 'Masuk'])
        tester.getTopLeft(find.text(teks)).dy,
    ];
    final semula = letak();

    tester.view.viewInsets = const FakeViewPadding(bottom: 885);
    await tester.pumpAndSettle();
    expect(letak(), semula);
    expect(find.text('Masuk').hitTestable(), findsOneWidget);

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(letak(), semula);
  });

  group('beranda', () {
    testWidgets('ganti anak, lalu keluar', (tester) async {
      await buka(tester);
      await tester.pumpAndSettle();
      expect(find.text('TK A1'), findsOneWidget);

      await ketuk(tester, 'Ganti');
      await ketuk(tester, 'Emin');
      expect(find.text('Lulus'), findsOneWidget);
      expect(find.text('TK A1'), findsNothing);

      await ketuk(tester, 'Keluar');
      expect(find.text('Masuk sebagai Wali Murid'), findsOneWidget);
      expect(simpanan.isi, isEmpty);
    });

    testWidgets('satu anak: tidak ada pilihan ganti', (tester) async {
      await buka(
        tester,
        balas: (_) => balasanJson(sukses(userContoh(jumlahAnak: 1))),
      );
      await tester.pumpAndSettle();

      expect(find.text('Asman'), findsOneWidget);
      expect(find.text('Ganti'), findsNothing);
    });

    testWidgets('belum ada anak tertaut', (tester) async {
      await buka(
        tester,
        balas: (_) => balasanJson(sukses(userContoh(jumlahAnak: 0))),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Belum ada anak yang tertaut'),
        findsOneWidget,
      );
    });
  });

  for (final (nama, adaToken, balas) in [
    ('pembuka galat', true, koneksiPutus),
    ('masuk', false, null),
    (
      'ganti password',
      true,
      (RequestOptions _) =>
          balasanJson(sukses(userContoh(wajibGantiPassword: true))),
    ),
    (
      'lengkapi profil',
      true,
      (RequestOptions _) =>
          balasanJson(sukses(userContoh(profilLengkap: false))),
    ),
    ('beranda', true, null),
  ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await buka(tester, adaToken: adaToken, balas: balas);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });

    testWidgets('$nama: muat di HP kecil dengan huruf dua kali lipat', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await buka(tester, adaToken: adaToken, balas: balas);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
