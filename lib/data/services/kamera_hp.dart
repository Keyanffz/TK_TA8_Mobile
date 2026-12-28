import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'penyimpanan.dart';

final kameraHpProvider = Provider<KameraHp>(
  (ref) => KameraHp(ref.watch(penyimpananProvider)),
);

/// Foto yang diambil sesaat sebelum app dimatikan Android, dan penanda alur yang memintanya.
typedef FotoTertinggal = ({String untuk, List<File> foto});

/// Foto dari aplikasi kamera atau galeri HP, dikecilkan supaya di bawah batas 2 MB dari backend.
class KameraHp {
  KameraHp(
    this._penyimpanan, {
    ImagePicker? pemilih,
    this.folderSementara = getTemporaryDirectory,
    this.jedaPeriksa = const Duration(milliseconds: 400),
  }) : _pemilih = pemilih ?? ImagePicker();

  final Penyimpanan _penyimpanan;
  final ImagePicker _pemilih;
  final Future<Directory> Function() folderSementara;
  final Duration jedaPeriksa;

  /// Null kalau batal. [untuk] dikembalikan [tertinggal] kalau Android mematikan app selama kamera terbuka.
  Future<File?> ambil({required String untuk, bool galeri = false}) async {
    await _penyimpanan.tulis(KunciSimpan.fotoDitunggu, untuk);
    try {
      final foto = await _pemilih.pickImage(
        source: galeri ? ImageSource.gallery : ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (foto == null) return null;
      final berkas = File(foto.path);
      await buang(kecuali: [berkas]);
      return berkas;
    } finally {
      await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
    }
  }

  /// Foto kegiatan, paling banyak [sisa]. Kosong kalau batal.
  Future<List<File>> ambilKegiatan({
    required String untuk,
    required int sisa,
    bool galeri = false,
  }) async {
    // Swafoto absen yang belum dikirim bisa sedang terbuka di tab lain.
    final milikLain = [for (final b in await _berkasPemilih()) File(b.path)];
    await _penyimpanan.tulis(KunciSimpan.fotoDitunggu, untuk);
    try {
      final foto = galeri
          ? await _pemilih.pickMultiImage(
              maxWidth: _sisiKegiatan,
              maxHeight: _sisiKegiatan,
              imageQuality: 80,
              limit: sisa,
            )
          : [
              ?await _pemilih.pickImage(
                source: ImageSource.camera,
                maxWidth: _sisiKegiatan,
                maxHeight: _sisiKegiatan,
                imageQuality: 80,
              ),
            ];
      // Android lama tidak membatasi jumlah yang bisa dipilih.
      return await simpanKegiatan([
        // Dua foto bernama sama ditulis image_picker ke berkas yang sama.
        for (final alamat in {for (final f in foto.take(sisa)) f.path})
          File(alamat),
      ]);
    } finally {
      await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
      await buang(kecuali: milikLain);
    }
  }

  /// Sama dengan lebar yang disimpan backend.
  static const _sisiKegiatan = 1600.0;

  Future<Directory> _folderKegiatan() async =>
      Directory('${(await folderSementara()).path}/foto-kegiatan');

  /// Dipindah ke foldernya sendiri, supaya tidak ikut terbuang saat absen dibuka di tab lain.
  Future<List<File>> simpanKegiatan(List<File> foto) async {
    if (foto.isEmpty) return const [];
    final folder = await (await _folderKegiatan()).create();
    final awal = DateTime.now().microsecondsSinceEpoch;
    return [
      for (final (i, f) in foto.indexed)
        await f.rename('${folder.path}/${awal + i}.jpg'),
    ];
  }

  Future<void> buangKegiatan() async {
    try {
      final folder = await _folderKegiatan();
      if (folder.existsSync()) await folder.delete(recursive: true);
    } on Exception catch (_) {
      // Dibuang lagi saat app dibuka dan saat keluar.
    }
  }

  /// Foto yang diambil sesaat sebelum app dimatikan Android, atau null.
  /// Diperiksa saat app dibuka dan saat tampil lagi, karena hasil kamera bisa tertahan di balik layar aplikasi lain.
  /// [tanpaFoto] menentukan alur yang tetap dilanjutkan walau fotonya ternyata tidak jadi diambil.
  Future<FotoTertinggal?> tertinggal({
    bool Function(String untuk)? tanpaFoto,
  }) async {
    // image_picker menyimpan hasilnya sesaat setelah app tampil.
    for (var ke = 0; ke < 3; ke++) {
      if (ke > 0) await Future<void>.delayed(jedaPeriksa);
      final untuk = await _penyimpanan.baca(KunciSimpan.fotoDitunggu);
      if (untuk == null) return null;
      final sisa = await _pemilih.retrieveLostData();
      // Yang disebut bisa foto lama yang sudah dibuang saat akun sebelumnya keluar.
      final foto = [
        for (final f in sisa.files ?? [?sisa.file])
          if (File(f.path).existsSync()) File(f.path),
      ];
      if (foto.isNotEmpty) {
        await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
        await buang(kecuali: foto);
        return (untuk: untuk, foto: foto);
      }
    }
    final untuk = await _penyimpanan.baca(KunciSimpan.fotoDitunggu);
    if (untuk != null && (tanpaFoto?.call(untuk) ?? false)) {
      await _penyimpanan.hapus(KunciSimpan.fotoDitunggu);
      await buang();
      return (untuk: untuk, foto: const <File>[]);
    }
    return null;
  }

  /// Membuang foto dari alur yang tidak sempat ditutup, kecuali hasil kameranya masih ditunggu.
  Future<void> bersihkanSisa() async {
    if (await _penyimpanan.baca(KunciSimpan.fotoDitunggu) == null) {
      await buang();
      await buangKegiatan();
    }
  }

  static final _hasilPemilih = RegExp(r'^(scaled_|[0-9a-f]{8}-[0-9a-f]{4}-)');

  /// image_picker menaruh hasil dan file antaranya di folder sementara app, dan tidak menghapusnya.
  Future<List<FileSystemEntity>> _berkasPemilih() async => [
    await for (final isi in (await folderSementara()).list())
      if (_hasilPemilih.hasMatch(
        isi.uri.pathSegments.lastWhere((s) => s.isNotEmpty),
      ))
        isi,
  ];

  Future<void> buang({List<File> kecuali = const []}) async {
    try {
      for (final isi in await _berkasPemilih()) {
        if (!kecuali.any((f) => f.path.startsWith(isi.path))) {
          await isi.delete(recursive: true);
        }
      }
    } on Exception catch (_) {
      // Sisa foto dibuang lagi di absen berikutnya dan saat keluar.
    }
  }
}
