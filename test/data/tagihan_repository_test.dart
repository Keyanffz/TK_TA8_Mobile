import 'dart:convert';
import 'dart:typed_data';

import 'package:app/data/repositories/tagihan_repository.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';

void main() {
  (TagihanRepository, AdaptorPalsu) siapkan(
    ResponseBody Function(RequestOptions) balas,
  ) {
    final adaptor = AdaptorPalsu(balas);
    final dio = Dio(BaseOptions(baseUrl: 'http://uji'))
      ..httpClientAdapter = adaptor;
    return (TagihanRepository(KlienApi(dio)), adaptor);
  }

  test('daftar disaring per anak dengan nama parameter milik API', () async {
    final (repo, adaptor) = siapkan(backend({'/tagihan': <Object>[]}));

    await repo.daftar(31);

    expect(adaptor.permintaan.single.queryParameters, {
      'filter[murid_id]': 31,
      'per_page': 100,
    });
  });

  test('anak yang menunggak diambil sekali untuk semua anak', () async {
    final terlambat = tagihanContoh(status: 'terlambat');
    final (repo, adaptor) = siapkan(
      backend({
        '/tagihan': [terlambat, terlambat],
      }),
    );

    expect(await repo.anakMenunggak(), {1});
    expect(adaptor.permintaan.single.queryParameters, {
      'filter[status]': 'terlambat',
      'per_page': 100,
    });
  });

  test('kwitansi diterima sebagai byte', () async {
    final (repo, _) = siapkan(
      (_) => ResponseBody.fromBytes(
        Uint8List.fromList(utf8.encode('%PDF-1.7')),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/pdf'],
        },
      ),
    );

    expect(utf8.decode(await repo.kwitansi(7)), '%PDF-1.7');
  });

  test('galat saat mengunduh tetap membawa pesan backend', () async {
    final (repo, _) = siapkan(backend({}));

    await expectLater(
      repo.kwitansi(7),
      throwsA(
        isA<GalatApi>()
            .having((g) => g.kode, 'kode', KodeGalat.tidakDitemukan)
            .having((g) => g.pesan, 'pesan', 'Data tidak ditemukan.'),
      ),
    );
  });
}
