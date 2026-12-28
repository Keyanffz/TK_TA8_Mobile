import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../absensi/absensi_view_model.dart';
import '../absensi/kartu_absen.dart';
import '../beranda/bagian_kabar.dart';
import '../beranda/sapaan.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tampilan_galat.dart';
import '../core/tema/ukuran.dart';

/// Kerangka beranda guru dan Kepala Sekolah: absen paling atas, lalu [bagian] dari ringkasan masing-masing.
/// Keduanya dimuat terpisah, supaya absen tetap bisa dibuka saat ringkasannya gagal.
class BerandaStaf<T> extends ConsumerWidget {
  const BerandaStaf(
    this.staf, {
    required this.ringkasan,
    required this.bagian,
    this.saatDitarik,
    super.key,
  });

  final Staf staf;
  final FutureProvider<T> ringkasan;

  /// Memuat ulang yang tampil di [bagian] tetapi tidak berasal dari [ringkasan].
  final VoidCallback? saatDitarik;
  final List<Widget> Function(T ringkasan) bagian;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isi = ref.watch(ringkasan);
    return Halaman(
      judul: 'Beranda',
      isi: IsiDariBackend(
        kepala: Sapaan(staf.nama),
        nilai: ref.watch(absensiHariIniProvider),
        muatUlang: () {
          saatDitarik?.call();
          return Future.wait([
            ref.refresh(absensiHariIniProvider.future),
            ref.refresh(ringkasan.future),
          ]);
        },
        utama: (hariIni) =>
            KartuAbsen(hariIni, kepalaSekolah: staf.kepalaSekolah),
        lainnya: (hariIni) => [
          if (hariIni.susulan.isNotEmpty) ...[
            TautanSusulan(hariIni.susulan),
            const SizedBox(height: Ukuran.antarBagian),
          ],
          const BarisBelumDibaca(),
          ...switch (isi) {
            AsyncValue(:final value, hasValue: true) => bagian(value as T),
            AsyncError(:final error, isLoading: false) => [
              Grup([
                IsiKotak(
                  child: TampilanGalat(
                    galat: error,
                    cobaLagi: () => ref.invalidate(ringkasan),
                  ),
                ),
              ]),
            ],
            _ => [
              const Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
            ],
          },
        ],
      ),
    );
  }
}
