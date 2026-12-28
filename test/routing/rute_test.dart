import 'package:app/domain/models/absensi_guru.dart';
import 'package:app/domain/models/pengguna.dart';
import 'package:app/domain/models/formulir_anak.dart';
import 'package:app/routing/rute.dart';
import 'package:app/ui/sesi/sesi_view_model.dart';
import 'package:app/utils/format.dart';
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
      Staf(id: 3, nama: 'Sari', email: 'sari@gmail.com', kepalaSekolah: false),
    ),
  );

  const kepalaSekolahMasuk = AsyncData<Sesi>(
    StafMasuk(
      Staf(id: 1, nama: 'Siti', email: 'siti@gmail.com', kepalaSekolah: true),
    ),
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
    ('guru membuka riwayatnya', guruMasuk, Rute.riwayatAbsensi, null),
    ('wali membuka riwayat guru', masuk(), Rute.riwayatAbsensi, Rute.beranda),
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
    ('Kepala Sekolah membuka tab Guru', kepalaSekolahMasuk, Rute.guru, null),
    (
      'Kepala Sekolah mengoreksi absensi',
      kepalaSekolahMasuk,
      '/guru/2026-12-28/3/koreksi',
      null,
    ),
    ('guru membuka tab Guru', guruMasuk, Rute.guru, Rute.beranda),
    (
      'guru membuka absensi orang lain',
      guruMasuk,
      '/guru/2026-12-28/3',
      Rute.beranda,
    ),
    ('wali membuka tab Guru', masuk(), Rute.guru, Rute.beranda),
    (
      'wali membuka absensi guru',
      masuk(),
      '/guru/2026-12-28/3/susulan',
      Rute.beranda,
    ),
    ('guru membuka pengumuman', guruMasuk, '/kabar/pengumuman/7', null),
    ('guru menambah kegiatan', guruMasuk, Rute.tambahKegiatan, null),
    ('wali menambah kegiatan', masuk(), Rute.tambahKegiatan, Rute.beranda),
    ('wali membuka kegiatan', masuk(), Rute.detailKegiatan(5), null),
    ('wali mengubah kegiatan', masuk(), Rute.ubahKegiatan(5), Rute.beranda),
    ('wali melengkapi data anak', masuk(), '/akun/anak/1/lengkapi', null),
    (
      'guru membuka formulir data anak',
      guruMasuk,
      '/akun/anak/1/lengkapi',
      Rute.beranda,
    ),
  ]) {
    test(nama, () => expect(arahkan(sesi, lokasi), tujuan));
  }

  test('galat saat memuat sesi tetap di halaman pembuka', () {
    final galat = AsyncError<Sesi>('putus', StackTrace.empty);
    expect(arahkan(galat, Rute.pembuka), isNull);
  });

  test('alamat formulir data anak, semua bagian atau satu saja', () {
    expect(Rute.lengkapiAnak(5), '/akun/anak/5/lengkapi');
    expect(
      Rute.lengkapiAnak(5, BagianFormulir.kesehatan),
      '/akun/anak/5/lengkapi?bagian=kesehatan',
    );
  });

  test('alamat tab Guru menyebut tanggal yang bukan hari ini', () {
    final hariIni = hariIniDiSekolah();
    final lama = DateTime(2026, 1, 5);
    expect(Rute.absensiGuru(), '/guru');
    expect(Rute.absensiGuru(tanggal: hariIni), '/guru');
    expect(
      Rute.absensiGuru(tanggal: lama, rekap: true),
      '/guru?bagian=rekap&tanggal=2026-01-05',
    );
    expect(Rute.absensiSeorang(3, hariIni), '/guru/${tanggalApi(hariIni)}/3');
    expect(
      Rute.absensiSeorang(3, lama, TindakanAbsen.koreksi),
      '/guru/2026-01-05/3/koreksi?tanggal=2026-01-05',
    );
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
    ('/mudarris/absensi/riwayat', Rute.riwayatAbsensi),
    (
      '/mudarris/absensi/riwayat?bulan=2026-11',
      '${Rute.riwayatAbsensi}?bulan=2026-11',
    ),
    ('/mudarris/absensi/riwayat?bulan=../akun', Rute.riwayatAbsensi),
    ('/mudarris/kelas', '/kelas'),
    ('/mudarris/kelas/3', '/kelas?id=3&bagian=absensi'),
    ('/mudarris/guru', '/guru'),
    ('/mudarris/murid/5', null),
    ('/mudarris/rapor/81', null),
    ('/dashboard/anak/4', '/akun/anak/4'),
    ('/dashboard/kelas/3', null),
    ('//jahat.test/mudarris/absensi/riwayat', null),
    ('/%zz', null),
    ('/dashboard/absensi', null),
    ('https://jahat.test/dashboard/tagihan/1', null),
  ]) {
    test('notifikasi $web membuka $app', () => expect(ruteDariWeb(web), app));
  }
}
