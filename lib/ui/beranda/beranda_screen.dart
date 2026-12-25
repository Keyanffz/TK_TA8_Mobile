import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda.dart';
import '../../domain/models/tagihan.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/petak_tanggal.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import '../tagihan/ringkasan_tagihan.dart';
import 'beranda_view_model.dart';
import 'pemilih_anak.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();
    final anak = sesi.anakAktif;

    return Halaman(
      sapaan: 'Halo,',
      judul: sesi.pengguna.nama,
      aksi: PemilihAnak(sesi),
      isi: anak == null
          ? const GulirHalaman(utama: BelumAdaAnak())
          : IsiDariBackend(
              nilai: ref.watch(berandaProvider(anak.id)),
              muatUlang: () => ref.refresh(berandaProvider(anak.id).future),
              utama: (beranda) => beranda.tagihan.isEmpty
                  ? TagihanBeres(
                      judul: 'Semua tagihan ${anak.namaPanggilan} sudah lunas',
                      keterangan: 'Tagihan baru akan muncul di sini.',
                    )
                  : RingkasanTagihan(
                      tagihan: beranda.tagihan,
                      sisa: beranda.totalBelumBayar,
                      tombol: _tombol(context, beranda.tagihan),
                    ),
              lainnya: (beranda) => _lainnya(context, beranda),
            ),
    );
  }

  Widget _tombol(BuildContext context, List<Tagihan> tagihan) =>
      tagihan.length == 1
      ? FilledButton(
          onPressed: () => context.go(Rute.detailTagihan(tagihan.first.id)),
          child: const Text('Lihat Rincian'),
        )
      : FilledButton(
          onPressed: () => context.go(Rute.tagihan),
          child: Text('Lihat ${tagihan.length} Tagihan'),
        );

  List<Widget> _lainnya(BuildContext context, Beranda beranda) {
    final huruf = Theme.of(context).textTheme;
    final info = beranda.info;
    return [
      if (info != null) ...[_Info(info), const SizedBox(height: 20)],
      Text('Agenda sekolah', style: huruf.titleLarge),
      const SizedBox(height: 8),
      Grup([
        if (beranda.agenda.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Belum ada agenda dalam waktu dekat.',
              style: huruf.bodyLarge,
            ),
          ),
        for (final a in beranda.agenda) _BarisAgenda(a),
      ]),
    ];
  }
}

class _Info extends StatelessWidget {
  const _Info(this.info);

  final InfoSekolah info;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final sampai = info.berlakuSampai;
    final (warna, latar, ikon) = switch (info.nada) {
      NadaInfo.info => (
        Warna.hijauTua,
        Warna.hijauLembut,
        Icons.campaign_outlined,
      ),
      NadaInfo.penting => (
        Warna.menunggu,
        Warna.menungguLembut,
        Icons.campaign_outlined,
      ),
      NadaInfo.peringatan => (
        Warna.bahaya,
        Warna.bahayaLembut,
        Icons.warning_amber_rounded,
      ),
    };
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bulatan(warna: Colors.white, latar: warna, child: Icon(ikon)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.nada.label,
                      style: huruf.bodyMedium?.copyWith(
                        color: warna,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(info.judul, style: huruf.titleLarge),
                    const SizedBox(height: 4),
                    Text(info.isi, style: huruf.bodyLarge),
                    if (sampai != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Berlaku sampai ${formatTanggal(sampai)}',
                        style: huruf.bodyMedium,
                      ),
                    ],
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

class _BarisAgenda extends StatelessWidget {
  const _BarisAgenda(this.agenda);

  final Agenda agenda;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final a = agenda;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            PetakTanggal(hari: a.mulai.day, keterangan: singkatBulan(a.mulai)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.judul, style: huruf.labelLarge),
                  Text(
                    a.mulai == a.selesai
                        ? formatHari(a.mulai)
                        : 'Sampai ${formatHari(a.selesai)}, ${formatTanggal(a.selesai)}',
                    semanticsLabel: formatRentang(a.mulai, a.selesai),
                    style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
