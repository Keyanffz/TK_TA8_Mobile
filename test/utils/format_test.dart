import 'package:app/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rupiah memakai titik tiap tiga angka', () {
    expect(formatRupiah(0), 'Rp\u00A00');
    expect(formatRupiah(500), 'Rp\u00A0500');
    expect(formatRupiah(150000), 'Rp\u00A0150.000');
    expect(formatRupiah(12500000), 'Rp\u00A012.500.000');
    expect(formatRupiah(-25000), '-Rp\u00A025.000');
  });

  test('tanggal dan rentang', () {
    final a = DateTime(2026, 12, 21);
    expect(formatTanggal(a), '21 Desember 2026');
    expect(formatRentang(a, a), '21 Desember 2026');
    expect(
      formatRentang(a, DateTime(2026, 12, 23)),
      '21 sampai 23 Desember 2026',
    );
    expect(
      formatRentang(a, DateTime(2027, 1, 2)),
      '21 Desember 2026 sampai 2 Januari 2027',
    );
  });

  test('waktu backend dibaca dalam WIB', () {
    expect(waktuSekolah('2026-09-02T00:30:00+07:00').day, 2);
    expect(waktuSekolah('2026-09-01T17:30:00Z').day, 2);
  });

  test('hari dan singkatan untuk petak tanggal', () {
    final natal = DateTime(2026, 12, 25);
    expect(formatHari(natal), 'Jumat');
    expect(singkatHari(natal), 'Jum');
    expect(singkatBulan(natal), 'Des');
    expect(formatHari(DateTime(2026, 12, 27)), 'Minggu');
  });

  test('waktu notifikasi', () {
    final kini = DateTime.utc(2026, 12, 25, 6, 5);
    expect(
      formatWaktu(DateTime.utc(2026, 12, 25, 0, 7), kini),
      'Hari ini, 00.07',
    );
    expect(
      formatWaktu(DateTime.utc(2026, 12, 24, 23, 59), kini),
      'Kemarin, 23.59',
    );
    expect(
      formatWaktu(DateTime.utc(2026, 12, 23, 9), kini),
      '23 Desember 2026',
    );
  });

  test('ukuran berkas', () {
    expect(formatUkuran(500), '1 KB');
    expect(formatUkuran(245000), '240 KB');
    expect(formatUkuran(2411724), '2,3 MB');
  });

  for (final (nomor, hasil) in [
    ('081234567890', '6281234567890'),
    ('+62 812-3456-7890', '6281234567890'),
    ('6281234567890', '6281234567890'),
    ('+62 0812 3456 7890', '6281234567890'),
    ('0062 81234567890', '6281234567890'),
    ('81234567890', '6281234567890'),
    ('0811234567', '62811234567'),
    ('0243512345', null),
    ('0812', null),
    ('', null),
  ]) {
    test('nomor WhatsApp untuk "$nomor"', () {
      expect(nomorWhatsApp(nomor), hasil);
    });
  }
}
