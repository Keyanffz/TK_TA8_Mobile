import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/tagihan_repository.dart';
import '../../domain/models/tagihan.dart';

typedef DaftarTagihan = ({
  List<Tagihan> belumLunas,
  List<Tagihan> selesai,
  int totalSisa,
});

final daftarTagihanProvider = FutureProvider.autoDispose
    .family<DaftarTagihan, int>((ref, idAnak) async {
      final semua = await ref.watch(tagihanRepositoryProvider).daftar(idAnak);
      final belumLunas = semua.where((t) => t.terbuka).toList()
        ..sort((a, b) => a.jatuhTempo.compareTo(b.jatuhTempo));
      final selesai = semua.where((t) => !t.terbuka).toList()
        ..sort((a, b) => b.jatuhTempo.compareTo(a.jatuhTempo));
      return (
        belumLunas: belumLunas,
        selesai: selesai,
        totalSisa: belumLunas.fold(0, (jumlah, t) => jumlah + t.sisa),
      );
    });

/// Untuk penanda di `PemilihAnak`. Gagal memuatnya tidak mengganggu halaman, penandanya saja yang tidak ada.
final anakMenunggakProvider = FutureProvider.autoDispose<Set<int>>(
  (ref) => ref.watch(tagihanRepositoryProvider).anakMenunggak(),
);

final detailTagihanProvider = FutureProvider.autoDispose.family<Tagihan, int>(
  (ref, id) => ref.watch(tagihanRepositoryProvider).detail(id),
);

final riwayatPembayaranProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(tagihanRepositoryProvider).riwayat(),
);
