import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengumuman.dart';
import '../../utils/format.dart';
import '../core/tema/warna.dart';

/// Satu pengumuman di dalam `Grup`.
class BarisPengumuman extends StatelessWidget {
  const BarisPengumuman(
    this.pengumuman, {
    required this.saatDiketuk,
    super.key,
  });

  final Pengumuman pengumuman;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final redup = huruf.bodyMedium?.copyWith(color: Warna.teksRedup);
    final p = pengumuman;
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: saatDiketuk,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p.disematkan)
                Text(
                  'Disematkan sekolah',
                  style: huruf.bodyMedium?.copyWith(
                    color: Warna.hijauTua,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(p.judul, style: huruf.titleLarge),
              const SizedBox(height: 4),
              Text(
                p.cuplikan,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: huruf.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    [
                      formatTanggal(p.terbit),
                      if (p.lampiran != null) 'ada lampiran',
                    ].join(', '),
                    style: redup,
                  ),
                  // Penanda saja: seluruh kotaknya satu tombol.
                  ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Lihat Detail',
                            style: huruf.labelLarge?.copyWith(
                              color: Warna.hijauTua,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Warna.hijauTua,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
