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
      expect(sisa?.foto.existsSync(), isTrue);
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

  test('foto lama yang sudah dibuang tidak dipakai', () async {
    simpanan.isi[KunciSimpan.fotoDitunggu] = 'absen pulang';
    pemilih.sisa = LostDataResponse(
      file: XFile('${folder.path}/scaled_hilang.jpg'),
      type: RetrieveType.image,
    );
    expect(await kamera.tertinggal(), isNull);
  });

  test('folder yang tidak bisa dibaca tidak melempar galat', () {
    final rusak = KameraHp(
      simpanan,
      pemilih: pemilih,
      folderSementara: () async => throw const FileSystemException('rusak'),
    );
    expect(rusak.buang(), completes);
  });
}
