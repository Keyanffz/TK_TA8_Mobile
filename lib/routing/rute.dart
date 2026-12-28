import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/absensi.dart' show ModeAbsen;
import '../domain/models/absensi_guru.dart' show TindakanAbsen;
import '../domain/models/formulir_anak.dart' show BagianFormulir;
import '../ui/sesi/sesi_view_model.dart';
import '../utils/format.dart';

/// Bagian tab Kelas, dengan nama yang sama di alamatnya.
enum BagianKelas { absensi, murid, rekap }

abstract final class Rute {
  static const pembuka = '/pembuka';
  static const masuk = '/masuk';
  static const gantiPassword = '/ganti-password';
  static const lengkapiProfil = '/lengkapi-profil';
  static const beranda = '/';
  static const riwayatAbsensi = '/akun/riwayat-absensi';
  static const tagihan = '/tagihan';
  static const riwayatPembayaran = '/tagihan/riwayat';
  static const kabar = '/kabar';
  static const semuaPengumuman = '/kabar?bagian=pengumuman';
  static const semuaAgenda = '/kabar?bagian=agenda';
  static const semuaKegiatan = '/kabar?bagian=kegiatan';
  static const tambahKegiatan = '/kabar/kegiatan/tambah';
  static const notifikasi = '/kabar/notifikasi';
  static const kelas = '/kelas';
  static const guru = '/guru';
  static const akun = '/akun';
  static const profil = '/akun/profil';
  static const password = '/akun/password';
  static const versi = '/akun/versi';
  static const tambahAnak = '/akun/tambah-anak';

  static String absen(ModeAbsen mode, [int? idSusulan]) =>
      ['/absen/${mode.path}', ?idSusulan].join('/');
  static String detailTagihan(int id) => '/tagihan/$id';
  static String detailKegiatan(int id) => '/kabar/kegiatan/$id';
  static String ubahKegiatan(int id) => '/kabar/kegiatan/$id/ubah';

  /// [bulan] berbentuk "2026-11", sama dengan di notifikasi. Null untuk bulan ini.
  static String riwayatAbsensiBulan(String? bulan) =>
      bulan == null ? riwayatAbsensi : '$riwayatAbsensi?bulan=$bulan';

  static String detailPengumuman(int id) => '/kabar/pengumuman/$id';

  /// Tab Kelas di satu kelas. Bagiannya selalu disebut, supaya tautan dari Beranda tidak membuka bagian yang terakhir.
  static String kelasDiampu(
    int id, [
    BagianKelas bagian = BagianKelas.absensi,
  ]) => '/kelas?id=$id&bagian=${bagian.name}';

  static String muridKelas(int id) => '/kelas/murid/$id';
  static String dataAnak(int id) => '/akun/anak/$id';

  /// Semua bagian yang belum lengkap, atau satu [bagian] saja.
  static String lengkapiAnak(int id, [BagianFormulir? bagian]) =>
      '/akun/anak/$id/lengkapi${bagian == null ? '' : '?bagian=${bagian.name}'}';

  /// Tab Guru. Tanpa [tanggal] daftarnya mengikuti hari ini.
  static String absensiGuru({DateTime? tanggal, bool rekap = false}) =>
      _guru(guru, tanggal, rekap: rekap);

  /// Absensi satu orang di satu tanggal, atau [tindakan] untuknya. Tanggalnya selalu tertulis, supaya koreksi yang
  /// terbuka sampai lewat tengah malam tidak pindah hari.
  static String absensiSeorang(
    int id,
    DateTime tanggal, [
    TindakanAbsen? tindakan,
  ]) => _guru(
    ['$guru/${tanggalApi(tanggal)}/$id', ?tindakan?.path].join('/'),
    tanggal,
  );

  static String _guru(String path, DateTime? tanggal, {bool rekap = false}) {
    final query = {
      if (rekap) 'bagian': 'rekap',
      if (tanggal != null && tanggal != hariIniDiSekolah())
        'tanggal': tanggalApi(tanggal),
    };
    return Uri(
      path: path,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  static const _sebelumBeranda = {
    pembuka,
    masuk,
    gantiPassword,
    lengkapiProfil,
  };

  static bool _hanyaStaf(String lokasi) =>
      lokasi.startsWith('/absen/') ||
      lokasi == riwayatAbsensi ||
      lokasi == tambahKegiatan ||
      (lokasi.startsWith('$kabar/') && lokasi.endsWith('/ubah'));

  static bool _hanyaGuru(String lokasi) => lokasi.startsWith(kelas);

  static bool _hanyaKepalaSekolah(String lokasi) => lokasi.startsWith(guru);

  static bool _hanyaWali(String lokasi) =>
      lokasi.startsWith(tagihan) ||
      (lokasi.startsWith('$akun/') &&
          lokasi != versi &&
          lokasi != riwayatAbsensi);
}

/// Halaman app untuk path web di notifikasi, atau null kalau halamannya hanya ada di web.
String? ruteDariWeb(String path) {
  final alamat = Uri.tryParse(path);
  if (alamat == null || alamat.hasScheme || alamat.hasAuthority) return null;
  if (alamat.path == '/mudarris/absensi/riwayat') {
    final bulan = alamat.queryParameters['bulan'] ?? '';
    return Rute.riwayatAbsensiBulan(
      RegExp(r'^\d{4}-\d{2}$').hasMatch(bulan) ? bulan : null,
    );
  }
  final cocok = RegExp(r'^/(dashboard|mudarris)/([a-z-]+)(?:/(\d+))?/?$')
      .firstMatch(alamat.path);
  final id = int.tryParse(cocok?[3] ?? '');
  return switch ((cocok?[2], id)) {
    ('pengumuman', null) => Rute.semuaPengumuman,
    ('pengumuman', final id?) => Rute.detailPengumuman(id),
    ('kegiatan', null) => Rute.semuaKegiatan,
    ('kegiatan', final id?) => Rute.detailKegiatan(id),
    ('agenda', _) => Rute.semuaAgenda,
    ('absensi', null) when cocok?[1] == 'mudarris' => Rute.beranda,
    ('kelas', null) when cocok?[1] == 'mudarris' => Rute.kelas,
    ('kelas', final id?) when cocok?[1] == 'mudarris' => Rute.kelasDiampu(id),
    ('guru', null) when cocok?[1] == 'mudarris' => Rute.guru,
    // Halaman guru dan Kepala Sekolah yang lain hanya ada di web. Data murid ada di app, tetapi hanya untuk guru,
    // sedangkan notifikasinya untuk Kepala Sekolah.
    _ when cocok?[1] == 'mudarris' => null,
    ('tagihan', null) => Rute.tagihan,
    ('tagihan', final id?) => Rute.detailTagihan(id),
    ('pembayaran', _) => Rute.riwayatPembayaran,
    ('anak', null) => Rute.akun,
    ('anak', final id?) => Rute.dataAnak(id),
    ('profil', _) => Rute.akun,
    _ => null,
  };
}

/// Halaman yang boleh dibuka untuk keadaan sesi sekarang, atau null kalau [lokasi] sudah benar.
/// Urutan wajib wali: masuk, ganti password awal, lengkapi profil, baru halaman lain. Guru dan Kepala Sekolah langsung ke beranda.
String? arahkan(AsyncValue<Sesi> sesi, String lokasi) {
  final tujuan = switch (sesi.value) {
    null => Rute.pembuka,
    BelumMasuk() => Rute.masuk,
    StafMasuk(:final staf) =>
      Rute._sebelumBeranda.contains(lokasi) ||
              Rute._hanyaWali(lokasi) ||
              (staf.kepalaSekolah
                  ? Rute._hanyaGuru(lokasi)
                  : Rute._hanyaKepalaSekolah(lokasi))
          ? Rute.beranda
          : lokasi,
    WaliMasuk(:final pengguna) when pengguna.wajibGantiPassword =>
      Rute.gantiPassword,
    WaliMasuk(:final pengguna) when !pengguna.profilLengkap =>
      Rute.lengkapiProfil,
    WaliMasuk() =>
      Rute._sebelumBeranda.contains(lokasi) ||
              Rute._hanyaStaf(lokasi) ||
              Rute._hanyaGuru(lokasi) ||
              Rute._hanyaKepalaSekolah(lokasi)
          ? Rute.beranda
          : lokasi,
  };
  return tujuan == lokasi ? null : tujuan;
}
