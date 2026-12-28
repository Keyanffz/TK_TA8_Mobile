import 'dart:async';

import 'package:app/data/services/push_hp.dart';
import 'package:app/domain/models/kegiatan.dart';
import 'package:app/ui/core/form/kolom_ketuk.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/ui/kabar/isian_kegiatan_view_model.dart';
import 'package:app/utils/format.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/gerak_uji.dart';
import '../../../testing/hp_palsu.dart';
import '../../../testing/layar_uji.dart';
import '../../../testing/push_palsu.dart';

void main() {
  late KameraPalsu kamera;
  late PushPalsu push;
  late LayarUji layar;
  late Map<String, Object?> data;

  /// Menggantikan balasan untuk kiriman, selain GET.
  ResponseBody Function(RequestOptions p)? terima;

  const satuKelas = [
    {'id': 1, 'nama': 'TK A1', 'jumlah_murid': 15},
  ];

  setUp(() {
    kamera = KameraPalsu();
    push = PushPalsu(keadaan: IzinPush.tidakTersedia, alamatHp: null);
    terima = null;
    data = {
      '/auth/me': guruContoh(),
      '/dashboard': berandaGuruContoh(kelas: satuKelas),
      '/absensi/hari-ini': absensiHariIniContoh(),
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      '/kegiatan': [kegiatanContoh(guru: 2, jumlahFoto: 0)],
      '/kegiatan/5': kegiatanContoh(guru: 2),
      '/kegiatan/9': kegiatanContoh(
        id: 9,
        judul: 'Menanam',
        jumlahFoto: 0,
        guru: 2,
      ),
      '/pengumuman/7': pengumumanContoh(),
    };
  });

  tearDown(() => kamera.buangKegiatan());

  Future<void> buka(
    WidgetTester tester, {
    Size ukuran = const Size(360, 1300),
  }) async {
    layar = await LayarUji.buka(
      tester,
      data,
      ukuran: ukuran,
      kamera: kamera,
      push: push,
    );
    layar.adaptor.balas = (p) =>
        p.method == 'GET' || terima == null ? backend(data)(p) : terima!(p);
  }

  Future<void> bukaTambah(
    WidgetTester tester, {
    Size ukuran = const Size(360, 1300),
  }) async {
    await buka(tester, ukuran: ukuran);
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Tambah Kegiatan');
  }

  Future<void> bukaDetail(
    WidgetTester tester, {
    Size ukuran = const Size(360, 1300),
  }) async {
    await buka(tester, ukuran: ukuran);
    await ketuk(tester, 'Kabar');
    await ketuk(tester, 'Membatik daun');
  }

  Future<void> tulis(WidgetTester tester, String label, String teks) async {
    await tester.enterText(find.widgetWithText(KolomTeks, label), teks);
    await tester.pumpAndSettle();
  }

  Iterable<RequestOptions> kiriman() =>
      layar.adaptor.permintaan.where((p) => p.method != 'GET');

  FormData terkirim() => kiriman().last.data as FormData;

  Finder petak() => find.byIcon(Icons.close_rounded);

  group('tambah', () {
    testWidgets('satu kelas langsung dipilihkan, hasilnya halaman kegiatan', (
      tester,
    ) async {
      terima = (_) => balasanJson(sukses({'id': 9}), status: 201);
      await bukaTambah(tester);
      expect(find.textContaining('Untuk TK A1.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text(formatTanggal(hariIniDiSekolah())), findsOneWidget);

      await tulis(tester, 'Judul', ' Menanam ');
      await tulis(tester, 'Cerita (opsional)', 'Kacang hijau di gelas.');
      await ketuk(tester, 'Pilih dari Galeri');
      expect(petak(), findsNWidgets(3));
      await ketuk(tester, 'Simpan Kegiatan');

      expect(Map.fromEntries(terkirim().fields), {
        'kelas_id': '1',
        'judul': 'Menanam',
        'tema': '',
        'tanggal': tanggalApi(hariIniDiSekolah()),
        'deskripsi': 'Kacang hijau di gelas.',
      });
      expect(terkirim().files, hasLength(3));
      expect(layar.jumlah('/kegiatan/9'), 1);
      expect(find.text('Kegiatan tersimpan.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      // Daftarnya dimuat ulang, dan fotonya tidak ditinggal di HP.
      expect(kamera.kegiatanDibuang, 1);
      expect(layar.jumlah('/kegiatan'), greaterThan(1));
    });

    testWidgets('tanpa foto juga bisa', (tester) async {
      terima = (_) => balasanJson(sukses({'id': 9}), status: 201);
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await ketuk(tester, 'Simpan Kegiatan');
      expect(terkirim().files, isEmpty);
      expect(find.text('Menanam'), findsOneWidget);
    });

    testWidgets('beberapa kelas: kelasnya wajib dipilih', (tester) async {
      data['/dashboard'] = berandaGuruContoh();
      terima = (_) => balasanJson(sukses({'id': 9}), status: 201);
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await ketuk(tester, 'Simpan Kegiatan');
      expect(find.text('Pilih kelas.'), findsOneWidget);
      expect(kiriman(), isEmpty);

      await tester.tap(find.byType(KolomPilihan));
      await tester.pumpAndSettle();
      await ketuk(tester, 'TK A2');
      expect(find.text('Pilih kelas.'), findsNothing);
      await ketuk(tester, 'Simpan Kegiatan');
      expect(
        terkirim().fields.firstWhere((f) => f.key == 'kelas_id').value,
        '2',
      );
    });

    testWidgets('judul wajib, galatnya hilang begitu diisi', (tester) async {
      await bukaTambah(tester);
      await ketuk(tester, 'Simpan Kegiatan');
      expect(find.text('Judul wajib diisi.'), findsOneWidget);
      await tulis(tester, 'Judul', 'M');
      expect(find.text('Judul wajib diisi.'), findsNothing);
      expect(kiriman(), isEmpty);
    });

    testWidgets('tanggalnya dari kalender, paling akhir hari ini', (
      tester,
    ) async {
      await bukaTambah(tester);
      await ketuk(tester, formatTanggal(hariIniDiSekolah()));
      final kalender = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(kalender.lastDate, hariIniDiSekolah());
      expect(kalender.initialCalendarMode, DatePickerMode.day);
    });

    testWidgets('koneksi putus: isian dan foto tetap, lalu tersimpan', (
      tester,
    ) async {
      terima = koneksiPutus;
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await ketuk(tester, 'Ambil Foto');
      await ketuk(tester, 'Simpan Kegiatan');
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('Menanam'), findsOneWidget);
      expect(petak(), findsOneWidget);

      terima = (_) => balasanJson(sukses({'id': 9}), status: 201);
      await ketuk(tester, 'Simpan Kegiatan');
      expect(terkirim().files, hasLength(1));
      expect(find.text('Kegiatan tersimpan.'), findsOneWidget);
    });

    testWidgets('selama mengirim, isian terkunci dan halamannya menetap', (
      tester,
    ) async {
      terima = (_) => balasanJson(sukses({'id': 9}), status: 201);
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await ketuk(tester, 'Ambil Foto');
      final balasan = Completer<void>();
      layar.adaptor.tahan = balasan.future;
      await tester.tap(find.text('Simpan Kegiatan'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Menyimpan...'), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus foto 1'), warnIfMissed: false);
      await tester.tap(find.text('Menanam'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.testTextInput.isVisible, isFalse);
      expect(petak(), findsOneWidget);
      expect(find.text('Buang isian ini?'), findsNothing);

      balasan.complete();
      await tester.pumpAndSettle();
      expect(find.text('Kegiatan tersimpan.'), findsOneWidget);
    });

    testWidgets('penolakan backend ditulis di isiannya', (tester) async {
      terima = (_) => balasanJson(
        gagal(
          'VALIDATION_ERROR',
          errors: {
            'judul': ['Judul terlalu panjang.'],
            'foto.1': ['Foto harus berupa gambar.'],
            'kelas_id': ['Anda hanya bisa mencatat untuk kelas Anda.'],
          },
        ),
        status: 422,
      );
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await ketuk(tester, 'Simpan Kegiatan');
      expect(find.text('Judul terlalu panjang.'), findsOneWidget);
      expect(find.text('Foto harus berupa gambar.'), findsOneWidget);
      // Kelasnya tidak ditanyakan, jadi pesannya di atas tombol.
      expect(find.textContaining('hanya bisa mencatat'), findsOneWidget);
    });

    testWidgets('sepuluh foto sekali kirim, yang dilepas bisa diganti', (
      tester,
    ) async {
      kamera.jumlahGaleri = 10;
      await bukaTambah(tester);
      await ketuk(tester, 'Pilih dari Galeri');
      expect(petak(), findsNWidgets(10));
      expect(find.text('Ambil Foto'), findsNothing);
      expect(find.textContaining('Sudah 10 foto.'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus foto 4'));
      await tester.pumpAndSettle();
      expect(petak(), findsNWidgets(9));
      expect(find.text('Ambil Foto'), findsOneWidget);
    });

    testWidgets('keluar di tengah pengisian ditanyakan dulu', (tester) async {
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Buang isian ini?'), findsOneWidget);
      await ketuk(tester, 'Kembali');
      expect(find.text('Menanam'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await ketuk(tester, 'Buang');
      expect(find.text('Tambah Kegiatan'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(kiriman(), isEmpty);
    });

    testWidgets('keluar tanpa mengisi tidak ditanyakan', (tester) async {
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'M');
      await tulis(tester, 'Judul', '');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('notifikasi yang diketuk tidak membuang isian diam-diam', (
      tester,
    ) async {
      push = PushPalsu();
      data['/perangkat'] = null;
      data['/notifikasi/a1/baca'] = null;
      await bukaTambah(tester);
      await tulis(tester, 'Judul', 'Menanam');
      push.diketuk.add((id: 'a1', url: '/mudarris/pengumuman/7'));
      await tester.pumpAndSettle();
      expect(find.text('Buang isian ini?'), findsOneWidget);
      await ketuk(tester, 'Kembali');
      expect(find.text('Menanam'), findsOneWidget);

      push.diketuk.add((id: 'a1', url: '/mudarris/pengumuman/7'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'Buang');
      expect(layar.jumlah('/pengumuman/7'), 1);
    });

    testWidgets(
      'app dimatikan Android selama kamera terbuka: isiannya lanjut',
      (tester) async {
        kamera.sisa = (
          untuk: DrafKegiatan(
            kelas: 1,
            isian: (
              judul: 'Menanam',
              tema: 'Tanaman',
              tanggal: DateTime(2026, 12, 18),
              cerita: '',
            ),
            foto: [kamera.foto()],
          ).keTeks(),
          foto: [kamera.foto()],
        );
        await buka(tester);
        expect(find.text('Menanam'), findsOneWidget);
        expect(find.text('18 Desember 2026'), findsOneWidget);
        expect(petak(), findsNWidgets(2));

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('Buang isian ini?'), findsOneWidget);
      },
    );

    testWidgets('foto lampiran yang tertinggal tidak membuka alur apa pun', (
      tester,
    ) async {
      kamera.sisa = (untuk: 'lampiran', foto: [KameraPalsu.berkas()]);
      await buka(tester);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(kamera.dibuang, 1);
    });
  });

  group('siapa yang bisa', () {
    testWidgets('tetap ditawari sesudah app dibuka kembali', (tester) async {
      await buka(tester);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await ketuk(tester, 'Kabar');
      expect(find.text('Tambah Kegiatan'), findsOneWidget);
    });

    testWidgets('guru tanpa kelas tidak ditawari', (tester) async {
      data['/dashboard'] = berandaGuruContoh(kelas: const []);
      await buka(tester);
      await ketuk(tester, 'Kabar');
      expect(find.text('Membatik daun'), findsOneWidget);
      expect(find.text('Tambah Kegiatan'), findsNothing);
    });

    testWidgets('wali hanya melihat', (tester) async {
      data['/auth/me'] = userContoh();
      data['/dashboard'] = berandaContoh();
      await bukaDetail(tester);
      expect(find.text('Hapus'), findsNothing);
      expect(find.text('Ubah'), findsNothing);
    });

    testWidgets('kegiatan guru lain hanya bisa dilihat', (tester) async {
      data['/kegiatan/5'] = kegiatanContoh(guru: 8);
      await bukaDetail(tester);
      expect(find.text('Ubah'), findsNothing);
    });

    testWidgets('Kepala Sekolah mengurus semua, dari semua kelas', (
      tester,
    ) async {
      data['/auth/me'] = kepalaSekolahContoh();
      data['/dashboard'] = berandaKepalaSekolahContoh();
      data['/kegiatan/5'] = kegiatanContoh(guru: 8);
      data['/kelas'] = [
        kelasDaftarContoh(1, 'TK A1'),
        kelasDaftarContoh(4, 'TK B2'),
      ];
      await bukaDetail(tester);
      expect(find.text('Ubah'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await ketuk(tester, 'Tambah Kegiatan');
      await tester.tap(find.byType(KolomPilihan));
      await tester.pumpAndSettle();
      expect(find.text('TK B2'), findsOneWidget);
    });
  });

  group('ubah dan hapus', () {
    testWidgets('isinya terisi, dan hanya yang berubah yang dikirim', (
      tester,
    ) async {
      terima = (_) => balasanJson(sukses(null));
      await bukaDetail(tester);
      await ketuk(tester, 'Ubah');
      expect(find.text('Lingkunganku'), findsOneWidget);
      expect(find.text('18 Desember 2026'), findsOneWidget);
      expect(petak(), findsNWidgets(2));

      await tester.tap(find.byTooltip('Hapus foto 1'));
      await tester.pumpAndSettle();
      await ketuk(tester, 'Ambil Foto');
      expect(petak(), findsNWidgets(2));
      await tulis(tester, 'Tema (opsional)', '');
      await ketuk(tester, 'Simpan Perubahan');

      expect(kiriman().map((p) => '${p.method} ${p.path}'), [
        'PUT /kegiatan/5',
        'DELETE /kegiatan-foto/51',
        'POST /kegiatan/5/foto',
      ]);
      expect((kiriman().first.data as Map)['tema'], '');
      expect(find.text('Perubahan tersimpan.'), findsOneWidget);
      expect(find.text('Ubah'), findsOneWidget);
    });

    testWidgets('tanpa perubahan bisa langsung kembali', (tester) async {
      await bukaDetail(tester);
      expect(
        tester.getTopLeft(find.text('Ubah')).dx,
        tester.getTopLeft(find.text('Membatik daun')).dx,
      );
      await ketuk(tester, 'Ubah');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Hapus'), findsOneWidget);
    });

    testWidgets('hapus ditanyakan dulu, lalu kembali ke daftar', (
      tester,
    ) async {
      terima = (_) => balasanJson({...sukses(null), 'message': 'Dihapus.'});
      await bukaDetail(tester);
      await ketuk(tester, 'Hapus');
      expect(
        find.textContaining('Kegiatan ini beserta fotonya juga akan hilang'),
        findsOneWidget,
      );
      await ketuk(tester, 'Batal');
      expect(kiriman(), isEmpty);

      data['/kegiatan'] = <Object>[];
      await ketuk(tester, 'Hapus');
      await tester.tap(find.text('Hapus').last);
      await tester.pumpAndSettle();
      expect(kiriman().single.path, '/kegiatan/5');
      expect(find.text('Kegiatan dihapus.'), findsOneWidget);
      expect(find.text('Belum ada kegiatan kelas.'), findsOneWidget);
    });

    testWidgets('gagal menghapus: sebabnya tampil dan kegiatannya tetap', (
      tester,
    ) async {
      terima = koneksiPutus;
      await bukaDetail(tester);
      await ketuk(tester, 'Hapus');
      await tester.tap(find.text('Hapus').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
    });
  });

  test('isian dari kegiatan yang tema dan ceritanya kosong', () {
    final kosong = Kegiatan.fromJson({
      ...kegiatanContoh(),
      'tema': null,
      'deskripsi': null,
    });
    expect((kosong.isian.tema, kosong.isian.cerita), ('', ''));
  });

  Future<void> formTerisi(WidgetTester tester, Size ukuran) async {
    data['/dashboard'] = berandaGuruContoh();
    await bukaTambah(tester, ukuran: ukuran);
    await ketuk(tester, 'Pilih dari Galeri');
    await ketuk(tester, 'Simpan Kegiatan');
  }

  for (final (nama, siapkan)
      in <(String, Future<void> Function(WidgetTester, Size))>[
        (
          'daftar guru',
          (t, u) async {
            await buka(t, ukuran: u);
            await ketuk(t, 'Kabar');
          },
        ),
        ('formulir baru', (t, u) => bukaTambah(t, ukuran: u)),
        ('formulir berfoto dengan galat', formTerisi),
        ('detail milik sendiri', (t, u) => bukaDetail(t, ukuran: u)),
        (
          'ubah',
          (t, u) async {
            await bukaDetail(t, ukuran: u);
            await ketuk(t, 'Ubah');
          },
        ),
      ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await siapkan(tester, const Size(360, 1300));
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
      await siapkan(tester, const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tanpa galat layout saat animasi HP mati', (tester) async {
    matikanAnimasi(tester);
    await formTerisi(tester, const Size(360, 800));
    expect(tester.takeException(), isNull);
  });
}
