import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/ui/core/form/tombol_kirim.dart';
import 'package:app/ui/core/lencana_status.dart';
import 'package:app/ui/kelas/isian_absensi.dart';
import 'package:app/utils/format.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/gerak_uji.dart';
import '../../../testing/layar_uji.dart';

void main() {
  const satuKelas = [
    {'id': 1, 'nama': 'TK A1', 'jumlah_murid': 3},
  ];
  const duaKelas = [
    ...satuKelas,
    {'id': 2, 'nama': 'TK B2', 'jumlah_murid': 1},
  ];
  final hariIni = hariIniDiSekolah();
  final kemarin = DateTime(hariIni.year, hariIni.month, hariIni.day - 1);
  String iso(DateTime t) => t.toIso8601String().substring(0, 10);

  late LayarUji layar;
  late Map<String, Object?> data;

  /// Yang tersimpan di backend tiruan, per tanggal.
  late Map<String, Map<int, (String, String?)>> tersimpan;
  late Map<String, String> terkunci;
  late List<String> murid;
  bool putus = false;

  ResponseBody balas(RequestOptions p) {
    if (p.path != '/kelas/1/absensi-murid') return backend(data)(p);
    if (p.method == 'PUT') {
      if (putus) koneksiPutus(p);
      final isi = p.data as Map<String, dynamic>;
      tersimpan[isi['tanggal'] as String] = {
        for (final a in (isi['absensi'] as List).cast<Map<String, dynamic>>())
          a['murid_id'] as int: (
            a['status'] as String,
            a['keterangan'] as String?,
          ),
      };
    }
    final tanggal =
        (p.queryParameters['tanggal'] ?? (p.data as Map)['tanggal']) as String;
    return balasanJson(
      sukses(
        absensiMuridContoh(
          tanggal: tanggal,
          alasan: terkunci[tanggal],
          murid: murid,
          status: tersimpan[tanggal] ?? const {},
        ),
      ),
    );
  }

  setUp(() {
    tersimpan = {};
    terkunci = {};
    murid = muridContoh;
    putus = false;
  });

  Future<void> buka(
    WidgetTester tester, {
    List<Map<String, dynamic>> kelas = satuKelas,
    Size ukuran = const Size(360, 1300),
    Map<String, dynamic>? detail,
    bool keKelas = true,
  }) async {
    data = {
      '/auth/me': guruContoh(),
      '/auth/logout': null,
      '/dashboard': berandaGuruContoh(kelas: kelas),
      '/absensi/hari-ini': absensiHariIniContoh(),
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      '/kelas/1': kelasContoh(murid: murid),
      '/kelas/1/absensi-murid/rekap': rekapMuridContoh(),
      '/kelas/2': kelasContoh(id: 2, nama: 'TK B2', murid: ['Zaki Contoh']),
      '/kelas/2/absensi-murid': absensiMuridContoh(murid: ['Zaki Contoh']),
      '/murid/1': detail ?? dataAnakContoh(wali: [waliContoh()]),
    };
    layar = await LayarUji.buka(tester, data, ukuran: ukuran);
    layar.adaptor.balas = balas;
    // Beranda memuat absensinya dari backend tiruan yang baru dipasang.
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    if (keKelas) await ketuk(tester, 'Kelas');
  }

  Iterable<RequestOptions> kiriman() =>
      layar.adaptor.permintaan.where((p) => p.method == 'PUT');

  final lencanaBaris = find.descendant(
    of: find.byType(InkWell),
    matching: find.byType(LencanaStatus),
  );

  /// Salah satu dari empat pilihan yang terbuka di bawah nama murid.
  Finder pilihan(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is SegmentedButton),
    matching: find.text(label),
  );

  group('mencatat absensi', () {
    testWidgets('kelas yang semuanya hadir cukup dua ketukan dari Beranda', (
      tester,
    ) async {
      await buka(tester, keKelas: false);
      expect(find.text('Absensi 3 murid'), findsOneWidget);
      expect(find.text('Belum Dicatat'), findsOneWidget);
      await ketuk(tester, 'TK A1');
      await ketuk(tester, 'Simpan Absensi');

      expect(kiriman().single.data, {
        'tanggal': iso(hariIni),
        'absensi': [
          for (final id in [1, 2, 3])
            {'murid_id': id, 'status': 'hadir', 'keterangan': null},
        ],
      });
      expect(find.text('Sudah Dicatat'), findsOneWidget);
      expect(find.byType(TombolKirim), findsNothing);
      await ketuk(tester, 'Beranda');
      expect(find.text('Sudah Dicatat'), findsOneWidget);
    });

    testWidgets('dari Beranda selalu terbuka di Absensi', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Rekap');
      expect(find.text('18 hari tercatat'), findsOneWidget);
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'Kelas');
      // Lewat menu, bagian yang terakhir dibuka dipertahankan.
      expect(find.text('18 hari tercatat'), findsOneWidget);

      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'TK A1');
      expect(find.text('Simpan Absensi'), findsOneWidget);
      expect(find.text('18 hari tercatat'), findsNothing);
    });

    testWidgets('hadir bawaan terbaca beda dari hadir yang tercatat', (
      tester,
    ) async {
      await buka(tester);
      expect(find.text('Belum Dicatat'), findsOneWidget);
      expect(find.text('Hadir'), findsNWidgets(3));
      expect(lencanaBaris, findsNothing);
      await ketuk(tester, 'Simpan Absensi');
      expect(find.text('Hadir'), findsNWidgets(3));
      expect(lencanaBaris, findsNWidgets(3));
    });

    testWidgets('yang sakit diubah dengan keterangan, lalu diperbaiki lagi', (
      tester,
    ) async {
      final getar = catatGetar(tester);
      await buka(tester);
      await ketuk(tester, 'Bilqis Contoh');
      expect(find.byType(KolomTeks), findsNothing);
      await ketuk(tester, 'Sakit');
      expect(getar.last, getarPilihan);
      await tester.enterText(find.byType(KolomTeks), ' demam ');
      await tester.pump();
      expect(find.text('2 hadir, 1 sakit'), findsOneWidget);
      await ketuk(tester, 'Simpan Absensi');
      expect((kiriman().single.data as Map)['absensi'], [
        {'murid_id': 1, 'status': 'hadir', 'keterangan': null},
        {'murid_id': 2, 'status': 'sakit', 'keterangan': 'demam'},
        {'murid_id': 3, 'status': 'hadir', 'keterangan': null},
      ]);
      expect(find.text('demam'), findsOneWidget);
      expect(pilihan('Hadir'), findsNothing);

      await ketuk(tester, 'Bilqis Contoh');
      await tester.tap(pilihan('Hadir'));
      await tester.pumpAndSettle();
      expect(find.text('Ada perubahan yang belum disimpan.'), findsOneWidget);
      await ketuk(tester, 'Simpan Perubahan');
      expect(kiriman(), hasLength(2));
      expect(tersimpan[iso(hariIni)]![2], ('hadir', null));
      expect(find.text('demam'), findsNothing);
    });

    testWidgets('koneksi putus: isian tetap ada dan bisa dikirim lagi', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Izin');
      putus = true;
      await ketuk(tester, 'Simpan Absensi');
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('2 hadir, 1 izin'), findsOneWidget);
      expect(find.text('Belum Dicatat'), findsOneWidget);

      putus = false;
      await ketuk(tester, 'Simpan Absensi');
      expect(find.text('Sudah Dicatat'), findsOneWidget);
      expect(find.textContaining('Tidak dapat terhubung'), findsNothing);
      expect(tersimpan[iso(hariIni)]![3], ('izin', null));
    });

    testWidgets('murid yang sudah pindah hanya bisa dilihat', (tester) async {
      tersimpan[iso(hariIni)] = semuaHadir;
      await buka(tester);
      data['/kelas/1'] = kelasContoh(pindah: {2});
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Sudah tidak di kelas ini'), findsOneWidget);
      await ketuk(tester, 'Bilqis Contoh');
      expect(find.text('Alpa'), findsNothing);
      await ketuk(tester, 'Asman Contoh');
      await ketuk(tester, 'Alpa');
      await ketuk(tester, 'Simpan Perubahan');
      expect(
        ((kiriman().single.data as Map)['absensi'] as List).map(
          (a) => (a as Map)['murid_id'],
        ),
        [1, 3],
      );
    });

    testWidgets('kelas tanpa murid', (tester) async {
      murid = const [];
      await buka(tester);
      expect(find.textContaining('Belum ada murid'), findsOneWidget);
      expect(find.byType(TombolKirim), findsNothing);
    });
  });

  group('tanggal', () {
    testWidgets('yang sudah lewat bisa dibuka dan disimpan', (tester) async {
      await buka(tester);
      expect(find.text('Hari ini'), findsOneWidget);
      await tester.tap(find.byTooltip('Tanggal sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text(formatHari(kemarin)), findsOneWidget);
      await ketuk(tester, 'Simpan Absensi');
      expect((kiriman().single.data as Map)['tanggal'], iso(kemarin));

      await tester.tap(find.byTooltip('Tanggal berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('Belum Dicatat'), findsOneWidget);
    });

    testWidgets('kalender tidak menawarkan tanggal sesudah hari ini', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, formatTanggal(hariIni));
      final kalender = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(kalender.lastDate, hariIni);
    });

    testWidgets('yang libur menampilkan alasannya, tanpa daftar hadir palsu', (
      tester,
    ) async {
      const alasan = 'Tanggal itu termasuk libur TK A1: Hari Guru.';
      terkunci[iso(kemarin)] = alasan;
      await buka(tester);
      await tester.tap(find.byTooltip('Tanggal sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text(alasan), findsOneWidget);
      expect(find.text('Asman Contoh'), findsNothing);
      expect(find.byType(TombolKirim), findsNothing);
    });

    testWidgets('yang dicatat sebelum jadi libur tetap bisa dilihat', (
      tester,
    ) async {
      terkunci[iso(hariIni)] = 'Libur.';
      tersimpan[iso(hariIni)] = semuaHadir;
      await buka(tester);
      expect(find.text('Hadir'), findsNWidgets(3));
      await ketuk(tester, 'Asman Contoh');
      expect(find.text('Sakit'), findsNothing);
    });
  });

  group('yang belum disimpan', () {
    Future<void> ubah(WidgetTester tester) async {
      await ketuk(tester, 'Asman Contoh');
      await ketuk(tester, 'Sakit');
    }

    testWidgets('ditanyakan sebelum pindah tanggal', (tester) async {
      await buka(tester);
      await ubah(tester);
      await tester.tap(find.byTooltip('Tanggal sebelumnya'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'Kembali');
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('2 hadir, 1 sakit'), findsOneWidget);

      await tester.tap(find.byTooltip('Tanggal sebelumnya'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'Buang');
      expect(find.text('Hari ini'), findsNothing);
      await tester.tap(find.byTooltip('Tanggal berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('3 hadir'), findsOneWidget);
    });

    testWidgets('ditanyakan sebelum pindah kelas, juga dari Beranda', (
      tester,
    ) async {
      await buka(tester, kelas: duaKelas);
      await ubah(tester);
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'TK B2');
      await ketuk(tester, 'Kembali');
      await ketuk(tester, 'TK A1');
      expect(find.text('2 hadir, 1 sakit'), findsOneWidget);
      await tester.tap(find.byTooltip('Ganti kelas'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'TK B2');
      await ketuk(tester, 'Buang');
      expect(find.text('Zaki Contoh'), findsOneWidget);
    });

    testWidgets('bertahan di tab dan bagian lain, dengan titik di menunya', (
      tester,
    ) async {
      await buka(tester);
      expect(find.bySemanticsLabel('Absensi belum disimpan'), findsNothing);
      await ubah(tester);
      await ketuk(tester, 'Murid');
      await ketuk(tester, 'Beranda');
      expect(
        find.bySemanticsLabel(RegExp('Absensi belum disimpan')),
        findsWidgets,
      );
      await ketuk(tester, 'Kelas');
      await ketuk(tester, 'Absensi');
      expect(find.text('2 hadir, 1 sakit'), findsOneWidget);
    });

    testWidgets('bertahan saat app dibuka kembali', (tester) async {
      await buka(tester);
      await ubah(tester);
      tersimpan[iso(hariIni)] = {...semuaHadir, 3: ('izin', null)};
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('1 hadir, 1 izin, 1 sakit'), findsOneWidget);
    });

    testWidgets('ditanyakan sebelum tombol kembali menutup app', (
      tester,
    ) async {
      await buka(tester);
      final ditutup = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (p) async {
          if (p.method == 'SystemNavigator.pop') ditutup.add(p);
          return null;
        },
      );
      await ubah(tester);
      await ketuk(tester, 'Beranda');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await ketuk(tester, 'Kembali');
      expect(ditutup, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await ketuk(tester, 'Buang');
      expect(ditutup, hasLength(1));
    });

    testWidgets('ditanyakan sebelum keluar, lalu datanya hilang dari app', (
      tester,
    ) async {
      await buka(tester);
      await ubah(tester);
      await ketuk(tester, 'Akun');
      await ketuk(tester, 'Keluar');
      await ketuk(tester, 'Buang');
      await ketuk(tester, 'Keluar');
      expect(find.text('Masuk ke akun Anda'), findsOneWidget);
      expect(find.textContaining('Contoh', skipOffstage: false), findsNothing);

      // Guru lain masuk di HP yang sama.
      murid = const ['Umar Lain'];
      data
        ..['/auth/staff/google'] = {'token': 'baru', 'user': guruContoh()}
        ..['/dashboard'] = berandaGuruContoh(kelas: satuKelas);
      await ketuk(tester, 'Masuk dengan Google');
      await ketuk(tester, 'Kelas');
      expect(find.text('Umar Lain'), findsOneWidget);
      expect(find.text('Asman Contoh'), findsNothing);
      expect(find.text('1 hadir'), findsOneWidget);
    });
  });

  group('kelas', () {
    testWidgets('yang hanya satu langsung terbuka tanpa pilihan', (
      tester,
    ) async {
      await buka(tester);
      expect(find.text('TK A1'), findsOneWidget);
      expect(find.byTooltip('Ganti kelas'), findsNothing);
    });

    testWidgets('lebih dari satu dibuka dari Beranda atau dipilih', (
      tester,
    ) async {
      await buka(tester, kelas: duaKelas, keKelas: false);
      await ketuk(tester, 'TK B2');
      expect(find.text('Zaki Contoh'), findsOneWidget);
      await tester.tap(find.byTooltip('Ganti kelas'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'TK A1');
      expect(find.text('Asman Contoh'), findsOneWidget);
    });

    testWidgets('kelas yang dipilih bertahan sesudah membuka data murid', (
      tester,
    ) async {
      await buka(tester, kelas: duaKelas, keKelas: false);
      await ketuk(tester, 'TK B2');
      await ketuk(tester, 'Murid');
      await ketuk(tester, 'Zaki Contoh');
      expect(find.text('Data Murid'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Zaki Contoh'), findsOneWidget);
    });

    testWidgets('guru tanpa kelas diberi tahu siapa yang menentukan', (
      tester,
    ) async {
      await buka(tester, kelas: const []);
      expect(find.textContaining('Anda belum mengampu kelas'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
    });
  });

  group('data murid', () {
    Future<void> bukaMurid(
      WidgetTester tester, {
      Map<String, dynamic>? detail,
    }) async {
      await buka(tester, detail: detail);
      await ketuk(tester, 'Murid');
      await ketuk(tester, 'Asman Contoh');
    }

    testWidgets('wali dihubungi lewat WhatsApp atau telepon', (tester) async {
      await bukaMurid(tester);
      expect(find.text('Ibu, 081200000002'), findsOneWidget);
      expect(find.text('Ayah, 081200000001'), findsOneWidget);
      await tester.tap(find.text('WhatsApp').first);
      await tester.tap(find.text('Telepon').first);
      await tester.pumpAndSettle();
      expect(layar.tautan.dibuka.map((u) => '$u'), [
        'https://wa.me/6281200000002',
        'tel:081200000002',
      ]);
      expect(find.text('Alergi udang'), findsOneWidget);
      expect(find.textContaining('3374'), findsNothing);
      expect(
        find.textContaining(RegExp(r'\bweb\b', caseSensitive: false)),
        findsNothing,
      );
    });

    testWidgets('NIS, dan panggilan hanya kalau belum ada di namanya', (
      tester,
    ) async {
      await buka(tester);
      final kelas = kelasContoh();
      (kelas['murid'] as List).cast<Map<String, dynamic>>()
        ..[0]['nis'] = 'TA20260001'
        ..[1]['nis'] = 'TA20260002'
        ..[1]['nama_panggilan'] = 'Neng'
        ..[2]['nis'] = null;
      data['/kelas/1'] = kelas;
      await ketuk(tester, 'Murid');
      expect(find.text('Asman Contoh'), findsOneWidget);
      expect(find.text('NIS TA20260001'), findsOneWidget);
      expect(find.text('Neng, NIS TA20260002'), findsOneWidget);
      expect(find.text('Belum ada NIS'), findsOneWidget);
    });

    testWidgets('tanpa nomor HP wali', (tester) async {
      await bukaMurid(
        tester,
        detail: dataAnakContoh(
          wali: [waliContoh(noHp: null)],
          orangTua: {'ayah': null, 'ibu': null, 'wali': null},
        ),
      );
      expect(find.textContaining('Belum ada nomor HP wali'), findsOneWidget);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Telepon'), findsNothing);
    });

    testWidgets('telepon rumah tidak menawarkan WhatsApp', (tester) async {
      await bukaMurid(
        tester,
        detail: dataAnakContoh(
          wali: [waliContoh(noHp: '024 351 2345')],
          orangTua: {'ayah': null, 'ibu': null, 'wali': null},
        ),
      );
      expect(find.text('WhatsApp'), findsNothing);
      await ketuk(tester, 'Telepon');
      expect('${layar.tautan.dibuka.single}', 'tel:0243512345');
    });
  });

  group('rekap', () {
    testWidgets('jumlah tiap murid, dan bulan lalu bisa dibuka', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Rekap');
      expect(find.text('18 hari tercatat'), findsOneWidget);
      expect(find.text('17 hadir, 1 sakit'), findsOneWidget);
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(layar.terakhir('/kelas/1/absensi-murid/rekap').queryParameters, {
        'bulan': iso(DateTime(hariIni.year, hariIni.month - 1)).substring(0, 7),
      });
    });

    testWidgets('bulan yang belum dicatat, dan dimuat lagi sesudah menyimpan', (
      tester,
    ) async {
      await buka(tester);
      data['/kelas/1/absensi-murid/rekap'] = rekapMuridContoh(hari: 0);
      await ketuk(tester, 'Rekap');
      expect(find.textContaining('Belum ada absensi'), findsOneWidget);
      data['/kelas/1/absensi-murid/rekap'] = rekapMuridContoh(hari: 1);
      await ketuk(tester, 'Catat Absensi Hari Ini');
      await ketuk(tester, 'Simpan Absensi');
      await ketuk(tester, 'Rekap');
      expect(find.text('1 hari tercatat'), findsOneWidget);
    });
  });

  final tigaPuluh = [
    for (var i = 1; i <= 30; i++) 'Muhammad Alfarizi Ramadhan $i',
  ];
  for (final (nama, siapkan) in <(String, Future<void> Function(WidgetTester))>[
    ('absensi', (_) async {}),
    (
      'absensi yang sedang diisi',
      (t) async {
        // Di layar kecil daftarnya belum dibangun sebelum digulir.
        await t.scrollUntilVisible(
          find.text(tigaPuluh[1]),
          100,
          scrollable: find
              .descendant(
                of: find.byType(IsianAbsensi),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await ketuk(t, tigaPuluh[1]);
        await ketuk(t, 'Sakit');
      },
    ),
    ('absensi yang tersimpan', (t) => ketuk(t, 'Simpan Absensi')),
    (
      'absensi yang gagal disimpan',
      (t) async {
        putus = true;
        await ketuk(t, 'Simpan Absensi');
      },
    ),
    ('daftar murid', (t) => ketuk(t, 'Murid')),
    (
      'data murid',
      (t) async {
        await ketuk(t, 'Murid');
        await ketuk(t, tigaPuluh.first);
      },
    ),
    ('rekap', (t) => ketuk(t, 'Rekap')),
  ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      murid = tigaPuluh;
      await buka(tester, kelas: duaKelas, ukuran: const Size(360, 800));
      await siapkan(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });

    testWidgets('$nama: muat di HP kecil dengan huruf dua kali lipat', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      murid = tigaPuluh;
      await buka(tester, kelas: duaKelas, ukuran: const Size(320, 568));
      await siapkan(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'tanggal dan keterangan terpisah dari isi lain bagi pembaca layar',
    (tester) async {
      final semantik = tester.ensureSemantics();
      await buka(tester);
      await ketuk(tester, 'Asman Contoh');
      await ketuk(tester, 'Sakit');
      for (final f in [
        find.text(formatTanggal(hariIni)),
        find.byType(EditableText),
      ]) {
        expect(tester.getSemantics(f).rect.height, lessThan(80));
      }
      semantik.dispose();
    },
  );

  testWidgets('tombol simpan terlihat tanpa menggulir kelas 30 murid', (
    tester,
  ) async {
    murid = tigaPuluh;
    await buka(tester, ukuran: const Size(360, 640));
    expect(find.text('Simpan Absensi').hitTestable(), findsOneWidget);
    expect(find.text(tigaPuluh.first).hitTestable(), findsOneWidget);
  });

  for (final animasi in [true, false]) {
    testWidgets(
      'pilihan murid di tepi bawah bergulir ke atas tombol simpan, animasi $animasi',
      (tester) async {
        if (!animasi) matikanAnimasi(tester);
        murid = tigaPuluh;
        await buka(tester, ukuran: const Size(360, 640));
        final terlihat = [
          for (final m in tigaPuluh)
            if (find.text(m).hitTestable().evaluate().isNotEmpty) m,
        ];
        await tester.tap(find.text(terlihat.last));
        await tester.pumpAndSettle();
        expect(find.text('Alpa').hitTestable(), findsOneWidget);
      },
    );
  }

  testWidgets('selama mengetik keterangan, tombol simpan menepi', (
    tester,
  ) async {
    murid = tigaPuluh;
    await buka(tester, ukuran: const Size(360, 640));
    await ketuk(tester, tigaPuluh.first);
    await ketuk(tester, 'Izin');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(find.byType(TombolKirim), findsNothing);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.byType(TombolKirim), findsOneWidget);
  });
}
