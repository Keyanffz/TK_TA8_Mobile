import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/kabar_repository.dart';
import '../../domain/models/pengumuman.dart';
import '../../utils/format.dart';
import '../core/buka_pdf.dart';
import '../core/foto_sekolah.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import 'isi_html.dart';
import 'kabar_view_model.dart';

class DetailPengumumanScreen extends ConsumerWidget {
  const DetailPengumumanScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Halaman(
    judul: 'Pengumuman',
    bisaKembali: true,
    isi: IsiDariBackend(
      nilai: ref.watch(pengumumanProvider(id)),
      muatUlang: () => ref.refresh(pengumumanProvider(id).future),
      utama: (p) => _utama(context, p),
      lainnya: (p) => [
        if (p.fotoLampiran case final foto?)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: FotoSekolah(
              foto,
              label: 'Lampiran ${p.lampiran!.nama}',
              fit: BoxFit.fitWidth,
            ),
          )
        else if (p.lampiran case final lampiran?)
          Grup([_LampiranPdf(p.id, lampiran)]),
      ],
    ),
  );

  Widget _utama(BuildContext context, Pengumuman p) {
    final huruf = Theme.of(context).textTheme;
    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(p.judul, style: huruf.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${formatTanggal(p.terbit)}, dari ${p.penulis}',
            style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: 16),
          IsiHtml(p.isi),
        ],
      ),
    );
  }
}

class _LampiranPdf extends ConsumerWidget {
  const _LampiranPdf(this.idPengumuman, this.lampiran);

  final int idPengumuman;
  final Lampiran lampiran;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Bulatan(
            warna: Warna.hijauTua,
            latar: Warna.hijauLembut,
            child: Icon(Icons.picture_as_pdf_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lampiran.nama, style: huruf.labelLarge),
                    Text(
                      'PDF, ${formatUkuran(lampiran.ukuran)}',
                      style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                    ),
                  ],
                ),
                TombolBukaPdf(
                  label: 'Buka',
                  labelPembacaLayar: 'Buka lampiran ${lampiran.nama}',
                  // Nama aslinya diketik orang, jadi tidak dipakai sebagai nama berkas.
                  namaBerkas: 'lampiran-pengumuman-$idPengumuman.pdf',
                  ambil: () =>
                      ref.read(kabarRepositoryProvider).lampiran(idPengumuman),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
