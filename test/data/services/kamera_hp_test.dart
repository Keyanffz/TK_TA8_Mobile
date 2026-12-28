import 'dart:io';

import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import '../../../testing/penyimpanan_palsu.dart';

const _uuid = '3f2b8c1a-9d4e-4f5a-8b6c-7d8e9f0a1b2c';

/// Meniru cara image_picker menaruh berkasnya di folder sementara.
class _PemilihPalsu extends ImagePicker {
  _PemilihPalsu(this.folder);

  final Directory folder;
  bool batal = false;
  LostDataResponse sisa = LostDataResponse.empty();
  ImageSource? sumber;
  double? lebar;
  CameraDevice? sisi;
  void Function()? selamaTerbuka;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    sumber = source;
    lebar = maxWidth;
    sisi = preferredCameraDevice;
    selamaTerbuka?.call();
    if (batal) return null;
    File('${folder.path}/$_uuid/surat.jpg').createSync(recursive: true);
    return XFile((File('${folder.path}/scaled_surat.jpg')..createSync()).path);
  }

  int? batasDipilih;

  /// Android lama mengabaikan batasnya.
  int dipilih = 2;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    batasDipilih = limit;
    lebar = maxWidth;
    selamaTerbuka?.call();
    return [
      for (var i = 0; i < dipilih; i++)
        XFile((File('${folder.path}/scaled_$i.jpg')..createSync()).path),
    ];
  }

  @override
  Future<LostDataResponse> retrieveLostData() async => sisa;
}

void main() {
  late Directory folder;
  late _PemilihPalsu pemilih;
  late PenyimpananPalsu simpanan;
  late KameraHp kamera;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('uji_kamera');
    addTearDown(() => folder.deleteSync(recursive: true));
    pemilih = _PemilihPalsu(folder);
    simpanan = PenyimpananPalsu();
    kamera = KameraHp(
      simpanan,
      pemilih: pemilih,
      folderSementara: () async => folder,
      jedaPeriksa: Duration.zero,
    );
  });

  List<String> isiFolder() =>
      [for (final f in folder.listSync()) f.path.split('/').last]..sort();

  test(
    'kamera depan, fotonya dikecilkan, dan berkas antaranya dibuang',
    () async {
      File('${folder.path}/$_uuid-lama.jpg').createSync();
      Directory('${folder.path}/berkas').createSync();
      String? dicatat;
      pemilih.selamaTerbuka = () =>
          dicatat = simpanan.isi[KunciSimpan.fotoDitunggu];

      final foto = await kamera.ambil(untuk: 'absen masuk');

      expect(pemilih.sumber, ImageSource.camera);
      expect(pemilih.sisi, CameraDevice.front);
      expect(pemilih.lebar, 1280);
      expect(dicatat, 'absen masuk');
      expect(simpanan.isi, isEmpty);
      expect(foto?.existsSync(), isTrue);
      expect(isiFolder(), ['berkas', 'scaled_surat.jpg']);

      await kamera.buang();
      expect(isiFolder(), ['berkas']);
    },
  );

  test('batal tidak membuang foto yang sudah ada', () async {
    await kamera.ambil(untuk: 'a', galeri: true);
    expect(pemilih.sumber, ImageSource.gallery);
    pemilih.batal = true;
    expect(await kamera.ambil(untuk: 'a'), isNull);
    expect(isiFolder(), ['scaled_surat.jpg']);
  });

  test(
    'foto yang tertinggal kembali bersama catatannya, sekali saja',
    () async {
      final berkas = File('${folder.path}/scaled_x.jpg')..createSync();
      simpanan.isi[KunciSimpan.fotoDitunggu] = 'absen pulang';
      pemilih.sisa = LostDataResponse(
        file: XFile(berkas.path),
        type: RetrieveType.image,
      );

      final sisa = await kamera.tertinggal();
      expect(sisa?.untuk, 'absen pulang');
      expect(sisa?.foto.single.existsSync(), isTrue);
      expect(simpanan.isi, isEmpty);

      expect(await kamera.tertinggal(), isNull);
      expect(berkas.existsSync(), isTrue);
      // Tanpa alur yang menunggu, sisa fotonya dibuang saat app dibuka.
      await kamera.bersihkanSisa();
      expect(isiFolder(), isEmpty);
    },
  );

  test('hasil kamera yang datang terlambat tetap ditunggu', () async {
    simpanan.isi[KunciSimpan.fotoDitunggu] = 'absen masuk';
    final mentah = File('${folder.path}/$_uuid.jpg')..createSync();
    expect(await kamera.tertinggal(), isNull);
    await kamera.bersihkanSisa();
    expect(mentah.existsSync(), isTrue);

    pemilih.sisa = LostDataResponse(
      file: XFile(mentah.path),
      type: RetrieveType.image,
    );
    expect((await kamera.tertinggal())?.untuk, 'absen masuk');
  });

  test('kamera yang dibatalkan: alur yang mau tetap dilanjutkan', () async {
    simpanan.isi[KunciSimpan.fotoDitunggu] = 'absen masuk';
    bool kegiatan(String untuk) => untuk.startsWith('kegiatan:');
    expect(await kamera.tertinggal(tanpaFoto: kegiatan), isNull);
    expect(simpanan.isi, isNotEmpty);

    simpanan.isi[KunciSimpan.fotoDitunggu] = 'kegiatan:x';
    expect(await kamera.tertinggal(), isNull);
    final sisa = await kamera.tertinggal(tanpaFoto: kegiatan);
    expect(sisa?.untuk, 'kegiatan:x');
    expect(sisa?.foto, isEmpty);
    expect(simpanan.isi, isEmpty);
  });

  test('foto lama yang sudah dibuang tidak dipakai', () async {
    simpanan.isi[KunciSimpan.fotoDitunggu] = 'absen pulang';
    pemilih.sisa = LostDataResponse(
      file: XFile('${folder.path}/scaled_hilang.jpg'),
      type: RetrieveType.image,
    );
    expect(await kamera.tertinggal(), isNull);
  });

  group('foto kegiatan', () {
    test('beberapa sekaligus dari galeri, lebih besar dari swafoto', () async {
      String? dicatat;
      pemilih.selamaTerbuka = () =>
          dicatat = simpanan.isi[KunciSimpan.fotoDitunggu];
      final foto = await kamera.ambilKegiatan(
        untuk: 'kegiatan:x',
        sisa: 10,
        galeri: true,
      );
      expect(foto, hasLength(2));
      expect((pemilih.batasDipilih, pemilih.lebar), (10, 1600));
      expect(dicatat, 'kegiatan:x');
      expect(simpanan.isi, isEmpty);
      expect(isiFolder(), ['foto-kegiatan']);
    });

    test('yang dipilih melebihi batas dipotong', () async {
      pemilih.dipilih = 5;
      final foto = await kamera.ambilKegiatan(
        untuk: 'k',
        sisa: 3,
        galeri: true,
      );
      expect(foto, hasLength(3));
      expect(isiFolder(), ['foto-kegiatan']);
    });

    test('kamera belakang, dan batal tidak menghasilkan apa-apa', () async {
      final foto = await kamera.ambilKegiatan(untuk: 'k', sisa: 1);
      expect(foto, hasLength(1));
      expect(
        (pemilih.sumber, pemilih.sisi),
        (ImageSource.camera, CameraDevice.rear),
      );
      pemilih.batal = true;
      expect(await kamera.ambilKegiatan(untuk: 'k', sisa: 1), isEmpty);
      expect(foto.single.existsSync(), isTrue);
    });

    test('swafoto absen yang belum dikirim tidak ikut terbuang', () async {
      final swafoto = await kamera.ambil(untuk: 'absen masuk');
      await kamera.ambilKegiatan(untuk: 'k', sisa: 4, galeri: true);
      expect(swafoto?.existsSync(), isTrue);
      expect(isiFolder(), ['foto-kegiatan', 'scaled_surat.jpg']);
    });

    test('tidak ikut terbuang saat absen, dan dibuang tersendiri', () async {
      final foto = await kamera.ambilKegiatan(
        untuk: 'k',
        sisa: 4,
        galeri: true,
      );
      await kamera.ambil(untuk: 'absen masuk');
      await kamera.buang();
      expect(foto.every((f) => f.existsSync()), isTrue);

      await kamera.buangKegiatan();
      expect(isiFolder(), isEmpty);
      await kamera.buangKegiatan();
    });

    test('semua yang tertinggal kembali, lalu dibersihkan', () async {
      simpanan.isi[KunciSimpan.fotoDitunggu] = 'kegiatan:x';
      final berkas = [
        for (final i in [1, 2])
          XFile((File('${folder.path}/scaled_$i.jpg')..createSync()).path),
      ];
      pemilih.sisa = LostDataResponse(
        file: berkas.last,
        files: berkas,
        type: RetrieveType.image,
      );
      final sisa = await kamera.tertinggal();
      final foto = await kamera.simpanKegiatan(sisa!.foto);
      expect(foto, hasLength(2));
      expect(isiFolder(), ['foto-kegiatan']);

      await kamera.bersihkanSisa();
      expect(isiFolder(), isEmpty);
    });
  });

  test('folder yang tidak bisa dibaca tidak melempar galat', () {
    final rusak = KameraHp(
      simpanan,
      pemilih: pemilih,
      folderSementara: () async => throw const FileSystemException('rusak'),
    );
    expect(rusak.buang(), completes);
    expect(rusak.buangKegiatan(), completes);
  });
}
