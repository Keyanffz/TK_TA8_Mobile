import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/foto_sekolah.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'isian_kegiatan_view_model.dart';
import 'kabar_view_model.dart';
import 'lihat_foto.dart';

class DetailKegiatanScreen extends ConsumerWidget {
  const DetailKegiatanScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    judul: 'Kegiatan',
    bisaKembali: true,
    isi: IsiDariBackend(
      nilai: ref.watch(kegiatanProvider(id)),
      muatUlang: () => ref.refresh(kegiatanProvider(id).future),
      utama: (k) => _utama(
        context,
        k,
        bisaDiurus: switch (ref.watch(sesiProvider).value) {
          StafMasuk(:final staf) => staf.bisaMengurus(k),
          _ => false,
        },
      ),
      lainnya: (k) => [
        for (final (i, f) in k.foto.indexed) ...[
          _FotoDanCaption(
            foto: f,
            label: labelFoto(k, i),
            saatDiketuk: () => lihatFoto(context, k, i),
          ),
          const SizedBox(height: 16),
        ],
      ],
    ),
  );

  Widget _utama(BuildContext context, Kegiatan k, {required bool bisaDiurus}) {
    final huruf = Theme.of(context).textTheme;
    final tema = k.tema;
    final deskripsi = k.deskripsi;
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k.judul, style: huruf.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${k.kelas}, ${formatTanggal(k.tanggal)}',
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          ),
          Text(
            [if (tema != null) 'Tema $tema', 'dari ${k.guru}'].join(', '),
            style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
          ),
          if (deskripsi != null) ...[
            const SizedBox(height: 12),
            Text(deskripsi, style: huruf.bodyLarge),
          ],
          if (bisaDiurus) ...[const SizedBox(height: 4), _Urus(k)],
        ],
      ),
    );
  }
}

/// Untuk guru yang mencatatnya dan Kepala Sekolah.
class _Urus extends ConsumerWidget {
  const _Urus(this.kegiatan);

  final Kegiatan kegiatan;

  Future<void> _hapus(BuildContext context, WidgetRef ref) async {
    final papan = ScaffoldMessenger.of(context);
    final yakin = await showDialog<bool>(
      context: context,
      builder: (konteks) => AlertDialog(
        title: const Text('Hapus kegiatan ini?'),
        content: Text(
          '${kegiatan.foto.isEmpty ? 'Kegiatannya' : 'Kegiatan dan fotonya'} juga hilang untuk wali murid, dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(konteks, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(konteks, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final galat = await ref
        .read(hapusKegiatanProvider.notifier)
        .hapus(kegiatan);
    papan.showSnackBar(
      SnackBar(content: Text(galat?.pesan ?? 'Kegiatan dihapus.')),
    );
    if (galat == null && context.mounted) context.go(Rute.semuaKegiatan);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menghapus = ref.watch(hapusKegiatanProvider).mengirim;
    // Rata dengan teks di atasnya.
    final gaya = TextButton.styleFrom(
      padding: EdgeInsets.zero,
      alignment: Alignment.centerLeft,
    );
    return Wrap(
      spacing: 16,
      children: [
        TextButton(
          onPressed: menghapus
              ? null
              : () => context.go(Rute.ubahKegiatan(kegiatan.id)),
          style: gaya,
          child: const Text('Ubah'),
        ),
        TextButton(
          onPressed: menghapus ? null : () => _hapus(context, ref),
          style: gaya,
          child: Text(menghapus ? 'Menghapus...' : 'Hapus'),
        ),
      ],
    );
  }
}

class _FotoDanCaption extends StatelessWidget {
  const _FotoDanCaption({
    required this.foto,
    required this.label,
    required this.saatDiketuk,
  });

  final Foto foto;
  final String label;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final caption = foto.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          child: Material(
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: FotoSekolah(foto, label: label),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: saatDiketuk),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 6),
          // Sudah dibacakan sebagai nama fotonya.
          ExcludeSemantics(
            child: Text(caption, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ],
    );
  }
}
