import 'package:app/domain/models/absensi.dart';
import 'package:app/domain/models/absensi_guru.dart';
import 'package:app/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  const depan = '2099-12-31T23:59:59+07:00';
  final tidakHadir = absensiContoh(status: 'tidak_hadir', jam: null);
  final pulang = absensiContoh(jenis: 'pulang', jam: '11:20');

  AbsensiHarian harian(
    List<Map<String, dynamic>> peserta, {
    String tanggal = '2026-12-28',
    bool hariKerja = true,
    bool libur = false,
    String? tanggalMulai = '2026-12-01',
    bool bisaBeriSusulan = true,
  }) => AbsensiHarian.fromJson(
    absensiHarianContoh(
      tanggal: tanggal,
      hariKerja: hariKerja,
      libur: libur,
      tanggalMulai: tanggalMulai,
      bisaBeriSusulan: bisaBeriSusulan,
      peserta: peserta,
    ),
  );

  PesertaAbsensi satu({
    Map<String, dynamic>? masuk,
    Map<String, dynamic>? pulang,
    List<Map<String, dynamic>> akses = const [],
    String tanggal = '2026-12-28',
  }) => PesertaAbsensi.fromJson(
    pesertaContoh(2, 'Budi', masuk: masuk, pulang: pulang, akses: akses),
    DateTime.parse(tanggal),
  );

  test('yang perlu perhatian lebih dulu, lalu urutan dari backend', () {
    final hasil = harian([
      pesertaContoh(2, 'Ani', masuk: absensiContoh()),
      pesertaContoh(3, 'Budi', masuk: absensiContoh(status: 'sakit')),
      pesertaContoh(4, 'Citra'),
      pesertaContoh(5, 'Dewi', masuk: absensiContoh(status: 'terlambat')),
      pesertaContoh(6, 'Eka', masuk: tidakHadir),
      pesertaContoh(7, 'Fitri', masuk: absensiContoh(status: 'izin')),
      pesertaContoh(8, 'Gita'),
      pesertaContoh(9, 'Hana', masuk: absensiContoh(status: 'cuti')),
    ]);
    expect(
      [for (final p in hasil.peserta) p.nama],
      ['Citra', 'Gita', 'Eka', 'Dewi', 'Fitri', 'Budi', 'Ani', 'Hana'],
    );
    expect(sebutBelumAbsen(hasil.guru(4)), '1 guru belum absen');
    expect(sebutBelumAbsen(hasil.guru(null)), '2 guru belum absen');
    expect(hasil.cari(4)?.nama, 'Citra');
    expect(hasil.cari(null), isNull);
  });

  test(
    'hari tanpa absensi menyebut sebabnya dan hanya memuat yang tercatat',
    () {
      final peserta = [
        pesertaContoh(2, 'Ani'),
        pesertaContoh(3, 'Budi', masuk: absensiContoh()),
      ];
      for (final (hasil, sebab) in [
        (harian(peserta, hariKerja: false, libur: true), 'libur sekolah'),
        (harian(peserta, hariKerja: false), 'bukan hari kerja'),
        (harian(peserta, tanggalMulai: '2027-01-04'), 'mulai 4 Januari 2027'),
      ]) {
        expect(hasil.alasan, contains(sebab));
        expect(hasil.peserta.single.nama, 'Budi');
        expect(hasil.tindakan(hasil.peserta.single, diriSendiri: false), [
          TindakanAbsen.koreksi,
          TindakanAbsen.susulan,
        ]);
      }
      expect(harian(peserta).alasan, isNull);
      expect(harian(peserta, tanggalMulai: null).alasan, isNull);
    },
  );

  group('tindakan', () {
    final sakit = absensiContoh(status: 'sakit');
    final aktif = susulanContoh(berlakuSampai: depan);
    for (final (nama, peserta, hasil) in [
      (
        'belum absen',
        satu(),
        [TindakanAbsen.catatMasuk, TindakanAbsen.susulan],
      ),
      (
        'sudah masuk, belum pulang',
        satu(masuk: absensiContoh()),
        [
          TindakanAbsen.koreksi,
          TindakanAbsen.catatPulang,
          TindakanAbsen.susulan,
        ],
      ),
      (
        'lengkap',
        satu(masuk: absensiContoh(), pulang: pulang),
        [TindakanAbsen.koreksi],
      ),
      ('sakit', satu(masuk: sakit), [TindakanAbsen.koreksi]),
      (
        'tidak hadir dari scheduler',
        satu(masuk: tidakHadir),
        [TindakanAbsen.koreksi, TindakanAbsen.susulan],
      ),
      (
        'dua akses masih aktif',
        satu(
          akses: [
            aktif,
            susulanContoh(jenis: 'pulang', berlakuSampai: depan),
          ],
        ),
        [TindakanAbsen.catatMasuk],
      ),
    ]) {
      test(nama, () {
        expect(harian([]).tindakan(peserta, diriSendiri: false), hasil);
      });
    }

    test('akses susulan tidak untuk diri sendiri dan tanggal lama', () {
      expect(harian([]).tindakan(satu(), diriSendiri: true), [
        TindakanAbsen.catatMasuk,
      ]);
      expect(
        harian([], bisaBeriSusulan: false).tindakan(satu(), diriSendiri: false),
        [TindakanAbsen.catatMasuk],
      );
    });
  });

  test('jenis susulan mengikuti yang belum tercatat dan belum diberi', () {
    const keduanya = [JenisAbsen.masuk, JenisAbsen.pulang];
    const hanyaPulang = [JenisAbsen.pulang];
    expect(satu().jenisSusulan, keduanya);
    expect(satu(masuk: tidakHadir).jenisSusulan, keduanya);
    expect(
      satu(masuk: {...tidakHadir, 'dikoreksi_at': '2026-12-28T12:00:00+07:00'})
          .jenisSusulan,
      hanyaPulang,
    );
    expect(
      satu(akses: [susulanContoh(berlakuSampai: depan)]).jenisSusulan,
      hanyaPulang,
    );
    expect(
      satu(akses: [susulanContoh(berlakuSampai: '2026-01-01T00:00:00+07:00')])
          .jenisSusulan,
      keduanya,
    );
    expect(
      satu(
        akses: [
          susulanContoh(
            berlakuSampai: depan,
            dipakai: '2026-12-28T10:00:00+07:00',
          ),
        ],
      ).aksesAktif,
      isEmpty,
    );
  });

  test('keterangan di daftar', () {
    final hariIni = tanggalApi(hariIniDiSekolah());
    for (final (peserta, hasil) in [
      (satu(), null),
      (satu(masuk: tidakHadir), null),
      (
        satu(masuk: absensiContoh(), pulang: pulang),
        'Masuk 06.58, pulang 11.20',
      ),
      (
        satu(masuk: absensiContoh(), tanggal: '2026-01-05'),
        'Masuk 06.58, tidak absen pulang',
      ),
      (satu(masuk: absensiContoh(), tanggal: hariIni), 'Masuk 06.58'),
      (
        satu(
          masuk: absensiContoh(jam: null, catatan: 'Lupa'),
          pulang: absensiContoh(jenis: 'pulang', jam: null, catatan: 'Lupa'),
        ),
        'Masuk tanpa jam, pulang tanpa jam',
      ),
      (
        satu(
          masuk: absensiContoh(),
          pulang: absensiContoh(
            jenis: 'pulang',
            jam: '10:05',
            pulangAwal: true,
            keterangan: 'Menjemput anak',
          ),
        ),
        'Masuk 06.58, pulang 10.05, lebih awal',
      ),
      (
        satu(
          masuk: absensiContoh(status: 'sakit', keterangan: 'Demam'),
        ),
        'Demam',
      ),
      (
        satu(akses: [susulanContoh(berlakuSampai: depan)]),
        'Akses masuk susulan belum digunakan',
      ),
    ]) {
      expect(peserta.keterangan, hasil);
    }
  });

  test('rekap satu orang', () {
    expect(
      rekapGuruDariJson(
        rekapGuruContoh(2, 'Budi', hadir: 18, tidakHadir: 1, tanpaPulang: 2),
      ),
      (
        nama: 'Budi',
        ringkasan: '18 hadir, 1 tidak hadir, 2 kali tidak absen pulang',
      ),
    );
    expect(rekapGuruDariJson(rekapGuruContoh(2, 'Budi')).ringkasan, isEmpty);
  });
}
