import 'dart:convert';
import 'dart:io';

import 'package:app/data/services/lokasi_hp.dart';
import 'package:app/ui/absensi/absen_screen.dart';
import 'package:app/ui/absensi/kartu_absen.dart';
import 'package:app/ui/core/form/kolom_teks.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';
import '../../testing/gerak_uji.dart';
import '../../testing/hp_palsu.dart';
import '../../testing/layar_uji.dart';

void main() {
  late LokasiPalsu lokasi;
  late KameraPalsu kamera;
  late Map<String, Object?> data;
  late LayarUji layar;

  /// Balasan `POST /absensi` berikutnya, atau diterima kalau null.
  ResponseBody Function(RequestOptions)? kiriman;

  setUp(() {
    lokasi = LokasiPalsu();
    kamera = KameraPalsu();
    kiriman = null;
  });

  Future<void> buka(
    WidgetTester tester, {
    Map<String, dynamic>? hariIni,
    String peran = 'guru',
    List<Object> riwayat = const [],
    Size ukuran = const Size(360, 1300),
  }) async {
    data = {
      '/auth/me': guruContoh(peran: peran),
      '/auth/logout': null,
      '/dashboard': peran == 'guru'
          ? berandaGuruContoh()
          : berandaKepalaSekolahContoh(),
      '/absensi/hari-ini': hariIni ?? absensiHariIniContoh(),
      '/absensi': riwayat,
      '/notifikasi/belum-dibaca': {'jumlah': 0},
    };
    layar = await LayarUji.buka(
      tester,
      data,
      ukuran: ukuran,
      lokasi: lokasi,
      kamera: kamera,
    );
    layar.adaptor.balas = (p) => p.method == 'POST' && p.path != '/auth/logout'
        ? (kiriman ??
              (_) => balasanJson({
                ...sukses(null),
                'message': 'Absen masuk tercatat pukul 07:00.',
              }, status: 201))(p)
        : backend(data)(p);
  }

  void kembaliKeApp(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

  Map<String, String> isian() => Map.fromEntries(
    (layar.adaptor.permintaan.lastWhere((p) => p.method == 'POST').data
            as FormData)
        .fields,
  );

  int kali(String metode, String path) => layar.adaptor.permintaan
      .where((p) => p.method == metode && p.path == path)
      .length;

  group('kartu di beranda', () {
    testWidgets('satu tombol sesuai jamnya, dan izin selama jam masuk', (
      tester,
    ) async {
      await buka(tester);
      expect(find.text('Absen Masuk'), findsOneWidget);
      expect(find.text('Izin atau Sakit'), findsOneWidget);
      expect(find.text('Absen Pulang'), findsNothing);
      expect(find.text('Pulang Lebih Awal'), findsNothing);
      expect(find.text('Kelas yang Anda ampu'), findsOneWidget);
    });

    testWidgets('sudah masuk: jamnya, statusnya, dan pulang lebih awal', (
      tester,
    ) async {
      await buka(tester, hariIni: absensiHariIniContoh(masuk: absensiContoh()));
      expect(find.text('Masuk 06.58'), findsOneWidget);
      expect(find.text('Hadir'), findsOneWidget);
      expect(find.text('Pulang Lebih Awal'), findsOneWidget);
      expect(find.text('Absen Masuk'), findsNothing);
      expect(find.text('Izin atau Sakit'), findsNothing);
    });

    testWidgets('Kepala Sekolah ikut absen, tanpa ajakan ke web', (
      tester,
    ) async {
      await buka(
        tester,
        peran: 'super_admin',
        hariIni: absensiHariIniContoh(jam: '09:01'),
      );
      expect(
        find.text(
          'Absen masuk sudah ditutup pukul 09.00 dan Anda belum absen.',
        ),
        findsOneWidget,
      );
      expect(find.text('Belum selesai'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'\bweb\b|Rekap', caseSensitive: false)),
        findsNothing,
      );
    });

    testWidgets('tombolnya berganti sendiri saat jam absen buka', (
      tester,
    ) async {
      await buka(tester, hariIni: absensiHariIniContoh(jam: '06:29'));
      expect(find.text('Absen Masuk'), findsNothing);
      data['/absensi/hari-ini'] = absensiHariIniContoh(jam: '06:30');
      await tester.pump(const Duration(seconds: 52));
      await tester.pumpAndSettle();
      expect(find.text('Absen Masuk'), findsOneWidget);
    });

    testWidgets('ringkasan yang gagal dimuat tidak menghalangi absen', (
      tester,
    ) async {
      await LayarUji.buka(tester, {
        '/auth/me': guruContoh(),
        '/absensi/hari-ini': absensiHariIniContoh(),
        '/notifikasi/belum-dibaca': {'jumlah': 0},
      });
      expect(find.text('Absen Masuk'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });
  });

  group('absen masuk', () {
    testWidgets('kamera langsung terbuka, lalu tinggal Kirim', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');

      expect(kamera.dibuka.single.galeri, isFalse);
      expect(find.text('Lokasi terbaca, 12 m dari sekolah.'), findsOneWidget);
      data['/absensi/hari-ini'] = absensiHariIniContoh(
        masuk: absensiContoh(jam: '07:00'),
      );
      await ketuk(tester, 'Kirim Absen');

      expect(isian(), {
        'jenis': 'masuk',
        'latitude': '-6.9902',
        'longitude': '110.4229',
        'akurasi': '12.0',
      });
      expect(find.text('Absen masuk tercatat pukul 07:00.'), findsOneWidget);
      expect(find.text('Masuk 07.00'), findsOneWidget);
      // Fotonya dibuang begitu halamannya tertutup.
      expect(kamera.dibuang, greaterThan(0));
    });

    testWidgets('kamera ditutup tanpa foto, lalu dibuka lagi', (tester) async {
      kamera.batal = true;
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      expect(find.text('Kirim Absen'), findsNothing);
      expect(find.text('Pilih dari Galeri'), findsNothing);

      kamera.batal = false;
      await ketuk(tester, 'Ambil Swafoto');
      expect(find.text('Kirim Absen'), findsOneWidget);
      await ketuk(tester, 'Ambil Ulang');
      expect(kamera.dibuka, hasLength(3));
      expect(find.text('Kirim Absen'), findsOneWidget);
    });

    testWidgets('kamera tidak bisa dibuka', (tester) async {
      kamera.galat = PlatformException(code: 'no_available_camera');
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      expect(find.textContaining('Kamera tidak dapat dibuka'), findsOneWidget);
      expect(find.text('Ambil Swafoto'), findsOneWidget);
    });

    testWidgets('di luar area: pesan backend, foto dan lokasi tetap ada', (
      tester,
    ) async {
      lokasi.posisi = (latitude: -6.98, longitude: 110.4229, akurasi: 10.0);
      kiriman = (_) => balasanJson(
        gagal(
          'BUSINESS_RULE',
          pesan: 'Anda berada 1146 m dari sekolah, di luar radius absen 100 m.',
        ),
        status: 422,
      );
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      expect(find.textContaining('Anda terbaca 1147 m'), findsOneWidget);

      await ketuk(tester, 'Kirim Absen');
      expect(find.textContaining('Anda berada 1146 m'), findsOneWidget);
      // Jaraknya cukup disebut sekali.
      expect(find.textContaining('Anda terbaca'), findsNothing);
      expect(kamera.dibuka, hasLength(1));

      lokasi.posisi = posisiDiSekolah;
      kiriman = null;
      await ketuk(tester, 'Cari Lagi');
      expect(find.text('Lokasi terbaca, 12 m dari sekolah.'), findsOneWidget);
      // Penolakan yang lama tidak boleh bertentangan dengan lokasi yang baru.
      expect(find.textContaining('Anda berada 1146 m'), findsNothing);
      await ketuk(tester, 'Kirim Absen');
      expect(isian()['latitude'], '-6.9902');
    });

    testWidgets('sinyal putus, lalu ternyata sudah tersimpan', (tester) async {
      kiriman = koneksiPutus;
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      await ketuk(tester, 'Kirim Absen');
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);

      kiriman = (_) => balasanJson(
        gagal(
          'BUSINESS_RULE',
          pesan: 'Anda sudah absen masuk hari ini pukul 07:00.',
        ),
        status: 422,
      );
      data['/absensi/hari-ini'] = absensiHariIniContoh(
        masuk: absensiContoh(jam: '07:00'),
      );
      await ketuk(tester, 'Kirim Absen');
      expect(kamera.dibuka, hasLength(1));
      expect(
        find.text('Anda sudah absen masuk hari ini pukul 07:00.'),
        findsOneWidget,
      );
      expect(find.text('Masuk 07.00'), findsOneWidget);
    });

    testWidgets('pesan galat tidak mendorong tombol kirim ke luar layar', (
      tester,
    ) async {
      kiriman = koneksiPutus;
      await buka(tester, ukuran: const Size(360, 640));
      await ketuk(tester, 'Izin atau Sakit');
      await ketuk(tester, 'Sakit');
      await tester.enterText(find.byType(KolomTeks), 'Demam');
      await ketuk(tester, 'Ambil Foto');
      await ketuk(tester, 'Kirim Keterangan');
      expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
      expect(find.text('Kirim Keterangan').hitTestable(), findsOneWidget);
    });

    testWidgets('jamnya tutup selama alur terbuka: kembali ke beranda', (
      tester,
    ) async {
      await buka(tester, hariIni: absensiHariIniContoh(jam: '08:59'));
      await ketuk(tester, 'Absen Masuk');
      data['/absensi/hari-ini'] = absensiHariIniContoh(jam: '09:01');
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(find.textContaining('sudah ditutup pukul 09.00'), findsOneWidget);
      expect(find.text('Kirim Absen'), findsNothing);
      expect(kali('POST', '/absensi'), 0);
    });

    testWidgets('isian yang ditolak backend ditampilkan apa adanya', (
      tester,
    ) async {
      kiriman = (_) => balasanJson(
        gagal(
          'VALIDATION_ERROR',
          errors: {
            'foto': ['Ukuran foto paling besar 2 MB.'],
          },
        ),
        status: 422,
      );
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      await ketuk(tester, 'Kirim Absen');
      expect(find.text('Ukuran foto paling besar 2 MB.'), findsOneWidget);
    });

    testWidgets('foto yang hilang dari HP diminta lagi', (tester) async {
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      File('${Directory.systemTemp.path}/uji-swafoto.png').deleteSync();
      await ketuk(tester, 'Kirim Absen');
      expect(kali('POST', '/absensi'), 0);
      expect(find.text('Ambil Swafoto'), findsOneWidget);
      expect(find.textContaining('sudah tidak ada di HP'), findsOneWidget);
    });
  });

  group('kartu di beranda berubah sesudah terkirim', () {
    Future<void> kirim(WidgetTester tester) async {
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      data['/absensi/hari-ini'] = absensiHariIniContoh(
        masuk: absensiContoh(jam: '07:00'),
      );
      await tester.tap(find.text('Kirim Absen'));
      await tester.pump();
    }

    testWidgets('centang dulu, lalu kartunya menunggu halamannya tertutup', (
      tester,
    ) async {
      await kirim(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AbsenScreen), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.text('Absen masuk tercatat pukul 07:00.'), findsNothing);

      // Halaman absen sedang menutup di atas beranda yang datanya sudah baru.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AbsenScreen), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      final kartu = find.byType(KartuAbsen);
      Finder diKartu(String teks) =>
          find.descendant(of: kartu, matching: find.text(teks));
      expect(diKartu('Absen Masuk'), findsOneWidget);
      expect(diKartu('Masuk 07.00'), findsNothing);

      await tester.pumpAndSettle();
      expect(find.byType(AbsenScreen), findsNothing);
      expect(diKartu('Absen Masuk'), findsNothing);
      expect(diKartu('Masuk 07.00'), findsOneWidget);
    });

    testWidgets('animasi HP mati: tanpa centang, langsung kembali', (
      tester,
    ) async {
      matikanAnimasi(tester);
      await kirim(tester);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(find.byType(AbsenScreen), findsNothing);
      expect(find.text('Masuk 07.00'), findsOneWidget);
    });
  });

  group('lokasi terhalang', () {
    for (final (sebab, tombol) in [
      (HalanganLokasi.mati, 'Nyalakan Lokasi'),
      (HalanganLokasi.ditolakTerus, 'Buka Pengaturan'),
      (HalanganLokasi.perkiraan, 'Buka Pengaturan'),
    ]) {
      testWidgets('${sebab.name}: tombol ke pengaturan, lalu lanjut sendiri', (
        tester,
      ) async {
        lokasi.penghalang = sebab;
        await buka(tester);
        await ketuk(tester, 'Absen Masuk');
        expect(kamera.dibuka, isEmpty);
        expect(find.text(sebab.pesan), findsOneWidget);

        await ketuk(tester, tombol);
        expect(lokasi.pengaturanDibuka, [sebab]);

        // Kembali tanpa mengubah apa pun: tidak bertanya izin lagi.
        kembaliKeApp(tester);
        await tester.pumpAndSettle();
        expect(find.text(sebab.pesan), findsOneWidget);
        expect(lokasi.diperiksa, [true, false]);

        lokasi.penghalang = null;
        kembaliKeApp(tester);
        await tester.pumpAndSettle();
        expect(find.textContaining('Lokasi terbaca'), findsOneWidget);
      });
    }

    testWidgets('sebab yang tampil mengikuti Pengaturan HP', (tester) async {
      lokasi.penghalang = HalanganLokasi.ditolakTerus;
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');

      // Android menyebut "ditolak" saja kalau tidak ditanya.
      lokasi.penghalang = HalanganLokasi.ditolak;
      kembaliKeApp(tester);
      await tester.pumpAndSettle();
      expect(find.text('Buka Pengaturan'), findsOneWidget);

      lokasi.penghalang = HalanganLokasi.perkiraan;
      kembaliKeApp(tester);
      await tester.pumpAndSettle();
      expect(find.text(HalanganLokasi.perkiraan.pesan), findsOneWidget);
    });

    testWidgets('ditolak: tombolnya bertanya lagi', (tester) async {
      lokasi.penghalang = HalanganLokasi.ditolak;
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      lokasi.penghalang = null;
      await ketuk(tester, 'Izinkan Lokasi');
      expect(lokasi.diperiksa, [true, true]);
      expect(find.textContaining('Lokasi terbaca'), findsOneWidget);
    });

    testWidgets('tidak terbaca dan kurang tepat bisa dicari lagi', (
      tester,
    ) async {
      lokasi.posisi = null;
      await buka(tester);
      await ketuk(tester, 'Absen Masuk');
      expect(find.text('Kirim Absen'), findsNothing);
      lokasi.posisi = (latitude: -6.9902, longitude: 110.4229, akurasi: 250.4);
      await ketuk(tester, 'Cari Lagi');
      expect(find.textContaining('dapat meleset 251 m'), findsOneWidget);
      // Peringatan tidak menahan kiriman; yang memutuskan backend.
      expect(find.text('Kirim Absen'), findsOneWidget);
    });

    testWidgets('izin dan sakit tetap bisa', (tester) async {
      lokasi.penghalang = HalanganLokasi.mati;
      await buka(tester);
      await ketuk(tester, 'Izin atau Sakit');
      expect(lokasi.diperiksa, isEmpty);
      expect(find.text('Ambil Foto'), findsOneWidget);
    });
  });

  testWidgets('sakit: alasan, keterangan, dan foto surat dari galeri', (
    tester,
  ) async {
    await buka(tester);
    await ketuk(tester, 'Izin atau Sakit');
    expect(kamera.dibuka, isEmpty);
    await ketuk(tester, 'Pilih dari Galeri');
    expect(kamera.dibuka.single.galeri, isTrue);

    await ketuk(tester, 'Kirim Keterangan');
    expect(find.text('Pilih sakit atau izin.'), findsOneWidget);
    expect(find.text('Keterangan wajib diisi.'), findsOneWidget);
    expect(kali('POST', '/absensi'), 0);

    await ketuk(tester, 'Sakit');
    await tester.enterText(find.byType(KolomTeks), ' Demam ');
    await ketuk(tester, 'Kirim Keterangan');
    expect(isian(), {
      'jenis': 'masuk',
      'status': 'sakit',
      'keterangan': 'Demam',
    });
  });

  testWidgets('absen pulang di jamnya: kamera langsung terbuka, tanpa alasan', (
    tester,
  ) async {
    await buka(
      tester,
      hariIni: absensiHariIniContoh(jam: '11:05', masuk: absensiContoh()),
    );
    await ketuk(tester, 'Absen Pulang');
    expect(kamera.dibuka, hasLength(1));
    expect(find.byType(KolomTeks), findsNothing);
    await ketuk(tester, 'Kirim Absen');
    expect(isian(), {
      'jenis': 'pulang',
      'latitude': '-6.9902',
      'longitude': '110.4229',
      'akurasi': '12.0',
    });
  });

  testWidgets('pulang lebih awal wajib beralasan, dengan lokasi', (
    tester,
  ) async {
    await buka(tester, hariIni: absensiHariIniContoh(masuk: absensiContoh()));
    await ketuk(tester, 'Pulang Lebih Awal');
    expect(kamera.dibuka, isEmpty);
    await ketuk(tester, 'Ambil Foto');
    await ketuk(tester, 'Kirim Absen');
    expect(find.text('Alasan wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(KolomTeks), 'Menjemput anak');
    await ketuk(tester, 'Kirim Absen');
    expect(isian(), containsPair('jenis', 'pulang'));
    expect(isian(), containsPair('keterangan', 'Menjemput anak'));
    expect(isian(), contains('akurasi'));
  });

  testWidgets('susulan: catatannya di beranda, lalu cukup swafoto', (
    tester,
  ) async {
    await buka(
      tester,
      hariIni: absensiHariIniContoh(jam: '10:00', susulan: [susulanContoh()]),
    );
    expect(find.textContaining('Catatan: Wifi sekolah mati'), findsOneWidget);
    await ketuk(tester, 'Absen masuk susulan, Sabtu 26 Desember 2026');
    expect(lokasi.diperiksa, isEmpty);
    expect(kamera.dibuka, hasLength(1));
    expect(
      find.textContaining('hanya memerlukan swafoto, tanpa lokasi.'),
      findsOneWidget,
    );
    await ketuk(tester, 'Kirim Absen');
    expect(kali('POST', '/absensi/susulan/5/absen'), 1);
  });

  testWidgets('app dimatikan Android selama kamera terbuka: alurnya lanjut', (
    tester,
  ) async {
    kamera.sisa = (
      untuk: jsonEncode({
        'mode': 'berhalangan',
        'idSusulan': null,
        'berhalangan': 'izin',
        'keterangan': 'Acara keluarga',
      }),
      foto: [KameraPalsu.berkas()],
    );
    await buka(tester);
    expect(find.text('Acara keluarga'), findsOneWidget);
    expect(kamera.dibuka, isEmpty);
    await ketuk(tester, 'Kirim Keterangan');
    expect(isian(), {
      'jenis': 'masuk',
      'status': 'izin',
      'keterangan': 'Acara keluarga',
    });
  });

  testWidgets('hasil kamera yang baru sampai saat app tampil lagi', (
    tester,
  ) async {
    await buka(tester);
    kamera.sisa = (
      untuk: jsonEncode({
        'mode': 'masuk',
        'idSusulan': null,
        'berhalangan': null,
        'keterangan': '',
      }),
      foto: [KameraPalsu.berkas()],
    );
    kembaliKeApp(tester);
    await tester.pumpAndSettle();
    expect(kamera.dibuka, isEmpty);
    expect(find.text('Kirim Absen'), findsOneWidget);
  });

  group('riwayat', () {
    final contoh = [
      absensiContoh(status: 'terlambat', jam: '07:32'),
      absensiContoh(tanggal: '2026-12-26', catatan: 'Lupa absen', jam: null),
      absensiContoh(tanggal: '2026-12-24', status: 'tidak_hadir', jam: null),
      absensiContoh(
        tanggal: '2026-12-23',
        status: 'izin',
        keterangan: 'Mengantar ibu kontrol',
      ),
      absensiContoh(tanggal: '2026-12-22', susulan: true),
      absensiContoh(
        tanggal: '2026-12-22',
        jenis: 'pulang',
        jam: '10:11',
        pulangAwal: true,
        keterangan: 'Menjemput anak',
      ),
    ];

    testWidgets('per hari, dengan jumlah tiap status', (tester) async {
      await buka(tester, riwayat: contoh);
      await ketuk(tester, 'Akun');
      await ketuk(tester, 'Riwayat Absensi');
      expect(
        find.text('2 hadir, 1 terlambat, 1 izin, 1 tidak hadir'),
        findsOneWidget,
      );
      expect(find.text('Masuk 07.32'), findsOneWidget);
      expect(find.text('Masuk 06.58, pulang 10.11'), findsOneWidget);
      expect(find.text('Pulang lebih awal: Menjemput anak'), findsOneWidget);
      expect(find.text('Absen masuk susulan'), findsOneWidget);
      expect(find.text('Mengantar ibu kontrol'), findsOneWidget);
      expect(find.text('Catatan Siti Aminah: Lupa absen'), findsOneWidget);
    });

    testWidgets('bulan lain, dan bulan depan tidak bisa dipilih', (
      tester,
    ) async {
      await buka(tester);
      await ketuk(tester, 'Akun');
      await ketuk(tester, 'Riwayat Absensi');
      expect(find.text('Belum ada absensi di bulan ini.'), findsOneWidget);
      IconButton tombol(String nama) => tester.widget(
        find.widgetWithIcon(IconButton, switch (nama) {
          'berikut' => Icons.chevron_right_rounded,
          _ => Icons.chevron_left_rounded,
        }),
      );
      expect(tombol('berikut').onPressed, isNull);

      final sebelum = layar.terakhir('/absensi').queryParameters['bulan'];
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      final sesudah = layar.terakhir('/absensi').queryParameters['bulan'];
      expect((sesudah as String).compareTo(sebelum as String), lessThan(0));
      expect(tombol('berikut').onPressed, isNotNull);
    });
  });

  final halaman = <(String, Future<void> Function(WidgetTester, Size))>[
    (
      'beranda setelah absen',
      (t, u) => buka(
        t,
        ukuran: u,
        hariIni: absensiHariIniContoh(
          jam: '11:30',
          masuk: absensiContoh(status: 'terlambat'),
          susulan: [susulanContoh()],
        ),
      ),
    ),
    (
      'absen masuk',
      (t, u) async {
        await buka(t, ukuran: u);
        await ketuk(t, 'Absen Masuk');
      },
    ),
    (
      'absen dengan lokasi mati',
      (t, u) async {
        lokasi.penghalang = HalanganLokasi.mati;
        await buka(t, ukuran: u);
        await ketuk(t, 'Absen Masuk');
      },
    ),
    (
      'izin atau sakit',
      (t, u) async {
        await buka(t, ukuran: u);
        await ketuk(t, 'Izin atau Sakit');
        await ketuk(t, 'Ambil Foto');
        await ketuk(t, 'Kirim Keterangan');
      },
    ),
    (
      'riwayat',
      (t, u) async {
        await buka(
          t,
          ukuran: u,
          riwayat: [
            absensiContoh(),
            absensiContoh(
              jenis: 'pulang',
              jam: '10:11',
              pulangAwal: true,
              keterangan: 'Menjemput anak',
            ),
            absensiContoh(tanggal: '2026-12-26', catatan: 'Lupa absen'),
          ],
        );
        await ketuk(t, 'Akun');
        await ketuk(t, 'Riwayat Absensi');
      },
    ),
  ];
  for (final (nama, siapkan) in halaman) {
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
}
