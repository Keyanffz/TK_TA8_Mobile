import 'package:app/domain/models/pengguna.dart';
import 'package:app/routing/rute.dart';
import 'package:app/ui/sesi/sesi_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

AsyncValue<Sesi> masuk({bool wajibGanti = false, bool lengkap = true}) =>
    AsyncData(
      WaliMasuk(
        Pengguna.fromJson(
          userContoh(wajibGantiPassword: wajibGanti, profilLengkap: lengkap),
        ),
      ),
    );

void main() {
  const belumMasuk = AsyncData<Sesi>(BelumMasuk());
  const guruMasuk = AsyncData<Sesi>(
    StafMasuk(
      Staf(nama: 'Sari', email: 'sari@gmail.com', kepalaSekolah: false),
    ),
  );

  const kepalaSekolahMasuk = AsyncData<Sesi>(
    StafMasuk(Staf(nama: 'Siti', email: 'siti@gmail.com', kepalaSekolah: true)),
  );

  for (final (nama, sesi, lokasi, tujuan) in [
    ('sesi masih dimuat', const AsyncLoading<Sesi>(), '/', Rute.pembuka),
    ('belum masuk', belumMasuk, '/', Rute.masuk),
    ('belum masuk, sudah di halamannya', belumMasuk, Rute.masuk, null),
    (
      'password awal didahulukan dari profil',
      masuk(wajibGanti: true, lengkap: false),
      '/',
      Rute.gantiPassword,
    ),
    ('profil belum lengkap', masuk(lengkap: false), '/', Rute.lengkapiProfil),
    ('selesai masuk', masuk(), Rute.masuk, Rute.beranda),
    ('profil sudah lengkap', masuk(), Rute.lengkapiProfil, Rute.beranda),
    (
      'belum masuk, membuka halaman dalam',
      belumMasuk,
      '/tagihan/12',
      Rute.masuk,
    ),
    ('wali membuka absen guru', masuk(), '/absen/masuk', Rute.beranda),
    ('guru membuka absen', guruMasuk, '/absen/masuk', null),
    ('halaman biasa dibiarkan', masuk(), '/tagihan/12', null),
    ('guru selesai masuk', guruMasuk, Rute.masuk, Rute.beranda),
    ('guru membuka tagihan', guruMasuk, '/tagihan/12', Rute.beranda),
    ('guru membuka profil wali', guruMasuk, Rute.profil, Rute.beranda),
    ('guru membuka versi aplikasi', guruMasuk, Rute.versi, null),
    ('guru membuka kelas', guruMasuk, Rute.kelas, null),
    ('guru membuka data murid', guruMasuk, '/kelas/murid/5', null),
    ('wali membuka kelas', masuk(), Rute.kelas, Rute.beranda),
    ('wali membuka data murid', masuk(), '/kelas/murid/5', Rute.beranda),
    (
      'Kepala Sekolah membuka kelas',
      kepalaSekolahMasuk,
      Rute.kelas,
      Rute.beranda,
    ),
    ('guru membuka pengumuman', guruMasuk, '/kabar/pengumuman/7', null),
  ]) {
    test(nama, () => expect(arahkan(sesi, lokasi), tujuan));
  }

  test('galat saat memuat sesi tetap di halaman pembuka', () {
    final galat = AsyncError<Sesi>('putus', StackTrace.empty);
    expect(arahkan(galat, Rute.pembuka), isNull);
  });

  for (final (web, app) in [
    ('/dashboard/tagihan/12', '/tagihan/12'),
    ('/dashboard/pembayaran', '/tagihan/riwayat'),
    ('/dashboard/pengumuman/7', '/kabar/pengumuman/7'),
    ('/dashboard/kegiatan/5', '/kabar/kegiatan/5'),
    ('/dashboard/agenda?bulan=2026-12', '/kabar?bagian=agenda'),
    ('/dashboard/anak', '/akun'),
    ('/dashboard/profil', '/akun'),
    ('/dashboard/ppdb/3', null),
    ('/dashboard', null),
    ('/mudarris/tagihan/12', null),
    ('/mudarris/pengumuman/7', '/kabar/pengumuman/7'),
    ('/mudarris/agenda', '/kabar?bagian=agenda'),
    ('/mudarris/absensi', '/'),
    ('/mudarris/absensi/riwayat?bulan=2026-12', '/absen/riwayat'),
    ('/dashboard/absensi', null),
    ('https://jahat.test/dashboard/tagihan/1', null),
  ]) {
    test('notifikasi $web membuka $app', () => expect(ruteDariWeb(web), app));
  }
}
