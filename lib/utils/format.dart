const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// 150000 menjadi "Rp 150.000", dengan spasi yang tidak bisa terpotong baris.
String formatRupiah(int nilai) {
  final angka = nilai.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return '${nilai < 0 ? '-' : ''}Rp\u00A0$angka';
}

/// "26 September 2026".
String formatTanggal(DateTime t) => '${t.day} ${formatBulan(t)}';

/// "September 2026".
String formatBulan(DateTime t) => '${_bulan[t.month - 1]} ${t.year}';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

String formatHari(DateTime t) => _hari[t.weekday - 1];

/// "Senin, 28 Desember 2026".
String formatHariTanggal(DateTime t) => '${formatHari(t)}, ${formatTanggal(t)}';

/// "Des" dan "Jum", untuk petak tanggal.
String singkatBulan(DateTime t) => _bulan[t.month - 1].substring(0, 3);
String singkatHari(DateTime t) => formatHari(t).substring(0, 3);

/// "26 September 2026", "21 sampai 23 Desember 2026", atau dua tanggal lengkap kalau beda bulan.
String formatRentang(DateTime mulai, DateTime selesai) {
  if (mulai == selesai) return formatTanggal(mulai);
  final sebulan = mulai.year == selesai.year && mulai.month == selesai.month;
  return '${sebulan ? mulai.day : formatTanggal(mulai)} sampai ${formatTanggal(selesai)}';
}

/// "06.58".
String formatJam(DateTime t) =>
    '${'${t.hour}'.padLeft(2, '0')}.${'${t.minute}'.padLeft(2, '0')}';

/// "Hari ini, 19.07", "Kemarin, 19.07", atau "23 Desember 2026".
String formatWaktu(DateTime t, DateTime sekarang) {
  DateTime tanggal(DateTime w) => DateTime.utc(w.year, w.month, w.day);
  final jam = formatJam(t);
  return switch (tanggal(sekarang).difference(tanggal(t)).inDays) {
    0 => 'Hari ini, $jam',
    1 => 'Kemarin, $jam',
    _ => formatTanggal(t),
  };
}

/// 2411724 menjadi "2,3 MB".
String formatUkuran(int byte) {
  if (byte < 1024 * 1024) return '${(byte / 1024).ceil()} KB';
  return '${(byte / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
}

DateTime sekarangDiSekolah() =>
    DateTime.now().toUtc().add(const Duration(hours: 7));

/// "2026-12-28", bentuk tanggal di API dan di alamat halaman.
String tanggalApi(DateTime t) => t.toIso8601String().substring(0, 10);

/// Tanggal hari ini di sekolah, tanpa jam.
DateTime hariIniDiSekolah() {
  final kini = sekarangDiSekolah();
  return DateTime(kini.year, kini.month, kini.day);
}

/// Waktu dari backend dalam jam sekolah (WIB), apa pun zona waktu HP-nya.
DateTime waktuSekolah(String iso) =>
    DateTime.parse(iso).toUtc().add(const Duration(hours: 7));

/// "081234567890", "+62 812-3456-7890", dan "812 3456 7890" menjadi "6281234567890", bentuk yang diminta WhatsApp.
/// Null kalau bukan nomor HP Indonesia, misalnya telepon rumah.
String? nomorWhatsApp(String nomor) {
  final angka = nomor.replaceAll(RegExp(r'\D'), '');
  final hp = RegExp(r'^(?:(?:00)?62)?0?(8\d{8,13})$').firstMatch(angka)?[1];
  return hp == null ? null : '62$hp';
}
