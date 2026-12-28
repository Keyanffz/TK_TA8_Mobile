import 'package:app/data/repositories/anak_repository.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';

void main() {
  test('melengkapi: PATCH ke anaknya, hasilnya data terbaru', () async {
    final adaptor = AdaptorPalsu(
      backend({'/wali/anak/1': dataAnakContoh(lengkap: true)}),
    );
    final repo = AnakRepository(
      KlienApi(
        Dio(BaseOptions(baseUrl: 'http://uji'))..httpClientAdapter = adaptor,
      ),
    );
    final anak = await repo.lengkapi(1, {
      'ayah': {'nama': 'Budi'},
    });

    final permintaan = adaptor.permintaan.single;
    expect(permintaan.method, 'PATCH');
    expect(permintaan.data, {
      'ayah': {'nama': 'Budi'},
    });
    expect(permintaan.queryParameters, isEmpty);
    expect(anak.lengkap, isTrue);
  });
}
