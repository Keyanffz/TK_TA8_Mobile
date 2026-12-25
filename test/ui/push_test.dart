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
