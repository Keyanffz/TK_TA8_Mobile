import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../core/form/pesan_galat.dart';
import '../core/foto_sekolah.dart';
import '../core/gerak.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import 'isian_kegiatan_view_model.dart';

/// Foto di formulir kegiatan: yang sudah tersimpan dulu, lalu yang baru dari HP. Urutannya sama dengan yang dilihat wali.
class IsianFoto extends ConsumerWidget {
  const IsianFoto({
    required this.tersimpan,
    required this.mati,
    required this.galat,
    required this.saatTambah,
    super.key,
  });

  final List<Foto> tersimpan;

  /// Selama kirimannya berjalan.
  final bool mati;
  final String? galat;
  final void Function({required bool galeri}) saatTambah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final vm = ref.read(isianKegiatanProvider.notifier);
    final (:baru, :dihapus, galat: galatFoto, terkirim: _) = ref.watch(
      isianKegiatanProvider,
    );
    final lama = [
      for (final f in tersimpan)
        if (!dihapus.contains(f.id)) f,
    ];
    final jumlah = lama.length + baru.length;
    final sisa = vm.sisa(tersimpan.length);
    final petak = [
      for (final (i, f) in lama.indexed)
        _Petak(
          key: ValueKey(f.id),
          ke: i + 1,
          gambar: FotoSekolah(
            f,
            label: 'Foto ${i + 1} dari $jumlah',
            petak: true,
          ),
          saatHapus: mati ? null : () => vm.hapus(f.id!),
        ),
      for (final (i, f) in baru.indexed)
        _Petak(
          key: ValueKey(f.path),
          ke: lama.length + i + 1,
          gambar: Image.file(
            f,
            fit: BoxFit.cover,
            semanticLabel: 'Foto ${lama.length + i + 1} dari $jumlah',
            cacheWidth: (160 * MediaQuery.devicePixelRatioOf(context)).round(),
            frameBuilder: (_, gambar, bingkai, _) => AnimatedOpacity(
              opacity: bingkai == null ? 0 : 1,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : lamaGerak,
              alwaysIncludeSemantics: true,
              child: gambar,
            ),
            errorBuilder: (_, _, _) => const Center(child: IkonFotoRusak()),
          ),
          saatHapus: mati ? null : () => vm.lepas(f),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Foto (opsional)', style: huruf.labelLarge),
        const SizedBox(height: 4),
        Text(
          jumlah == 0
              ? 'Paling banyak ${IsianKegiatanViewModel.maksimalSekaliKirim} foto.'
              : 'Foto pertama tampil di daftar kegiatan.',
          style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
        ),
        GantiHalus(
          child: petak.isEmpty
              ? const SizedBox(width: double.infinity)
              : GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 12),
                  physics: const NeverScrollableScrollPhysics(),
                  children: petak,
                ),
        ),
        const SizedBox(height: 4),
        if (sisa > 0)
          Wrap(
            spacing: 20,
            children: [
              TextButton.icon(
                onPressed: mati ? null : () => saatTambah(galeri: false),
                style: tombolTeksRata,
                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                label: const Text('Ambil Foto'),
              ),
              TextButton.icon(
                onPressed: mati ? null : () => saatTambah(galeri: true),
                style: tombolTeksRata,
                icon: const Icon(Icons.photo_library_outlined, size: 20),
                label: const Text('Pilih dari Galeri'),
              ),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              baru.length == IsianKegiatanViewModel.maksimalSekaliKirim
                  ? 'Sudah ${IsianKegiatanViewModel.maksimalSekaliKirim} foto. Foto lain dapat ditambahkan setelah kegiatan ini disimpan.'
                  : 'Sudah ${IsianKegiatanViewModel.maksimalPerKegiatan} foto, batas untuk satu kegiatan.',
              style: huruf.bodyMedium,
            ),
          ),
        PesanGalat(galatFoto ?? galat),
      ],
    );
  }
}

/// Satu foto dengan tombol hapus di pojoknya.
class _Petak extends StatelessWidget {
  const _Petak({
    required this.ke,
    required this.gambar,
    required this.saatHapus,
    super.key,
  });

  final int ke;
  final Widget gambar;
  final VoidCallback? saatHapus;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Warna.latarMenu, child: gambar),
        Align(
          alignment: Alignment.topRight,
          child: IconButton(
            onPressed: saatHapus,
            tooltip: 'Hapus foto $ke',
            // Daerah sentuhnya tetap 48, lingkarannya lebih kecil supaya fotonya terlihat.
            icon: const DecoratedBox(
              decoration: BoxDecoration(
                color: Warna.teks,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close_rounded, color: Colors.white, size: 18),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
