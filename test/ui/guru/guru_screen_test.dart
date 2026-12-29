import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:app/ui/core/form/tombol_kirim.dart';
import 'package:app/ui/core/kartu.dart';
import 'package:app/ui/core/lencana_status.dart';
import 'package:app/ui/guru/foto_absensi.dart';
import 'package:app/utils/format.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/adaptor_palsu.dart';
import '../../../testing/data_contoh.dart';
import '../../../testing/gerak_uji.dart';
import '../../../testing/hp_palsu.dart';
import '../../../testing/layar_uji.dart';

void main() {
  final hariIni = hariIniDiSekolah();
  final kemarin = DateTime(hariIni.year, hariIni.month, hariIni.day - 1);
  final malamIni = '${tanggalApi(hariIni)}T23:59:59+07:00';
  const pesanSukses = 'Kalimat dari backend.';

  late LayarUji layar;
  late KameraPalsu kamera;
  late Map<String, Object?> data;

  /// Isi `GET /absensi/harian` per tanggal, tanpa `tanggal`-nya.
  late Map<DateTime, Map<String, dynamic>> harian;
  Map<String, dynamic>? penolakan;
  bool putus = false;

  Map<String, dynamic> hadir(int id, {String jam = '06:58'}) =>
      absensiContoh(id: id, jam: jam);

  Map<String, dynamic> hari(
    List<Map<String, dynamic>> peserta, {
    bool hariKerja = true,
    bool libur = false,
    bool susulan = true,
  }) => absensiHarianContoh(
    hariKerja: hariKerja,
    libur: libur,
    bisaBeriSusulan: susulan,
    tanggalMulai: '2020-01-01',
    peserta: peserta,
  );

  final sendiri = pesertaContoh(1, 'Siti Aminah', jabatan: null);

  setUp(() {
    putus = false;
    penolakan = null;
    kamera = KameraPalsu();
    harian = {
      hariIni: hari([
        pesertaContoh(2, 'Ani Contoh', masuk: hadir(41)),
        pesertaContoh(3, 'Budi Contoh'),
        pesertaContoh(
          4,
          'Citra Contoh',
          masuk: absensiContoh(id: 43, status: 'terlambat', jam: '07:31'),
        ),
        sendiri,
      ]),
      kemarin: hari([
        pesertaContoh(
          2,
          'Ani Contoh',
          masuk: hadir(31),
          pulang: absensiContoh(id: 32, jenis: 'pulang', jam: '11:20'),
        ),
        pesertaContoh(3, 'Budi Contoh', masuk: hadir(33)),
      ]),
    };
  });

  ResponseBody balas(RequestOptions p) {
    if (p.path.endsWith('/foto')) {
      if (putus) koneksiPutus(p);
      return ResponseBody.fromBytes(
        KameraPalsu.berkas().readAsBytesSync(),
        200,
      );
    }
    if (p.path == '/absensi/harian') {
      final tanggal = p.queryParameters['tanggal'] as String;
      return balasanJson(
        sukses({
          ...harian[DateTime.parse(tanggal)] ?? hari([]),
          'tanggal': tanggal,
        }),
      );
    }
    if (p.method != 'GET' && p.path.startsWith('/absensi/')) {
      if (putus) koneksiPutus(p);
      if (penolakan case final isi?) return balasanJson(isi, status: 422);
      return balasanJson({...sukses(null), 'message': pesanSukses});
    }
    return backend(data)(p);
  }

  Future<void> buka(
    WidgetTester tester, {
    Size ukuran = const Size(360, 1300),
    bool keGuru = true,
  }) async {
    data = {
      '/auth/me': kepalaSekolahContoh(),
      '/dashboard': berandaKepalaSekolahContoh(),
      '/absensi/hari-ini': absensiHariIniContoh(),
      '/notifikasi/belum-dibaca': {'jumlah': 0},
      '/absensi': [
        absensiContoh(
          id: 90,
          tanggal: tanggalApi(kemarin),
          status: 'terlambat',
          jam: '07:31',
        ),
      ],
      '/guru': [
        for (final id in [2, 3])
          {
            'id': id,
            'user': {'id': id, 'no_hp': '08120000000$id'},
          },
      ],
      '/absensi/rekap': [
        rekapGuruContoh(2, 'Ani Contoh', hadir: 18, terlambat: 2),
        rekapGuruContoh(3, 'Budi Contoh', hadir: 17, tanpaPulang: 1),
      ],
    };
    layar = await LayarUji.buka(tester, data, ukuran: ukuran, kamera: kamera);
    layar.adaptor.balas = balas;
    // Beranda memuat absensi guru dari backend tiruan yang baru dipasang.
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    if (keGuru) await ketuk(tester, 'Guru');
  }

  Iterable<RequestOptions> kiriman() =>
      layar.adaptor.permintaan.where((p) => p.method != 'GET');

  /// Status di kartu utama detailnya, bukan di jumlah bulanan dan hari lainnya.
  Finder status(String teks) =>
      find.descendant(of: find.byType(KartuUtama), matching: find.text(teks));

  Finder namaDiDaftar() => find.descendant(
    of: find.byType(InkWell),
    matching: find.textContaining('Contoh'),
  );

  Future<void> mundurSehari(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Tanggal sebelumnya'));
    await tester.pumpAndSettle();
  }

  Future<void> tulisCatatan(WidgetTester tester, String teks) async {
    await tester.enterText(find.byType(KolomTeks), teks);
    await tester.pumpAndSettle();
  }

  group('daftar', () {
    testWidgets('terbuka dari Beranda, yang belum absen paling atas', (
      tester,
    ) async {
      await buka(tester, keGuru: false);
      expect(find.text('1 guru belum absen'), findsOneWidget);
      await ketuk(tester, 'Absensi guru hari ini');

      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('1 guru belum absen'), findsOneWidget);
      expect(find.text('1 hadir, 1 terlambat'), findsOneWidget);
      expect(
        [for (final e in namaDiDaftar().evaluate()) (e.widget as Text).data],
        ['Budi Contoh', 'Citra Contoh', 'Ani Contoh'],
      );
      expect(find.text('Masuk 06.58'), findsOneWidget);
    });

    testWidgets('absen Kepala Sekolah terpisah dan tidak ikut dihitung', (
      tester,
    ) async {
      await buka(tester);
      expect(find.text('Absensi Anda'), findsOneWidget);
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Belum Absen'), findsNWidgets(2));
      expect(find.text('1 guru belum absen'), findsOneWidget);
    });

    testWidgets('tanggal lain, lalu kembali ke tanggal itu dari detailnya', (
      tester,
    ) async {
      await buka(tester);
      await mundurSehari(tester);
      expect(find.text(formatHari(kemarin)), findsOneWidget);
      expect(find.text('Semua guru sudah tercatat'), findsOneWidget);
      expect(find.text('Masuk 06.58, tidak absen pulang'), findsOneWidget);

      await ketuk(tester, 'Budi Contoh');
      expect(find.text(formatHariTanggal(kemarin)), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text(formatHari(kemarin)), findsOneWidget);

      await tester.tap(find.byTooltip('Tanggal berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Hari ini'), findsOneWidget);
    });

    testWidgets('baris di Beranda selalu membuka absensi hari ini', (
      tester,
    ) async {
      await buka(tester);
      await mundurSehari(tester);
      await ketuk(tester, 'Rekap');
      await ketuk(tester, 'Beranda');
      await ketuk(tester, 'Absensi guru hari ini');
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('1 guru belum absen'), findsOneWidget);
    });

    testWidgets('hari libur menyebut sebabnya, juga di Beranda', (
      tester,
    ) async {
      harian[hariIni] = hari(
        [pesertaContoh(3, 'Budi Contoh'), sendiri],
        hariKerja: false,
        libur: true,
        susulan: false,
      );
      await buka(tester, keGuru: false);
      expect(find.text('Tidak ada absensi hari ini'), findsOneWidget);
      await ketuk(tester, 'Guru');
      expect(
        find.text('Tanggal ini libur sekolah sehingga tidak ada absensi.'),
        findsOneWidget,
      );
      expect(find.byType(LencanaStatus), findsNothing);
      expect(find.text('Absensi Anda'), findsNothing);
    });

    testWidgets('belum ada guru aktif', (tester) async {
      harian[hariIni] = hari([sendiri]);
      await buka(tester);
      expect(find.text('Belum ada guru yang akunnya aktif.'), findsOneWidget);
      expect(find.text('Absensi Anda'), findsOneWidget);
    });

    testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
      await buka(tester, keGuru: false);
      layar.adaptor.balas = (p) =>
          p.path == '/absensi/harian' ? koneksiPutus(p) : balas(p);
      await ketuk(tester, 'Guru');
      await mundurSehari(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      layar.adaptor.balas = balas;
      await ketuk(tester, 'Coba Lagi');
      expect(find.text('Semua guru sudah tercatat'), findsOneWidget);
    });

    testWidgets('daftar hari ini memuat ulang dirinya tiap menit', (
      tester,
    ) async {
      await buka(tester);
      harian[hariIni] = hari([
        pesertaContoh(3, 'Budi Contoh', masuk: hadir(50, jam: '07:05')),
      ]);
      await tester.pump(const Duration(seconds: 61));
      await tester.pumpAndSettle();
      expect(find.text('Semua guru sudah tercatat'), findsOneWidget);
      expect(find.text('Masuk 07.05'), findsOneWidget);

      await mundurSehari(tester);
      final sebelum = layar.jumlah('/absensi/harian');
      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();
      final kemarinSaja = layar.adaptor.permintaan
          .skip(sebelum)
          .where((p) => p.queryParameters['tanggal'] == tanggalApi(kemarin));
      expect(kemarinSaja, hasLength(lessThanOrEqualTo(1)));
    });
  });

  group('detail', () {
    testWidgets('foto, jam, jarak, dan pulang lebih awal', (tester) async {
      harian[hariIni] = hari([
        pesertaContoh(
          2,
          'Ani Contoh',
          masuk: hadir(41),
          pulang: absensiContoh(
            id: 42,
            jenis: 'pulang',
            jam: '10:05',
            pulangAwal: true,
            keterangan: 'Menjemput anak',
          ),
        ),
      ]);
      await buka(tester, ukuran: const Size(360, 2000));
      expect(layar.jumlah('/absensi/41/foto'), 0);
      await ketuk(tester, 'Ani Contoh');
      expect(layar.jumlah('/absensi/41/foto'), 1);
      expect(layar.jumlah('/absensi/42/foto'), 1);
      expect(find.text('06.58'), findsOneWidget);
      expect(find.text('10.05'), findsOneWidget);
      expect(find.text('11 m dari sekolah'), findsNWidgets(2));
      expect(find.text('Alasan pulang lebih awal'), findsOneWidget);
      expect(find.text('Menjemput anak'), findsOneWidget);
      expect(find.text('Koreksi Status'), findsOneWidget);
      expect(find.text('Catat Absen Pulang'), findsNothing);

      await tester.tap(find.byType(FotoAbsensi).first);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
    });

    testWidgets('foto yang gagal dimuat bisa dicoba lagi', (tester) async {
      await buka(tester);
      putus = true;
      await ketuk(tester, 'Ani Contoh');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('06.58'), findsOneWidget);
      putus = false;
      await ketuk(tester, 'Coba Lagi');
      expect(find.textContaining('Tidak dapat terhubung'), findsNothing);
    });

    testWidgets('yang belum absen bisa langsung dihubungi', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Budi Contoh');
      await ketuk(tester, 'WhatsApp');
      await ketuk(tester, 'Telepon');
      expect(layar.tautan.dibuka.map((u) => '$u'), [
        'https://wa.me/6281200000003',
        'tel:081200000003',
      ]);
    });

    testWidgets('guru tanpa nomor HP tidak punya tombolnya', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Telepon'), findsNothing);
    });

    testWidgets('kebiasaannya bulan itu, dan hari lain bisa dibuka', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Budi Contoh');
      expect(find.text('Absensi ${formatBulan(hariIni)}'), findsOneWidget);
      expect(layar.terakhir('/absensi').queryParameters['user_id'], 3);
      await ketuk(tester, formatHariTanggal(kemarin));
      expect(find.text('06.58'), findsOneWidget);
    });

    testWidgets('catatan koreksi, susulan, dan lampiran', (tester) async {
      harian[hariIni] = hari([
        pesertaContoh(
          2,
          'Ani Contoh',
          masuk: absensiContoh(
            id: 41,
            status: 'sakit',
            keterangan: 'Demam',
            catatan: 'Surat dokter ada',
            lampiran: {'jenis': 'pdf', 'url': 'http://uji/media/surat'},
          ),
        ),
        pesertaContoh(
          3,
          'Budi Contoh',
          masuk: {...hadir(44), 'jarak_meter': null, 'susulan': true},
          pulang: absensiContoh(
            id: 45,
            jenis: 'pulang',
            jam: null,
            catatan: 'HP mati',
            lampiran: {'jenis': 'gambar', 'url': 'http://uji/media/foto'},
          ),
        ),
      ]);
      await buka(tester);
      data['http://uji/media/surat'] = 'pdf';
      data['http://uji/media/foto'] = 'gambar';
      await ketuk(tester, 'Ani Contoh');
      expect(find.text('Demam'), findsOneWidget);
      expect(find.text('Surat dokter ada'), findsOneWidget);
      expect(
        find.text('Siti Aminah, 28 Desember 2026 pukul 12.00'),
        findsOneWidget,
      );
      // Isinya file update yang dibuang saat app dibuka.
      layar.pembuka.dihapus.clear();
      await ketuk(tester, 'Buka PDF');
      expect(layar.pembuka.dibuka.single, 'lampiran-absensi-41.pdf');
      expect(layar.pembuka.dihapus, isEmpty);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(layar.pembuka.dihapus, ['lampiran-absensi-41.pdf']);

      await ketuk(tester, 'Budi Contoh');
      expect(find.text('Absen susulan, tanpa lokasi'), findsOneWidget);
      expect(find.text('Tanpa jam'), findsOneWidget);
      expect(find.text('HP mati'), findsOneWidget);
      expect(layar.jumlah('http://uji/media/foto'), 1);
      expect(find.byType(FotoAbsensi), findsNWidgets(2));
    });

    testWidgets('foto lampiran tidak diunduh lagi saat alamatnya berganti', (
      tester,
    ) async {
      Map<String, dynamic> denganAlamat(String url) => hari([
        pesertaContoh(
          2,
          'Ani Contoh',
          masuk: absensiContoh(
            id: 41,
            status: 'izin',
            catatan: 'Surat',
            lampiran: {'jenis': 'gambar', 'url': url},
          ),
        ),
      ]);
      harian[hariIni] = denganAlamat('http://uji/media/a');
      await buka(tester);
      data['http://uji/media/a'] = 'gambar';
      await ketuk(tester, 'Ani Contoh');
      harian[hariIni] = denganAlamat('http://uji/media/b');
      await tester.pump(const Duration(seconds: 61));
      await tester.pumpAndSettle();
      expect(layar.jumlah('http://uji/media/a'), 1);
      expect(layar.jumlah('http://uji/media/b'), 0);
      expect(layar.jumlah('/absensi/41/foto'), 1);
    });

    testWidgets('tidak hadir dari scheduler tidak punya rincian kosong', (
      tester,
    ) async {
      harian[hariIni] = hari([
        pesertaContoh(
          3,
          'Budi Contoh',
          masuk: absensiContoh(status: 'tidak_hadir', jam: null),
        ),
      ]);
      await buka(tester);
      await ketuk(tester, 'Budi Contoh');
      expect(status('Tidak Hadir'), findsOneWidget);
      expect(find.text('Absen masuk'), findsNothing);
      expect(find.text('Koreksi Status'), findsOneWidget);
      expect(find.text('Beri Akses Susulan'), findsOneWidget);
    });

    testWidgets('untuk diri sendiri tanpa akses susulan', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Siti Aminah');
      expect(find.text('Catat Absen Masuk'), findsOneWidget);
      expect(find.text('Beri Akses Susulan'), findsNothing);
      await ketuk(tester, 'Catat Absen Masuk');
      expect(find.textContaining('Guru juga dapat membaca'), findsNothing);
    });
  });

  group('koreksi', () {
    testWidgets('akibatnya disebut sebelum dikirim', (tester) async {
      final getar = catatGetar(tester);
      await buka(tester);
      await mundurSehari(tester);
      await ketuk(tester, 'Ani Contoh');
      await ketuk(tester, 'Koreksi Status');
      expect(find.textContaining('Status saat ini Hadir'), findsOneWidget);
      expect(find.text('Hadir'), findsNothing);
      expect(find.textContaining('ikut dihapus'), findsNothing);

      await ketuk(tester, 'Izin');
      expect(getar.last, getarPilihan);
      expect(
        find.text(
          'Absen pulang pukul 11.20 di tanggal ini ikut dihapus beserta fotonya dan tidak dapat dikembalikan.',
        ),
        findsOneWidget,
      );
      await ketuk(tester, 'Terlambat');
      expect(find.textContaining('ikut dihapus'), findsNothing);
      await ketuk(tester, 'Izin');

      await ketuk(tester, 'Simpan Koreksi');
      expect(find.text('Catatan wajib diisi.'), findsOneWidget);
      expect(kiriman(), isEmpty);

      await tulisCatatan(tester, ' Acara keluarga ');
      harian[kemarin] = hari([
        pesertaContoh(
          2,
          'Ani Contoh',
          masuk: absensiContoh(
            id: 31,
            status: 'izin',
            catatan: 'Acara keluarga',
          ),
        ),
      ]);
      await ketuk(tester, 'Simpan Koreksi');
      expect(kiriman().single.method, 'PATCH');
      expect(kiriman().single.path, '/absensi/31/koreksi');
      expect(kiriman().single.data, {
        'status': 'izin',
        'catatan': 'Acara keluarga',
      });
      expect(find.text(pesanSukses), findsOneWidget);
      expect(find.text('Detail Absensi'), findsOneWidget);
      expect(status('Izin'), findsOneWidget);
      expect(find.text('Absen pulang'), findsNothing);
    });

    testWidgets(
      'absen pulang yang baru masuk selama form terbuka ikut disebut',
      (tester) async {
        await buka(tester);
        await ketuk(tester, 'Ani Contoh');
        await ketuk(tester, 'Koreksi Status');
        await ketuk(tester, 'Izin');
        expect(find.textContaining('ikut dihapus'), findsNothing);
        harian[hariIni] = hari([
          pesertaContoh(
            2,
            'Ani Contoh',
            masuk: hadir(41),
            pulang: absensiContoh(id: 42, jenis: 'pulang', jam: '11:02'),
          ),
        ]);
        await tester.pump(const Duration(seconds: 61));
        await tester.pumpAndSettle();
        expect(find.textContaining('Absen pulang pukul 11.02'), findsOneWidget);
      },
    );

    testWidgets('statusnya wajib dipilih', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Koreksi Status');
      await tulisCatatan(tester, 'GPS bermasalah');
      await ketuk(tester, 'Simpan Koreksi');
      expect(find.text('Pilih status.'), findsOneWidget);
      expect(kiriman(), isEmpty);
    });

    testWidgets('koneksi putus: isian tetap ada dan bisa dikirim lagi', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Koreksi Status');
      await ketuk(tester, 'Hadir');
      await tulisCatatan(tester, 'GPS bermasalah');
      putus = true;
      await ketuk(tester, 'Simpan Koreksi');
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('GPS bermasalah'), findsOneWidget);

      putus = false;
      await ketuk(tester, 'Simpan Koreksi');
      expect(kiriman(), hasLength(2));
      expect(find.text('Detail Absensi'), findsOneWidget);
    });

    testWidgets('penolakan tampil apa adanya dan absensinya dimuat ulang', (
      tester,
    ) async {
      const pesan = 'Status absensi ini sudah Hadir.';
      await buka(tester, ukuran: const Size(360, 2000));
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Koreksi Status');
      await ketuk(tester, 'Hadir');
      await tulisCatatan(tester, 'GPS bermasalah');
      penolakan = gagal('BUSINESS_RULE', pesan: pesan);
      harian[hariIni] = hari([
        pesertaContoh(4, 'Citra Contoh', masuk: hadir(43)),
      ]);
      await ketuk(tester, 'Simpan Koreksi');
      expect(find.text(pesan), findsOneWidget);
      // Pilihannya tidak berganti walau statusnya sudah berubah.
      expect(find.text('Hadir'), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(status('Hadir'), findsOneWidget);
      expect(status('Terlambat'), findsNothing);
    });

    testWidgets('foto surat ikut dikirim, lalu dibuang dari HP', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Koreksi Status');
      await ketuk(tester, 'Sakit');
      await tulisCatatan(tester, 'Surat dokter');
      await ketuk(tester, 'Lampirkan Foto Surat');
      expect(kamera.dibuka.single, (untuk: 'lampiran', galeri: true));
      await ketuk(tester, 'Hapus Foto');
      expect(find.text('Lampirkan Foto Surat'), findsOneWidget);
      await ketuk(tester, 'Lampirkan Foto Surat');
      final dibuang = kamera.dibuang;
      await ketuk(tester, 'Simpan Koreksi');
      final isi = kiriman().single.data as FormData;
      expect(isi.files.single.key, 'lampiran');
      expect(find.text('Detail Absensi'), findsOneWidget);
      expect(kamera.dibuang, greaterThan(dibuang));
    });

    testWidgets('foto yang tidak bisa dibuka disebut sebabnya', (tester) async {
      kamera.galat = PlatformException(code: 'invalid_image');
      await buka(tester);
      await ketuk(tester, 'Citra Contoh');
      await ketuk(tester, 'Koreksi Status');
      await ketuk(tester, 'Lampirkan Foto Surat');
      expect(
        find.text('Foto itu tidak dapat dibuka. Pilih foto lain.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('absen masuk yang terlupa dicatat tanpa pilihan Tidak Hadir', (
    tester,
  ) async {
    await buka(tester);
    await ketuk(tester, 'Budi Contoh');
    await ketuk(tester, 'Catat Absen Masuk');
    expect(find.text('Tidak Hadir'), findsNothing);
    await ketuk(tester, 'Hadir');
    await tulisCatatan(tester, 'Lupa absen');
    await ketuk(tester, 'Simpan Absen Masuk');
    expect(kiriman().single.data, {
      'user_id': 3,
      'tanggal': tanggalApi(hariIni),
      'jenis': 'masuk',
      'status': 'hadir',
      'catatan': 'Lupa absen',
    });
  });

  testWidgets('absen pulang yang terlupa dicatat tanpa status', (tester) async {
    await buka(tester);
    await mundurSehari(tester);
    await ketuk(tester, 'Budi Contoh');
    await ketuk(tester, 'Catat Absen Pulang');
    expect(find.text('Status'), findsNothing);
    await tulisCatatan(tester, 'HP mati');
    await ketuk(tester, 'Simpan Absen Pulang');
    expect(kiriman().single.data, {
      'user_id': 3,
      'tanggal': tanggalApi(kemarin),
      'jenis': 'pulang',
      'catatan': 'HP mati',
    });
  });

  group('akses susulan', () {
    testWidgets('diberikan untuk masuk atau pulang', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Budi Contoh');
      await ketuk(tester, 'Beri Akses Susulan');
      expect(find.textContaining('Akses ini berlaku sekali'), findsOneWidget);
      expect(find.text('Lampirkan Foto Surat'), findsNothing);
      await tulisCatatan(tester, 'Wi-Fi mati');
      await ketuk(tester, 'Beri Akses');
      expect(find.text('Pilih absen masuk atau pulang.'), findsOneWidget);
      await ketuk(tester, 'Masuk');
      await ketuk(tester, 'Beri Akses');
      expect(kiriman().single.path, '/absensi/susulan');
      expect(kiriman().single.data, {
        'user_id': 3,
        'tanggal': tanggalApi(hariIni),
        'jenis': 'masuk',
        'catatan': 'Wi-Fi mati',
      });
      expect(find.text(pesanSukses), findsOneWidget);
    });

    testWidgets('satu-satunya pilihan tidak ditanyakan', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Ani Contoh');
      await ketuk(tester, 'Beri Akses Susulan');
      expect(
        find.textContaining('guru mengirim sendiri absen pulang'),
        findsOneWidget,
      );
      expect(find.text('Untuk absen'), findsNothing);
      await tulisCatatan(tester, 'Wi-Fi mati');
      await ketuk(tester, 'Beri Akses');
      expect((kiriman().single.data as Map)['jenis'], 'pulang');
    });

    testWidgets('yang masih aktif bisa dicabut', (tester) async {
      harian[hariIni] = hari([
        pesertaContoh(
          3,
          'Budi Contoh',
          akses: [
            susulanContoh(berlakuSampai: malamIni),
            susulanContoh(
              id: 6,
              jenis: 'pulang',
              berlakuSampai: '2026-01-01T23:59:59+07:00',
            ),
          ],
        ),
      ]);
      await buka(tester);
      expect(find.text('Akses masuk susulan belum digunakan'), findsOneWidget);
      await ketuk(tester, 'Budi Contoh');
      expect(find.text('Cabut Akses'), findsOneWidget);
      await ketuk(tester, 'Cabut Akses');
      await ketuk(tester, 'Batal');
      expect(kiriman(), isEmpty);

      await ketuk(tester, 'Cabut Akses');
      penolakan = gagal('BUSINESS_RULE', pesan: 'Akses ini sudah dipakai.');
      await ketuk(tester, 'Cabut');
      expect(find.text('Akses ini sudah dipakai.'), findsOneWidget);

      penolakan = null;
      harian[hariIni] = hari([pesertaContoh(3, 'Budi Contoh')]);
      await ketuk(tester, 'Cabut Akses');
      await ketuk(tester, 'Cabut');
      expect(kiriman().last.method, 'DELETE');
      expect(kiriman().last.path, '/absensi/susulan/5');
      expect(find.text('Cabut Akses'), findsNothing);
    });
  });

  testWidgets('rekap per guru, dan bulan lalu bisa dibuka', (tester) async {
    await buka(tester);
    await ketuk(tester, 'Rekap');
    expect(find.text('18 hadir, 2 terlambat'), findsOneWidget);
    expect(find.text('17 hadir, 1 kali tidak absen pulang'), findsOneWidget);
    data['/absensi/rekap'] = [rekapGuruContoh(2, 'Ani Contoh')];
    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada absensi yang dicatat di bulan ini.'),
      findsOneWidget,
    );
  });

  testWidgets('tidak ada ajakan ke web', (tester) async {
    await buka(tester);
    final web = find.textContaining(RegExp(r'\bweb\b', caseSensitive: false));
    expect(web, findsNothing);
    await ketuk(tester, 'Budi Contoh');
    expect(web, findsNothing);
    await ketuk(tester, 'Beri Akses Susulan');
    expect(web, findsNothing);
  });

  for (final (nama, siapkan) in <(String, Future<void> Function(WidgetTester))>[
    ('daftar guru', (t) async {}),
    ('rekap', (t) => ketuk(t, 'Rekap')),
    ('detail', (t) => ketuk(t, 'Ani Contoh')),
    (
      'koreksi',
      (t) async {
        await mundurSehari(t);
        await ketuk(t, 'Ani Contoh');
        await ketuk(t, 'Koreksi Status');
        await ketuk(t, 'Tidak Hadir');
        await ketuk(t, 'Simpan Koreksi');
      },
    ),
    (
      'akses susulan',
      (t) async {
        await ketuk(t, 'Budi Contoh');
        await ketuk(t, 'Beri Akses Susulan');
      },
    ),
  ]) {
    testWidgets('$nama: kontras, ukuran sentuh, dan label', (tester) async {
      final semantik = tester.ensureSemantics();
      await buka(tester, ukuran: const Size(360, 800));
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
      await buka(tester, ukuran: const Size(320, 568));
      await siapkan(tester);
      expect(tester.takeException(), isNull);
    });
  }

  for (final animasi in [true, false]) {
    testWidgets('detail dan form tanpa galat layout, animasi $animasi', (
      tester,
    ) async {
      if (!animasi) matikanAnimasi(tester);
      await buka(tester, ukuran: const Size(360, 640));
      await mundurSehari(tester);
      await ketuk(tester, 'Ani Contoh');
      await ketuk(tester, 'Koreksi Status');
      await ketuk(tester, 'Sakit');
      expect(find.byType(KotakCatatan), findsOneWidget);
      await tulisCatatan(tester, 'Demam');
      await ketuk(tester, 'Simpan Koreksi');
      expect(find.byType(TombolKirim), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
