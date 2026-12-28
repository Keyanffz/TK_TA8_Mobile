import 'package:app/domain/models/data_anak.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  List<String> kontak(
    List<Map<String, dynamic>> wali, {
    Map<String, dynamic>? orangTua,
  }) => [
    for (final k in DataAnak.fromJson(
      dataAnakContoh(
        wali: wali,
        orangTua: orangTua ?? {'ayah': null, 'ibu': null, 'wali': null},
      ),
    ).kontak)
      '${k.hubungan.label} ${k.nama} ${k.noHp}',
  ];

  test('kontak utama disebut dulu', () {
    expect(
      kontak([
        waliContoh(nama: 'Budi', hubungan: 'ayah', noHp: '081', utama: false),
        waliContoh(),
      ]),
      ['Ibu Sri Wahyuni 081200000002', 'Ayah Budi 081'],
    );
  });

  test('nomor yang sama di formulir orang tua tidak diulang', () {
    expect(
      kontak(
        [waliContoh()],
        orangTua: {
          'ayah': {'nama': 'Budi', 'no_hp': '081200000001'},
          'ibu': {'nama': 'Sri W.', 'no_hp': '+62 812-0000-0002'},
          'wali': null,
        },
      ),
      ['Ibu Sri Wahyuni 081200000002', 'Ayah Budi 081200000001'],
    );
  });

  test('tanpa wali, atau wali tanpa nomor, tidak punya kontak', () {
    expect(kontak([]), isEmpty);
    expect(kontak([waliContoh(noHp: null), waliContoh(noHp: ' ')]), isEmpty);
  });
}
