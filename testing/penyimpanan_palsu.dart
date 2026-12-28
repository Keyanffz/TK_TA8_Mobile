import 'package:app/data/services/penyimpanan.dart';

class PenyimpananPalsu implements Penyimpanan {
  PenyimpananPalsu([Map<KunciSimpan, String>? isi]) : isi = {...?isi};

  final Map<KunciSimpan, String> isi;

  @override
  Future<String?> baca(KunciSimpan kunci) async => isi[kunci];

  @override
  Future<void> tulis(KunciSimpan kunci, String nilai) async =>
      isi[kunci] = nilai;

  @override
  Future<void> hapus(KunciSimpan kunci) async => isi.remove(kunci);

  @override
  Future<void> kosongkan() async => isi.clear();
}
