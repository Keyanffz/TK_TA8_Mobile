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
  static const kabar = '/kabar';
  static const semuaPengumuman = '/kabar?bagian=pengumuman';
  static const semuaAgenda = '/kabar?bagian=agenda';
  static const semuaKegiatan = '/kabar?bagian=kegiatan';
  static const notifikasi = '/kabar/notifikasi';
  static const akun = '/akun';
  static const profil = '/akun/profil';
  static const password = '/akun/password';
  static const versi = '/akun/versi';
  static const tambahAnak = '/akun/tambah-anak';

  static String detailTagihan(int id) => '/tagihan/$id';
  static String detailKegiatan(int id) => '/kabar/kegiatan/$id';
  static String detailPengumuman(int id) => '/kabar/pengumuman/$id';
  static String dataAnak(int id) => '/akun/anak/$id';

  static const _sebelumBeranda = {
    pembuka,
    masuk,
    gantiPassword,
    lengkapiProfil,
  };
}

/// Halaman app untuk path web di notifikasi, atau null kalau halamannya hanya ada di web.
String? ruteDariWeb(String path) {
  final cocok = RegExp(r'^/dashboard/([a-z-]+)(?:/(\d+))?/?$')
      .firstMatch(path.split('?').first);
  final id = int.tryParse(cocok?[2] ?? '');
  return switch ((cocok?[1], id)) {
    ('tagihan', null) => Rute.tagihan,
    ('tagihan', final id?) => Rute.detailTagihan(id),
    ('pembayaran', _) => Rute.riwayatPembayaran,
    ('pengumuman', null) => Rute.semuaPengumuman,
    ('pengumuman', final id?) => Rute.detailPengumuman(id),
    ('kegiatan', null) => Rute.semuaKegiatan,
    ('kegiatan', final id?) => Rute.detailKegiatan(id),
    ('agenda', _) => Rute.semuaAgenda,
    ('anak', null) => Rute.akun,
    ('anak', final id?) => Rute.dataAnak(id),
    ('profil', _) => Rute.akun,
    _ => null,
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
