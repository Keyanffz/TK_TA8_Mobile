import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/tagihan.dart';
import '../../routing/rute.dart';
import '../beranda/pemilih_anak.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../sesi/sesi_view_model.dart';
import 'baris_tagihan.dart';
import 'ringkasan_tagihan.dart';
import 'tagihan_view_model.dart';

class TagihanScreen extends ConsumerWidget {
  const TagihanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! WaliMasuk) return const SizedBox.shrink();
    final anak = sesi.anakAktif;

    void buka(Tagihan t) => context.go(Rute.detailTagihan(t.id));

    return Halaman(
      judul: 'Tagihan',
      aksi: PemilihAnak(sesi),
      isi: anak == null
          ? const GulirHalaman(utama: BelumAdaAnak())
          : IsiDariBackend(
              nilai: ref.watch(daftarTagihanProvider(anak.id)),
              muatUlang: () {
                ref.invalidate(anakMenunggakProvider);
                return ref.refresh(daftarTagihanProvider(anak.id).future);
              },
              utama: (data) => data.belumLunas.isEmpty
                  ? TagihanBeres(
                      judul: data.selesai.isEmpty
                          ? 'Belum ada tagihan untuk ${anak.namaPanggilan}'
                          : 'Semua tagihan ${anak.namaPanggilan} sudah lunas',
                    )
                  : RingkasanTagihan(
                      tagihan: data.belumLunas,
                      sisa: data.totalSisa,
                      // Beberapa tagihan dibuka dari daftarnya di bawah.
                      tombol: data.belumLunas.length > 1
                          ? null
                          : FilledButton(
                              onPressed: () => buka(data.belumLunas.first),
                              child: const Text('Lihat Rincian'),
                            ),
                    ),
              lainnya: (data) => [
                if (data.belumLunas.length > 1) ...[
                  Grup([
                    for (final t in data.belumLunas)
                      BarisTagihan(t, saatDiketuk: () => buka(t)),
                  ]),
                  const SizedBox(height: 24),
                ],
                Grup([
                  BarisTautan(
                    judul: 'Riwayat Pembayaran',
                    saatDiketuk: () => context.go(Rute.riwayatPembayaran),
                  ),
                ]),
                if (data.selesai.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Sudah selesai',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Grup([
                    for (final t in data.selesai)
                      BarisTagihan(t, saatDiketuk: () => buka(t)),
                  ]),
                ],
              ],
            ),
    );
  }
}
