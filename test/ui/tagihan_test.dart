import 'dart:io';

import 'package:app/data/services/penyimpanan.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/aplikasi_uji.dart';
import '../../testing/data_contoh.dart';
import '../../testing/pembuka_palsu.dart';
import '../../testing/penyimpanan_palsu.dart';

void main() {
  final terlambat = tagihanContoh(status: 'terlambat');
  final dicicil = tagihanContoh(
    id: 182,
    jenis: 'Uang Kegiatan',
    periode: null,
    total: 300000,
    terbayar: 100000,
    jatuhTempo: '2026-10-31',
  );
  final lunas = tagihanContoh(
    id: 121,
    periode: '2026-08-01',
    terbayar: 150000,
    status: 'lunas',
    lunasPada: '2026-08-02T09:00:00+07:00',
  );

  Map<String, Object?> isiBackend({
    List<Map<String, dynamic>>? aktif,
    Map<String, dynamic>? info,
  }) => {
    '/auth/me': userContoh(),
    '/dashboard': berandaContoh(tagihan: aktif ?? [terlambat], info: info),
    '/tagihan': [lunas, dicicil, terlambat],
    '/tagihan/181': {...terlambat, 'pembayaran': <Object>[]},
    '/tagihan/182': {
      ...dicicil,
      'pembayaran': [
        pembayaranContoh(jumlah: 100000),
        pembayaranContoh(id: 9, status: 'dibatalkan', alasan: 'Salah catat'),
      ],
    },
    '/pembayaran': [pembayaranContoh(tagihan: lunas)],
    '/pembayaran/116/kwitansi': 'pdf',
  };

  late AdaptorPalsu adaptor;
  late PembukaPalsu pembuka;

  Future<void> buka(
    WidgetTester tester, {
    Map<String, Object?>? data,
    Future<bool> Function()? bukaPdf,
    Size ukuran = const Size(360, 1300),
  }) async {
    tester.view.physicalSize = ukuran;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    adaptor = AdaptorPalsu(backend(data ?? isiBackend()));
    pembuka = bukaPdf == null ? PembukaPalsu() : PembukaPalsu(buka: bukaPdf);
    await tester.pumpWidget(
      aplikasiUji(
        adaptor,
        PenyimpananPalsu({KunciSimpan.token: 'token'}),
        pembuka: pembuka,
      ),
    );
    await tester.pumpAndSettle();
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

  RequestOptions terakhir(String path) =>
      adaptor.permintaan.lastWhere((p) => p.path == path);

  int jumlah(String path) =>
      adaptor.permintaan.where((p) => p.path == path).length;

  group('beranda', () {
    testWidgets('sisa tagihan, jatuh tempo, dan agenda', (tester) async {
      await buka(tester);

      expect(find.text('Belum dibayar'), findsOneWidget);
      // Satu tagihan: semuanya di kartu utama, tidak diulang di daftar.
      expect(find.text('Rp\u00A0150.000'), findsOneWidget);
      expect(find.text('Terlambat'), findsOneWidget);
      expect(find.text('SPP September 2026'), findsOneWidget);
      expect(find.text('Jatuh tempo 10 September 2026'), findsOneWidget);
      expect(find.text('Sampai Sabtu, 2 Januari 2027'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Libur semester 1\n21 Desember 2026 sampai 2 Januari 2027'),
        ),
        findsOneWidget,
      );
      expect(terakhir('/dashboard').queryParameters, {'murid_id': 1});
    });

    testWidgets('pembaca layar mendapat satu tombol per tagihan', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await buka(tester);
      await ketuk(tester, 'Tagihan');

      for (final nama in ['SPP September 2026', 'Uang Kegiatan']) {
        final label = tester.getSemantics(find.text(nama)).label;
        expect(label, startsWith(nama));
        expect(label, isNot(contains('Belum dibayar')));
      }
      semantik.dispose();
    });

    testWidgets('semua lunas dan info dari Kepala Sekolah', (tester) async {
      await buka(
        tester,
        data: isiBackend(
          aktif: [],
          info: {
            'judul': 'Jam pulang berubah',
            'isi': 'Jumat ini pulang pukul 10.00.',
            'nada': 'penting',
            'berlaku_sampai': '2026-12-31',
          },
        ),
      );

      expect(find.text('Semua tagihan Asman sudah lunas'), findsOneWidget);
      expect(find.text('Jam pulang berubah'), findsOneWidget);
      expect(find.text('Berlaku sampai 31 Desember 2026'), findsOneWidget);
    });

    testWidgets('beberapa tagihan: jumlahnya di beranda, daftarnya di tab', (
      tester,
    ) async {
      await buka(tester, data: isiBackend(aktif: [terlambat, dicicil]));
      expect(find.text('Rp\u00A0350.000'), findsOneWidget);
      expect(find.text('Uang Kegiatan'), findsNothing);

      await ketuk(tester, 'Lihat Tagihan');
      expect(find.text('Uang Kegiatan'), findsOneWidget);
      expect(find.text('Riwayat Pembayaran'), findsOneWidget);
    });

    testWidgets('ganti anak memuat beranda anak itu', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Asman');
      await ketuk(tester, 'Emin');

      expect(find.text('Belum dibayar'), findsOneWidget);
      expect(terakhir('/dashboard').queryParameters, {'murid_id': 31});
    });

    testWidgets('gagal memuat bisa dicoba lagi', (tester) async {
      await buka(tester, data: {'/auth/me': userContoh()});
      expect(find.text('Data tidak ditemukan.'), findsOneWidget);

      adaptor.balas = backend(isiBackend());
      await ketuk(tester, 'Coba Lagi');
      expect(find.text('Belum dibayar'), findsOneWidget);
    });

    testWidgets('tarik untuk memuat ulang yang gagal tidak menghapus data', (
      tester,
    ) async {
      await buka(tester);
      adaptor.balas = backend({});
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Belum dibayar'), findsOneWidget);
      expect(find.text('Data tidak ditemukan.'), findsOneWidget);
    });

    testWidgets('data dimuat ulang saat app dibuka kembali', (tester) async {
      await buka(tester);
      expect(jumlah('/dashboard'), 1);

      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
      expect(jumlah('/dashboard'), 2);
    });
  });

  group('tagihan', () {
    testWidgets('dari beranda ke detail, kembali ke daftar', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Lihat Rincian');
      expect(find.text('Nomor tagihan'), findsOneWidget);
      expect(find.textContaining('Bayar tunai di sekolah'), findsWidgets);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Rp\u00A0350.000'), findsOneWidget);
      expect(find.text('2 tagihan'), findsOneWidget);
      expect(find.text('1 terlambat'), findsOneWidget);
      expect(
        find.text('Melewati jatuh tempo 10 September 2026'),
        findsOneWidget,
      );
      expect(find.text('Sudah selesai'), findsOneWidget);
    });

    testWidgets('yang paling dulu jatuh tempo di atas', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Tagihan');

      double letak(String teks) => tester.getTopLeft(find.text(teks).last).dy;
      expect(letak('SPP September 2026'), lessThan(letak('Uang Kegiatan')));
      expect(letak('Uang Kegiatan'), lessThan(letak('SPP Agustus 2026')));
      expect(find.text('Sisa dari Rp\u00A0300.000'), findsOneWidget);
      expect(find.text('Dibayar 2 Agustus 2026'), findsOneWidget);
    });

    testWidgets('detail cicilan dan pembayaran yang dibatalkan', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Tagihan');
      await ketuk(tester, 'Uang Kegiatan');

      expect(find.text('Sisa yang belum dibayar'), findsOneWidget);
      expect(
        find.text('Sudah dibayar Rp\u00A0100.000 dari Rp\u00A0300.000'),
        findsOneWidget,
      );
      expect(find.text('Alasan: Salah catat'), findsOneWidget);
      expect(find.text('Kwitansi'), findsOneWidget);
    });

    testWidgets('kwitansi dibuka dengan nama dari nomor pembayaran', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Tagihan');
      await ketuk(tester, 'Riwayat Pembayaran');
      expect(find.text('September 2026'), findsOneWidget);
      expect(find.text('Rab'), findsOneWidget);
      expect(find.text('SPP Agustus 2026, Asman'), findsOneWidget);
      await ketuk(tester, 'Kwitansi');

      expect(pembuka.dibuka, ['kwitansi-PAY-20260902-00001.pdf']);
    });

    for (final (nama, bukaPdf, pesan) in [
      (
        'HP tanpa pembaca PDF',
        () async => false,
        'belum memiliki aplikasi pembaca PDF',
      ),
      (
        'penyimpanan HP penuh',
        () async => throw const FileSystemException('penuh'),
        'Berkas gagal dibuka',
      ),
    ]) {
      testWidgets('$nama mendapat petunjuk', (tester) async {
        await buka(tester, bukaPdf: bukaPdf);
        await ketuk(tester, 'Tagihan');
        await ketuk(tester, 'Riwayat Pembayaran');
        await ketuk(tester, 'Kwitansi');

        expect(find.textContaining(pesan), findsOneWidget);
        expect(find.text('Kwitansi'), findsOneWidget);
      });
    }

    testWidgets('belum ada tagihan dan pembayaran', (tester) async {
      await buka(
        tester,
        data: {
          ...isiBackend(aktif: []),
          '/tagihan': <Object>[],
          '/pembayaran': <Object>[],
        },
      );
      await ketuk(tester, 'Tagihan');
      expect(find.text('Belum ada tagihan untuk Asman'), findsOneWidget);
      await ketuk(tester, 'Riwayat Pembayaran');
      expect(find.textContaining('Belum ada pembayaran.'), findsOneWidget);
    });
  });

  for (final (nama, langkah) in [
    ('beranda', <String>[]),
    ('tagihan', ['Tagihan']),
    ('detail', ['Tagihan', 'Uang Kegiatan']),
    ('riwayat', ['Tagihan', 'Riwayat Pembayaran']),
    ('akun', ['Akun']),
  ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await buka(tester);
      for (final l in langkah) {
        await ketuk(tester, l);
      }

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
      await buka(tester, ukuran: const Size(320, 568));
      for (final l in langkah) {
        await ketuk(tester, l);
      }

      expect(tester.takeException(), isNull);
    });
  }
}
