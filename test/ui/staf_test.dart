import 'package:app/data/services/penyimpanan.dart';
import 'package:app/data/services/push_hp.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/utils/format.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/aplikasi_uji.dart';
import '../../testing/data_contoh.dart';
import '../../testing/layar_uji.dart' show ketuk;
import '../../testing/penyimpanan_palsu.dart';
import '../../testing/push_palsu.dart';

void main() {
  late AdaptorPalsu adaptor;
  late PenyimpananPalsu simpanan;
  late PushPalsu push;

  Map<String, Object?> isi({
    Map<String, dynamic>? beranda,
    String peran = 'guru',
    List<Object>? pengumuman,
  }) => {
    '/auth/staff/google': {
      'token': 'token-staf',
      'user': guruContoh(peran: peran),
    },
    '/auth/staff/login': {
      'token': 'token-staf',
      'user': guruContoh(peran: peran),
    },
    '/auth/me': guruContoh(peran: peran),
    '/auth/logout': null,
    '/dashboard':
        beranda ??
        (peran == 'guru' ? berandaGuruContoh() : berandaKepalaSekolahContoh()),
    '/absensi/hari-ini': absensiHariIniContoh(),
    '/absensi': [absensiContoh(tanggal: tanggalApi(hariIniDiSekolah()))],
    '/absensi/harian': absensiHarianContoh(
      peserta: [pesertaContoh(2, 'Ani Contoh')],
    ),
    '/notifikasi/belum-dibaca': {'jumlah': 0},
    '/notifikasi': <Object>[],
    '/kegiatan': <Object>[],
    '/pengumuman': pengumuman ?? <Object>[],
  };

  Future<void> buka(
    WidgetTester tester, {
    bool sudahMasuk = false,
    ResponseBody Function(RequestOptions)? balas,
    Future<String?> Function()? google,
    Size ukuran = const Size(360, 1000),
  }) async {
    tester.view.physicalSize = ukuran;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    adaptor = AdaptorPalsu(balas ?? backend(isi()));
    simpanan = PenyimpananPalsu({if (sudahMasuk) KunciSimpan.token: 'lama'});
    push = PushPalsu(keadaan: IzinPush.nyala);
    await tester.pumpWidget(
      aplikasiUji(adaptor, simpanan, push: push, google: google),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tulis(WidgetTester tester, String label, String nilai) async {
    await tester.enterText(find.widgetWithText(KolomTeks, label), nilai);
    await tester.pump();
  }

  int jumlah(String path) =>
      adaptor.permintaan.where((p) => p.path == path).length;

  testWidgets('masuk dengan Google langsung ke beranda guru', (tester) async {
    await buka(tester);
    await ketuk(tester, 'Masuk dengan Google');

    final kirim = adaptor.permintaan.firstWhere(
      (p) => p.path == '/auth/staff/google',
    );
    expect(kirim.data, {
      'credential': 'id-token-google',
      'perangkat': 'mobile',
    });
    expect(simpanan.isi, {KunciSimpan.token: 'token-staf'});
    expect(find.textContaining('Sari Wulandari'), findsOneWidget);
    expect(find.text('TK A1'), findsOneWidget);
    expect(find.text('14 murid'), findsOneWidget);
  });

  List<String> tab(WidgetTester tester) => [
    for (final t in tester.widgetList<NavigationDestination>(
      find.byType(NavigationDestination),
    ))
      t.label,
  ];

  testWidgets('menu guru berisi Kelas, dan tab lainnya membuka halamannya', (
    tester,
  ) async {
    await buka(tester, sudahMasuk: true);
    expect(tab(tester), ['Beranda', 'Kelas', 'Kabar', 'Akun']);

    await ketuk(tester, 'Kabar');
    expect(find.text('Belum ada kegiatan kelas.'), findsOneWidget);
    await ketuk(tester, 'Akun');
    expect(find.text('Guru, sari.wulandari@gmail.com'), findsOneWidget);
    expect(find.text('Ganti Password'), findsNothing);
    expect(find.text('Tidak Hadir'), findsOneWidget);
    await ketuk(tester, 'Versi Aplikasi');
    expect(find.text('Versi di HP ini'), findsOneWidget);
  });

  testWidgets('batal memilih akun tidak mengirim apa pun', (tester) async {
    await buka(
      tester,
      google: () => throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      ),
    );
    await ketuk(tester, 'Masuk dengan Google');
    expect(find.textContaining('Anda belum masuk.'), findsOneWidget);
    expect(jumlah('/auth/staff/google'), 0);
  });

  testWidgets('email yang tidak terdaftar memakai pesan backend', (
    tester,
  ) async {
    await buka(
      tester,
      balas: (_) => balasanJson(
        gagal(
          'VALIDATION_ERROR',
          errors: {
            'credential': ['Akun Google ini belum terdaftar.'],
          },
        ),
        status: 422,
      ),
    );
    await ketuk(tester, 'Masuk dengan Google');
    expect(find.text('Akun Google ini belum terdaftar.'), findsOneWidget);
    expect(simpanan.isi, isEmpty);
  });

  group('Kepala Sekolah', () {
    testWidgets('masuk dengan email dan password', (tester) async {
      await buka(tester, balas: backend(isi(peran: 'super_admin')));
      await tulis(tester, 'NIS anak atau email', ' Kepsek@gmail.com ');
      await tulis(tester, 'Password', 'rahasia1');
      await ketuk(tester, 'Masuk');

      expect(
        adaptor.permintaan
            .firstWhere((p) => p.path == '/auth/staff/login')
            .data,
        {
          'email': 'Kepsek@gmail.com',
          'password': 'rahasia1',
          'perangkat': 'mobile',
        },
      );
      expect(find.text('Belum selesai'), findsOneWidget);
      expect(find.text('Rapor menunggu review'), findsOneWidget);
      expect(find.text('Pendaftar PPDB baru'), findsNothing);
      expect(
        find.textContaining(RegExp(r'\bweb\b', caseSensitive: false)),
        findsNothing,
      );
      // Jumlah yang jarang berubah ada di paling bawah, sesudah agenda.
      await tester.scrollUntilVisible(find.text('Murid aktif'), 200);
      expect(find.text('Murid aktif'), findsOneWidget);
    });

    testWidgets('masuk dengan Google, lalu melihat akunnya', (tester) async {
      await buka(tester, balas: backend(isi(peran: 'super_admin')));
      await ketuk(tester, 'Masuk dengan Google');
      expect(find.text('Belum selesai'), findsOneWidget);
      expect(tab(tester), ['Beranda', 'Guru', 'Kabar', 'Akun']);

      await ketuk(tester, 'Kabar');
      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pendaftar PPDB'), findsOneWidget);

      await ketuk(tester, 'Akun');
      expect(
        find.text('Kepala Sekolah, sari.wulandari@gmail.com'),
        findsOneWidget,
      );
    });

    testWidgets('bagian belum selesai tidak tampil kalau kosong', (
      tester,
    ) async {
      await buka(
        tester,
        sudahMasuk: true,
        balas: backend(
          isi(
            peran: 'super_admin',
            beranda: berandaKepalaSekolahContoh(rapor: 0),
          ),
        ),
      );
      expect(find.text('Sekolah'), findsOneWidget);
      expect(find.text('Belum selesai'), findsNothing);
    });
  });

  testWidgets('guru yang mencoba password diarahkan ke tombol Google', (
    tester,
  ) async {
    await buka(
      tester,
      balas: (_) => balasanJson(
        gagal(
          'VALIDATION_ERROR',
          errors: {
            'email': ['Email atau password salah.'],
          },
        ),
        status: 422,
      ),
    );
    await tulis(tester, 'NIS anak atau email', 'guru@gmail.com');
    await tulis(tester, 'Password', 'apa saja');
    await ketuk(tester, 'Masuk');
    expect(find.textContaining('Jika Anda guru'), findsOneWidget);
  });

  testWidgets('keluar kembali ke halaman masuk yang sama', (tester) async {
    await buka(tester, sudahMasuk: true);
    await ketuk(tester, 'Akun');
    await ketuk(tester, 'Keluar');
    await ketuk(tester, 'Keluar');
    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    expect(simpanan.isi, isEmpty);
  });

  testWidgets('sesi yang dicabut kembali ke halaman masuk', (tester) async {
    await buka(tester, sudahMasuk: true);
    adaptor.balas = (_) => balasanJson(gagal('UNAUTHENTICATED'), status: 401);
    await ketuk(tester, 'Kabar');
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.textContaining('Sesi Anda sudah berakhir'), findsOneWidget);
  });

  testWidgets('guru tanpa kelas diberi tahu siapa yang menentukan', (
    tester,
  ) async {
    await buka(
      tester,
      sudahMasuk: true,
      balas: backend(isi(beranda: berandaGuruContoh(kelas: const []))),
    );
    expect(
      find.textContaining('ditentukan oleh Kepala Sekolah'),
      findsOneWidget,
    );
  });

  testWidgets('pengumuman yang masih draf tetap bisa ditampilkan', (
    tester,
  ) async {
    await buka(
      tester,
      sudahMasuk: true,
      balas: backend(isi(pengumuman: [pengumumanContoh(draf: true)])),
    );
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Pengumuman');
    expect(find.text('Belum terbit'), findsOneWidget);
  });

  for (final (nama, siapkan)
      in <(String, Future<void> Function(WidgetTester, Size))>[
        ('halaman masuk', (t, u) => buka(t, ukuran: u)),
        (
          'beranda Kepala Sekolah',
          (t, u) => buka(
            t,
            sudahMasuk: true,
            ukuran: u,
            balas: backend(isi(peran: 'super_admin')),
          ),
        ),
        ('beranda guru', (t, u) => buka(t, sudahMasuk: true, ukuran: u)),
        (
          'akun guru',
          (t, u) async {
            await buka(t, sudahMasuk: true, ukuran: u);
            await ketuk(t, 'Akun');
          },
        ),
      ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await siapkan(tester, const Size(360, 1000));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });

    testWidgets('$nama: muat di HP kecil dengan huruf dua kali lipat', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await siapkan(tester, const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
