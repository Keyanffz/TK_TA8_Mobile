import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../../utils/format.dart';
import '../core/foto_sekolah.dart';
import '../core/tema/warna.dart';

/// Satu kegiatan kelas dengan foto pertamanya.
class KartuKegiatan extends StatelessWidget {
  const KartuKegiatan(this.kegiatan, {required this.saatDiketuk, super.key});

  final Kegiatan kegiatan;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final k = kegiatan;
    final fotoLain = k.foto.length - 1;
    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: saatDiketuk,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (k.foto.isNotEmpty)
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ExcludeSemantics(
                        child: FotoSekolah(k.foto.first, label: ''),
                      ),
                      if (fotoLain > 0)
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Warna.teks,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                '+$fotoLain foto',
                                style: huruf.bodyMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.judul, style: huruf.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '${k.kelas}, ${formatTanggal(k.tanggal)}',
                      style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
