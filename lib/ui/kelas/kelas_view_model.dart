import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kelas_repository.dart';
import '../../data/services/galat_api.dart';
import '../../domain/models/kelas.dart';
import '../core/form/form_view_model.dart';

final muridKelasProvider = FutureProvider.autoDispose
    .family<List<MuridKelas>, int>(
      (ref, kelas) => ref.watch(kelasRepositoryProvider).murid(kelas),
    );

/// Kuncinya id kelas dan tanggal 1 bulan itu.
final rekapKelasProvider = FutureProvider.autoDispose
    .family<RekapKelas, ({int kelas, DateTime bulan})>(
      (ref, k) => ref.watch(kelasRepositoryProvider).rekap(k.kelas, k.bulan),
    );

typedef LembarAbsensi = ({int kelas, DateTime tanggal});

final absensiKelasProvider = AsyncNotifierProvider.autoDispose
    .family<AbsensiKelasViewModel, AbsensiKelas, LembarAbsensi>(
      AbsensiKelasViewModel.new,
    );

final simpanAbsensiProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

/// Lembar yang diubah guru dan belum disimpan, atau null. Hanya satu, karena pindah lembar selalu ditanyakan dulu.
final belumDisimpanProvider =
    NotifierProvider.autoDispose<BelumDisimpan, LembarAbsensi?>(
      BelumDisimpan.new,
    );

class BelumDisimpan extends Notifier<LembarAbsensi?> {
  @override
  LembarAbsensi? build() => null;

  void tandai(LembarAbsensi lembar, {required bool berubah}) {
    if (berubah) {
      state = lembar;
    } else if (state == lembar) {
      state = null;
    }
  }
}

/// Isian guru hanya ada di memori. Data murid tidak disimpan di HP.
class AbsensiKelasViewModel extends AsyncNotifier<AbsensiKelas> {
  AbsensiKelasViewModel(this.lembar);

  final LembarAbsensi lembar;

  @override
  Future<AbsensiKelas> build() async {
    final baru = await ref
        .watch(kelasRepositoryProvider)
        .absensi(lembar.kelas, lembar.tanggal);
    if (!ref.mounted) return baru;
    // Dimuat ulang misalnya saat app dibuka kembali. Isian yang belum disimpan tidak boleh hilang.
    final lama = state.value;
    final hasil = lama == null ? baru : baru.teruskan(lama);
    _tandai(hasil);
    return hasil;
  }

  void _tandai(AbsensiKelas absensi) => ref
      .read(belumDisimpanProvider.notifier)
      .tandai(lembar, berubah: absensi.berubah);

  void _pakai(AbsensiKelas absensi) {
    state = AsyncData(absensi);
    _tandai(absensi);
  }

  void ubah(int idMurid, CatatanMurid isian) =>
      _pakai(state.requireValue.ubah(idMurid, isian));

  void buangPerubahan() => _pakai(state.requireValue.tanpaPerubahan());

  /// [saatDiterima] ditunggu sebelum isinya berganti, karena pergantian itu yang menutup tombolnya.
  Future<void> simpan({Future<void> Function()? saatDiterima}) async {
    try {
      final hasil = await ref
          .read(kelasRepositoryProvider)
          .simpanAbsensi(lembar.kelas, lembar.tanggal, state.requireValue);
      await saatDiterima?.call();
      if (!ref.mounted) return;
      _pakai(hasil);
      ref.invalidate(rekapKelasProvider);
    } on GalatApi catch (galat) {
      // Murid atau hari liburnya berubah sejak dimuat, jadi menyimpan lagi harus memakai daftar yang baru.
      if (galat.kode == KodeGalat.aturanBisnis && ref.mounted) {
        ref.invalidateSelf();
      }
      rethrow;
    }
  }
}
