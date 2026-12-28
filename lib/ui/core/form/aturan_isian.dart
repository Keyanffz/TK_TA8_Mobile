/// Aturan yang sama dengan backend, supaya salah isi ketahuan sebelum dikirim.
abstract final class AturanIsian {
  static String rapikanNis(String nilai) =>
      nilai.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  static String? Function(String?) wajib(String nama, {int? maksimal}) =>
      (nilai) {
        final isi = nilai?.trim() ?? '';
        if (isi.isEmpty) return '$nama wajib diisi.';
        return maksimal == null ? null : paling(nama, maksimal)(nilai);
      };

  static String? Function(String?) paling(String nama, int maksimal) =>
      (nilai) => (nilai?.trim().length ?? 0) > maksimal
      ? '$nama maksimal $maksimal karakter.'
      : null;

  static String? passwordBaru(String? nilai) {
    final isi = nilai ?? '';
    if (isi.length < 8) return 'Password minimal 8 karakter.';
    if (!isi.contains(RegExp('[A-Za-z]'))) {
      return 'Password harus berisi huruf.';
    }
    if (!isi.contains(RegExp('[0-9]'))) return 'Password harus berisi angka.';
    return null;
  }

  static String? nomorHp(String? nilai) =>
      RegExp(r'^08\d{8,13}$').hasMatch(nilai?.trim() ?? '')
      ? null
      : 'Nomor HP diawali 08 dan berisi 10 sampai 15 angka.';

  static String? nik(String? nilai) =>
      RegExp(r'^\d{16}$').hasMatch(nilai?.trim() ?? '')
      ? null
      : 'NIK berisi 16 angka sesuai Kartu Keluarga.';

  /// Angka dengan koma atau titik, misalnya "1,5".
  static String? Function(String?) antara(num terkecil, num terbesar) =>
      (nilai) {
        final angka = num.tryParse((nilai ?? '').trim().replaceAll(',', '.'));
        return angka != null && angka >= terkecil && angka <= terbesar
            ? null
            : 'Isi angka $terkecil sampai $terbesar.';
      };

  static String? nikOpsional(String? nilai) =>
      RegExp(r'^(\d{16})?$').hasMatch(nilai?.trim() ?? '')
      ? null
      : 'NIK berisi 16 angka sesuai KTP. Boleh dikosongkan.';
}
