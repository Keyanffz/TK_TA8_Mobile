import 'package:app/data/repositories/kelas_repository.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/domain/models/kelas.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/adaptor_palsu.dart';
import '../../testing/data_contoh.dart';

void main() {
  final tanggal = DateTime(2026, 12, 8);

  (KelasRepository, AdaptorPalsu) siapkan(Map<String, Object?> data) {
    final adaptor = AdaptorPalsu(backend(data));
    final dio = Dio(BaseOptions(baseUrl: 'http://uji'))
      ..httpClientAdapter = adaptor;
    return (KelasRepository(KlienApi(dio)), adaptor);
  }

  test('kelas tahun ajaran lama tidak ditawarkan', () async {
    final (repo, adaptor) = siapkan({
      '/kelas': [
        kelasDaftarContoh(1, 'TK A1'),
        kelasDaftarContoh(9, 'TK B1', aktif: false),
      ],
    });
    expect((await repo.aktif()).map((k) => (k.id, k.nama)), [(1, 'TK A1')]);
    expect(adaptor.permintaan.single.queryParameters, {'per_page': 100});
  });

  test('absensi yang belum dicatat cukup satu permintaan', () async {
    final (repo, adaptor) = siapkan({
      '/kelas/1/absensi-murid': absensiMuridContoh(),
    });
    final absensi = await repo.absensi(1, tanggal);
    expect(adaptor.permintaan.single.queryParameters, {
      'tanggal': '2026-12-08',
    });
    expect(absensi.murid.every((m) => m.aktif), isTrue);
  });

  test('absensi yang sudah dicatat menandai murid yang sudah pindah', () async {
    final (repo, _) = siapkan({
      '/kelas/1/absensi-murid': absensiMuridContoh(status: semuaHadir),
      '/kelas/1': kelasContoh(pindah: {2}),
    });
    final absensi = await repo.absensi(1, tanggal);
    expect(absensi.murid.map((m) => m.aktif), [true, false, true]);
  });

  test('menyimpan mengirim semua murid aktif sekaligus', () async {
    final (repo, adaptor) = siapkan({
      '/kelas/1/absensi-murid': absensiMuridContoh(
        status: {...semuaHadir, 3: ('alpa', null)},
      ),
      '/kelas/1': kelasContoh(pindah: {2}),
    });
    final absensi = await repo.absensi(1, tanggal);
    final hasil = await repo.simpanAbsensi(
      1,
      tanggal,
      absensi.ubah(1, (
        status: StatusAbsensiMurid.izin,
        keterangan: ' acara keluarga ',
      )),
    );

    final kirim = adaptor.permintaan.last;
    expect(kirim.method, 'PUT');
    expect(kirim.data, {
      'tanggal': '2026-12-08',
      'absensi': [
        {'murid_id': 1, 'status': 'izin', 'keterangan': 'acara keluarga'},
        {'murid_id': 3, 'status': 'alpa', 'keterangan': null},
      ],
    });
    // Balasannya tidak menyebut siapa yang masih aktif, jadi diteruskan dari yang dikirim.
    expect(hasil.murid.map((m) => m.aktif), [true, false, true]);
  });

  test('rekap diminta per bulan', () async {
    final (repo, adaptor) = siapkan({
      '/kelas/1/absensi-murid/rekap': rekapMuridContoh(),
    });
    final rekap = await repo.rekap(1, DateTime(2026, 9));
    expect(adaptor.permintaan.single.queryParameters, {'bulan': '2026-09'});
    expect(rekap.hariTercatat, 18);
  });
}
