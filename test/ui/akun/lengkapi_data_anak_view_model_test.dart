import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/formulir_anak.dart';
import 'package:app/ui/akun/lengkapi_data_anak_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/formulir_palsu.dart';

void main() {
  late FormulirPalsu palsu;
  late AdaptorPalsu adaptor;
  late ProviderContainer wadah;
  const dibuka = (id: 1, hanya: null);
  final provider = lengkapiProvider(dibuka);

  KeadaanLengkapi keadaan() => wadah.read(provider).requireValue;
  LengkapiViewModel vm() => wadah.read(provider.notifier);
  FormulirDibuka? tanda() => wadah.read(formulirBelumDisimpanProvider);

  Future<void> buka(Map<String, dynamic> murid) async {
    palsu = FormulirPalsu(murid);
    adaptor = AdaptorPalsu(palsu.balas);
    wadah = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        klienApiProvider.overrideWithValue(
          KlienApi(
            Dio(BaseOptions(baseUrl: 'http://uji'))
              ..httpClientAdapter = adaptor,
          ),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    wadah
      ..listen(provider, (_, _) {})
      ..listen(formulirBelumDisimpanProvider, (_, _) {});
    await wadah.read(provider.future);
  }

  ResponseBody isianDitolak(Map<String, List<String>> errors) =>
      balasanJson(gagal('VALIDATION_ERROR', errors: errors), status: 422);

  test('bagian disimpan satu per satu, lalu berlanjut ke berikutnya', () async {
    await buka(dataAnakKosongContoh());
    expect(keadaan().kini, BagianFormulir.anak);
    expect(keadaan().jumlah, 8);

    vm()
      ..jawab('nik', '3374010101200001')
      ..jawab('kewarganegaraan', 'wni')
      ..jawab('anak_ke', '1');
    expect(tanda(), dibuka);

    final hasil = await vm().simpan();
    expect(palsu.kiriman.single, {
      'nik': '3374010101200001',
      'kewarganegaraan': 'wni',
      'anak_ke': 1,
    });
    expect(keadaan().kini, BagianFormulir.anak, reason: 'menunggu centang');

    expect(vm().lanjut(hasil), isTrue);
    expect(keadaan().kini, BagianFormulir.alamat);
    expect(keadaan().dilewati, hasLength(1));
    expect(keadaan().jawaban, isEmpty);
    expect(tanda(), isNull);
  });

  test(
    'yang dilewati tidak ditawarkan lagi selama formulirnya terbuka',
    () async {
      await buka(
        dataAnakContoh(
          kurang: ['nik', 'kecamatan'],
          isian: {'nik': null, 'golongan_darah': 'O'},
        ),
      );
      expect(vm().lanjut(), isTrue);
      expect(keadaan().kini, BagianFormulir.alamat);
      expect(vm().lanjut(), isFalse);
      expect(palsu.kiriman, isEmpty);

      wadah.invalidate(provider);
      await wadah.read(provider.future);
      expect(keadaan().dilewati, hasLength(1));
    },
  );

  test('ayah meninggal: bagian pekerjaannya hilang dari hitungan', () async {
    await buka(dataAnakKosongContoh());
    vm()
      ..lanjut()
      ..lanjut();
    expect(keadaan().kini, BagianFormulir.ayah);
    vm()
      ..jawab('status_yatim_piatu', 'yatim')
      ..jawab('ayah.nama', 'Budi');
    vm().lanjut(await vm().simpan());
    expect(keadaan().kini, BagianFormulir.ibu);
    expect(keadaan().jumlah, 7);
  });

  test('jawaban yang dikosongkan lagi tidak dianggap berubah', () async {
    await buka(dataAnakKosongContoh());
    vm()
      ..jawab('nik', '33')
      ..jawab('nik', '');
    expect(keadaan().jawaban, isEmpty);
    expect(tanda(), isNull);
  });

  test('tidak ada yang bisa dikirim: tanpa permintaan ke backend', () async {
    await buka(dataAnakKosongContoh());
    vm()
      ..lanjut()
      ..lanjut()
      ..jawab('ayah.pekerjaan', 'buruh');
    await vm().simpan();
    expect(palsu.kiriman, isEmpty, reason: 'bukan isian bagian ayah');
  });

  test('koneksi putus: isian tetap ada dan bisa dikirim lagi', () async {
    await buka(dataAnakKosongContoh());
    vm().jawab('nik', '3374010101200001');
    palsu.tolak = koneksiPutus;
    await expectLater(vm().simpan(), throwsA(isA<GalatApi>()));
    expect(keadaan().jawaban, {'nik': '3374010101200001'});
    expect(tanda(), dibuka);

    palsu.tolak = null;
    await vm().simpan();
    expect(palsu.murid['nik'], '3374010101200001');
  });

  test(
    'sudah diisi dari HP lain: tidak ditanyakan lagi, sisanya tetap',
    () async {
      await buka(dataAnakKosongContoh());
      vm()
        ..jawab('nik', '3374010101200001')
        ..jawab('anak_ke', '2');
      palsu
        ..isikan('nik', '3374010101200009')
        ..tolak = (_) => isianDitolak({
          'nik': ['NIK anak sudah terisi.'],
        });
      await expectLater(vm().simpan(), throwsA(isA<GalatApi>()));
      expect(keadaan().jawaban, {'anak_ke': '2'});
      expect(keadaan().kini, BagianFormulir.anak);

      palsu.tolak = null;
      await vm().simpan();
      expect(palsu.kiriman.last, {'anak_ke': 2});
    },
  );

  test('NIK yang ditolak tetap di isiannya', () async {
    await buka(dataAnakKosongContoh());
    vm().jawab('nik', '3374010101200001');
    palsu.tolak = (_) => isianDitolak({
      'nik': ['NIK ini tidak bisa disimpan.'],
    });
    await expectLater(vm().simpan(), throwsA(isA<GalatApi>()));
    expect(keadaan().jawaban, {'nik': '3374010101200001'});
  });

  test('dimuat ulang di tengah mengisi: isiannya bertahan', () async {
    await buka(dataAnakKosongContoh());
    vm().jawab('nik', '3374010101200001');
    wadah.invalidate(provider);
    await wadah.read(provider.future);
    expect(keadaan().jawaban, {'nik': '3374010101200001'});
    vm().buang();
    expect(keadaan().jawaban, isEmpty);
    expect(tanda(), isNull);
  });
}
