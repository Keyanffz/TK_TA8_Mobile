import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../core/tombol_pilih.dart';
import '../sesi/sesi_view_model.dart';

/// Anak yang datanya sedang ditampilkan, lewat `aksi` di `Halaman`.
class PemilihAnak extends ConsumerWidget {
  const PemilihAnak(this.sesi, {super.key});

  final WaliMasuk sesi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktif = sesi.anakAktif;
    if (aktif == null) return const SizedBox.shrink();
    return TombolPilih(
      pilihan: sesi.pengguna.anak,
      aktif: aktif,
      tampil: _Anak.new,
      tooltip: 'Ganti anak',
      jarakKiri: 6,
      saatPilih: (anak) => ref.read(sesiProvider.notifier).pilihAnak(anak.id),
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
  const _Anak(this.anak, {required this.satuBaris});

  final Anak anak;
  final bool satuBaris;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final baris = satuBaris ? 1 : null;
    final potong = satuBaris ? TextOverflow.ellipsis : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Bulatan.inisial(anak.namaPanggilan),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                anak.namaPanggilan,
                maxLines: baris,
                overflow: potong,
                style: huruf.labelLarge?.copyWith(
                  color: Warna.teks,
                  height: 1.2,
                ),
              ),
              Text(
                anak.keterangan,
                maxLines: baris,
                overflow: potong,
                style: huruf.bodySmall?.copyWith(
                  color: Warna.teksRedup,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
