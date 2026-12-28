import 'package:app/data/services/penyimpanan.dart';
import 'package:app/data/services/push_hp.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/data_contoh.dart';
import '../../testing/layar_uji.dart';
import '../../testing/push_palsu.dart';

void main() {
  Map<String, Object?> isi() => {
    '/auth/me': userContoh(),
    '/dashboard': berandaContoh(),
    '/notifikasi/belum-dibaca': {'jumlah': 1},
    '/notifikasi': [notifikasiContoh()],
    '/notifikasi/a1/baca': null,
    '/wali/perangkat': null,
    '/tagihan/181': {...tagihanContoh(), 'pembayaran': <Object>[]},
  };
  const judulTawaran = 'Nyalakan notifikasi?';
  const kotakMati = 'Notifikasi di HP ini belum menyala';
  const ketukanTagihan = (id: 'a1', url: '/dashboard/tagihan/181');

  Future<void> bukaNotifikasi(WidgetTester tester) async {
    await ketuk(tester, 'Kabar');
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
  }

  void bukaKembali(WidgetTester tester) => [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);

  testWidgets('HP yang sudah diizinkan langsung didaftarkan, tanpa bertanya', (
    tester,
  ) async {
    final push = PushPalsu();
    final layar = await LayarUji.buka(tester, isi(), push: push);

    expect(layar.jumlah('/wali/perangkat'), 1);
    expect(layar.terakhir('/wali/perangkat').data, {'fcm_token': 'fid-hp'});
    expect(find.text(judulTawaran), findsNothing);
    expect(push.ditanya, 0);

    bukaKembali(tester);
    await tester.pumpAndSettle();
    expect(layar.jumlah('/wali/perangkat'), 1);
  });

  testWidgets('pilih Nyalakan: Android bertanya, lalu HP didaftarkan', (
    tester,
  ) async {
    final push = PushPalsu(keadaan: IzinPush.belumDitanya);
    final layar = await LayarUji.buka(tester, isi(), push: push);
    expect(find.text(judulTawaran), findsOneWidget);
    expect(layar.jumlah('/wali/perangkat'), 0);
    final judul = tester.renderObject<RenderParagraph>(find.text(judulTawaran));
    expect(judul.text.style?.fontFamily, 'Gabarito');

    await ketuk(tester, 'Nyalakan');

    expect(push.ditanya, 1);
    expect(layar.jumlah('/wali/perangkat'), 1);
    expect(find.text(judulTawaran), findsNothing);
  });

  testWidgets(
    'pilih Nanti: tidak ditanya lagi, bisa dinyalakan di Notifikasi',
    (tester) async {
      final push = PushPalsu(keadaan: IzinPush.belumDitanya);
      final layar = await LayarUji.buka(tester, isi(), push: push);

      await ketuk(tester, 'Nanti');
      expect(push.ditanya, 0);
      expect(layar.simpanan.isi, contains(KunciSimpan.pushDitawarkan));
      bukaKembali(tester);
      await tester.pumpAndSettle();
      expect(find.text(judulTawaran), findsNothing);

      await bukaNotifikasi(tester);
      expect(find.text(kotakMati), findsOneWidget);
      await ketuk(tester, 'Nyalakan');

      expect(layar.jumlah('/wali/perangkat'), 1);
      expect(find.text(kotakMati), findsNothing);
    },
  );

  testWidgets('izin ditolak Android: diarahkan ke Pengaturan, lalu dikenali', (
    tester,
  ) async {
    final push = PushPalsu(keadaan: IzinPush.mati, jawaban: IzinPush.mati);
    final layar = await LayarUji.buka(tester, isi(), push: push);
    expect(find.text(judulTawaran), findsNothing);
    await bukaNotifikasi(tester);

    await ketuk(tester, 'Nyalakan');
    expect(find.textContaining('Pengaturan HP'), findsOneWidget);
    expect(find.text(kotakMati), findsOneWidget);

    push.keadaan = IzinPush.nyala;
    bukaKembali(tester);
    await tester.pumpAndSettle();
    expect(find.text(kotakMati), findsNothing);
    expect(layar.jumlah('/wali/perangkat'), 1);
  });

  testWidgets('pendaftaran yang gagal diulang saat app dibuka kembali', (
    tester,
  ) async {
    final data = isi()..remove('/wali/perangkat');
    final layar = await LayarUji.buka(tester, data, push: PushPalsu());
    expect(layar.jumlah('/wali/perangkat'), 1);

    data['/wali/perangkat'] = null;
    for (var i = 0; i < 2; i++) {
      bukaKembali(tester);
      await tester.pumpAndSettle();
    }

    expect(layar.jumlah('/wali/perangkat'), 2);
  });

  testWidgets('tanpa Firebase tidak ada tawaran dan app tetap jalan', (
    tester,
  ) async {
    final push = PushPalsu(keadaan: IzinPush.tidakTersedia, alamatHp: null);
    final layar = await LayarUji.buka(tester, isi(), push: push);
    expect(find.text(judulTawaran), findsNothing);

    await bukaNotifikasi(tester);
    expect(find.text(kotakMati), findsNothing);
    expect(layar.jumlah('/wali/perangkat'), 0);
  });

  testWidgets(
    'ketukan saat app tertutup membuka halamannya dan ditandai dibaca',
    (tester) async {
      final layar = await LayarUji.buka(
        tester,
        isi(),
        push: PushPalsu(ketukanAwal: ketukanTagihan),
      );

      expect(layar.jumlah('/tagihan/181'), 1);
      expect(layar.jumlah('/notifikasi/a1/baca'), 1);
    },
  );

  testWidgets(
    'ketukan yang halamannya hanya di web membuka daftar notifikasi',
    (tester) async {
      final push = PushPalsu();
      final layar = await LayarUji.buka(tester, isi(), push: push);

      push.diketuk.add((id: 'hilang', url: '/dashboard/ppdb/3'));
      await tester.pumpAndSettle();

      expect(layar.jumlah('/notifikasi/hilang/baca'), 1);
      expect(layar.jumlah('/notifikasi'), 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('push yang datang saat app terbuka memperbarui angkanya', (
    tester,
  ) async {
    final data = isi();
    final push = PushPalsu();
    await LayarUji.buka(tester, data, push: push);
    expect(find.text('1 notifikasi belum dibaca'), findsOneWidget);

    data['/notifikasi/belum-dibaca'] = {'jumlah': 2};
    push.datang.add(null);
    await tester.pumpAndSettle();

    expect(find.text('2 notifikasi belum dibaca'), findsOneWidget);
  });

  group('guru dan Kepala Sekolah', () {
    Map<String, Object?> isiGuru() => {
      '/auth/me': guruContoh(),
      '/dashboard': berandaGuruContoh(),
      '/absensi/hari-ini': absensiHariIniContoh(),
      '/absensi': <Object>[],
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      '/notifikasi': [notifikasiContoh()],
      '/perangkat': null,
      '/pengumuman/7': pengumumanContoh(),
    };

    testWidgets('HP-nya didaftarkan lewat alamat untuk semua peran', (
      tester,
    ) async {
      final layar = await LayarUji.buka(tester, isiGuru(), push: PushPalsu());
      expect(layar.terakhir('/perangkat').data, {'fcm_token': 'fid-hp'});
      expect(layar.jumlah('/wali/perangkat'), 0);
    });

    testWidgets('backend yang belum mengenal HP staf tidak menimbulkan galat', (
      tester,
    ) async {
      final data = isiGuru()..remove('/perangkat');
      final layar = await LayarUji.buka(tester, data, push: PushPalsu());
      expect(layar.jumlah('/perangkat'), 1);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);

      // Begitu backend-nya diperbarui, HP terdaftar saat app dibuka lagi.
      data['/perangkat'] = null;
      for (var i = 0; i < 2; i++) {
        bukaKembali(tester);
        await tester.pumpAndSettle();
      }
      expect(layar.jumlah('/perangkat'), 2);
    });

    testWidgets('tawarannya menyebut kabar untuk perannya', (tester) async {
      await LayarUji.buka(
        tester,
        isiGuru(),
        push: PushPalsu(keadaan: IzinPush.belumDitanya),
      );
      expect(find.text(judulTawaran), findsOneWidget);
      expect(find.textContaining('absensi yang dikoreksi'), findsOneWidget);
      expect(find.textContaining('tagihan'), findsNothing);
    });

    testWidgets('tawaran Kepala Sekolah tidak menjanjikan pengumuman', (
      tester,
    ) async {
      await LayarUji.buka(tester, {
        ...isiGuru(),
        '/auth/me': kepalaSekolahContoh(),
        '/dashboard': berandaKepalaSekolahContoh(),
      }, push: PushPalsu(keadaan: IzinPush.belumDitanya));
      expect(find.textContaining('pendaftar PPDB baru'), findsOneWidget);
      expect(find.textContaining('pengumuman'), findsNothing);
    });

    testWidgets('koreksi absensi bulan lalu membuka riwayat bulan itu', (
      tester,
    ) async {
      final push = PushPalsu();
      final layar = await LayarUji.buka(tester, isiGuru(), push: push);
      push.diketuk.add((
        id: 'a1',
        url: '/mudarris/absensi/riwayat?bulan=2026-10',
      ));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Absensi'), findsOneWidget);
      expect(find.text('Oktober 2026'), findsOneWidget);

      // Riwayatnya sudah terbuka saat notifikasi berikutnya diketuk.
      push.diketuk.add((
        id: 'a1',
        url: '/mudarris/absensi/riwayat?bulan=2026-09',
      ));
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(
        layar.terakhir('/absensi').queryParameters.values,
        contains('2026-09'),
      );
    });

    testWidgets('pengumuman, dan yang halamannya belum ada di app', (
      tester,
    ) async {
      final push = PushPalsu();
      final layar = await LayarUji.buka(tester, isiGuru(), push: push);
      push.diketuk.add((id: 'a1', url: '/mudarris/pengumuman/7'));
      await tester.pumpAndSettle();
      expect(layar.jumlah('/pengumuman/7'), 1);

      push.diketuk.add((id: 'a1', url: '/mudarris/rapor/81'));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi'), findsOneWidget);
    });
  });

  testWidgets('tawaran dan kotaknya terbaca dan mudah disentuh', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await LayarUji.buka(
      tester,
      isi(),
      ukuran: const Size(320, 640),
      push: PushPalsu(keadaan: IzinPush.belumDitanya),
    );
    Future<void> periksa() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await periksa();
    await ketuk(tester, 'Nanti');
    await bukaNotifikasi(tester);
    expect(find.text(kotakMati), findsOneWidget);
    await periksa();
    handle.dispose();
  });
}
