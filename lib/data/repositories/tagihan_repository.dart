import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/tagihan.dart';
import '../services/klien_api.dart';

final tagihanRepositoryProvider = Provider<TagihanRepository>(
  (ref) => TagihanRepository(ref.watch(klienApiProvider)),
);

class TagihanRepository {
  const TagihanRepository(this._klien);

  final KlienApi _klien;

  // ponytail: satu halaman terbesar API, cukup untuk sekitar tujuh tahun SPP satu anak. Pakai paginasi kalau lebih.
  static const _perHalaman = 100;

  Future<List<Tagihan>> daftar(int idAnak) => _klien.get(
    '/tagihan',
    (data) => [
      for (final t in data as List) Tagihan.fromJson(t as Map<String, dynamic>),
    ],
    query: {'filter[murid_id]': idAnak, 'per_page': _perHalaman},
  );

  /// Id anak wali ini yang punya tagihan terlambat.
  Future<Set<int>> anakMenunggak() => _klien.get(
    '/tagihan',
    (data) => {
      for (final t in data as List)
        ((t as Map<String, dynamic>)['murid'] as Map<String, dynamic>)['id']
            as int,
    },
    query: {
      'filter[status]': StatusTagihan.terlambat.kode,
      'per_page': _perHalaman,
    },
  );

  Future<Tagihan> detail(int id) => _klien.get(
    '/tagihan/$id',
    (data) => Tagihan.fromJson(data as Map<String, dynamic>),
  );

  /// Pembayaran semua anak wali ini, terbaru dulu.
  Future<List<Pembayaran>> riwayat() => _klien.get(
    '/pembayaran',
    (data) => [
      for (final p in data as List)
        Pembayaran.fromJson(p as Map<String, dynamic>),
    ],
    query: {'per_page': _perHalaman},
  );

  Future<List<int>> kwitansi(int idPembayaran) =>
      _klien.unduh('/pembayaran/$idPembayaran/kwitansi');
}
