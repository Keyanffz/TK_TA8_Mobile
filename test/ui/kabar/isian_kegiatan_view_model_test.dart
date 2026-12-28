import 'dart:io';

import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/pembuka_berkas.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:app/data/services/push_hp.dart';
import 'package:app/domain/models/kegiatan.dart';
import 'package:app/ui/kabar/isian_kegiatan_view_model.dart';
import 'package:app/ui/sesi/sesi_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/hp_palsu.dart';
import '../../../testing/pembuka_palsu.dart';
import '../../../testing/penyimpanan_palsu.dart';
import '../../../testing/push_palsu.dart';

void main() {
  late ProviderContainer wadah;
  late AdaptorPalsu adaptor;
  late KameraPalsu kamera;
  late PembukaPalsu berkas;

  final IsianKegiatan isian = (
    judul: 'Menanam',
    tema: '',
    tanggal: DateTime(2026, 12, 18),
    cerita: '',
  );
  final draf = DrafKegiatan(isian: isian, kelas: 1);
  final lama = Kegiatan.fromJson(kegiatanContoh(jumlahFoto: 3, guru: 2));

  Future<void> siapkan([Map<String, dynamic>? akun]) async {
    kamera = KameraPalsu();
    berkas = PembukaPalsu();
    adaptor = AdaptorPalsu(
      backend({'/auth/me': akun ?? guruContoh(), '/kegiatan': <Object>[]}),
    );
    wadah = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        klienApiProvider.overrideWithValue(
          KlienApi(
            Dio(BaseOptions(baseUrl: 'http://uji'))
              ..httpClientAdapter = adaptor,
          ),
        ),
        penyimpananProvider.overrideWithValue(
          PenyimpananPalsu({KunciSimpan.token: 'token'}),
        ),
        pushHpProvider.overrideWithValue(PushPalsu()),
        kameraHpProvider.overrideWithValue(kamera),
        pembukaBerkasProvider.overrideWithValue(berkas),
      ],
    );
    await wadah.read(sesiProvider.future);
    wadah.listen(isianKegiatanProvider, (_, _) {});
    adaptor.permintaan.clear();
  }

  setUp(siapkan);
  tearDown(() => wadah.dispose());

  IsianKegiatanViewModel vm() => wadah.read(isianKegiatanProvider.notifier);
  KeadaanFoto keadaan() => wadah.read(isianKegiatanProvider);
  List<String> dikirim() => [
    for (final p in adaptor.permintaan) '${p.method} ${p.path}',
  ];

  /// [balas] untuk kiriman, selain itu daftar kegiatan berisi [ada].
  void backendnya(
    ResponseBody Function(RequestOptions p) balas, {
    List<Object> ada = const [],
  }) => adaptor.balas = (p) => p.method == 'GET'
      ? balasanJson(sukses(p.path == '/kegiatan' ? ada : ada.first))
      : balas(p);

  test('draf kembali utuh, dan penanda alur lain diabaikan', () {
    final teks = DrafKegiatan(
      id: 5,
      kelas: 2,
      isian: isian,
      foto: [File('/a/1.jpg')],
      dihapus: const {51},
    ).keTeks();
    final hasil = DrafKegiatan.dariTeks(teks)!;
    expect((hasil.id, hasil.kelas, hasil.isian), (5, 2, isian));
    expect(hasil.foto.single.path, '/a/1.jpg');
    expect(hasil.dihapus, {51});
    expect(DrafKegiatan.dariTeks('lampiran'), isNull);
    expect(DrafKegiatan.dariTeks('{"mode":"masuk"}'), isNull);
  });

  test('foto yang sudah tidak ada tidak ikut dilanjutkan', () {
    final ada = kamera.foto();
    final hasil = DrafKegiatan(
      isian: isian,
      foto: [File('/hilang.jpg')],
    ).ditambah([ada]);
    expect(hasil.foto, [ada]);
  });

  test(
    'foto ditambah sampai 10, dan penandanya memuat yang sudah ada',
    () async {
      kamera.jumlahGaleri = 8;
      await vm().tambah(draf, tersimpan: 0, galeri: true);
      await vm().tambah(draf, tersimpan: 0, galeri: true);
      expect(kamera.sisaDiminta, [10, 2]);
      expect(keadaan().baru, hasLength(10));
      expect(vm().sisa(0), 0);
      expect(
        DrafKegiatan.dariTeks(kamera.dibuka.last.untuk)!.foto,
        hasLength(8),
      );

      vm().lepas(keadaan().baru.first);
      expect(vm().sisa(0), 1);
    },
  );

  test('satu kegiatan paling banyak 30 foto, yang dihapus memberi tempat', () {
    expect(vm().sisa(25), 5);
    vm().hapus(51);
    expect(vm().sisa(25), 6);
    expect(vm().sisa(12), 10);
  });

  test('batal atau gagal memilih mempertahankan foto sebelumnya', () async {
    await vm().tambah(draf, tersimpan: 0);
    kamera.batal = true;
    await vm().tambah(draf, tersimpan: 0);
    expect(keadaan().baru, hasLength(1));
    kamera.galat = PlatformException(code: 'no_available_camera');
    await vm().tambah(draf, tersimpan: 0);
    expect(keadaan().baru, hasLength(1));
    expect(keadaan().galat, contains('Kamera tidak dapat dibuka'));
  });

  test('foto dibuang dari HP saat formulirnya ditutup', () async {
    await vm().tambah(draf, tersimpan: 0, galeri: true);
    final foto = keadaan().baru;
    wadah.dispose();
    expect(kamera.kegiatanDibuang, 1);
    expect(foto.any((f) => f.existsSync()), isFalse);
  });

  test('kiriman yang gagal mempertahankan foto', () async {
    await vm().tambah(draf, tersimpan: 0, galeri: true);
    backendnya((_) => balasanJson(gagal('VALIDATION_ERROR'), status: 422));
    await expectLater(vm().simpanBaru(1, isian), throwsA(isA<GalatApi>()));
    expect(keadaan().baru, hasLength(3));
    expect(keadaan().terkirim, isNull);

    // Ditolak berarti pasti belum tersimpan, jadi langsung dikirim lagi.
    adaptor.permintaan.clear();
    backendnya((_) => balasanJson(sukses({'id': 9})));
    expect(await vm().simpanBaru(1, isian), 9);
    expect(dikirim(), ['POST /kegiatan']);
  });

  test('balasan yang hilang tidak membuat kegiatan dobel', () async {
    await vm().tambah(draf, tersimpan: 0, galeri: true);
    backendnya(koneksiPutus);
    await expectLater(vm().simpanBaru(1, isian), throwsA(isA<GalatApi>()));

    adaptor.permintaan.clear();
    backendnya(
      (_) => fail('Kegiatannya sudah tersimpan'),
      ada: [
        {
          ...kegiatanContoh(id: 12, judul: 'Menanam', jumlahFoto: 3, guru: 2),
          'tema': null,
          'deskripsi': null,
        },
      ],
    );
    expect(await vm().simpanBaru(1, isian), 12);
    expect(dikirim(), ['GET /kegiatan']);
  });

  test('putus sebelum sampai: dikirim ulang seperti biasa', () async {
    backendnya(koneksiPutus);
    await expectLater(vm().simpanBaru(1, isian), throwsA(isA<GalatApi>()));
    adaptor.permintaan.clear();
    backendnya((_) => balasanJson(sukses({'id': 9})));
    expect(await vm().simpanBaru(1, isian), 9);
    expect(dikirim(), ['GET /kegiatan', 'POST /kegiatan']);
  });

  test('foto yang hilang dari HP disebut, sisanya tetap ada', () async {
    await vm().tambah(draf, tersimpan: 0, galeri: true);
    keadaan().baru.first.deleteSync();
    await expectLater(
      vm().simpanBaru(1, isian),
      throwsA(
        isA<GalatApi>().having((g) => g.pesan, 'pesan', contains('tidak ada')),
      ),
    );
    expect(dikirim(), isEmpty);
    expect(keadaan().baru, hasLength(2));
  });

  group('mengubah', () {
    test('tanpa perubahan tidak mengirim apa pun', () async {
      await vm().simpanPerubahan(lama, lama.isian);
      expect(dikirim(), isEmpty);
    });

    test('hanya yang berubah yang dikirim, foto lama dihapus dulu', () async {
      backendnya((_) => balasanJson(sukses(null)));
      vm().hapus(51);
      await vm().tambah(draf, tersimpan: 3);
      await vm().simpanPerubahan(lama, isian);
      expect(dikirim(), [
        'PUT /kegiatan/5',
        'DELETE /kegiatan-foto/51',
        'POST /kegiatan/5/foto',
      ]);
      expect(berkas.dihapus, ['foto-kegiatan-51']);
    });

    test('putus di tengah: sisanya dilanjutkan, tanpa foto dobel', () async {
      backendnya(
        (p) => p.method == 'POST' ? koneksiPutus(p) : balasanJson(sukses(null)),
      );
      vm().hapus(51);
      await vm().tambah(draf, tersimpan: 3);
      await expectLater(
        vm().simpanPerubahan(lama, lama.isian),
        throwsA(isA<GalatApi>()),
      );

      // Fotonya ternyata sudah masuk: 52 dan 53 dari semula, 59 yang baru.
      final terbaru = kegiatanContoh(jumlahFoto: 3, guru: 2);
      (terbaru['foto'] as List).first['id'] = 59;
      adaptor.permintaan.clear();
      backendnya(
        (p) => fail('Tidak perlu ${p.method} ${p.path}'),
        ada: [terbaru],
      );
      await vm().simpanPerubahan(lama, lama.isian);
      expect(dikirim(), ['GET /kegiatan/5']);
    });

    test('foto yang belum masuk dikirim lagi', () async {
      backendnya(koneksiPutus);
      await vm().tambah(draf, tersimpan: 3);
      await expectLater(
        vm().simpanPerubahan(lama, lama.isian),
        throwsA(isA<GalatApi>()),
      );
      adaptor.permintaan.clear();
      backendnya(
        (_) => balasanJson(sukses(null)),
        ada: [kegiatanContoh(jumlahFoto: 3, guru: 2)],
      );
      await vm().simpanPerubahan(lama, lama.isian);
      expect(dikirim(), ['GET /kegiatan/5', 'POST /kegiatan/5/foto']);
    });
  });

  test('menghapus ikut membuang foto yang tersimpan di HP', () async {
    backendnya((_) => balasanJson({...sukses(null), 'message': 'Dihapus.'}));
    final galat = await wadah.read(hapusKegiatanProvider.notifier).hapus(lama);
    expect(galat, isNull);
    expect(dikirim(), ['DELETE /kegiatan/5']);
    expect(berkas.dihapus, hasLength(3));
  });

  test('Kepala Sekolah memilih dari semua kelas yang aktif', () async {
    wadah.dispose();
    await siapkan(kepalaSekolahContoh());
    adaptor.balas = backend({
      '/kelas': [kelasDaftarContoh(1, 'TK A1'), kelasDaftarContoh(4, 'TK B2')],
    });
    wadah.listen(kelasKegiatanProvider, (_, _) {});
    await wadah.read(semuaKelasProvider.future);
    final kelas = wadah.read(kelasKegiatanProvider).value;
    expect(kelas?.map((k) => k.nama), ['TK A1', 'TK B2']);
  });
}
