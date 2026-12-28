import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/pembuka_berkas.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:app/data/services/push_hp.dart';
import 'package:app/ui/sesi/sesi_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/hp_palsu.dart';
import '../../../testing/pembuka_palsu.dart';
import '../../../testing/penyimpanan_palsu.dart';
import '../../../testing/push_palsu.dart';

void main() {
  late AdaptorPalsu adaptor;
  late PenyimpananPalsu simpanan;
  late KlienApi klien;
  late PembukaPalsu pembuka;
  late PushPalsu push;
  late KameraPalsu kamera;

  ProviderContainer siapkan({
    Map<KunciSimpan, String> tersimpan = const {},
    required ResponseBody Function(RequestOptions) balas,
  }) {
    adaptor = AdaptorPalsu(balas);
    simpanan = PenyimpananPalsu(tersimpan);
    pembuka = PembukaPalsu();
    push = PushPalsu();
    kamera = KameraPalsu();
    klien = KlienApi(
      Dio(BaseOptions(baseUrl: 'http://uji'))..httpClientAdapter = adaptor,
    );
    final wadah = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        klienApiProvider.overrideWithValue(klien),
        penyimpananProvider.overrideWithValue(simpanan),
        pembukaBerkasProvider.overrideWithValue(pembuka),
        pushHpProvider.overrideWithValue(push),
        kameraHpProvider.overrideWithValue(kamera),
      ],
    );
    wadah.listen(sesiProvider, (_, _) {});
    return wadah;
  }

  const adaToken = {KunciSimpan.token: 'token-lama'};
  ResponseBody saya(RequestOptions _) => balasanJson(sukses(userContoh()));

  test('tanpa token tersimpan langsung belum masuk, tanpa request', () async {
    final wadah = siapkan(balas: saya);

    final sesi = await wadah.read(sesiProvider.future) as BelumMasuk;

    expect(sesi.pesan, isNull);
    expect(adaptor.permintaan, isEmpty);
  });

  test('token tersimpan memulihkan sesi dan anak yang dipilih', () async {
    final wadah = siapkan(
      tersimpan: {...adaToken, KunciSimpan.anakTerpilih: '31'},
      balas: saya,
    );

    final sesi = await wadah.read(sesiProvider.future) as WaliMasuk;

    expect(sesi.anakAktif?.namaPanggilan, 'Emin');
    expect(
      adaptor.permintaan.single.headers['Authorization'],
      'Bearer token-lama',
    );
  });

  test('token yang ditolak dihapus dan sebabnya disampaikan', () async {
    final wadah = siapkan(
      tersimpan: adaToken,
      balas: (_) => balasanJson(gagal('UNAUTHENTICATED'), status: 401),
    );

    final sesi = await wadah.read(sesiProvider.future) as BelumMasuk;

    expect(sesi.pesan, 'Sesi Anda sudah berakhir. Silakan masuk kembali.');
    expect(simpanan.isi, isEmpty);
    expect(klien.token, isNull);
  });

  test('akun nonaktif memakai pesan backend', () async {
    final wadah = siapkan(
      tersimpan: adaToken,
      balas: (_) => balasanJson(
        gagal('ACCOUNT_INACTIVE', pesan: 'Akun Anda dinonaktifkan.'),
        status: 403,
      ),
    );

    final sesi = await wadah.read(sesiProvider.future) as BelumMasuk;

    expect(sesi.pesan, 'Akun Anda dinonaktifkan.');
  });

  test('koneksi putus saat membuka app tidak menghapus token', () async {
    final wadah = siapkan(tersimpan: adaToken, balas: koneksiPutus);

    await expectLater(
      wadah.read(sesiProvider.future),
      throwsA(isA<GalatApi>()),
    );
    expect(simpanan.isi, adaToken);
  });

  test('masuk mengirim perangkat mobile dan menyimpan token', () async {
    final wadah = siapkan(
      balas: (_) =>
          balasanJson(sukses({'token': 'token-baru', 'user': userContoh()})),
    );
    await wadah.read(sesiProvider.future);

    await wadah
        .read(sesiProvider.notifier)
        .masuk(nama: 'TA20260001', password: 'rahasia1');

    final kirim = adaptor.permintaan.single;
    expect(kirim.path, '/auth/wali/login');
    expect(kirim.headers.containsKey('Authorization'), isFalse);
    expect(kirim.data, {
      'username': 'TA20260001',
      'password': 'rahasia1',
      'perangkat': 'mobile',
    });
    expect(simpanan.isi, {KunciSimpan.token: 'token-baru'});
    expect(wadah.read(sesiProvider).value, isA<WaliMasuk>());
  });

  test('401 dari endpoint lain mengeluarkan wali', () async {
    final wadah = siapkan(tersimpan: adaToken, balas: saya);
    await wadah.read(sesiProvider.future);

    adaptor.balas = (_) => balasanJson(gagal('UNAUTHENTICATED'), status: 401);
    await expectLater(klien.get('/tagihan', (_) {}), throwsA(isA<GalatApi>()));
    await pumpEventQueue();

    expect(wadah.read(sesiProvider).value, isA<BelumMasuk>());
    expect(simpanan.isi, isEmpty);
  });

  test(
    'password direset sekolah: sesi dimuat ulang, bukan dikeluarkan',
    () async {
      final wadah = siapkan(tersimpan: adaToken, balas: saya);
      await wadah.read(sesiProvider.future);

      adaptor.balas = (permintaan) => permintaan.path == '/auth/me'
          ? balasanJson(sukses(userContoh(wajibGantiPassword: true)))
          : balasanJson(gagal('PASSWORD_WAJIB_DIGANTI'), status: 403);
      await expectLater(
        klien.get('/tagihan', (_) {}),
        throwsA(isA<GalatApi>()),
      );
      await pumpEventQueue();

      final sesi = wadah.read(sesiProvider).value! as WaliMasuk;
      expect(sesi.pengguna.wajibGantiPassword, isTrue);
      expect(simpanan.isi, adaToken);
    },
  );

  test('ganti password selesai tanpa mengambil ulang profil', () async {
    final wadah = siapkan(
      tersimpan: adaToken,
      balas: (permintaan) => permintaan.path == '/auth/me'
          ? balasanJson(sukses(userContoh(wajibGantiPassword: true)))
          : balasanJson(sukses(null)),
    );
    await wadah.read(sesiProvider.future);

    await wadah
        .read(sesiProvider.notifier)
        .gantiPassword(lama: 'awal1234', baru: 'baru1234', ulangi: 'baru1234');

    final sesi = wadah.read(sesiProvider).value! as WaliMasuk;
    expect(sesi.pengguna.wajibGantiPassword, isFalse);
    expect(adaptor.permintaan.map((p) => p.path), [
      '/auth/me',
      '/auth/password',
    ]);
  });

  test('pilihan anak disimpan di HP', () async {
    final wadah = siapkan(tersimpan: adaToken, balas: saya);
    await wadah.read(sesiProvider.future);

    await wadah.read(sesiProvider.notifier).pilihAnak(31);

    final sesi = wadah.read(sesiProvider).value! as WaliMasuk;
    expect(sesi.anakAktif?.id, 31);
    expect(simpanan.isi[KunciSimpan.anakTerpilih], '31');
  });

  for (final (nama, balas) in [
    ('server menjawab', (RequestOptions _) => balasanJson(sukses(null))),
    ('koneksi putus', koneksiPutus),
    (
      'token sudah mati',
      (RequestOptions _) => balasanJson(gagal('UNAUTHENTICATED'), status: 401),
    ),
  ]) {
    test('keluar menghapus token dan berkas di HP ($nama)', () async {
      final wadah = siapkan(tersimpan: adaToken, balas: saya);
      await wadah.read(sesiProvider.future);

      adaptor.balas = balas;
      await wadah.read(sesiProvider.notifier).keluar();
      await pumpEventQueue();

      expect(adaptor.permintaan.last.path, '/auth/logout');
      expect(simpanan.isi, isEmpty);
      expect(pembuka.dibersihkan, isPositive);
      expect(kamera.dibuang, isPositive);
      expect(push.dilupakan, isPositive);
      expect(klien.token, isNull);
      expect(wadah.read(sesiProvider).value, isA<BelumMasuk>());
    });
  }
}
