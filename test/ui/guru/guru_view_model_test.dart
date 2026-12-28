import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/absensi.dart';
import 'package:app/domain/models/absensi_guru.dart';
import 'package:app/ui/absensi/absen_view_model.dart';
import 'package:app/ui/guru/guru_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/hp_palsu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tanggal = DateTime(2026, 1, 5);
  final peserta = PesertaAbsensi.fromJson(
    pesertaContoh(2, 'Budi', masuk: absensiContoh(id: 41)),
    tanggal,
  );
  const isian = (
    status: StatusAbsensi.izin,
    jenis: JenisAbsen.masuk,
    catatan: 'Acara keluarga',
  );

  late AdaptorPalsu adaptor;
  late KameraPalsu kamera;
  late ProviderContainer wadah;
  Map<String, dynamic>? penolakan;

  setUp(() {
    penolakan = null;
    kamera = KameraPalsu();
    adaptor = AdaptorPalsu((p) {
      if (p.method == 'GET') {
        return balasanJson(
          sukses(absensiHarianContoh(tanggal: '2026-01-05', peserta: [])),
        );
      }
      return switch (penolakan) {
        final isi? => balasanJson(isi, status: 422),
        null => balasanJson({...sukses(null), 'message': 'Tersimpan.'}),
      };
    });
    wadah = ProviderContainer.test(
      retry: jedaCobaUlang,
      overrides: [
        klienApiProvider.overrideWithValue(
          KlienApi(
            Dio(BaseOptions(baseUrl: 'http://uji'))
              ..httpClientAdapter = adaptor,
          ),
        ),
        kameraHpProvider.overrideWithValue(kamera),
      ],
    );
    wadah
      ..listen(absensiHarianProvider(tanggal), (_, _) {})
      ..listen(tindakanProvider, (_, _) {})
      ..listen(lampiranProvider, (_, _) {});
  });

  int dimuat() => adaptor.permintaan.where((p) => p.method == 'GET').length;

  Future<List<String>> koreksi() async {
    final pesan = <String>[];
    await wadah
        .read(tindakanProvider.notifier)
        .jalankan(
          TindakanAbsen.koreksi,
          peserta,
          isian,
          saatDiterima: (p) async => pesan.add(p),
        );
    await wadah.read(absensiHarianProvider(tanggal).future);
    return pesan;
  }

  test('sesudah diterima, absensinya dimuat ulang', () async {
    await wadah.read(absensiHarianProvider(tanggal).future);
    expect(await koreksi(), ['Tersimpan.']);
    expect(dimuat(), 2);
    expect(wadah.read(tindakanProvider).galat, isNull);
  });

  test('penolakan aturan juga memuat ulang, galat isian tidak', () async {
    await wadah.read(absensiHarianProvider(tanggal).future);
    penolakan = gagal('BUSINESS_RULE');
    expect(await koreksi(), isEmpty);
    expect(wadah.read(tindakanProvider).galat?.pesan, 'Pesan dari backend');
    expect(dimuat(), 2);

    penolakan = gagal(
      'VALIDATION_ERROR',
      errors: {
        'catatan': ['Catatan terlalu panjang.'],
      },
    );
    await koreksi();
    expect(
      wadah.read(tindakanProvider).pesanIsian('catatan'),
      'Catatan terlalu panjang.',
    );
    expect(dimuat(), 2);
  });

  test('hasil mencabut tetap diketahui walau halamannya ditutup', () async {
    final akses = AksesSusulan.fromJson(susulanContoh());
    await wadah.read(absensiHarianProvider(tanggal).future);
    final sebelum = dimuat();
    Future<String> cabutLaluTutup() async {
      final halaman = wadah.listen(cabutSusulanProvider, (_, _) {});
      final hasil = wadah.read(cabutSusulanProvider.notifier).cabut(akses);
      halaman.close();
      return hasil;
    }

    expect(await cabutLaluTutup(), 'Tersimpan.');
    await wadah.read(absensiHarianProvider(tanggal).future);
    expect(dimuat(), sebelum + 1);

    penolakan = gagal('BUSINESS_RULE', pesan: 'Sudah dipakai.');
    expect(await cabutLaluTutup(), 'Sudah dipakai.');
  });

  test('lampiran yang hilang dari HP tidak terkirim diam-diam', () async {
    final aksi = wadah.read(lampiranProvider.notifier);
    await aksi.pilih();
    wadah.read(lampiranProvider).foto!.deleteSync();
    await koreksi();
    expect(adaptor.permintaan.where((p) => p.method == 'PATCH'), isEmpty);
    expect(
      wadah.read(tindakanProvider).galat?.pesan,
      contains('Pilih fotonya lagi'),
    );
    expect(wadah.read(lampiranProvider).foto, isNull);
  });

  test('batal atau gagal memilih mempertahankan foto sebelumnya', () async {
    final aksi = wadah.read(lampiranProvider.notifier);
    await aksi.pilih();
    kamera.batal = true;
    await aksi.pilih();
    expect(wadah.read(lampiranProvider).foto, isNotNull);
    kamera.galat = PlatformException(code: 'invalid_image');
    await aksi.pilih();
    expect(wadah.read(lampiranProvider).foto, isNotNull);
    expect(wadah.read(lampiranProvider).galat, contains('Pilih foto lain'));
  });

  test('foto dibuang dari HP saat halamannya ditutup', () async {
    await wadah.read(lampiranProvider.notifier).pilih();
    wadah.dispose();
    expect(kamera.dibuang, 1);
  });

  test('lampiran yang tertinggal tidak membuka alur absen', () async {
    kamera.sisa = (untuk: untukLampiran, foto: KameraPalsu.berkas());
    expect(await pulihkanAbsen(kamera), isNull);
    expect(kamera.dibuang, 1);
  });
}
