import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/notifikasi_repository.dart';
import '../../data/services/klien_api.dart';
import '../../domain/models/notifikasi.dart';
import '../core/daftar_bertahap.dart';

/// Dipakai lonceng, menu bawah, dan beranda.
final jumlahBelumDibacaProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(notifikasiRepositoryProvider).belumDibaca(),
);

final daftarNotifikasiProvider =
    AsyncNotifierProvider.autoDispose<
      NotifikasiViewModel,
      HalamanData<Notifikasi>
    >(NotifikasiViewModel.new);

class NotifikasiViewModel extends DaftarBertahap<Notifikasi> {
  NotifikasiRepository get _repo => ref.read(notifikasiRepositoryProvider);

  @override
  Future<HalamanData<Notifikasi>> ambil(int halaman) => _repo.daftar(halaman);

  Future<void> baca(String id) async {
    await _repo.baca(id);
    _tandai((n) => n.id == id);
  }

  Future<void> bacaSemua() async {
    await _repo.bacaSemua();
    _tandai((_) => true);
  }

  void _tandai(bool Function(Notifikasi n) cocok) {
    if (!ref.mounted) return;
    ref.invalidate(jumlahBelumDibacaProvider);
    final data = state.value;
    if (data == null) return;
    state = AsyncData(
      HalamanData(
        isi: [for (final n in data.isi) cocok(n) ? n.setelahDibaca() : n],
        halaman: data.halaman,
        masihAda: data.masihAda,
      ),
    );
  }
}
