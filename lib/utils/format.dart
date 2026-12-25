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

/// "Des" dan "Jum", untuk petak tanggal.
String singkatBulan(DateTime t) => _bulan[t.month - 1].substring(0, 3);
String singkatHari(DateTime t) => formatHari(t).substring(0, 3);

/// "26 September 2026", "21 sampai 23 Desember 2026", atau dua tanggal lengkap kalau beda bulan.
String formatRentang(DateTime mulai, DateTime selesai) {
  if (mulai == selesai) return formatTanggal(mulai);
  final sebulan = mulai.year == selesai.year && mulai.month == selesai.month;
  return '${sebulan ? mulai.day : formatTanggal(mulai)} sampai ${formatTanggal(selesai)}';
}

/// Waktu dari backend dalam jam sekolah (WIB), apa pun zona waktu HP-nya.
DateTime waktuSekolah(String iso) =>
    DateTime.parse(iso).toUtc().add(const Duration(hours: 7));
