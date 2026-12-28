import 'package:app/data/services/klien_api.dart';
import 'package:app/ui/beranda/pemilih_anak.dart';
import 'package:app/ui/core/kartu.dart';
import 'package:app/ui/core/tema/ukuran.dart';
import 'package:app/ui/kabar/baris_pengumuman.dart';
import 'package:app/utils/format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/gerak_uji.dart';
import '../../testing/layar_uji.dart';

void main() {
  final agenda = berandaContoh()['agenda_mendatang'] as List;
  Map<String, Object?> isi() => {
    '/auth/me': userContoh(),
    '/dashboard': berandaContoh(
      kegiatan: [kegiatanContoh()],
      pengumuman: [pengumumanContoh()],
    ),
    '/notifikasi/belum-dibaca': {'jumlah': 2},
    '/notifikasi': [
      notifikasiContoh(),
      notifikasiContoh(id: 'b2', judul: 'PPDB', url: '/dashboard/ppdb/3'),
    ],
    '/notifikasi/a1/baca': null,
    '/notifikasi/baca-semua': null,
    '/kegiatan': [
      kegiatanContoh(),
      kegiatanContoh(id: 6, judul: 'Senam pagi', jumlahFoto: 0),
    ],
    '/kegiatan/5': kegiatanContoh(),
    '/pengumuman': [
      pengumumanContoh(disematkan: true, lampiran: lampiranPdfContoh),
    ],
    '/pengumuman/7': pengumumanContoh(lampiran: lampiranPdfContoh),
    'http://uji/media/surat': 'pdf',
    '/agenda': agenda,
    '/tagihan/181': {...tagihanContoh(), 'pembayaran': <Object>[]},
  };

  testWidgets('beranda menampilkan kegiatan, pengumuman, dan notifikasi', (
    tester,
  ) async {
    await LayarUji.buka(tester, isi(), ukuran: const Size(360, 2000));

    expect(find.text('2 notifikasi belum dibaca'), findsOneWidget);
    expect(find.text('Membatik daun'), findsOneWidget);
    expect(find.text('+1 foto'), findsOneWidget);
    expect(find.text('Isi formulir di tautan ini. Baju putih Bekal'), findsOne);

    await tester.tap(find.bySemanticsLabel('Lihat semua Pengumuman'));
    await tester.pumpAndSettle();
    expect(find.text('Disematkan sekolah'), findsOneWidget);
    expect(find.text('20 Desember 2026, ada lampiran'), findsOneWidget);
  });

  testWidgets('kartu utama di bawah blok hijau, kotak daftar tidak mepet', (
    tester,
  ) async {
    final data = isi();
    data['/pengumuman'] = [
      pengumumanContoh(),
      pengumumanContoh(id: 8, judul: 'Libur'),
    ];
    await LayarUji.buka(tester, data);
    final bawahHijau = tester.getBottomLeft(find.byType(PemilihAnak)).dy + 16;
    expect(
      tester.getTopLeft(find.byType(KartuUtama)).dy,
      greaterThanOrEqualTo(bawahHijau + 20),
    );

    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Pengumuman');
    final kotak = find.byType(BarisPengumuman);
    expect(
      tester.getTopLeft(kotak.at(1)).dy - tester.getBottomLeft(kotak.first).dy,
      Ukuran.antarKotak,
    );
  });

  testWidgets('pil yang diketuk memberi getar pilihan, sekali', (tester) async {
    await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    final getar = catatGetar(tester);
    await ketuk(tester, 'Pengumuman');
    expect(getar, [getarPilihan]);
    await ketuk(tester, 'Pengumuman');
    expect(getar, [getarPilihan]);
  });

  testWidgets('Lihat Detail membuka isi pengumuman', (tester) async {
    await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Pengumuman');
    await ketuk(tester, 'Lihat Detail');
    expect(find.text('PDF, 240 KB'), findsOneWidget);
  });

  testWidgets('tautan bagian berpindah walau Kabar sudah terbuka', (
    tester,
  ) async {
    await LayarUji.buka(tester, isi(), ukuran: const Size(360, 2000));
    await ketuk(tester, 'Kabar');
    expect(find.text('Senam pagi'), findsOneWidget);

    await ketuk(tester, 'Beranda');
    await tester.tap(find.bySemanticsLabel('Lihat semua Agenda sekolah'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bulan berikutnya'), findsOneWidget);
  });

  testWidgets(
    'tautan ke bagian yang sama tetap berpindah sesudah pil digeser',
    (tester) async {
      await LayarUji.buka(tester, isi(), ukuran: const Size(360, 2000));
      final bulan = find.byTooltip('Bulan berikutnya');
      for (final pindah in [
        () => ketuk(tester, 'Kegiatan'),
        () async {
          await tester.fling(
            find.byType(TabBarView),
            const Offset(300, 0),
            1000,
          );
          await tester.pumpAndSettle();
        },
      ]) {
        await ketuk(tester, 'Beranda');
        await tester.tap(find.bySemanticsLabel('Lihat semua Agenda sekolah'));
        await tester.pumpAndSettle();
        expect(bulan, findsOneWidget);
        await pindah();
        expect(bulan, findsNothing);
      }
      await ketuk(tester, 'Beranda');
      await tester.tap(find.bySemanticsLabel('Lihat semua Agenda sekolah'));
      await tester.pumpAndSettle();
      expect(bulan, findsOneWidget);
    },
  );

  testWidgets('pil yang terakhir dibuka bertahan saat pindah tab', (
    tester,
  ) async {
    await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Agenda');
    await ketuk(tester, 'Beranda');
    await ketuk(tester, 'Kabar');
    expect(find.byTooltip('Bulan berikutnya'), findsOneWidget);
    await ketuk(tester, 'Kabar');
    expect(find.byTooltip('Bulan berikutnya'), findsOneWidget);
  });

  testWidgets('kegiatan: detail lalu foto selayar penuh', (tester) async {
    await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Membatik daun');

    expect(find.text('Tema Lingkunganku, dari Bu Sari'), findsOneWidget);
    expect(find.text('Memilih daun'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel(RegExp('Foto 2 dari 2, Membatik daun')).first,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 dari 2'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Tema Lingkunganku, dari Bu Sari'), findsOneWidget);
  });

  testWidgets('foto selayar penuh tertutup saat server menolak sesi', (
    tester,
  ) async {
    final layar = await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Membatik daun');
    await tester.tap(
      find.bySemanticsLabel(RegExp('Foto 2 dari 2, Membatik daun')).first,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 dari 2'), findsOneWidget);

    layar.adaptor.balas = (_) =>
        balasanJson(gagal('UNAUTHENTICATED'), status: 401);
    ProviderScope.containerOf(tester.element(find.byType(CloseButton)))
        .read(klienApiProvider)
        .get('/auth/me', (_) {})
        .ignore();
    await tester.pumpAndSettle();

    expect(find.text('2 dari 2'), findsNothing);
    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    expect(layar.pembuka.dibersihkan, 1);
  });

  testWidgets('kegiatan berikutnya ditambahkan ke daftar', (tester) async {
    final layar = await LayarUji.buka(tester, isi());
    final biasa = layar.adaptor.balas;
    layar.adaptor.balas = (p) => p.path == '/kegiatan'
        ? balasanJson({
            'success': true,
            'data': [
              kegiatanContoh(
                id: 100 + (p.queryParameters['page'] as int),
                judul: 'Halaman ${p.queryParameters['page']}',
                jumlahFoto: 0,
              ),
            ],
            'meta': {'last_page': 2},
          })
        : biasa(p);
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Tampilkan Lebih Banyak');

    expect(find.text('Halaman 1'), findsOneWidget);
    expect(find.text('Halaman 2'), findsOneWidget);
    expect(find.text('Tampilkan Lebih Banyak'), findsNothing);
  });

  testWidgets('pengumuman: isi, tautan, dan lampiran PDF', (tester) async {
    final layar = await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Pengumuman');
    await ketuk(tester, 'Pentas akhir tahun');

    expect(find.text('2.'), findsOneWidget);
    expect(find.text('PDF, 240 KB'), findsOneWidget);

    await tester.tapOnText(find.textRange.ofSubstring('tautan ini'));
    await tester.pumpAndSettle();
    expect(layar.tautan.dibuka, [Uri.parse('https://contoh.test/form')]);

    await ketuk(tester, 'Buka');
    expect(layar.pembuka.dibuka, ['lampiran-pengumuman-7.pdf']);
  });

  testWidgets('agenda berpindah bulan', (tester) async {
    final layar = await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Agenda');
    final kini = sekarangDiSekolah();
    expect(find.text(formatBulan(kini)), findsOneWidget);
    expect(find.text('Libur semester 1'), findsOneWidget);

    layar.adaptor.balas = backend({'/agenda': <Object>[]});
    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    expect(
      find.text(formatBulan(DateTime(kini.year, kini.month + 1))),
      findsOneWidget,
    );
    expect(find.text('Tidak ada agenda sekolah di bulan ini.'), findsOneWidget);
  });

  testWidgets('notifikasi membuka halamannya dan ditandai dibaca', (
    tester,
  ) async {
    final layar = await LayarUji.buka(tester, isi());
    await ketuk(tester, 'Kabar');
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Belum dibaca')), findsNWidgets(2));

    await ketuk(tester, 'Tagihan baru');
    expect(find.text('Nomor tagihan'), findsOneWidget);
    expect(layar.jumlah('/notifikasi/a1/baca'), 1);

    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Tandai Semua Dibaca');
    expect(find.bySemanticsLabel(RegExp('Belum dibaca')), findsNothing);
    expect(find.text('Tandai Semua Dibaca'), findsNothing);
  });

  testWidgets('semuanya kosong punya kalimatnya sendiri', (tester) async {
    await LayarUji.buka(tester, {
      '/auth/me': userContoh(),
      '/dashboard': berandaContoh(agenda: []),
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      for (final p in ['/kegiatan', '/pengumuman', '/agenda', '/notifikasi'])
        p: <Object>[],
    });
    await ketuk(tester, 'Kabar');
    expect(find.textContaining('Belum ada kegiatan.'), findsOneWidget);
    await ketuk(tester, 'Pengumuman');
    expect(find.textContaining('Belum ada pengumuman'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada notifikasi.'), findsOneWidget);
  });

  final langkah = <String, Future<void> Function(WidgetTester)>{
    'beranda': (_) async {},
    'kegiatan': (t) => ketuk(t, 'Kabar'),
    'detail kegiatan': (t) async {
      await ketuk(t, 'Kabar');
      await ketuk(t, 'Membatik daun');
    },
    'pengumuman': (t) async {
      await ketuk(t, 'Kabar');
      await ketuk(t, 'Pengumuman');
    },
    'detail pengumuman': (t) async {
      await ketuk(t, 'Kabar');
      await ketuk(t, 'Pengumuman');
      await ketuk(t, 'Pentas akhir tahun');
    },
    'agenda': (t) async {
      await ketuk(t, 'Kabar');
      await ketuk(t, 'Agenda');
    },
    'notifikasi': (t) async {
      await ketuk(t, 'Kabar');
      await t.tap(find.byIcon(Icons.notifications_outlined));
      await t.pumpAndSettle();
    },
  };
  for (final MapEntry(key: nama, value: jalan) in langkah.entries) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await LayarUji.buka(tester, isi());
      await jalan(tester);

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
      await LayarUji.buka(tester, isi(), ukuran: const Size(320, 568));
      await jalan(tester);

      expect(tester.takeException(), isNull);
    });
  }
}
