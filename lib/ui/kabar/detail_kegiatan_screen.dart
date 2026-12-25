import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../../utils/format.dart';
import '../core/foto_sekolah.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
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
      utama: (k) => _utama(context, k),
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

  Widget _utama(BuildContext context, Kegiatan k) {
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
        ],
      ),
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
