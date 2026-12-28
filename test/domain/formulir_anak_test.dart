import 'package:app/domain/models/data_anak.dart';
import 'package:app/domain/models/formulir_anak.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  FormulirAnak formulir(Map<String, dynamic> json) =>
      FormulirAnak.fromJson(json);
  final kosong = formulir(dataAnakKosongContoh());

  List<String> wajib(FormulirAnak f, BagianFormulir b, Jawaban jawaban) => [
    for (final isian in f.ditanyakan(b, jawaban))
      if (f.wajib(b, isian, jawaban)) isian,
  ];

  group('bagian yang ditawarkan', () {
    test('data yang kosong: semua kecuali wali', () {
      expect(kosong.bagian, [
        for (final b in BagianFormulir.values)
          if (b != BagianFormulir.wali) b,
      ]);
      expect(kosong.kurangDiSekolah, isEmpty);
    });

    test('tinggal sedikit: hanya bagian yang punya isian wajib kosong', () {
      final f = formulir(
        dataAnakContoh(
          kurang: ['nik', 'ibu.pekerjaan'],
          isian: {'nik': null, 'golongan_darah': 'O'},
        ),
      );
      expect(f.bagian, [BagianFormulir.anak, BagianFormulir.pekerjaanIbu]);
      expect(f.kurang, ['nik', 'ibu.pekerjaan']);
    });

    test('yang tidak wajib tidak membuka bagiannya', () {
      final f = formulir(
        dataAnakContoh(lengkap: true, isian: {'golongan_darah': 'O'}),
      );
      expect(f.adaYangKosong(BagianFormulir.anak), isTrue);
      expect(f.adaYangKosong(BagianFormulir.kesehatan), isTrue);
      expect(f.bagian, isEmpty);
    });

    test('keadaan ayah dan ibu saja yang kosong: cukup bagian kontak', () {
      final f = formulir(
        dataAnakContoh(
          kurang: ['status_yatim_piatu'],
          isian: {'kontak_utama': 'ayah', 'golongan_darah': 'O'},
        ),
      );
      expect(f.bagian, [BagianFormulir.kontak]);
      expect(f.ditanyakan(BagianFormulir.kontak, {}), [
        'status_yatim_piatu',
        isianTinggal,
      ]);
    });

    test('nomor HP saja yang kosong: cukup bagian kontak', () {
      final f = formulir(
        dataAnakContoh(
          kurang: ['ayah.no_hp', 'kontak_utama'],
          isian: {'status_yatim_piatu': 'tidak', 'golongan_darah': 'O'},
          orangTua: {
            'ayah': {'nama': 'Budi'},
            'ibu': {'nama': 'Sri'},
            'wali': null,
          },
        ),
      );
      expect(f.bagian, [BagianFormulir.kontak]);
    });

    test('yang tidak diterima dari wali diserahkan ke sekolah', () {
      final f = formulir(
        dataAnakContoh(
          kurang: ['tempat_lahir', 'kontak_utama', 'nik'],
          isian: {'nik': null, 'kontak_utama': 'ayah', 'golongan_darah': 'O'},
        ),
      );
      expect(f.kurangDiSekolah, ['tempat_lahir', 'kontak_utama']);
      expect(f.bagian, [BagianFormulir.anak]);
    });

    test('sisa data wali ditawarkan sesudah walinya tercatat', () {
      final f = formulir(
        dataAnakContoh(
          orangTua: {
            'ayah': null,
            'ibu': null,
            'wali': {'hubungan': 'nenek', 'nama': 'Aminah', 'no_hp': '0812'},
          },
        ),
      );
      expect(f.bagian, [BagianFormulir.wali, BagianFormulir.kesehatan]);
      expect(wajib(f, BagianFormulir.wali, {}), isEmpty);
    });
  });

  test('yang sudah terisi tidak ditanyakan, termasuk angka 0', () {
    final f = formulir(
      dataAnakKosongContoh(
        kecuali: {'nik', 'ayah.nama', 'ayah.alamat_rumah'},
        isian: {'nik': '3374000000000001', 'jumlah_saudara_tiri': 0},
        orangTua: {
          'ayah': {'nama': 'Budi', 'alamat_sama_dengan_anak': true},
        },
      ),
    );
    final anak = f.ditanyakan(BagianFormulir.anak, {});
    expect(anak, isNot(contains('nik')));
    expect(anak, isNot(contains('jumlah_saudara_tiri')));
    expect(anak, contains('jumlah_saudara_angkat'));
    expect(f.ditanyakan(BagianFormulir.ayah, {}), isNot(contains('ayah.nama')));
    expect(
      f.ditanyakan(BagianFormulir.pekerjaanAyah, {}),
      isNot(contains('ayah.alamat_sama_dengan_anak')),
    );
    expect(f.nama(HubunganAnak.ayah), 'Budi');
  });

  test('wajib dan opsional', () {
    expect(wajib(kosong, BagianFormulir.anak, {}), [
      'nik',
      'kewarganegaraan',
      'anak_ke',
    ]);
    expect(wajib(kosong, BagianFormulir.pekerjaanAyah, {}), [
      'status_yatim_piatu',
      'ayah.pendidikan_terakhir',
      'ayah.pekerjaan',
      'ayah.alamat_sama_dengan_anak',
    ]);
    expect(wajib(kosong, BagianFormulir.kesehatan, {}), isEmpty);
  });

  group('jawaban yang menentukan isian lain', () {
    test('ayah atau ibu yang sudah meninggal cukup nama', () {
      const yatim = {'status_yatim_piatu': 'yatim'};
      expect(kosong.ditanyakan(BagianFormulir.ayah, yatim), [
        'status_yatim_piatu',
        'ayah.nama',
      ]);
      expect(kosong.ditanyakan(BagianFormulir.pekerjaanAyah, yatim), [
        'status_yatim_piatu',
      ]);
      expect(
        kosong.ditanyakan(BagianFormulir.ibu, yatim),
        contains('ibu.agama'),
      );
    });

    test('keadaan yang sudah tersimpan tidak ditanyakan lagi', () {
      final f = formulir(
        dataAnakKosongContoh(
          kecuali: {
            'status_yatim_piatu',
            for (final k in kosong.kurang)
              if (k.startsWith('ibu.') && k != 'ibu.nama') k,
          },
          isian: {'status_yatim_piatu': 'piatu'},
        ),
      );
      expect(f.ditanyakan(BagianFormulir.ibu, {}), ['ibu.nama']);
      expect(f.bagian, isNot(contains(BagianFormulir.pekerjaanIbu)));
    });

    test('pekerjaan lainnya dan alamat lain membuka isiannya', () {
      expect(
        kosong.ditanyakan(BagianFormulir.pekerjaanIbu, {
          'ibu.pekerjaan': 'lainnya',
          'ibu.alamat_sama_dengan_anak': 'lain',
        }),
        containsAll(['ibu.pekerjaan_lainnya', 'ibu.alamat_rumah']),
      );
      expect(
        kosong.ditanyakan(BagianFormulir.pekerjaanIbu, {
          'ibu.pekerjaan': 'buruh',
          'ibu.alamat_sama_dengan_anak': 'sama',
        }),
        isNot(
          anyOf(
            contains('ibu.pekerjaan_lainnya'),
            contains('ibu.alamat_rumah'),
          ),
        ),
      );
    });

    test('pekerjaan lainnya yang sudah tersimpan tanpa tulisannya', () {
      final f = formulir(
        dataAnakContoh(
          kurang: ['ayah.pekerjaan_lainnya'],
          orangTua: {
            'ayah': {'pekerjaan': 'lainnya', 'alamat_rumah': 'Jl. A'},
            'ibu': null,
            'wali': null,
          },
        ),
      );
      expect(f.bagian.first, BagianFormulir.pekerjaanAyah);
      expect(
        wajib(f, BagianFormulir.pekerjaanAyah, {}),
        contains('ayah.pekerjaan_lainnya'),
      );
    });
  });

  group('kontak utama', () {
    test(
      'wali hanya ditanyakan kalau anak tinggal dengan selain orang tua',
      () {
        const kontak = BagianFormulir.kontak;
        const hidup = {'status_yatim_piatu': 'tidak'};
        expect(kosong.pilihanKontak(hidup), [
          HubunganAnak.ayah,
          HubunganAnak.ibu,
        ]);
        expect(
          kosong.ditanyakan(kontak, {...hidup, isianTinggal: 'orang_tua'}),
          ['status_yatim_piatu', isianTinggal, 'kontak_utama'],
        );
        const denganWali = {...hidup, isianTinggal: 'wali'};
        expect(kosong.pilihanKontak(denganWali), HubunganAnak.values);
        expect(
          kosong.ditanyakan(kontak, denganWali),
          containsAll(['wali.hubungan', 'wali.nama', 'wali.no_hp']),
        );
      },
    );

    test('ayah dan ibu meninggal: walinya langsung diminta', () {
      const jawaban = {'status_yatim_piatu': 'yatim_piatu'};
      expect(kosong.pilihanKontak(jawaban), [HubunganAnak.wali]);
      expect(kosong.ditanyakan(BagianFormulir.kontak, jawaban), [
        'status_yatim_piatu',
        'wali.hubungan',
        'wali.nama',
        'wali.no_hp',
        'kontak_utama',
      ]);
    });

    test('nomor HP yang belum ada ditanyakan untuk orang yang dipilih', () {
      const jawaban = {'status_yatim_piatu': 'tidak', 'kontak_utama': 'ibu'};
      final isian = kosong.ditanyakan(BagianFormulir.kontak, jawaban);
      expect(isian, contains('ibu.no_hp'));
      expect(isian, isNot(contains('ayah.no_hp')));
      expect(kosong.wajib(BagianFormulir.kontak, 'ibu.no_hp', jawaban), isTrue);
    });

    test('pilihan yang tidak berlaku lagi tidak ikut dikirim', () {
      expect(
        kosong.kiriman(BagianFormulir.kontak, {
          'status_yatim_piatu': 'yatim',
          'kontak_utama': 'ayah',
          'ayah.no_hp': '081200000001',
        }),
        {'status_yatim_piatu': 'yatim'},
      );
    });

    test('kontak tanpa nomor HP menyusul bersama nomornya', () {
      const jawaban = {'status_yatim_piatu': 'tidak', 'kontak_utama': 'ibu'};
      expect(kosong.kiriman(BagianFormulir.kontak, jawaban), {
        'status_yatim_piatu': 'tidak',
      });
      expect(
        kosong.kiriman(BagianFormulir.kontak, {
          ...jawaban,
          'ibu.no_hp': '081200000002',
        }),
        {
          'status_yatim_piatu': 'tidak',
          'kontak_utama': 'ibu',
          'ibu': {'no_hp': '081200000002'},
        },
      );
    });

    test('nomor yang sudah tercatat cukup kontaknya', () {
      final f = formulir(
        dataAnakKosongContoh(
          kecuali: {'status_yatim_piatu', 'ayah.no_hp'},
          isian: {'status_yatim_piatu': 'tidak'},
          orangTua: {
            'ayah': {'no_hp': '081200000001'},
          },
        ),
      );
      expect(
        f.kiriman(BagianFormulir.kontak, {
          isianTinggal: 'orang_tua',
          'kontak_utama': 'ayah',
        }),
        {'kontak_utama': 'ayah'},
      );
    });
  });

  test(
    'kiriman: angka jadi angka, teks dirapikan, alamat sama jadi centang',
    () {
      expect(
        kosong.kiriman(BagianFormulir.anak, {
          'nik': '3374010101200001',
          'anak_ke': '2',
          'asal_sekolah': ' KB Melati ',
        }),
        {'nik': '3374010101200001', 'anak_ke': 2, 'asal_sekolah': 'KB Melati'},
      );
      expect(kosong.kiriman(BagianFormulir.alamat, {'jarak_rumah_km': '1,5'}), {
        'jarak_rumah_km': 1.5,
      });
      expect(
        kosong.kiriman(BagianFormulir.kesehatan, {
          'imunisasi': ['bcg', 'polio'],
          'tinggi_badan': '105',
        }),
        {
          'imunisasi': ['bcg', 'polio'],
          'tinggi_badan': 105,
        },
      );
      expect(
        kosong.kiriman(BagianFormulir.pekerjaanAyah, {
          'status_yatim_piatu': 'tidak',
          'ayah.alamat_sama_dengan_anak': 'sama',
        }),
        {
          'status_yatim_piatu': 'tidak',
          'ayah': {'alamat_sama_dengan_anak': true},
        },
      );
      expect(
        kosong.kiriman(BagianFormulir.pekerjaanAyah, {
          'ayah.alamat_sama_dengan_anak': 'lain',
          'ayah.alamat_rumah': 'Jl. Lain 9',
        }),
        {
          'ayah': {'alamat_rumah': 'Jl. Lain 9'},
        },
      );
    },
  );
}
