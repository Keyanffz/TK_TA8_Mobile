import 'package:app/domain/models/absensi.dart' show ModeAbsen;
import 'package:app/domain/models/absensi_guru.dart' show TindakanAbsen;
import 'package:app/routing/router.dart';
import 'package:app/routing/rute.dart';
import 'package:app/ui/core/halaman.dart';
import 'package:app/ui/core/pil_bagian.dart';
import 'package:app/ui/core/tema/ukuran.dart';
import 'package:app/ui/core/tombol_pilih.dart';
import 'package:app/ui/notifikasi/lonceng.dart';
import 'package:app/utils/format.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/data_contoh.dart';
import '../../../testing/layar_uji.dart';
import '../../../testing/muat_font.dart';

/// Tinggi bagian jam, supaya terbaca kalau bar ikut memakainya.
const _jam = 28.0;

typedef _Letak = ({Rect bar, double kiri, double tengah, double huruf});

void main() {
  setUpAll(muatFontSekolah);

  const namaTagihan = 'Uang Kegiatan Akhir Tahun dan Perpisahan TK B';
  final hariIni = hariIniDiSekolah();
  final bersama = <String, Object?>{
    '/notifikasi/belum-dibaca': {'jumlah': 2},
    '/notifikasi': <Object>[],
    '/kegiatan': <Object>[],
    '/kegiatan/1': kegiatanContoh(id: 1),
    '/pengumuman': <Object>[],
    '/pengumuman/1': pengumumanContoh(id: 1),
  };

  /// Semua halaman di dalam menu, menurut peran yang bisa membukanya.
  final peran = <String, (Map<String, Object?>, List<String>)>{
    'wali': (
      {
        ...bersama,
        '/auth/me': userContoh(),
        '/dashboard': berandaContoh(),
        '/tagihan': [tagihanContoh()],
        '/tagihan/181': tagihanContoh(jenis: namaTagihan, periode: null),
        '/pembayaran': <Object>[],
        '/murid/1': dataAnakKosongContoh(),
      },
      [
        Rute.beranda,
        Rute.tagihan,
        Rute.riwayatPembayaran,
        Rute.detailTagihan(181),
        Rute.semuaKegiatan,
        Rute.semuaPengumuman,
        Rute.semuaAgenda,
        Rute.notifikasi,
        Rute.detailKegiatan(1),
        Rute.detailPengumuman(1),
        Rute.akun,
        Rute.profil,
        Rute.password,
        Rute.versi,
        Rute.tambahAnak,
        Rute.dataAnak(1),
        Rute.lengkapiAnak(1),
      ],
    ),
    'guru': (
      {
        ...bersama,
        '/auth/me': guruContoh(),
        '/dashboard': berandaGuruContoh(),
        '/absensi/hari-ini': absensiHariIniContoh(),
        '/absensi/riwayat': <Object>[],
        '/kelas/1': kelasContoh(),
        '/kelas/1/absensi-murid': absensiMuridContoh(),
        '/kelas/1/absensi-murid/rekap': rekapMuridContoh(),
        '/murid/1': dataAnakContoh(wali: [waliContoh()]),
      },
      [
        Rute.beranda,
        for (final mode in ModeAbsen.values)
          Rute.absen(mode, mode == ModeAbsen.susulan ? 1 : null),
        for (final bagian in BagianKelas.values) Rute.kelasDiampu(1, bagian),
        Rute.muridKelas(1),
        Rute.semuaKegiatan,
        Rute.tambahKegiatan,
        Rute.ubahKegiatan(1),
        Rute.akun,
        Rute.riwayatAbsensi,
      ],
    ),
    'Kepala Sekolah': (
      {
        ...bersama,
        '/auth/me': kepalaSekolahContoh(),
        '/dashboard': berandaKepalaSekolahContoh(),
        '/absensi/hari-ini': absensiHariIniContoh(),
        '/absensi/harian': absensiHarianContoh(
          peserta: [pesertaContoh(2, 'Ani Contoh')],
        ),
      },
      [
        Rute.beranda,
        Rute.absensiGuru(),
        Rute.absensiGuru(rekap: true),
        Rute.absensiSeorang(2, hariIni),
        for (final tindakan in TindakanAbsen.values)
          Rute.absensiSeorang(2, hariIni, tindakan),
        Rute.semuaKegiatan,
        Rute.akun,
      ],
    ),
  };

  void aturLayar(WidgetTester tester, double huruf) {
    tester.view.padding = const FakeViewPadding(top: _jam);
    tester.platformDispatcher.textScaleFactorTestValue = huruf;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Hanya halaman yang sedang tampil, bukan yang ada di belakangnya atau di tab lain.
  final bar = find.byType(BarHalaman).hitTestable();

  RenderParagraph judul(WidgetTester tester) => tester.renderObject(
    find.descendant(
      of: find.descendant(
        of: bar,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.header ?? false),
        ),
      ),
      matching: find.byType(RichText),
    ),
  );

  Rect kotakJudul(WidgetTester tester) {
    final j = judul(tester);
    return j.localToGlobal(Offset.zero) & j.size;
  }

  _Letak letak(WidgetTester tester) {
    final j = judul(tester);
    final kotak = kotakJudul(tester);
    return (
      bar: tester.getRect(bar),
      kiri: kotak.left,
      tengah: kotak.center.dy,
      huruf: j.textScaler.scale(j.text.style!.fontSize!),
    );
  }

  /// Yang terlihat di pojok kanan atas, tanpa area sentuh kosong di sekelilingnya.
  Iterable<Rect> tombol(WidgetTester tester) => [
    for (final jenis in [
      find.byWidgetPredicate((w) => w is TombolPilih),
      find.byType(Lonceng),
    ])
      for (final e in find.descendant(of: bar, matching: jenis).evaluate())
        tester.getRect(
          find
              .descendant(
                of: find.byElementPredicate((lain) => lain == e),
                matching: find.byType(Material),
              )
              .first,
        ),
  ];

  /// Alamat semua halaman di router, kecuali yang sebelum Beranda.
  Set<String> semuaAlamat(GoRouter router) {
    const sebelumBeranda = {
      Rute.pembuka,
      Rute.masuk,
      Rute.gantiPassword,
      Rute.lengkapiProfil,
    };
    final hasil = <String>{};
    void telusuri(List<RouteBase> rute, String induk) {
      for (final r in rute) {
        var alamat = induk;
        if (r is GoRoute) {
          alamat = r.path.startsWith('/')
              ? r.path
              : '${induk == '/' ? '' : induk}/${r.path}';
          hasil.add(alamat);
        }
        telusuri(r.routes, alamat);
      }
    }

    telusuri(router.configuration.routes, '');
    return hasil.difference(sebelumBeranda);
  }

  for (final (lebar, huruf) in [
    (360.0, 1.0),
    (320.0, 1.0),
    (320.0, 1.15),
    (411.0, 1.3),
    (360.0, 2.0),
    (320.0, 2.0),
  ]) {
    testWidgets(
      'lebar $lebar, huruf $huruf: bar dan judul di tempat yang sama di semua halaman',
      (tester) async {
        aturLayar(tester, huruf);
        final semua = <String, _Letak>{};
        final dibuka = <String>{};
        late Set<String> seharusnya;

        for (final MapEntry(key: nama, value: (data, alamat))
            in peran.entries) {
          await tester.pumpWidget(const SizedBox());
          await LayarUji.buka(tester, data, ukuran: Size(lebar, 700));
          final router = ProviderScope.containerOf(tester.element(bar))
              .read(routerProvider);
          seharusnya = semuaAlamat(router);

          for (final a in alamat) {
            router.go(a);
            await tester.pumpAndSettle();
            final halaman = '$nama $a';
            expect(tester.takeException(), isNull, reason: halaman);
            expect(router.state.uri.toString(), a, reason: halaman);
            dibuka.add(router.state.fullPath!);

            semua[halaman] = letak(tester);
            final kotak = kotakJudul(tester);
            expect(
              judul(tester).didExceedMaxLines,
              isFalse,
              reason: '$halaman: judulnya terpotong',
            );
            for (final isi in [kotak, ...tombol(tester)]) {
              final b = tester.getRect(bar);
              expect(isi.top, greaterThanOrEqualTo(b.top), reason: halaman);
              expect(isi.bottom, lessThanOrEqualTo(b.bottom), reason: halaman);
              expect(isi.right, lessThanOrEqualTo(lebar), reason: halaman);
            }
            for (final t in tombol(tester)) {
              expect(t.left, greaterThan(kotak.right), reason: halaman);
              expect(
                t.height,
                moreOrLessEquals(Ukuran.tombolBar),
                reason: halaman,
              );
              expect(t.right, moreOrLessEquals(lebar - 20), reason: halaman);
            }
          }
        }

        expect(
          seharusnya.difference(dibuka),
          isEmpty,
          reason: 'halaman baru belum ada di daftar test ini',
        );
        final acuan = semua.values.first;
        expect(acuan.bar.top, _jam);
        for (final MapEntry(key: halaman, value: l) in semua.entries) {
          expect(l.bar, acuan.bar, reason: halaman);
          expect(l.kiri, acuan.kiri, reason: halaman);
          expect(l.tengah, moreOrLessEquals(acuan.tengah), reason: halaman);
          // Nama tagihan yang sangat panjang boleh mengecil, tempatnya tetap.
          if (halaman != 'wali ${Rute.detailTagihan(181)}') {
            expect(l.huruf, acuan.huruf, reason: halaman);
          }
        }
      },
    );
  }

  testWidgets('tingginya 72 dp di ukuran huruf biasa', (tester) async {
    await LayarUji.buka(tester, peran['wali']!.$1);
    expect(tester.getSize(bar).height, Ukuran.tinggiBar);
    expect(Ukuran.tinggiBar, 72);
  });

  testWidgets('tombol di bar kecil, tetapi tepinya yang kosong ikut menekan', (
    tester,
  ) async {
    await LayarUji.buka(tester, peran['wali']!.$1);
    final terlihat = tombol(tester).single;
    expect(terlihat.height, 44);

    for (final tepi in [
      terlihat.topCenter.translate(0, -1),
      terlihat.bottomCenter.translate(0, 1),
    ]) {
      await tester.tapAt(tepi);
      await tester.pumpAndSettle();
      expect(find.text('TK A1'), findsOneWidget);
      await ketuk(tester, 'Asman');
      expect(find.text('TK A1'), findsNothing);
    }
  });

  testWidgets('pilihan bagian tepat di bawah bar dan cukup besar ditekan', (
    tester,
  ) async {
    aturLayar(tester, 1);
    await LayarUji.buka(
      tester,
      peran['guru']!.$1,
      ukuran: const Size(320, 700),
    );
    await ketuk(tester, 'Kelas');
    final pil = tester.getRect(find.byType(PilBagian));
    expect(pil.top, tester.getRect(bar).bottom + 12);
    for (final label in ['Absensi', 'Murid', 'Rekap']) {
      final sentuh = tester.getSize(
        find
            .descendant(
              of: find.byType(PilBagian),
              matching: find.ancestor(
                of: find.text(label),
                matching: find.byType(InkWell),
              ),
            )
            .first,
      );
      expect(sentuh.height, greaterThanOrEqualTo(48), reason: label);
      expect(sentuh.width, greaterThanOrEqualTo(48), reason: label);
    }
  });

  for (final huruf in [1.0, 1.15, 1.3, 2.0]) {
    testWidgets(
      'nama panjang di HP kecil, huruf $huruf: tombolnya memendek, menunya menyebut lengkap',
      (tester) async {
        const panjang = 'Muhammad Fathurrahman';
        aturLayar(tester, huruf);
        final akun = userContoh();
        ((akun['wali_murid'] as Map)['anak'] as List).first['nama_panggilan'] =
            panjang;
        await LayarUji.buka(tester, {
          ...peran['wali']!.$1,
          '/auth/me': akun,
        }, ukuran: const Size(320, 700));
        expect(tester.takeException(), isNull);
        expect(tombol(tester).single.right, 300);

        await tester.tap(find.byTooltip('Ganti anak'));
        await tester.pumpAndSettle();
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: find.byWidgetPredicate((w) => w is PopupMenuItem),
                  matching: find.descendant(
                    of: find.text(panjang),
                    matching: find.byType(RichText),
                  ),
                ),
              )
              .didExceedMaxLines,
          isFalse,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'huruf $huruf: nama anak yang biasa terbaca utuh di layar 320',
      (tester) async {
        aturLayar(tester, huruf);
        await LayarUji.buka(
          tester,
          peran['wali']!.$1,
          ukuran: const Size(320, 700),
        );
        final nama = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.descendant(of: bar, matching: find.text('Asman')),
            matching: find.byType(RichText),
          ),
        );
        expect(
          nama.size.width,
          greaterThanOrEqualTo(
            nama.getMaxIntrinsicWidth(double.infinity) - 0.5,
          ),
        );
      },
    );
  }

  testWidgets('sapaan di atas kartu utama menyebut nama lengkapnya', (
    tester,
  ) async {
    await LayarUji.buka(tester, peran['wali']!.$1);
    final sapaan = find.textContaining('Selamat datang, Adiarja Astuti');
    expect(sapaan, findsOneWidget);
    expect(
      tester.getTopLeft(sapaan).dy,
      greaterThan(tester.getRect(bar).bottom),
    );
  });
}
