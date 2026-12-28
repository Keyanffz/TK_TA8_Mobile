import 'package:app/data/services/penyimpanan.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/aplikasi_uji.dart';
import '../../testing/data_contoh.dart';
import '../../testing/penyimpanan_palsu.dart';

ResponseBody Function(RequestOptions) sudahMasuk([
  Map<String, dynamic>? user,
]) => backend({
  '/auth/me': user ?? userContoh(),
  '/auth/wali/login': {'token': 'token-baru', 'user': user ?? userContoh()},
  '/auth/password': null,
  '/auth/logout': null,
  '/wali/profil': userContoh(),
  '/dashboard': berandaContoh(),
  '/tagihan': <Object>[],
});

void main() {
  late AdaptorPalsu adaptor;
  late PenyimpananPalsu simpanan;

  Future<void> buka(
    WidgetTester tester, {
    bool adaToken = true,
    ResponseBody Function(RequestOptions)? balas,
  }) async {
    adaptor = AdaptorPalsu(balas ?? sudahMasuk());
    simpanan = PenyimpananPalsu({
      if (adaToken) KunciSimpan.token: 'token-lama',
    });
    await tester.pumpWidget(aplikasiUji(adaptor, simpanan));
  }

  Future<void> isi(WidgetTester tester, String label, String nilai) async {
    final kolom = find.widgetWithText(KolomTeks, label);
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
      expect(find.textContaining('Adiarja Astuti'), findsOneWidget);
    });

    testWidgets('koneksi putus tampil dalam dua detik dan bisa dicoba lagi', (
      tester,
    ) async {
      await buka(tester, balas: koneksiPutus);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);

      adaptor.balas = sudahMasuk();
      await ketuk(tester, 'Coba Lagi');
      expect(find.textContaining('Adiarja Astuti'), findsOneWidget);
    });
  });

  group('masuk', () {
    testWidgets('isian NIS tidak memakai jenis keyboard email', (tester) async {
      await buka(tester, adaToken: false);
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(KolomTeks).first);
      final isian = tester.testTextInput.setClientArgs!;
      // Email tanpa saran kata jadi jenis isian yang keliru di Android, dan ketikan hilang.
      expect(isian['enableSuggestions'], isFalse);
      expect((isian['inputType'] as Map)['name'], 'TextInputType.text');
    });

    testWidgets('isian kosong tidak dikirim', (tester) async {
      await buka(tester, adaToken: false);
      await tester.pumpAndSettle();
      await ketuk(tester, 'Masuk');

      expect(find.text('NIS anak atau email wajib diisi.'), findsOneWidget);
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
      await isi(tester, 'NIS anak atau email', 'ta2026 0001');
      await isi(tester, 'Password', 'salah');
      await ketuk(tester, 'Masuk');

      expect(
        find.textContaining('NIS anak atau password salah'),
        findsOneWidget,
      );
      expect(badan(0)['username'], 'TA20260001');

      adaptor.balas = sudahMasuk();
      await isi(tester, 'Password', 'wali2026');
      await tester.pumpAndSettle();
      expect(find.textContaining('NIS anak atau password salah'), findsNothing);
      await ketuk(tester, 'Masuk');

      expect(find.textContaining('Adiarja Astuti'), findsOneWidget);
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
      await isi(tester, 'NIS anak atau email', 'TA20260001');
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
        find.text('Sesi Anda sudah berakhir. Silakan masuk kembali.'),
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

    adaptor.balas = sudahMasuk();
    await isi(tester, 'Alamat rumah', ' Jl. Contoh 1 ');
    await isi(tester, 'Pekerjaan', 'Guru');
    await ketuk(tester, 'Simpan dan Lanjut');

    final simpan = adaptor.permintaan.singleWhere(
      (p) => p.path == '/wali/profil',
    );
    expect(simpan.data, {
      'nama': 'Adiarja Astuti',
      'no_hp': '081200000001',
      'alamat': 'Jl. Contoh 1',
      'pekerjaan': 'Guru',
      'nik': null,
    });
    expect(find.textContaining('Adiarja Astuti'), findsOneWidget);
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
    await ketuk(tester, 'Simpan dan Lanjut');

    expect(find.text('Nama wajib diisi.').hitTestable(), findsOneWidget);
  });

  group('beranda', () {
    testWidgets('ganti anak, lalu keluar', (tester) async {
      final semantik = tester.ensureSemantics();
      await buka(tester);
      await tester.pumpAndSettle();
      expect(find.text('Emin'), findsNothing);
      expect(
        tester.getSemantics(find.text('Asman')),
        isSemantics(isButton: true, hasTapAction: true, tooltip: 'Ganti anak'),
      );

      await ketuk(tester, 'Asman');
      expect(
        tester.getSemantics(find.text('Emin')),
        isSemantics(isSelected: false, hasTapAction: true),
      );
      await ketuk(tester, 'Emin');
      expect(find.text('Emin'), findsOneWidget);
      expect(find.text('Asman'), findsNothing);

      await ketuk(tester, 'Akun');
      await ketuk(tester, 'Keluar');
      await ketuk(tester, 'Batal');
      expect(simpanan.isi, isNotEmpty);

      await ketuk(tester, 'Keluar');
      await tester.tap(find.text('Keluar').last);
      await tester.pumpAndSettle();
      expect(find.text('Masuk ke akun Anda'), findsOneWidget);
      expect(simpanan.isi, isEmpty);
      semantik.dispose();
    });

    testWidgets('satu anak: tidak ada pilihan ganti', (tester) async {
      final semantik = tester.ensureSemantics();
      await buka(tester, balas: sudahMasuk(userContoh(jumlahAnak: 1)));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.text('Asman')),
        isSemantics(isButton: false, hasTapAction: false),
      );
      semantik.dispose();
    });

    testWidgets('belum ada anak tertaut', (tester) async {
      await buka(tester, balas: sudahMasuk(userContoh(jumlahAnak: 0)));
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
