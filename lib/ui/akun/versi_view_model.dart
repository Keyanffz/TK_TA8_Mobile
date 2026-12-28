import 'package:flutter/services.dart' show appBuildName, appBuildNumber;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/pembaruan_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/pembuka_berkas.dart';
import '../../domain/models/versi_app.dart';

/// Dari `version` di pubspec saat app dibuat.
final versiTerpasangProvider = Provider<VersiApp>(
  (_) => VersiApp(
    nama: appBuildName ?? '-',
    kode: int.tryParse(appBuildNumber ?? '') ?? 0,
  ),
);

final versiTerbaruProvider = FutureProvider.autoDispose<VersiApp>(
  (ref) => ref.watch(pembaruanRepositoryProvider).terbaru(),
);

/// Untuk titik penanda di tab Akun dan di menunya. Gagal memeriksa dianggap tidak ada update.
final adaUpdateProvider = Provider.autoDispose<bool>((ref) {
  final terbaru = ref.watch(versiTerbaruProvider).value;
  return terbaru != null &&
      terbaru.kode > ref.watch(versiTerpasangProvider).kode;
});

class KeadaanUpdate {
  const KeadaanUpdate({this.persen, this.galat, this.dibuka = false});

  /// Null kalau tidak sedang mengunduh.
  final int? persen;
  final String? galat;

  /// Layar pembaruan Android sudah dibuka. Wali masih bisa membatalkannya di sana.
  final bool dibuka;
}

final updateProvider =
    NotifierProvider.autoDispose<UpdateViewModel, KeadaanUpdate>(
      UpdateViewModel.new,
    );

class UpdateViewModel extends Notifier<KeadaanUpdate> {
  @override
  KeadaanUpdate build() => const KeadaanUpdate();

  Future<void> mulai(VersiApp versi) async {
    if (state.persen != null) return;
    state = const KeadaanUpdate(persen: 0);
    // Unduhan dan kemajuannya tetap ada kalau wali membuka halaman lain.
    final tahan = ref.keepAlive();
    try {
      final apk = await ref
          .read(pembaruanRepositoryProvider)
          .unduh(versi, saatMaju: _catat);
      final asli = await ref.read(pembukaBerkasProvider).pasang(apk);
      state = asli
          ? const KeadaanUpdate(dibuka: true)
          : const KeadaanUpdate(
              galat: 'File update ini tidak cocok dengan aplikasi sekolah sehingga tidak dipasang. Beri tahu sekolah.',
            );
    } on GalatApi catch (galat) {
      state = KeadaanUpdate(galat: galat.pesan);
    } on Exception catch (_) {
      state = const KeadaanUpdate(
        galat: 'Update gagal dibuka di HP ini. Pastikan penyimpanan HP masih cukup, lalu coba lagi.',
      );
    } finally {
      tahan.close();
    }
  }

  void _catat(double bagian) {
    final persen = (bagian * 100).floor().clamp(0, 100);
    if (persen != state.persen) state = KeadaanUpdate(persen: persen);
  }
}
