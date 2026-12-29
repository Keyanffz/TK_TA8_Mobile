import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../core/titik_penanda.dart';
import '../core/tombol_pilih.dart';
import '../sesi/sesi_view_model.dart';
import '../tagihan/tagihan_view_model.dart';

/// Anak yang datanya sedang ditampilkan, lewat `aksi` di `Halaman`.
class PemilihAnak extends ConsumerWidget {
  const PemilihAnak(this.sesi, {super.key});

  final WaliMasuk sesi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktif = sesi.anakAktif;
    if (aktif == null) return const SizedBox.shrink();
    final semua = sesi.pengguna.anak;
    final menunggak = semua.length > 1
        ? ref.watch(anakMenunggakProvider).value ?? const {}
        : const <int>{};
    // Tagihan anak yang sedang tampil sudah terbaca di halamannya.
    final lainnya = [
      for (final anak in semua)
        if (anak.id != aktif.id && menunggak.contains(anak.id))
          anak.namaPanggilan,
    ];
    // Di layar sempit atau huruf besar, tempatnya untuk nama anak, bukan huruf awalnya.
    final sempit =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(300);
    return TombolPilih(
      pilihan: semua,
      aktif: aktif,
      tampil: (anak, {required satuBaris}) => _Anak(
        anak,
        satuBaris: satuBaris,
        denganInisial: !satuBaris || !sempit,
        menunggak: !satuBaris && menunggak.contains(anak.id),
      ),
      tooltip: 'Ganti anak',
      jarakKiri: sempit ? 14 : 5,
      penanda: lainnya.isEmpty
          ? null
          : 'Tagihan ${lainnya.join(', ')} terlambat',
      saatPilih: (anak) {
        ref.invalidate(anakMenunggakProvider);
        ref.read(sesiProvider.notifier).pilihAnak(anak.id);
      },
    );
  }
}

class BelumAdaAnak extends StatelessWidget {
  const BelumAdaAnak({super.key});

  @override
  Widget build(BuildContext context) => KartuUtama(
    child: Text(
      'Belum ada anak yang tertaut ke akun ini. Hubungi Kepala Sekolah.',
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}

class _Anak extends StatelessWidget {
  const _Anak(
    this.anak, {
    required this.satuBaris,
    required this.denganInisial,
    required this.menunggak,
  });

  final Anak anak;
  final bool satuBaris;
  final bool denganInisial;
  final bool menunggak;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (denganInisial) ...[
          Bulatan.inisial(anak.namaPanggilan, kecil: satuBaris),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                anak.namaPanggilan,
                maxLines: satuBaris ? 1 : null,
                overflow: satuBaris ? TextOverflow.ellipsis : null,
                style: huruf.labelLarge?.copyWith(
                  color: Warna.teks,
                  height: 1.2,
                ),
              ),
              // Di tombolnya cukup nama, supaya barnya lega. Kelasnya ada di menu dan di halaman Akun.
              if (!satuBaris)
                Text(
                  anak.keterangan,
                  style: huruf.bodySmall?.copyWith(
                    color: Warna.teksRedup,
                    height: 1.2,
                  ),
                ),
              if (menunggak) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const TitikPenanda('Tagihan terlambat'),
                    const SizedBox(width: 6),
                    Flexible(
                      child: ExcludeSemantics(
                        child: Text(
                          'Tagihan terlambat',
                          style: huruf.bodyMedium?.copyWith(
                            color: Warna.bahaya,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
