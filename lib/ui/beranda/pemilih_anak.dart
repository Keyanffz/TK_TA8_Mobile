import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';

/// Anak yang datanya sedang ditampilkan, di pojok kanan atas. Menunya hanya ada kalau anaknya lebih dari satu.
class PemilihAnak extends ConsumerWidget {
  const PemilihAnak(this.sesi, {super.key});

  final SudahMasuk sesi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktif = sesi.anakAktif;
    if (aktif == null) return const SizedBox.shrink();
    final semua = sesi.pengguna.anak;
    final bisaGanti = semua.length > 1;
    final isi = Padding(
      padding: EdgeInsets.fromLTRB(6, 6, bisaGanti ? 10 : 18, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _Anak(aktif, satuBaris: true)),
          if (bisaGanti) ...[
            const SizedBox(width: 4),
            const Icon(Icons.expand_more_rounded, color: Warna.hijauTua),
          ],
        ],
      ),
    );
    return Material(
      color: Warna.kartu,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: bisaGanti
          ? Semantics(
              container: true,
              button: true,
              child: PopupMenuButton<int>(
                tooltip: 'Ganti anak',
                position: PopupMenuPosition.under,
                offset: const Offset(0, 8),
                constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
                onSelected: (id) {
                  HapticFeedback.selectionClick();
                  ref.read(sesiProvider.notifier).pilihAnak(id);
                },
                itemBuilder: (_) => [
                  for (final anak in semua)
                    PopupMenuItem(
                      value: anak.id,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Semantics(
                        selected: anak.id == aktif.id,
                        child: Row(
                          children: [
                            Expanded(child: _Anak(anak)),
                            if (anak.id == aktif.id)
                              const Icon(
                                Icons.check_rounded,
                                color: Warna.hijauTua,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
                child: isi,
              ),
            )
          : MergeSemantics(child: isi),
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
  const _Anak(this.anak, {this.satuBaris = false});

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
