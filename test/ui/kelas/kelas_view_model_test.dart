import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/kelas.dart';
import 'package:app/ui/kelas/kelas_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';

void main() {
  const sakit = (status: StatusAbsensiMurid.sakit, keterangan: 'demam');
  final lembar = (kelas: 1, tanggal: DateTime(2026, 12, 28));
  final provider = absensiKelasProvider(lembar);

  late Map<String, Object?> data;
  late AdaptorPalsu adaptor;
  late ProviderContainer wadah;

  setUp(() {
    data = {
      '/kelas/1/absensi-murid': absensiMuridContoh(),
      '/kelas/1': kelasContoh(),
    };
    adaptor = AdaptorPalsu(backend(data));
    wadah = ProviderContainer.test(
      retry: jedaCobaUlang,
      overrides: [
        klienApiProvider.overrideWithValue(
          KlienApi(
            Dio(BaseOptions(baseUrl: 'http://uji'))
              ..httpClientAdapter = adaptor,
          ),
        ),
      ],
    );
    wadah
      ..listen(provider, (_, _) {})
      ..listen(belumDisimpanProvider, (_, _) {});
  });

  AbsensiKelas kini() => wadah.read(provider).requireValue;
  AbsensiKelasViewModel aksi() => wadah.read(provider.notifier);

  test('mengubah lalu mengembalikannya menghapus penanda', () async {
    await wadah.read(provider.future);
    expect(wadah.read(belumDisimpanProvider), isNull);
    aksi().ubah(2, sakit);
    expect(wadah.read(belumDisimpanProvider), lembar);
    aksi().buangPerubahan();
    expect(wadah.read(belumDisimpanProvider), isNull);
    expect(kini().ringkasan, '3 hadir');
  });

  test('isian tetap ada saat dimuat ulang, di atas catatan terbaru', () async {
    await wadah.read(provider.future);
    aksi().ubah(2, sakit);
    data['/kelas/1/absensi-murid'] = absensiMuridContoh(
      status: {...semuaHadir, 3: ('izin', null)},
    );
    wadah.invalidate(provider);
    await wadah.read(provider.future);
    expect(kini().ringkasan, '1 hadir, 1 izin, 1 sakit');
    expect(kini().tercatat, isTrue);
    expect(wadah.read(belumDisimpanProvider), lembar);
  });

  test('menyimpan memakai balasan backend dan menghapus penanda', () async {
    await wadah.read(provider.future);
    aksi().ubah(2, sakit);
    data['/kelas/1/absensi-murid'] = absensiMuridContoh(
      status: {...semuaHadir, 2: ('sakit', 'demam')},
    );
    var diterima = 0;
    await aksi().simpan(
      saatDiterima: () async {
        diterima++;
        expect(kini().tercatat, isFalse);
      },
    );
    expect(diterima, 1);
    expect(kini().perluDisimpan, isFalse);
    expect(wadah.read(belumDisimpanProvider), isNull);
  });

  test('koneksi putus saat menyimpan: isian dan penandanya tetap', () async {
    await wadah.read(provider.future);
    aksi().ubah(2, sakit);
    adaptor.balas = koneksiPutus;
    await expectLater(aksi().simpan(), throwsA(isA<GalatApi>()));
    expect(kini().ringkasan, '2 hadir, 1 sakit');
    expect(wadah.read(belumDisimpanProvider), lembar);
  });

  test('ditolak aturan backend: daftarnya dimuat ulang, isian tetap', () async {
    await wadah.read(provider.future);
    aksi().ubah(2, sakit);
    data['/kelas/1/absensi-murid'] = absensiMuridContoh(
      murid: [...muridContoh, 'Dimas Contoh'],
    );
    adaptor.balas = (p) => p.method == 'PUT'
        ? balasanJson(gagal('BUSINESS_RULE'), status: 422)
        : backend(data)(p);
    await expectLater(aksi().simpan(), throwsA(isA<GalatApi>()));
    await wadah.read(provider.future);
    expect(kini().ringkasan, '3 hadir, 1 sakit');
    expect(kini().kiriman, hasLength(4));
  });
}
