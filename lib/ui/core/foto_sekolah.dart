import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/gudang_foto.dart';
import '../../domain/models/kegiatan.dart';
import 'tema/warna.dart';

@immutable
class _PenyediaFoto extends ImageProvider<_PenyediaFoto> {
  const _PenyediaFoto(this.foto, this.gudang);

  final Foto foto;
  final GudangFoto gudang;

  @override
  Future<_PenyediaFoto> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _PenyediaFoto key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _muat(decode), scale: 1);

  Future<ui.Codec> _muat(ImageDecoderCallback decode) async {
    final isi = await gudang.ambil(foto);
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(isi));
    } catch (_) {
      await gudang.buang(foto);
      rethrow;
    }
  }

  // Alamatnya ikut dibandingkan supaya foto yang gagal dicoba lagi setelah halaman dimuat ulang.
  @override
  bool operator ==(Object other) =>
      other is _PenyediaFoto &&
      other.foto.kunci == foto.kunci &&
      other.foto.url == foto.url;

  @override
  int get hashCode => Object.hash(foto.kunci, foto.url);
}

/// Foto dari sekolah yang alamatnya bertanda tangan.
class FotoSekolah extends ConsumerWidget {
  const FotoSekolah(
    this.foto, {
    required this.label,
    this.fit = BoxFit.cover,
    this.latar = Warna.hijauLembut,
    this.petak = false,
    super.key,
  });

  final Foto foto;

  /// Untuk pembaca layar.
  final String label;
  final BoxFit fit;
  final Color latar;

  /// Petak kecil di grid tiga kolom: didekode sekecil itu, dan gagalnya cukup ikon.
  final bool petak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    return Semantics(
      // Di luar Image, supaya tetap bernama selama fotonya belum termuat.
      image: true,
      label: label,
      child: ColoredBox(
        color: latar,
        child: Image(
          // Foto aslinya selebar 1600; didekode selebar layar supaya hemat memori.
          image: ResizeImage(
            _PenyediaFoto(foto, ref.watch(gudangFotoProvider)),
            width: (media.size.width * media.devicePixelRatio / (petak ? 3 : 1))
                .round(),
          ),
          fit: fit,
          excludeFromSemantics: true,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => Center(
            child: petak
                ? const IkonFotoRusak()
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Foto gagal dimuat. Tarik halaman ke bawah untuk memuat ulang.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: latar == Warna.hijauLembut
                            ? Warna.hijauTua
                            : Colors.white,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Pengganti foto yang petaknya terlalu kecil untuk tulisan.
class IkonFotoRusak extends StatelessWidget {
  const IkonFotoRusak({super.key});

  @override
  Widget build(BuildContext context) => const Icon(
    Icons.broken_image_outlined,
    color: Warna.teksRedup,
    semanticLabel: 'Foto tidak dapat ditampilkan',
  );
}
