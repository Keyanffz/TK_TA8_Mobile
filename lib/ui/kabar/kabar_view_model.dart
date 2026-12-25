import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kabar_repository.dart';
import '../../data/services/klien_api.dart';
import '../../domain/models/agenda.dart';
import '../../domain/models/kegiatan.dart';
import '../../domain/models/pengumuman.dart';
import '../core/daftar_bertahap.dart';

class _Kegiatan extends DaftarBertahap<Kegiatan> {
  @override
  Future<HalamanData<Kegiatan>> ambil(int halaman) =>
      ref.read(kabarRepositoryProvider).kegiatan(halaman);
}

class _Pengumuman extends DaftarBertahap<Pengumuman> {
  @override
  Future<HalamanData<Pengumuman>> ambil(int halaman) =>
      ref.read(kabarRepositoryProvider).pengumuman(halaman);
}

final daftarKegiatanProvider =
    AsyncNotifierProvider.autoDispose<
      DaftarBertahap<Kegiatan>,
      HalamanData<Kegiatan>
    >(_Kegiatan.new);

final daftarPengumumanProvider =
    AsyncNotifierProvider.autoDispose<
      DaftarBertahap<Pengumuman>,
      HalamanData<Pengumuman>
    >(_Pengumuman.new);

final kegiatanProvider = FutureProvider.autoDispose.family<Kegiatan, int>(
  (ref, id) => ref.watch(kabarRepositoryProvider).satuKegiatan(id),
);

final pengumumanProvider = FutureProvider.autoDispose.family<Pengumuman, int>(
  (ref, id) => ref.watch(kabarRepositoryProvider).satuPengumuman(id),
);

/// Agenda satu bulan, kuncinya tanggal 1 bulan itu.
final agendaProvider = FutureProvider.autoDispose
    .family<List<Agenda>, DateTime>(
      (ref, bulan) => ref.watch(kabarRepositoryProvider).agenda(bulan),
    );
