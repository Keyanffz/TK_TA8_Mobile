import 'package:app/ui/core/form/aturan_isian.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NIS dirapikan seperti di backend', () {
    expect(AturanIsian.rapikanNis(' ta 2026\t0001 '), 'TA20260001');
  });

  test('password baru minimal 8 karakter, berisi huruf dan angka', () {
    expect(AturanIsian.passwordBaru('abc1234'), contains('8 karakter'));
    expect(AturanIsian.passwordBaru('12345678'), contains('huruf'));
    expect(AturanIsian.passwordBaru('abcdefgh'), contains('angka'));
    expect(AturanIsian.passwordBaru('abcd1234'), isNull);
  });

  test('nomor HP diawali 08, 10 sampai 15 angka', () {
    expect(AturanIsian.nomorHp('0812345678'), isNull);
    expect(AturanIsian.nomorHp('081234567890123'), isNull);
    expect(AturanIsian.nomorHp('081234567'), isNotNull);
    expect(AturanIsian.nomorHp('0812345678901234'), isNotNull);
    expect(AturanIsian.nomorHp('+6281234567890'), isNotNull);
  });

  test('NIK boleh kosong, kalau diisi harus 16 angka', () {
    expect(AturanIsian.nikOpsional(''), isNull);
    expect(AturanIsian.nikOpsional('3374000000000001'), isNull);
    expect(AturanIsian.nikOpsional('337480432816204'), isNotNull);
  });

  test('NIK anak harus 16 angka', () {
    expect(AturanIsian.nik('3374000000000001'), isNull);
    expect(AturanIsian.nik('337400000000001'), contains('Kartu Keluarga'));
    expect(AturanIsian.nik('33740000000000011'), isNotNull);
  });

  test('angka dalam rentang, dengan koma atau titik', () {
    final periksa = AturanIsian.antara(30, 200);
    for (final benar in ['30', '105,5', '105.5', '200']) {
      expect(periksa(benar), isNull, reason: benar);
    }
    for (final salah in ['29,9', '200,1', '', ',', '-40']) {
      expect(periksa(salah), 'Isi angka 30 sampai 200.', reason: salah);
    }
  });

  test('isian wajib menolak spasi dan yang terlalu panjang', () {
    final periksa = AturanIsian.wajib('Nama', maksimal: 5);
    expect(periksa('   '), 'Nama wajib diisi.');
    expect(periksa('abcdef'), 'Nama maksimal 5 karakter.');
    expect(periksa(' abcde '), isNull);
  });
}
