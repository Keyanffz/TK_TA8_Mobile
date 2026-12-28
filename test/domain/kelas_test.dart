import 'package:app/domain/models/kelas.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  const sakit = (status: StatusAbsensiMurid.sakit, keterangan: 'demam');
  const hadir = (status: StatusAbsensiMurid.hadir, keterangan: '');

  AbsensiKelas baca(
    Map<int, (String, String?)> status, {
    Set<int> aktif = const {1, 2, 3},
    String? alasan,
  }) => AbsensiKelas.fromJson(
    absensiMuridContoh(status: status, alasan: alasan),
    idAktif: aktif,
  );

  test('belum dicatat: semua dianggap hadir, dan perlu disimpan', () {
    final absensi = baca(const {});
    expect(absensi.tercatat, isFalse);
    expect(absensi.berubah, isFalse);
    expect(absensi.perluDisimpan, isTrue);
    expect(absensi.ringkasan, '3 hadir');
    expect(absensi.kiriman, [
      for (final id in [1, 2, 3])
        {'murid_id': id, 'status': 'hadir', 'keterangan': null},
    ]);
  });

  test('sudah dicatat: tidak ada yang perlu disimpan sampai diubah', () {
    final absensi = baca(semuaHadir);
    expect(absensi.tercatat, isTrue);
    expect(absensi.perluDisimpan, isFalse);

    final diubah = absensi.ubah(2, sakit);
    expect(diubah.berubah, isTrue);
    expect(diubah.ringkasan, '2 hadir, 1 sakit');
    expect(diubah.kiriman[1], {
      'murid_id': 2,
      'status': 'sakit',
      'keterangan': 'demam',
    });
    expect(diubah.ubah(2, hadir).berubah, isFalse);
    expect(diubah.tanpaPerubahan().berubah, isFalse);
  });

  test(
    'keterangan yang hanya beda spasi, atau milik yang hadir, diabaikan',
    () {
      final absensi = baca({...semuaHadir, 1: ('izin', 'acara keluarga')});
      expect(
        absensi.ubah(1, (
          status: StatusAbsensiMurid.izin,
          keterangan: ' acara keluarga ',
        )).berubah,
        isFalse,
      );
      final kembali = absensi.ubah(1, (
        status: StatusAbsensiMurid.hadir,
        keterangan: 'acara keluarga',
      ));
      expect(kembali.berubah, isTrue);
      expect(kembali.kiriman.first['keterangan'], isNull);
    },
  );

  test('murid yang sudah pindah tetap tampil tetapi tidak dikirim', () {
    final absensi = baca(semuaHadir, aktif: {1, 3});
    expect(absensi.murid.map((m) => m.aktif), [true, false, true]);
    expect(absensi.kiriman.map((k) => k['murid_id']), [1, 3]);
  });

  test('murid baru di kelas yang sudah dicatat masih perlu disimpan', () {
    final absensi = baca(const {1: ('hadir', null), 2: ('hadir', null)});
    expect(absensi.tercatat, isTrue);
    expect(absensi.belumDicatat, 1);
    expect(absensi.berubah, isFalse);
    expect(absensi.perluDisimpan, isTrue);
    expect(absensi.kiriman, hasLength(3));
  });

  test('tanggal yang terkunci tidak bisa disimpan', () {
    const alasan = 'Minggu, 27 Desember 2026 bukan hari sekolah TK A1.';
    final absensi = baca(const {}, alasan: alasan);
    expect(absensi.alasan, alasan);
    expect(absensi.perluDisimpan, isFalse);
  });

  group('data yang dimuat ulang', () {
    test('memakai catatan guru lain, tanpa menghapus isian sendiri', () {
      final lama = baca(const {}).ubah(2, sakit);
      final baru = baca({...semuaHadir, 1: ('alpa', null)}).teruskan(lama);
      expect(baru.ringkasan, '1 hadir, 1 sakit, 1 alpa');
      expect(baru.murid.map((m) => m.berubah), [false, true, false]);
    });

    test('membuang isian kalau tanggalnya ternyata terkunci', () {
      final lama = baca(const {}).ubah(2, sakit);
      final baru = baca(semuaHadir, alasan: 'Libur.').teruskan(lama);
      expect(baru.berubah, isFalse);
      expect(baru.ringkasan, '3 hadir');
    });

    test('membuang isian murid yang sudah pindah', () {
      final lama = baca(semuaHadir).ubah(2, sakit);
      final baru = baca(semuaHadir, aktif: {1, 3}).teruskan(lama);
      expect(baru.berubah, isFalse);
    });
  });

  test('status yang belum dikenal app jadi galat, bukan ditimpa', () {
    expect(() => baca(const {1: ('terlambat', null)}), throwsArgumentError);
  });

  test('daftar murid tanpa yang sudah keluar dari kelas', () {
    expect(
      muridAktifDariJson(kelasContoh(pindah: {2})).map((m) => m.panggilan),
      ['Asman', 'Citra'],
    );
  });

  test('rekap hanya menyebut status yang ada', () {
    final rekap = RekapKelas.fromJson(rekapMuridContoh());
    expect(rekap.murid.map((m) => m.ringkasan), [
      '18 hadir',
      '17 hadir, 1 sakit',
      '',
    ]);
  });
}
