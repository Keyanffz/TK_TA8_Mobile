import 'package:app/ui/core/form/tombol_kirim.dart';
import 'package:app/ui/core/gerak.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/formulir_palsu.dart';
import '../../../testing/layar_uji.dart';

void main() {
  late FormulirPalsu palsu;

  Future<void> buka(
    WidgetTester tester,
    Map<String, dynamic> murid, {
    Size ukuran = const Size(360, 1300),
    bool keFormulir = true,
    Map<String, dynamic>? akun,
  }) async => (_, palsu) = await bukaLengkapiData(
    tester,
    murid,
    ukuran: ukuran,
    keFormulir: keFormulir,
    akun: akun,
  );

  group('Data Anak', () {
    testWidgets('menyebut apa yang kosong, tanpa menyebut web', (tester) async {
      await buka(tester, dataAnakKosongContoh(), keFormulir: false);
      expect(
        find.text(
          'Data yang masih kosong: data anak, alamat anak, data ayah, data ibu, dan kontak utama.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('tinggal sedikit: disebut satu per satu', (tester) async {
      await buka(
        tester,
        dataTinggal(['nik', 'ibu.pekerjaan']),
        keFormulir: false,
      );
      expect(
        find.text('Data yang masih kosong: NIK anak dan pekerjaan ibu.'),
        findsOneWidget,
      );
    });

    testWidgets('yang hanya bisa diisi sekolah tidak punya tombol', (
      tester,
    ) async {
      await buka(tester, dataTinggal(['tempat_lahir']), keFormulir: false);
      expect(
        find.textContaining('Belum diisi sekolah: tempat lahir.'),
        findsOneWidget,
      );
      expect(find.text('Lengkapi Data'), findsNothing);
    });

    testWidgets('lengkap: tidak ditagih, kesehatan tetap bisa ditambah', (
      tester,
    ) async {
      await buka(
        tester,
        dataAnakContoh(lengkap: true, isian: {'golongan_darah': 'O'}),
        keFormulir: false,
      );
      expect(find.text('Lengkapi Data'), findsNothing);
      await ketuk(tester, 'Tambah Data Kesehatan');
      expect(find.textContaining('Bagian 1'), findsNothing);
      expect(isian('Golongan darah'), findsNothing);
      await tulis(tester, 'Penyakit yang pernah diderita', 'Asma');
      await simpan(tester);
      expect(palsu.kiriman.single, {'riwayat_penyakit': 'Asma'});
      expect(find.text('Asma'), findsOneWidget);
      expect(find.textContaining('sudah lengkap'), findsNothing);
    });

    testWidgets('anak yang sudah tidak bersekolah tidak ditagih', (
      tester,
    ) async {
      await buka(tester, {
        ...dataAnakKosongContoh(),
        'status': 'lulus',
      }, keFormulir: false);
      expect(find.text('Lengkapi Data'), findsNothing);
      expect(find.text('Tambah Data Kesehatan'), findsNothing);
    });
  });

  group('mengisi', () {
    testWidgets('dari kosong sampai lengkap, satu bagian per layar', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      expect(find.text('Lengkapi Data Asman'), findsOneWidget);
      expect(find.text('Bagian 1 dari 8'), findsOneWidget);
      expect(find.text('Simpan dan Lanjut'), findsOneWidget);
      await isiDataAnak(tester);
      await simpan(tester);

      expect(find.text('Bagian 2 dari 8'), findsOneWidget);
      expect(find.textContaining('Jl. Contoh 1'), findsOneWidget);
      await tulis(tester, 'Desa/kelurahan', 'Pleburan');
      await tulis(tester, 'Kecamatan', 'Semarang Selatan');
      await tulis(tester, 'Kabupaten/kota', 'Kota Semarang');
      await tulis(tester, 'Provinsi', 'Jawa Tengah');
      await tulis(tester, 'Jarak rumah ke sekolah (km) (opsional)', '1,5');
      await simpan(tester);

      for (final (orang, nama) in [('ayah', 'Budi'), ('ibu', 'Sri')]) {
        if (orang == 'ayah') await ketuk(tester, 'Keduanya masih hidup');
        await tulis(tester, 'Nama $orang', nama);
        await ketuk(tester, 'Kandung');
        await tulis(tester, 'Tempat lahir', 'Semarang');
        await tester.tap(isian('Tanggal lahir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('${DateTime.now().year - 35}').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        await ketuk(tester, 'OKE');
        await pilih(tester, 'Agama', 'Islam');
        await ketuk(tester, 'WNI');
        await simpan(tester);

        expect(find.text('Nama yang tercatat: $nama.'), findsOneWidget);
        await pilih(tester, 'Pendidikan terakhir', 'SLTA');
        await pilih(tester, 'Pekerjaan', 'Lainnya');
        await tulis(tester, 'Tulis pekerjaannya', 'Penjahit');
        await ketuk(tester, 'Sama dengan alamat anak');
        if (orang == 'ibu') {
          await tulis(tester, 'Nomor HP ibu (opsional)', '081200000002');
        }
        await simpan(tester);
      }

      expect(find.text('Bagian 7 dari 8'), findsOneWidget);
      await ketuk(tester, 'Ayah atau ibu');
      await ketuk(tester, 'Ibu, 081200000002');
      await simpan(tester);

      expect(find.text('Bagian 8 dari 8'), findsOneWidget);
      expect(
        tester.widget<TombolKirim>(find.byType(TombolKirim)).saatDitekan,
        isNull,
        reason: 'belum ada yang bisa disimpan',
      );
      await ketuk(tester, 'BCG');
      await ketuk(tester, 'Polio');
      await simpan(tester);

      expect(palsu.murid['data_lengkap'], isTrue);
      expect(find.text('Data Asman sudah lengkap.'), findsNothing);
      expect(find.text('Lengkapi Data'), findsNothing);
      expect(find.text('Budi'), findsOneWidget);
      expect(palsu.kiriman, hasLength(8));
      final lahir = (palsu.kiriman[2]['ayah'] as Map)['tanggal_lahir'];
      expect(lahir, matches(RegExp(r'^\d{4}-\d\d-15$')));
      expect(palsu.kiriman[3], {
        'ayah': {
          'pendidikan_terakhir': 'slta',
          'pekerjaan': 'lainnya',
          'pekerjaan_lainnya': 'Penjahit',
          'alamat_sama_dengan_anak': true,
        },
      });
      expect(palsu.kiriman[6], {'kontak_utama': 'ibu'});
      expect(palsu.kiriman[7], {
        'imunisasi': ['bcg', 'polio'],
      });
    });

    testWidgets('isian terakhir: kembali ke Data Anak dengan kabarnya', (
      tester,
    ) async {
      await buka(tester, dataTinggal(['nik']));
      expect(find.textContaining('Bagian 1'), findsNothing);
      expect(isian('NIK anak'), findsOneWidget);
      await tulis(tester, 'NIK anak', '3374010101200001');
      await simpan(tester);
      expect(find.text('Data Asman sudah lengkap.'), findsOneWidget);
      expect(find.text('Data Anak'), findsOneWidget);
    });

    testWidgets('wajib yang kosong ditandai dan hilang begitu diisi', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      await simpan(tester);
      expect(find.text('NIK anak wajib diisi.'), findsOneWidget);
      expect(find.text('Kewarganegaraan wajib diisi.'), findsOneWidget);
      expect(find.text('Anak ke- wajib diisi.'), findsOneWidget);
      expect(palsu.kiriman, isEmpty);

      await isiDataAnak(tester);
      expect(find.textContaining('wajib diisi'), findsNothing);
    });

    testWidgets('bentuk yang salah tidak sampai ke backend', (tester) async {
      await buka(tester, dataAnakKosongContoh());
      await isiDataAnak(tester);
      await tulis(tester, 'NIK anak', '33740');
      await tulis(tester, 'Anak ke-', '21');
      await simpan(tester);
      expect(
        find.text('NIK berisi 16 angka sesuai Kartu Keluarga.'),
        findsOneWidget,
      );
      expect(find.text('Isi angka 1 sampai 20.'), findsOneWidget);
      expect(palsu.kiriman, isEmpty);
    });

    testWidgets('Isi Nanti melewati tanpa mengirim, sisanya bisa menyusul', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      await ketuk(tester, 'Isi Nanti');
      expect(find.text('Alamat anak'), findsOneWidget);
      expect(palsu.kiriman, isEmpty);

      await tulis(tester, 'Provinsi', 'Jawa Tengah');
      expect(find.text('Isi Nanti'), findsNothing);
      await ketuk(tester, 'Isi Sisanya Nanti');
      expect(palsu.kiriman.single, {'provinsi': 'Jawa Tengah'});
      expect(find.text('Bagian 3 dari 8'), findsOneWidget);
    });

    testWidgets('Isi Sisanya Nanti tetap memeriksa yang sudah diisi', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      await tulis(tester, 'NIK anak', '33');
      await ketuk(tester, 'Isi Sisanya Nanti');
      expect(
        find.text('NIK berisi 16 angka sesuai Kartu Keluarga.'),
        findsOneWidget,
      );
      expect(find.textContaining('wajib diisi'), findsNothing);
      expect(palsu.kiriman, isEmpty);
    });

    testWidgets('ayah meninggal: cukup nama, bagian pekerjaannya dilewati', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      await ketuk(tester, 'Isi Nanti');
      await ketuk(tester, 'Isi Nanti');
      expect(isian('Agama'), findsOneWidget);
      await ketuk(tester, 'Ayah sudah meninggal');
      expect(isian('Agama'), findsNothing);
      await tulis(tester, 'Nama ayah', 'Budi');
      await simpan(tester);
      expect(palsu.kiriman.single, {
        'status_yatim_piatu': 'yatim',
        'ayah': {'nama': 'Budi'},
      });
      expect(isian('Nama ibu'), findsOneWidget);
    });

    testWidgets('anak yang tinggal dengan kakek: data wali dan kontaknya', (
      tester,
    ) async {
      await buka(
        tester,
        dataTinggal(
          ['kontak_utama', 'ayah.no_hp'],
          orangTua: {
            'ayah': {'nama': 'Budi'},
            'ibu': {'nama': 'Sri'},
            'wali': null,
          },
        ),
      );
      expect(isian('Nama wali'), findsNothing);
      await ketuk(tester, 'Wali lain, misalnya kakek atau nenek');
      await pilih(tester, 'Hubungan dengan anak', 'Kakek');
      await tulis(tester, 'Nama wali', 'Hasan');
      await tulis(tester, 'Nomor HP wali', '081200000003');
      await ketuk(tester, 'Wali');
      await simpan(tester);
      expect(palsu.kiriman.single, {
        'wali': {'hubungan': 'kakek', 'nama': 'Hasan', 'no_hp': '081200000003'},
        'kontak_utama': 'wali',
      });
      // Sisa data wali tidak wajib, jadi ditawarkan sekali.
      expect(find.text('Data wali'), findsOneWidget);
      await ketuk(tester, 'Lewati');
      expect(find.text('Data Anak'), findsOneWidget);
    });

    testWidgets('kontak utama meminta nomor HP orang yang dipilih', (
      tester,
    ) async {
      await buka(
        tester,
        dataTinggal(
          ['kontak_utama', 'ayah.no_hp'],
          orangTua: {
            'ayah': {'nama': 'Budi'},
            'ibu': {'nama': 'Sri'},
            'wali': null,
          },
        ),
      );
      await ketuk(tester, 'Ayah atau ibu');
      await ketuk(tester, 'Ibu');
      await simpan(tester);
      expect(find.text('Nomor HP ibu wajib diisi.'), findsOneWidget);
      await tulis(tester, 'Nomor HP ibu', '081200000002');
      await simpan(tester);
      expect(palsu.kiriman.single, {
        'kontak_utama': 'ibu',
        'ibu': {'no_hp': '081200000002'},
      });
    });

    testWidgets('pilihan yang boleh kosong bisa dikosongkan lagi', (
      tester,
    ) async {
      await buka(tester, dataTinggal(['ayah.pekerjaan']));
      await pilih(
        tester,
        'Penghasilan per bulan (opsional)',
        'Tidak berpenghasilan',
      );
      await pilih(tester, 'Pekerjaan', 'Buruh');
      await pilih(tester, 'Penghasilan per bulan (opsional)', 'Kosongkan');
      await simpan(tester);
      expect(palsu.kiriman.single, {
        'ayah': {'pekerjaan': 'buruh'},
      });
    });
  });

  group('kiriman gagal', () {
    testWidgets('koneksi putus: isian tetap ada, tinggal simpan lagi', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh());
      await isiDataAnak(tester);
      palsu.tolak = koneksiPutus;
      await simpan(tester);
      expect(find.textContaining('Periksa koneksi'), findsOneWidget);
      expect(find.text('3374010101200001'), findsOneWidget);

      palsu.tolak = null;
      await simpan(tester);
      expect(palsu.murid['nik'], '3374010101200001');
      expect(find.text('Bagian 2 dari 8'), findsOneWidget);
    });

    testWidgets(
      'NIK sudah dipakai: pesannya di isiannya, dan digulir ke sana',
      (tester) async {
        await buka(
          tester,
          dataAnakKosongContoh(),
          ukuran: const Size(360, 560),
        );
        await isiDataAnak(tester);
        palsu.tolak = (_) => balasanJson(
          gagal(
            'VALIDATION_ERROR',
            errors: {
              'nik': ['NIK ini tidak bisa disimpan. Periksa kembali nomornya.'],
            },
          ),
          status: 422,
        );
        await simpan(tester);
        await tester.pump(lamaGerak * 2);
        await tester.pumpAndSettle();
        final pesan = find.textContaining('NIK ini tidak bisa disimpan.');
        expect(pesan, findsOneWidget);
        final letak = tester.getRect(pesan);
        expect(letak.top, greaterThan(100));
        expect(letak.bottom, lessThan(480));

        await tulis(tester, 'NIK anak', '3374010101200002');
        expect(pesan, findsNothing);
      },
    );

    testWidgets(
      'sudah diisi orang tua lain: isiannya hilang, sebabnya disebut',
      (tester) async {
        await buka(tester, dataAnakKosongContoh());
        await isiDataAnak(tester);
        palsu
          ..isikan('nik', '3374010101200009')
          ..tolak = (_) => balasanJson(
            gagal(
              'VALIDATION_ERROR',
              errors: {
                'nik': ['NIK anak sudah terisi. Perubahan lewat sekolah.'],
              },
            ),
            status: 422,
          );
        await simpan(tester);
        expect(
          find.text('NIK anak sudah terisi. Perubahan lewat sekolah.'),
          findsOneWidget,
        );
        expect(isian('NIK anak'), findsNothing);

        palsu.tolak = null;
        await simpan(tester);
        expect(palsu.kiriman.last, {'kewarganegaraan': 'wni', 'anak_ke': 1});
      },
    );

    testWidgets(
      'batas percobaan NIK: disebut sebabnya, tombol menghitung jam',
      (tester) async {
        await buka(tester, dataAnakKosongContoh());
        await isiDataAnak(tester);
        palsu.tolak = (_) => balasanJson(
          gagal('TOO_MANY_REQUESTS', pesan: 'Coba lagi dalam 61260 detik.'),
          status: 429,
          header: {
            'retry-after': ['61260'],
          },
        );
        await simpan(tester);
        expect(find.textContaining('terlalu sering ditolak'), findsOneWidget);
        expect(find.textContaining('61260'), findsNothing);
        expect(find.textContaining('Coba lagi dalam 17 jam'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  });

  group('keluar di tengah pengisian', () {
    Future<void> kembali(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }

    testWidgets('tanpa isian langsung kembali', (tester) async {
      await buka(tester, dataAnakKosongContoh());
      await kembali(tester);
      expect(find.text('Data Anak'), findsOneWidget);
    });

    testWidgets('tombol kembali menanyakan dulu', (tester) async {
      await buka(tester, dataAnakKosongContoh());
      await tulis(tester, 'NIK anak', '3374010101200001');
      await kembali(tester);
      expect(find.text('Buang isian ini?'), findsOneWidget);
      expect(find.textContaining('bagian Data anak'), findsOneWidget);
      await ketuk(tester, 'Kembali');
      expect(find.text('3374010101200001'), findsOneWidget);

      await kembali(tester);
      await ketuk(tester, 'Buang');
      expect(find.text('Data Anak'), findsOneWidget);
      await ketuk(tester, 'Lengkapi Data');
      expect(find.text('3374010101200001'), findsNothing);
    });

    testWidgets('tab lain tidak menghapus isian, tab Akun menanyakan dulu', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await buka(tester, dataAnakKosongContoh());
      await tulis(tester, 'NIK anak', '3374010101200001');
      await ketuk(tester, 'Kabar');
      expect(find.text('Buang isian ini?'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Data anak belum disimpan')),
        findsOneWidget,
      );
      await ketuk(tester, 'Akun');
      expect(find.text('3374010101200001'), findsOneWidget);

      await ketuk(tester, 'Akun');
      expect(find.text('Buang isian ini?'), findsOneWidget);
      await ketuk(tester, 'Buang');
      expect(find.text('Profil Saya'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Data anak belum disimpan')),
        findsNothing,
      );
      semantik.dispose();
    });

    testWidgets('app tidak tertutup begitu saja dari tab lain', (tester) async {
      await buka(tester, dataAnakKosongContoh());
      await tulis(tester, 'NIK anak', '3374010101200001');
      await ketuk(tester, 'Beranda');
      final keluar = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (p) async {
          keluar.add(p.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Buang isian ini?'), findsOneWidget);
      expect(keluar, isNot(contains('SystemNavigator.pop')));
      await ketuk(tester, 'Buang');
      expect(keluar, contains('SystemNavigator.pop'));
    });

    testWidgets('selama mengirim halamannya tidak bisa ditutup', (
      tester,
    ) async {
      await buka(tester, dataTinggal(['nik']));
      await tulis(tester, 'NIK anak', '3374010101200001');
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Buang isian ini?'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Data Asman sudah lengkap.'), findsOneWidget);
    });
  });

  group('Beranda', () {
    testWidgets('baris pengingat di bawah tagihan membuka formulirnya', (
      tester,
    ) async {
      await buka(tester, dataAnakKosongContoh(), keFormulir: false);
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'Lengkapi Data Asman');
      expect(find.text('Bagian 1 dari 8'), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Data Anak'), findsOneWidget);
    });

    testWidgets('formulir anak lain yang belum disimpan ditanyakan dulu', (
      tester,
    ) async {
      final akun = userContoh();
      ((akun['wali_murid'] as Map)['anak'] as List)[1]['status'] = 'aktif';
      await buka(tester, dataAnakKosongContoh(), keFormulir: false, akun: akun);
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'Lengkapi Data Asman');
      await tulis(tester, 'NIK anak', '3374010101200001');
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'Asman');
      await ketuk(tester, 'Emin');
      await ketuk(tester, 'Lengkapi Data Emin');
      expect(find.text('Buang isian ini?'), findsOneWidget);
      await ketuk(tester, 'Buang');
      expect(find.text('Lengkapi Data Emin'), findsWidgets);
      expect(find.text('3374010101200001'), findsNothing);
    });

    testWidgets('data lengkap: tanpa baris pengingat', (tester) async {
      await buka(tester, dataAnakContoh(lengkap: true), keFormulir: false);
      await ketuk(tester, 'Beranda');
      expect(find.text('Lengkapi Data Asman'), findsNothing);
    });
  });

  testWidgets('papan ketik HP tidak mengingat data keluarga', (tester) async {
    await buka(tester, dataAnakKosongContoh());
    final kolom = tester.widgetList<TextField>(
      find.byWidgetPredicate((w) => w is TextField && !w.readOnly),
    );
    expect(kolom, isNotEmpty);
    for (final k in kolom) {
      expect(k.enableIMEPersonalizedLearning, isFalse);
      expect(k.autofillHints, isNull);
    }
    expect(
      tester
          .widget<TextField>(
            find.ancestor(
              of: isian('NIK anak'),
              matching: find.byType(TextField),
            ),
          )
          .keyboardType,
      TextInputType.number,
    );
  });
}
