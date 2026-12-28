import 'dart:typed_data';

import 'package:app/data/repositories/absensi_guru_repository.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/absensi.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';

void main() {
  late AdaptorPalsu adaptor;
  final tanggal = DateTime(2026, 12, 28);

  AbsensiGuruRepository repo(ResponseBody Function(RequestOptions) balas) {
    adaptor = AdaptorPalsu(balas);
    final klien = KlienApi(
      Dio(BaseOptions(baseUrl: 'http://uji'))..httpClientAdapter = adaptor,
    )..token = 'token-kepsek';
    return AbsensiGuruRepository(klien);
  }

  RequestOptions kiriman() => adaptor.permintaan.single;

  AbsensiGuruRepository penerima() => repo(
    (_) => balasanJson({...sukses(null), 'message': 'Kalimat backend.'}),
  );

  test('riwayat satu orang dikelompokkan per hari', () async {
    final hasil = await repo(
      backend({
        '/absensi': [
          absensiContoh(id: 2, jenis: 'pulang', jam: '11:20'),
          absensiContoh(),
          absensiContoh(id: 3, tanggal: '2026-12-26', status: 'terlambat'),
        ],
      }),
    ).riwayat(7, DateTime(2026, 12));
    expect(kiriman().queryParameters, {'user_id': 7, 'bulan': '2026-12'});
    expect(hasil.map((h) => h.jam), [
      'Masuk 06.58, pulang 11.20',
      'Masuk 06.58',
    ]);
  });

  test('nomor HP guru, tanpa yang kosong', () async {
    final hasil = await repo(
      backend({
        '/guru': [
          {
            'id': 1,
            'user': {'id': 7, 'no_hp': '081200000007'},
          },
          {
            'id': 2,
            'user': {'id': 8, 'no_hp': null},
          },
        ],
      }),
    ).nomorHp();
    expect(hasil, {7: '081200000007'});
  });

  test('absensi satu tanggal, dengan lampiran dan pengoreksinya', () async {
    final hasil = await repo(
      backend({
        '/absensi/harian': absensiHarianContoh(
          peserta: [
            pesertaContoh(
              2,
              'Budi',
              masuk: absensiContoh(
                status: 'sakit',
                catatan: 'Surat dokter menyusul',
                lampiran: {'jenis': 'pdf', 'url': 'http://uji/media/surat'},
              ),
            ),
          ],
        ),
      }),
    ).harian(tanggal);
    expect(kiriman().queryParameters, {'tanggal': '2026-12-28'});
    final masuk = hasil.peserta.single.hari.masuk!;
    expect(masuk.id, 40);
    expect(masuk.jarak, 11);
    expect(masuk.adaFoto, isTrue);
    expect(masuk.lampiran, (pdf: true, url: 'http://uji/media/surat'));
    expect(masuk.dikoreksiPada, DateTime.utc(2026, 12, 28, 12));
  });

  test('rekap diminta per bulan', () async {
    final hasil = await repo(
      backend({
        '/absensi/rekap': [rekapGuruContoh(2, 'Budi', hadir: 3)],
      }),
    ).rekap(DateTime(2026, 9));
    expect(kiriman().queryParameters, {'bulan': '2026-09'});
    expect(hasil.single.ringkasan, '3 hadir');
  });

  test('swafoto memakai token, lampiran bertanda tangan tidak', () async {
    ResponseBody gambar(RequestOptions _) =>
        ResponseBody.fromBytes([1, 2, 3], 200);
    expect(await repo(gambar).foto(40), [1, 2, 3]);
    expect(kiriman().path, '/absensi/40/foto');
    expect(kiriman().headers['Authorization'], 'Bearer token-kepsek');

    expect(await repo(gambar).lampiran('http://uji/media/surat'), [1, 2, 3]);
    expect(kiriman().headers, isNot(contains('Authorization')));
  });

  test('koreksi tanpa lampiran, hasilnya kalimat backend', () async {
    final pesan = await penerima().koreksi(
      40,
      status: StatusAbsensi.tidakHadir,
      catatan: 'Tidak datang',
    );
    expect(pesan, 'Kalimat backend.');
    expect(kiriman().method, 'PATCH');
    expect(kiriman().path, '/absensi/40/koreksi');
    expect(kiriman().data, {
      'status': 'tidak_hadir',
      'catatan': 'Tidak datang',
    });
  });

  test('lampiran ikut sebagai berkas', () async {
    await penerima().koreksi(
      40,
      status: StatusAbsensi.sakit,
      catatan: 'Surat dokter',
      lampiran: Uint8List.fromList([1, 2, 3]),
    );
    expect(kiriman().method, 'PATCH');
    final isi = kiriman().data as FormData;
    expect(Map.fromEntries(isi.fields), {
      'status': 'sakit',
      'catatan': 'Surat dokter',
    });
    expect(isi.files.single.key, 'lampiran');
    expect(isi.files.single.value.length, 3);
  });

  test('status hanya dikirim untuk absen masuk', () async {
    await penerima().catat(
      idGuru: 2,
      tanggal: tanggal,
      jenis: JenisAbsen.masuk,
      status: StatusAbsensi.hadir,
      catatan: 'Lupa absen',
    );
    expect(kiriman().path, '/absensi/koreksi');
    expect(kiriman().data, {
      'user_id': 2,
      'tanggal': '2026-12-28',
      'jenis': 'masuk',
      'status': 'hadir',
      'catatan': 'Lupa absen',
    });

    await penerima().catat(
      idGuru: 2,
      tanggal: tanggal,
      jenis: JenisAbsen.pulang,
      catatan: 'Lupa absen',
    );
    expect(kiriman().data, isNot(contains('status')));
  });

  test('akses susulan diberi dan dicabut', () async {
    await penerima().beriSusulan(
      idGuru: 2,
      tanggal: tanggal,
      jenis: JenisAbsen.pulang,
      catatan: 'Wi-Fi mati',
    );
    expect(kiriman().method, 'POST');
    expect(kiriman().data, {
      'user_id': 2,
      'tanggal': '2026-12-28',
      'jenis': 'pulang',
      'catatan': 'Wi-Fi mati',
    });

    expect(await penerima().cabutSusulan(5), 'Kalimat backend.');
    expect(kiriman().method, 'DELETE');
    expect(kiriman().path, '/absensi/susulan/5');
  });
}
