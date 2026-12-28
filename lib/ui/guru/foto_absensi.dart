import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/foto_penuh.dart';
import '../core/gerak.dart';
import '../core/tampilan_galat.dart';
import '../core/tema/warna.dart';

/// Swafoto atau lampiran milik satu orang, utuh tanpa dipotong. Diketuk untuk memperbesar.
class FotoAbsensi extends ConsumerWidget {
  const FotoAbsensi(this.isi, {required this.label, super.key});

  static const _tinggi = 240.0;

  final FutureProvider<Uint8List> isi;

  /// Untuk pembaca layar.
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ColoredBox(
      color: Warna.netralLembut,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: _tinggi,
          minWidth: double.infinity,
        ),
        child: GantiHalus(
          child: switch (ref.watch(isi)) {
            AsyncValue(:final value?) => _gambar(context, value),
            AsyncError(:final error, isLoading: false) => Padding(
              padding: const EdgeInsets.all(16),
              child: TampilanGalat(
                galat: error,
                cobaLagi: () => ref.invalidate(isi),
              ),
            ),
            _ => const SizedBox(
              height: _tinggi,
              child: Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat foto'),
              ),
            ),
          },
        ),
      ),
    );
  }

  Widget _gambar(BuildContext context, Uint8List foto) {
    Widget gambar() => Image.memory(
      foto,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (context, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ColoredBox(
            color: Warna.netralLembut,
            child: Text(
              'Foto ini tidak dapat ditampilkan.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      button: true,
      image: true,
      label: label,
      child: InkWell(
        onTap: () => bukaFotoPenuh(context, [
          (
            gambar: Semantics(image: true, label: label, child: gambar()),
            caption: null,
          ),
        ]),
        child: SizedBox(height: _tinggi, child: gambar()),
      ),
    );
  }
}
