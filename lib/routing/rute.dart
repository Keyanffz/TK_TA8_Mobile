import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/sesi/sesi_view_model.dart';

abstract final class Rute {
  static const pembuka = '/pembuka';
  static const masuk = '/masuk';
  static const gantiPassword = '/ganti-password';
  static const lengkapiProfil = '/lengkapi-profil';
  static const beranda = '/';
  static const tagihan = '/tagihan';
  static const riwayatPembayaran = '/tagihan/riwayat';
  static const akun = '/akun';

  static String detailTagihan(int id) => '/tagihan/$id';

  static const _sebelumBeranda = {
    pembuka,
    masuk,
    gantiPassword,
    lengkapiProfil,
  };
}

/// Halaman yang boleh dibuka untuk keadaan sesi sekarang, atau null kalau [lokasi] sudah benar.
/// Urutan wajib wali: masuk, ganti password awal, lengkapi profil, baru halaman lain.
String? arahkan(AsyncValue<Sesi> sesi, String lokasi) {
  final tujuan = switch (sesi.value) {
    null => Rute.pembuka,
    BelumMasuk() => Rute.masuk,
    SudahMasuk(:final pengguna) when pengguna.wajibGantiPassword =>
      Rute.gantiPassword,
    SudahMasuk(:final pengguna) when !pengguna.profilLengkap =>
      Rute.lengkapiProfil,
    SudahMasuk() =>
      Rute._sebelumBeranda.contains(lokasi) ? Rute.beranda : lokasi,
  };
  return tujuan == lokasi ? null : tujuan;
}
