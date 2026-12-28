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

  /// Berlaku selama login ini berlaku. Backend melepasnya sendiri saat pengguna keluar.
  /// Wali memakai alamat lama, supaya app ini tetap jalan dengan backend yang belum punya `/perangkat`.
  Future<void> daftarkanHp(String alamatPush, {required bool staf}) =>
      _klien.put(
        staf ? '/perangkat' : '/wali/perangkat',
        (_) {},
        isi: {'fcm_token': alamatPush},
      );

  Future<void> bacaSemua() => _klien.post('/notifikasi/baca-semua', (_) {});
}
