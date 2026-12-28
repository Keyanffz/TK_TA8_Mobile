import 'dart:convert';
import 'dart:io';

import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/lokasi_hp.dart';
import 'package:app/domain/models/absensi.dart';

/// Sekitar 11 m dari titik sekolah di `absensiHariIniContoh`.
const posisiDiSekolah = (latitude: -6.9902, longitude: 110.4229, akurasi: 12.0);

/// GPS tiruan. [penghalang] diganti di tengah test untuk meniru Pengaturan HP yang diubah.
class LokasiPalsu implements LokasiHp {
  LokasiPalsu({this.penghalang, this.posisi = posisiDiSekolah});

  HalanganLokasi? penghalang;

  /// Null meniru HP yang tidak menangkap sinyal.
  Posisi? posisi;
  final List<bool> diperiksa = [];
  final List<HalanganLokasi> pengaturanDibuka = [];

  @override
  Duration get batasTunggu => Duration.zero;

  @override
  Future<HalanganLokasi?> halangan({required bool minta}) async {
    diperiksa.add(minta);
    return penghalang;
  }

  @override
  Future<Posisi?> cari({required bool Function(Posisi) cukup}) async => posisi;

  @override
  Future<void> bukaPengaturan(HalanganLokasi halangan) async =>
      pengaturanDibuka.add(halangan);
}

/// PNG 1x1, supaya ada berkas sungguhan yang bisa dikirim.
final _piksel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class KameraPalsu implements KameraHp {
  KameraPalsu({this.batal = false, this.sisa, this.galat});

  /// Pengguna menutup kamera tanpa mengambil foto.
  bool batal;
  Exception? galat;

  /// Foto dari sebelum app dimatikan Android.
  ({String untuk, File foto})? sisa;

  final List<({String untuk, bool galeri})> dibuka = [];
  int dibuang = 0;

  static File berkas() =>
      File('${Directory.systemTemp.path}/uji-swafoto.png')
        ..writeAsBytesSync(_piksel);

  @override
  Future<Directory> Function() get folderSementara =>
      () async => Directory.systemTemp;

  @override
  Future<File?> ambil({required String untuk, bool galeri = false}) async {
    dibuka.add((untuk: untuk, galeri: galeri));
    if (galat case final galat?) throw galat;
    return batal ? null : berkas();
  }

  @override
  Duration get jedaPeriksa => Duration.zero;

  @override
  Future<({String untuk, File foto})?> tertinggal() async {
    final hasil = sisa;
    sisa = null;
    return hasil;
  }

  @override
  Future<void> bersihkanSisa() async {}

  @override
  Future<void> buang({File? kecuali}) async => dibuang++;
}
