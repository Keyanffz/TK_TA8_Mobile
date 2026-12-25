import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/notifikasi.dart';
import '../services/klien_api.dart';

final notifikasiRepositoryProvider = Provider<NotifikasiRepository>(
  (ref) => NotifikasiRepository(ref.watch(klienApiProvider)),
);

class NotifikasiRepository {
  const NotifikasiRepository(this._klien);

  final KlienApi _klien;

  Future<HalamanData<Notifikasi>> daftar(int halaman) =>
      _klien.daftar('/notifikasi', Notifikasi.fromJson, halaman: halaman);

  Future<int> belumDibaca() => _klien.get(
    '/notifikasi/belum-dibaca',
    (data) => (data as Map<String, dynamic>)['jumlah'] as int,
  );

  Future<void> baca(String id) => _klien.post('/notifikasi/$id/baca', (_) {});

  Future<void> bacaSemua() => _klien.post('/notifikasi/baca-semua', (_) {});
}
