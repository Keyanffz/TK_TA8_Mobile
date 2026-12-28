import 'dart:typed_data';

import 'package:app/data/repositories/absensi_repository.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/absensi.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/hp_palsu.dart';

void main() {
  final foto = Uint8List.fromList([1, 2, 3]);

  (AbsensiRepository, AdaptorPalsu) siapkan(
    ResponseBody Function(RequestOptions) balas,
  ) {
    final adaptor = AdaptorPalsu(balas);
    final dio = Dio(BaseOptions(baseUrl: 'http://uji'))
      ..httpClientAdapter = adaptor;
    return (AbsensiRepository(KlienApi(dio)), adaptor);
  }

  ResponseBody tercatat(RequestOptions _) => balasanJson({
    ...sukses(absensiContoh()),
    'message': 'Absen masuk tercatat pukul 06:58.',
  }, status: 201);

  Map<String, String> isian(AdaptorPalsu adaptor) =>
      Map.fromEntries((adaptor.permintaan.single.data as FormData).fields);

  test('status hari ini, termasuk akses susulan', () async {
    final (repo, _) = siapkan(
      backend({
        '/absensi/hari-ini': absensiHariIniContoh(
          masuk: absensiContoh(),
          susulan: [susulanContoh()],
        ),
      }),
    );
    final hariIni = await repo.hariIni();
    expect(hariIni.masuk.absensi?.status, StatusAbsensi.hadir);
    expect(hariIni.pulang.absensi, isNull);
    expect(hariIni.bolehPulangAwal, isTrue);
    expect(hariIni.susulan.single.catatan, 'Wifi sekolah mati');
    expect(hariIni.susulan.single.berlakuSampai.hour, 23);
  });

  test('riwayat diminta per bulan', () async {
    final (repo, adaptor) = siapkan(
      backend({
        '/absensi': [
          absensiContoh(catatan: 'Lupa absen'),
          absensiContoh(jenis: 'pulang', jam: '11:20'),
        ],
      }),
    );
    final hari = (await repo.riwayat(DateTime(2026, 9))).single;
    expect(adaptor.permintaan.single.queryParameters, {'bulan': '2026-09'});
    expect(hari.masuk?.catatanKoreksi, 'Lupa absen');
    expect(hari.masuk?.pengoreksi, 'Siti Aminah');
    expect(hari.pulang?.status, isNull);
  });

  test('absen membawa lokasi dan foto, hasilnya kalimat backend', () async {
    final (repo, adaptor) = siapkan(tercatat);
    final pesan = await repo.absen(
      jenis: JenisAbsen.masuk,
      foto: foto,
      posisi: posisiDiSekolah,
    );
    expect(pesan, 'Absen masuk tercatat pukul 06:58.');
    expect(isian(adaptor), {
      'jenis': 'masuk',
      'latitude': '-6.9902',
      'longitude': '110.4229',
      'akurasi': '12.0',
    });
    final berkas = (adaptor.permintaan.single.data as FormData).files.single;
    expect(berkas.key, 'foto');
    expect(berkas.value.length, 3);
    expect(adaptor.permintaan.single.sendTimeout, isNotNull);
  });

  test('izin dan sakit tanpa lokasi', () async {
    final (repo, adaptor) = siapkan(tercatat);
    await repo.absen(
      jenis: JenisAbsen.masuk,
      foto: foto,
      berhalangan: StatusAbsensi.sakit,
      keterangan: 'Demam',
    );
    expect(isian(adaptor), {
      'jenis': 'masuk',
      'status': 'sakit',
      'keterangan': 'Demam',
    });
  });

  test('susulan hanya mengirim foto', () async {
    final (repo, adaptor) = siapkan(tercatat);
    await repo.susulan(5, foto);
    expect(adaptor.permintaan.single.path, '/absensi/susulan/5/absen');
    expect(isian(adaptor), isEmpty);
  });

  test('penolakan memakai pesan backend', () async {
    final (repo, _) = siapkan(
      (_) => balasanJson(
        gagal('BUSINESS_RULE', pesan: 'Anda berada 350 m dari sekolah.'),
        status: 422,
      ),
    );
    await expectLater(
      repo.absen(jenis: JenisAbsen.pulang, foto: foto, posisi: posisiDiSekolah),
      throwsA(
        isA<GalatApi>()
            .having((g) => g.kode, 'kode', KodeGalat.aturanBisnis)
            .having((g) => g.pesan, 'pesan', 'Anda berada 350 m dari sekolah.'),
      ),
    );
  });
}
