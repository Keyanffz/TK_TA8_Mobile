import 'dart:io';

import 'package:app/data/repositories/pembaruan_repository.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/pembuka_berkas.dart';
import 'package:app/domain/models/versi_app.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';

void main() {
  const versi = VersiApp(nama: '1.0.3', kode: 4, ukuran: 8);
  late AdaptorPalsu adaptor;
  late Directory sementara;

  setUp(() async {
    sementara = await Directory.systemTemp.createTemp('uji_pembaruan');
    addTearDown(() => sementara.delete(recursive: true));
  });

  PembaruanRepository repo(ResponseBody Function(RequestOptions) balas) =>
      PembaruanRepository(
        KlienApi(
          Dio(BaseOptions(baseUrl: 'http://uji'))
            ..httpClientAdapter = adaptor = AdaptorPalsu(balas),
        )..token = 'rahasia',
        PembukaBerkas(folderSementara: () async => sementara),
      );

  ResponseBody apk(RequestOptions _) =>
      ResponseBody.fromBytes(List.filled(versi.ukuran, 7), 200);

  test('versi terbaru dibaca dari situs tanpa mengirim token', () async {
    final hasil = await repo(
      // GitHub mengirim file rilis sebagai octet-stream, bukan JSON.
      (_) => ResponseBody.fromString(
        '{"versi": "1.0.3", "kode": 4, "ukuran": 8}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/octet-stream'],
        },
      ),
    ).terbaru();

    expect((hasil.nama, hasil.kode, hasil.ukuran), ('1.0.3', 4, 8));
    expect(adaptor.permintaan.single.uri.path, '/aplikasi/versi.json');
    expect(adaptor.permintaan.single.headers, isNot(contains('Authorization')));
  });

  test('halaman login Wi-Fi dianggap galat jaringan', () {
    expect(
      repo((_) => ResponseBody.fromString('<html></html>', 200)).terbaru(),
      throwsA(
        isA<GalatApi>().having((g) => g.kode, 'kode', KodeGalat.jaringan),
      ),
    );
  });

  test('APK diunduh sekali, tanpa token, dan membuang APK lama', () async {
    final lama = File('${sementara.path}/berkas/tk-ta8-3.apk')
      ..createSync(recursive: true);
    final maju = <double>[];
    final r = repo(apk);

    final berkas = await r.unduh(versi, saatMaju: maju.add);
    expect(berkas.lengthSync(), 8);
    expect(maju.last, 1);
    expect(lama.existsSync(), isFalse);
    expect(adaptor.permintaan.single.headers, isNot(contains('Authorization')));

    await r.unduh(versi, saatMaju: maju.add);
    expect(adaptor.permintaan, hasLength(1));
  });

  test('APK yang sudah terpasang dibuang, yang lebih baru tetap', () async {
    final folder = Directory('${sementara.path}/berkas')..createSync();
    final terpasang = File('${folder.path}/tk-ta8-3.apk')..createSync();
    final baru = File('${folder.path}/tk-ta8-4.apk')..createSync();

    await repo(apk).buangTerpasang(3);
    expect(terpasang.existsSync(), isFalse);
    expect(baru.existsSync(), isTrue);

    await repo(apk).buangTerpasang(3);
  });

  test('APK yang ukurannya salah ditolak dan diunduh ulang', () async {
    final r = repo((_) => ResponseBody.fromString('<html></html>', 200));
    await expectLater(
      r.unduh(versi, saatMaju: (_) {}),
      throwsA(isA<GalatApi>()),
    );

    adaptor.balas = apk;
    final berkas = await r.unduh(versi, saatMaju: (_) {});
    expect(berkas.lengthSync(), 8);
  });

  test('koneksi putus menjadi galat jaringan', () {
    expect(
      repo(koneksiPutus).unduh(versi, saatMaju: (_) {}),
      throwsA(
        isA<GalatApi>().having((g) => g.kode, 'kode', KodeGalat.jaringan),
      ),
    );
  });

  test('file yang tidak bisa ditulis bukan galat jaringan', () {
    final r = PembaruanRepository(
      KlienApi(
        Dio(BaseOptions(baseUrl: 'http://uji'))
          ..httpClientAdapter = AdaptorPalsu(apk),
      ),
      _TanpaFolder(),
    );
    expect(
      r.unduh(versi, saatMaju: (_) {}),
      throwsA(isA<FileSystemException>()),
    );
  });
}

class _TanpaFolder extends PembukaBerkas {
  @override
  Future<File> tempat(String nama) async => File('/dev/null/$nama');

  @override
  Future<void> bersihkan() async {}
}
