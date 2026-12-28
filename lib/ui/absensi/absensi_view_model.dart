import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/absensi_repository.dart';
import '../../domain/models/absensi.dart';

final absensiHariIniProvider = FutureProvider.autoDispose<AbsensiHariIni>((
  ref,
) async {
  final status = await ref.watch(absensiRepositoryProvider).hariIni();
  final sisa = status.sampaiBerubah;
  if (sisa != null && ref.mounted) {
    // Tombolnya berganti sendiri saat jam absen buka atau tutup.
    final pengingat = Timer(
      sisa + const Duration(seconds: 1),
      ref.invalidateSelf,
    );
    ref.onDispose(pengingat.cancel);
  }
  return status;
});

/// Satu bulan, kuncinya tanggal 1 bulan itu.
final riwayatAbsensiProvider = FutureProvider.autoDispose
    .family<List<HariAbsensi>, DateTime>(
      (ref, bulan) => ref.watch(absensiRepositoryProvider).riwayat(bulan),
    );
