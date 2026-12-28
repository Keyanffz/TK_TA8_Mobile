import 'dart:io';
import 'dart:typed_data';

import 'package:app/data/repositories/anak_repository.dart';
import 'package:app/data/repositories/kabar_repository.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/gudang_foto.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/pembuka_berkas.dart';
import 'package:app/data/services/pembuka_tautan.dart';
import 'package:app/domain/models/data_anak.dart';
import 'package:app/domain/models/kegiatan.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';

void main() {
  late AdaptorPalsu adaptor;

  KlienApi klien(ResponseBody Function(RequestOptions) balas) => KlienApi(
    Dio(BaseOptions(baseUrl: 'http://uji'))
      ..httpClientAdapter = adaptor = AdaptorPalsu(balas),
  )..token = 'rahasia';

  test('daftar dipaginasi sampai halaman terakhir', () async {
    final repo = KabarRepository(
      klien(
        (_) => balasanJson({
          'success': true,
          'data': [kegiatanContoh()],
          'meta': {'last_page': 2},
        }),
      ),
    );

    final satu = await repo.kegiatan(1);
    final dua = await repo.kegiatan(2);

    expect(satu.isi.single.foto.first.kunci, 'kegiatan-51');
    expect((satu.masihAda, dua.masihAda), (true, false));
    expect(adaptor.permintaan.last.queryParameters['page'], 2);
  });

  test('lampiran memakai alamat terbaru dan tidak mengirim token', () async {
    final repo = KabarRepository(
      klien(
        (p) => p.path == '/pengumuman/7'
            ? balasanJson(sukses(pengumumanContoh(lampiran: lampiranPdfContoh)))
            : ResponseBody.fromBytes([1, 2], 200),
      ),
    );

    expect(await repo.lampiran(7), [1, 2]);
    expect(adaptor.permintaan.map((p) => p.path), [
      '/pengumuman/7',
      'http://uji/media/surat',
    ]);
    expect(adaptor.permintaan.first.headers['Authorization'], 'Bearer rahasia');
    expect(
      adaptor.permintaan.last.headers.containsKey('Authorization'),
      isFalse,
    );
  });

  test('agenda diminta per bulan', () async {
    final repo = KabarRepository(klien((_) => balasanJson(sukses([]))));
    await repo.agenda(DateTime(2027));
    expect(adaptor.permintaan.single.queryParameters, {'bulan': '2027-01'});
  });

  test('tambah anak mengirim tanggal tanpa jam', () async {
    final repo = AnakRepository(klien((_) => balasanJson(sukses({'id': 31}))));
    final id = await repo.tambah(
      nis: 'TA20260002',
      tanggalLahir: DateTime(2021, 3, 4),
      hubungan: HubunganAnak.ibu,
    );
    expect(id, 31);
    expect(adaptor.permintaan.single.data, {
      'nis': 'TA20260002',
      'tanggal_lahir': '2021-03-04',
      'hubungan': 'ibu',
    });
  });

  group('mencatat kegiatan', () {
    final IsianKegiatan isian = (
      judul: 'Membatik daun',
      tema: 'Lingkunganku',
      tanggal: DateTime(2026, 12, 18),
      cerita: 'Anak-anak mencetak pola daun di kain.',
    );

    test('dikirim bersama fotonya, hasilnya id yang baru', () async {
      final repo = KabarRepository(
        klien((_) => balasanJson(sukses({'id': 9}), status: 201)),
      );
      final id = await repo.tambahKegiatan(1, isian, [
        Uint8List(3),
        Uint8List(4),
      ], saatMaju: (_) {});
      expect(id, 9);
      final form = adaptor.permintaan.single.data as FormData;
      expect(Map.fromEntries(form.fields), {
        'kelas_id': '1',
        'judul': 'Membatik daun',
        'tema': 'Lingkunganku',
        'tanggal': '2026-12-18',
        'deskripsi': 'Anak-anak mencetak pola daun di kain.',
      });
      expect(form.files, hasLength(2));
    });

    test('mengubah mengirim yang dikosongkan, tanpa kelas dan foto', () async {
      final repo = KabarRepository(klien((_) => balasanJson(sukses(null))));
      await repo.ubahKegiatan(5, (
        judul: 'Membatik',
        tema: '',
        tanggal: DateTime(2026, 12, 18),
        cerita: '',
      ));
      final p = adaptor.permintaan.single;
      expect((p.method, p.path), ('PUT', '/kegiatan/5'));
      expect(p.data, {
        'judul': 'Membatik',
        'tema': '',
        'tanggal': '2026-12-18',
        'deskripsi': '',
      });
    });

    test('kegiatan kembar harus sama isinya, gurunya, dan fotonya', () async {
      final repo = KabarRepository(
        klien((_) => balasanJson(sukses([kegiatanContoh(id: 8)]))),
      );
      Future<int?> cari(IsianKegiatan isian, {int guru = 3, int foto = 2}) =>
          repo.cariKegiatan(1, isian, idGuru: guru, jumlahFoto: foto);

      expect(await cari(isian), 8);
      expect(await cari(isian, guru: 4), isNull);
      expect(await cari(isian, foto: 1), isNull);
      expect(
        await cari((
          judul: 'Lain',
          tema: isian.tema,
          tanggal: isian.tanggal,
          cerita: isian.cerita,
        )),
        isNull,
      );
      expect(adaptor.permintaan.last.queryParameters, {
        'filter[kelas_id]': 1,
        'sort': '-created_at',
        'per_page': 5,
      });
    });

    test('foto yang sudah terhapus dianggap berhasil', () async {
      final repo = KabarRepository(
        klien((_) => balasanJson(gagal('NOT_FOUND'), status: 404)),
      );
      await repo.hapusFotoKegiatan(51);
      adaptor.balas = (_) => balasanJson(gagal('FORBIDDEN'), status: 403);
      expect(repo.hapusFotoKegiatan(51), throwsA(isA<GalatApi>()));
    });
  });

  group('gudang foto', () {
    late Directory folder;
    setUp(() async {
      folder = await Directory.systemTemp.createTemp('uji_foto');
    });
    tearDown(() => folder.delete(recursive: true));

    GudangFoto gudang(ResponseBody Function(RequestOptions) balas) =>
        GudangFoto(
          klien(balas),
          PembukaBerkas(folderSementara: () async => folder),
        );
    Foto foto(String url) => Foto(kunci: 'kegiatan-1', url: url, caption: null);

    test('diunduh sekali walau alamatnya berganti, tanpa token', () async {
      final g = gudang((_) => ResponseBody.fromBytes([7, 8], 200));
      expect(await g.ambil(foto('http://uji/a')), [7, 8]);
      expect(await g.ambil(foto('http://uji/b')), [7, 8]);

      expect(adaptor.permintaan, hasLength(1));
      expect(
        adaptor.permintaan.single.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('unduhan gagal tidak tersimpan', () async {
      final g = gudang((_) => balasanJson(gagal('FORBIDDEN'), status: 403));
      await expectLater(
        g.ambil(foto('http://uji/a')),
        throwsA(isA<GalatApi>()),
      );

      adaptor.balas = (_) => ResponseBody.fromBytes([9], 200);
      expect(await g.ambil(foto('http://uji/a')), Uint8List.fromList([9]));
    });

    test('foto ikut terhapus saat keluar', () async {
      final berkas = PembukaBerkas(folderSementara: () async => folder);
      final g = GudangFoto(
        klien((_) => ResponseBody.fromBytes([7], 200)),
        berkas,
      );
      await g.ambil(foto('http://uji/a'));
      expect(folder.listSync(recursive: true).whereType<File>(), isNotEmpty);

      await berkas.bersihkan();
      expect(folder.listSync(recursive: true).whereType<File>(), isEmpty);
    });
  });

  test('hanya tautan web, email, dan telepon yang boleh dibuka', () {
    for (final boleh in ['https://a.test', 'mailto:a@b.c', 'tel:0812']) {
      expect(PembukaTautan.periksa(boleh), isNotNull, reason: boleh);
    }
    for (final tolak in [
      'javascript:alert(1)',
      'intent://x#Intent;end',
      'file:///sdcard/a',
      '/dashboard',
      '',
    ]) {
      expect(PembukaTautan.periksa(tolak), isNull, reason: tolak);
    }
  });
}
