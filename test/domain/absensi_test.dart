import 'package:app/domain/models/absensi.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  AbsensiHariIni status(Map<String, dynamic> json) =>
      AbsensiHariIni.fromJson(json);

  const hubungi = ' Hubungi Kepala Sekolah jika perlu koreksi.';

  group('langkah absen', () {
    for (final (nama, json, jenis, keterangan, denganKoreksi) in [
      (
        'libur sekolah',
        absensiHariIniContoh(hariKerja: false, libur: true),
        null,
        'Hari ini libur sekolah sehingga tidak ada absensi.',
        '',
      ),
      (
        'bukan hari kerja',
        absensiHariIniContoh(hariKerja: false),
        null,
        'Hari ini bukan hari kerja sehingga tidak ada absensi.',
        '',
      ),
      (
        'sebelum tanggal mulai',
        absensiHariIniContoh(tanggalMulai: '2027-01-04'),
        null,
        'Absensi baru berlaku mulai 4 Januari 2027.',
        '',
      ),
      (
        'lokasi sekolah belum diatur',
        absensiHariIniContoh(lokasi: null),
        null,
        'Lokasi sekolah belum diatur sehingga absen belum dapat dilakukan.',
        ' Minta Kepala Sekolah mengisinya.',
      ),
      (
        'absen masuk belum dibuka',
        absensiHariIniContoh(jam: '06:29'),
        null,
        'Absen masuk dibuka pukul 06.30.',
        '',
      ),
      (
        'absen masuk dibuka',
        absensiHariIniContoh(jam: '06:30'),
        JenisAbsen.masuk,
        'Absen masuk sampai pukul 09.00. Setelah pukul 07.15 tercatat terlambat.',
        '',
      ),
      (
        'absen masuk tutup',
        absensiHariIniContoh(jam: '09:01'),
        null,
        'Absen masuk sudah ditutup pukul 09.00 dan Anda belum absen.',
        hubungi,
      ),
      (
        'sudah masuk, pulang belum dibuka',
        absensiHariIniContoh(masuk: absensiContoh()),
        null,
        'Absen pulang dibuka pukul 11.00.',
        '',
      ),
      (
        'absen pulang dibuka, termasuk untuk yang terlambat',
        absensiHariIniContoh(
          jam: '11:00',
          masuk: absensiContoh(status: 'terlambat'),
        ),
        JenisAbsen.pulang,
        'Absen pulang sampai pukul 15.00.',
        '',
      ),
      (
        'absen pulang tutup',
        absensiHariIniContoh(jam: '15:01', masuk: absensiContoh()),
        null,
        'Absen pulang sudah ditutup pukul 15.00.',
        hubungi,
      ),
      (
        'masuk dan pulang tercatat',
        absensiHariIniContoh(
          jam: '12:00',
          masuk: absensiContoh(),
          pulang: absensiContoh(jenis: 'pulang', jam: '11:20'),
        ),
        null,
        'Absen hari ini sudah lengkap.',
        '',
      ),
      (
        'izin',
        absensiHariIniContoh(
          jam: '12:00',
          masuk: absensiContoh(status: 'izin'),
        ),
        null,
        'Tidak ada absen pulang hari ini.',
        '',
      ),
      (
        'sakit',
        absensiHariIniContoh(masuk: absensiContoh(status: 'sakit')),
        null,
        'Tidak ada absen pulang hari ini.',
        '',
      ),
      (
        'tidak hadir',
        absensiHariIniContoh(
          jam: '12:00',
          masuk: absensiContoh(status: 'tidak_hadir', jam: null),
        ),
        null,
        'Tidak ada absen pulang hari ini.',
        hubungi,
      ),
    ]) {
      test(nama, () {
        final hariIni = status(json);
        expect(hariIni.langkah(kepalaSekolah: false), (
          jenis: jenis,
          keterangan: '$keterangan$denganKoreksi',
        ));
        // Kepala Sekolah tidak disuruh menghubungi dirinya sendiri.
        expect(hariIni.langkah(kepalaSekolah: true), (
          jenis: jenis,
          keterangan: keterangan,
        ));
      });
    }

    test('izin dan sakit tetap bisa selama lokasi sekolah belum diatur', () {
      expect(
        status(absensiHariIniContoh(lokasi: null)).bolehBerhalangan,
        isTrue,
      );
      expect(
        status(absensiHariIniContoh(jam: '09:01')).bolehBerhalangan,
        isFalse,
      );
    });
  });

  group('alur yang masih bisa dikirim', () {
    final belumAbsen = status(absensiHariIniContoh());
    final sudahMasuk = status(absensiHariIniContoh(masuk: absensiContoh()));
    final jamPulang = status(
      absensiHariIniContoh(jam: '11:00', masuk: absensiContoh()),
    );
    final tutup = status(absensiHariIniContoh(jam: '09:01'));

    for (final (nama, hariIni, mode, bisa) in [
      ('masuk', belumAbsen, ModeAbsen.masuk, true),
      ('masuk, sudah absen dari web', sudahMasuk, ModeAbsen.masuk, false),
      ('masuk, jamnya tutup', tutup, ModeAbsen.masuk, false),
      ('izin, jamnya tutup', tutup, ModeAbsen.berhalangan, false),
      ('pulang', jamPulang, ModeAbsen.pulang, true),
      ('pulang sebelum jamnya', sudahMasuk, ModeAbsen.pulang, false),
      ('pulang lebih awal', sudahMasuk, ModeAbsen.pulangAwal, true),
      (
        'pulang lebih awal, jam pulang baru buka',
        jamPulang,
        ModeAbsen.pulangAwal,
        true,
      ),
      (
        'pulang lebih awal, belum masuk',
        belumAbsen,
        ModeAbsen.pulangAwal,
        false,
      ),
    ]) {
      test(nama, () => expect(hariIni.masihBisa(mode, null), bisa));
    }

    test('susulan mengikuti aksesnya', () {
      final hariIni = status(
        absensiHariIniContoh(susulan: [susulanContoh(id: 5)]),
      );
      expect(hariIni.masihBisa(ModeAbsen.susulan, 5), isTrue);
      expect(hariIni.masihBisa(ModeAbsen.susulan, 6), isFalse);
    });
  });

  test('waktu sampai jam absen berikutnya dihitung dari jam server', () {
    Duration? sisa(String jam, {bool hariKerja = true}) =>
        status(absensiHariIniContoh(jam: jam, hariKerja: hariKerja))
            .sampaiBerubah;

    // Jam server di contoh selalu di detik ke-10.
    expect(sisa('06:29'), const Duration(seconds: 50));
    expect(sisa('09:00'), const Duration(seconds: 50));
    expect(sisa('10:00'), const Duration(minutes: 59, seconds: 50));
    expect(sisa('15:01'), isNull);
    expect(sisa('07:00', hariKerja: false), isNull);
  });

  group('lokasi', () {
    final hariIni = status(absensiHariIniContoh());
    // 0,001 derajat lintang sekitar 111 m.
    Posisi utara(double derajat, double akurasi) =>
        (latitude: -6.9903 + derajat, longitude: 110.4229, akurasi: akurasi);

    for (final (nama, posisi, luar, meleset, jelas) in [
      ('di sekolah', utara(0.0005, 20), false, false, true),
      ('di sekolah, bacaannya kasar', utara(0.0005, 300), false, true, false),
      (
        'terbaca di luar, mungkin meleset',
        utara(0.001, 60),
        true,
        false,
        false,
      ),
      ('jelas di luar', utara(0.01, 60), true, false, true),
    ]) {
      test(nama, () {
        expect(hariIni.diLuarArea(posisi), luar);
        expect(hariIni.kurangTepat(posisi), meleset);
        expect(hariIni.jelas(posisi), jelas);
      });
    }

    test('jaraknya dalam meter, dan null tanpa titik sekolah', () {
      expect(hariIni.jarak(utara(0.001, 5)), closeTo(112, 1));
      final tanpaTitik = status(absensiHariIniContoh(lokasi: null));
      expect(tanpaTitik.jarak(utara(0, 5)), isNull);
      expect(tanpaTitik.diLuarArea(utara(1, 5)), isFalse);
    });
  });

  test('masuk dan pulang digabung per tanggal, urutannya tetap', () {
    final hari = kelompokkanPerHari([
      for (final json in [
        absensiContoh(),
        absensiContoh(jenis: 'pulang', jam: '11:20'),
        absensiContoh(tanggal: '2026-12-26', status: 'sakit', jam: '06:40'),
        absensiContoh(tanggal: '2026-12-24', jam: null),
        absensiContoh(tanggal: '2026-12-24', jenis: 'pulang', jam: '11:05'),
      ])
        Absensi.fromJson(json),
    ]);

    expect(hari.map((h) => h.tanggal.day), [28, 26, 24]);
    expect(hari.map((h) => h.jam), [
      'Masuk 06.58, pulang 11.20',
      // Jam mengirim keterangan sakit bukan jam masuk.
      null,
      // Absen masuknya dicatat Kepala Sekolah tanpa jam.
      'Pulang 11.05',
    ]);
  });
}
