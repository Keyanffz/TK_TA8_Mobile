import 'dart:async';
import 'dart:typed_data';

import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';

KlienApi klien(ResponseBody Function(RequestOptions) balas) {
  final dio = Dio(BaseOptions(baseUrl: 'http://uji/api/v1'))
    ..httpClientAdapter = AdaptorPalsu(balas);
  return KlienApi(dio);
}

Future<GalatApi> galatDari(ResponseBody Function(RequestOptions) balas) async {
  try {
    await klien(balas).get<dynamic>('/apa-saja', (data) => data);
  } on GalatApi catch (galat) {
    return galat;
  }
  fail('Seharusnya melempar GalatApi');
}

/// Menerima sambungan tetapi tidak pernah membaca kirimannya.
class _AdaptorMacet implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Completer<ResponseBody>().future;

  @override
  void close({bool force = false}) {}
}

void main() {
  test('mengembalikan isi data dan mengirim query', () async {
    late RequestOptions terkirim;
    final hasil = await klien(
      (permintaan) {
        terkirim = permintaan;
        return balasanJson({
          'success': true,
          'message': 'Berhasil',
          'data': {'id': 7},
          'meta': null,
        });
      },
    ).get('/tagihan', (data) => (data as Map)['id'] as int, query: {'page': 2});

    expect(hasil, 7);
    expect(terkirim.uri.toString(), 'http://uji/api/v1/tagihan?page=2');
  });

  for (final (status, kodeApi, kode) in [
    (401, 'UNAUTHENTICATED', KodeGalat.sesiHabis),
    (403, 'FORBIDDEN', KodeGalat.dilarang),
    (403, 'ACCOUNT_INACTIVE', KodeGalat.akunNonaktif),
    (403, 'PASSWORD_WAJIB_DIGANTI', KodeGalat.passwordWajibDiganti),
    (404, 'NOT_FOUND', KodeGalat.tidakDitemukan),
    (422, 'BUSINESS_RULE', KodeGalat.aturanBisnis),
    (500, 'SERVER_ERROR', KodeGalat.server),
    (418, 'KODE_BARU', KodeGalat.server),
  ]) {
    test(
      '$status $kodeApi menjadi ${kode.name} dengan pesan backend',
      () async {
        final galat = await galatDari(
          (_) => balasanJson({
            'success': false,
            'message': 'Pesan dari backend',
            'code': kodeApi,
            'errors': null,
          }, status: status),
        );

        expect(galat.kode, kode);
        expect(galat.pesan, 'Pesan dari backend');
      },
    );
  }

  test('422 membawa pesan pertama tiap isian', () async {
    final galat = await galatDari(
      (_) => balasanJson({
        'success': false,
        'message': 'Data tidak valid',
        'code': 'VALIDATION_ERROR',
        'errors': {
          'username': ['NIS atau password salah.', 'Pesan kedua'],
        },
      }, status: 422),
    );

    expect(galat.kode, KodeGalat.isianSalah);
    expect(galat.isian, {'username': 'NIS atau password salah.'});
  });

  test('429 membawa lama menunggu dari Retry-After', () async {
    final galat = await galatDari(
      (_) => balasanJson(
        {
          'success': false,
          'message': 'Tunggu',
          'code': 'TOO_MANY_REQUESTS',
          'errors': null,
        },
        status: 429,
        header: {
          'retry-after': ['42'],
        },
      ),
    );

    expect(galat.kode, KodeGalat.terlaluSering);
    expect(galat.tungguDetik, 42);
  });

  test('koneksi putus menjadi galat jaringan', () async {
    expect((await galatDari(koneksiPutus)).kode, KodeGalat.jaringan);
  });

  test(
    'halaman HTML dari Wi-Fi yang minta login menjadi galat jaringan',
    () async {
      final galat = await galatDari(
        (_) => ResponseBody.fromString(
          '<html>Login Wi-Fi</html>',
          200,
          headers: {
            Headers.contentTypeHeader: ['text/html'],
          },
        ),
      );

      expect(galat.kode, KodeGalat.jaringan);
    },
  );

  test('502 tanpa JSON dari Nginx menjadi galat server', () async {
    final galat = await galatDari(
      (_) => ResponseBody.fromString(
        '<html>502 Bad Gateway</html>',
        502,
        headers: {
          Headers.contentTypeHeader: ['text/html'],
        },
      ),
    );

    expect(galat.kode, KodeGalat.server);
  });

  test('401 untuk token yang sedang dipakai diumumkan ke sesi', () async {
    final api = klien(
      (_) => balasanJson({'code': 'UNAUTHENTICATED'}, status: 401),
    )..token = 'token-lama';
    final penolakan = <KodeGalat>[];
    api.penolakanSesi.listen((galat) => penolakan.add(galat.kode));

    await expectLater(api.get('/tagihan', (_) {}), throwsA(isA<GalatApi>()));
    await pumpEventQueue();
    expect(penolakan, [KodeGalat.sesiHabis]);

    // Token diganti (masuk ulang) sebelum balasan untuk token lama tiba.
    final terlambat = api.get('/tagihan', (_) {});
    api.token = 'token-baru';
    await expectLater(terlambat, throwsA(isA<GalatApi>()));
    await pumpEventQueue();
    expect(penolakan, hasLength(1));
  });

  test('beberapa foto dikirim sekaligus, dengan kemajuannya', () async {
    late RequestOptions terkirim;
    final maju = <double>[];
    final id =
        await klien((permintaan) {
          terkirim = permintaan;
          return balasanJson({
            'success': true,
            'message': 'Kegiatan tersimpan.',
            'data': {'id': 7},
            'meta': null,
          }, status: 201);
        }).kirimBanyakFoto(
          '/kegiatan',
          [Uint8List(100 * 1024), Uint8List(20)],
          (data) => (data as Map)['id'] as int,
          isi: {'judul': 'Menanam'},
          saatMaju: maju.add,
        );

    expect(id, 7);
    final form = terkirim.data as FormData;
    expect(form.fields.single.value, 'Menanam');
    expect(form.files.map((f) => f.key), ['foto[]', 'foto[]']);
    expect(form.files.map((f) => f.value.length), [100 * 1024, 20]);
    expect((maju.first, maju.last), (0, 1));
    expect(maju, orderedEquals([...maju]..sort()));
    expect(maju.where((m) => m > 0 && m < 1).length, greaterThan(3));
  });

  testWidgets('kiriman yang berhenti di tengah jalan dianggap putus', (
    tester,
  ) async {
    GalatApi? galat;
    final dio = Dio(BaseOptions(baseUrl: 'http://uji'))
      ..httpClientAdapter = _AdaptorMacet();
    unawaited(
      KlienApi(dio)
          .kirimBanyakFoto(
            '/kegiatan',
            [Uint8List(10)],
            (_) {},
            saatMaju: (_) {},
          )
          .then((_) {}, onError: (Object e) => galat = e as GalatApi),
    );
    await tester.pump(const Duration(seconds: 29));
    expect(galat, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(galat?.kode, KodeGalat.jaringan);
  });

  test('hanya galat jaringan yang diulang otomatis, satu kali', () {
    const jaringan = GalatApi.jaringan();
    const terlaluSering = GalatApi(KodeGalat.terlaluSering, 'Tunggu');

    expect(jedaCobaUlang(0, jaringan), const Duration(seconds: 1));
    expect(jedaCobaUlang(1, jaringan), isNull);
    expect(jedaCobaUlang(0, terlaluSering), isNull);
    expect(jedaCobaUlang(0, StateError('bug')), isNull);
  });
}
