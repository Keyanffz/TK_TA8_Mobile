import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda.dart';
import '../../domain/models/tagihan.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../kabar/baris_agenda.dart';
import '../kabar/baris_pengumuman.dart';
import '../kabar/kartu_kegiatan.dart';
import '../notifikasi/notifikasi_view_model.dart';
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
              lainnya: (beranda) => _lainnya(context, ref, beranda),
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

  List<Widget> _lainnya(BuildContext context, WidgetRef ref, Beranda beranda) {
    final info = beranda.info;
    final kegiatan = beranda.kegiatan.firstOrNull;
    final belumDibaca = ref.watch(jumlahBelumDibacaProvider).value ?? 0;
    return [
      if (belumDibaca > 0) ...[
        Grup([
          BarisTautan(
            judul: '$belumDibaca notifikasi belum dibaca',
            saatDiketuk: () => context.go(Rute.notifikasi),
          ),
        ]),
        const SizedBox(height: 24),
      ],
      if (info != null) ...[_Info(info), const SizedBox(height: 24)],
      if (kegiatan != null) ...[
        _Judul(
          'Kegiatan kelas',
          saatSemua: () => context.go(Rute.semuaKegiatan),
        ),
        KartuKegiatan(
          kegiatan,
          saatDiketuk: () => context.go(Rute.detailKegiatan(kegiatan.id)),
        ),
        const SizedBox(height: 24),
      ],
      if (beranda.pengumuman.isNotEmpty) ...[
        _Judul('Pengumuman', saatSemua: () => context.go(Rute.semuaPengumuman)),
        Grup([
          for (final p in beranda.pengumuman.take(2))
            BarisPengumuman(
              p,
              saatDiketuk: () => context.go(Rute.detailPengumuman(p.id)),
            ),
        ]),
        const SizedBox(height: 24),
      ],
      _Judul('Agenda sekolah', saatSemua: () => context.go(Rute.semuaAgenda)),
      Grup([
        if (beranda.agenda.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Belum ada agenda dalam waktu dekat.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        for (final a in beranda.agenda.take(3)) BarisAgenda(a),
      ]),
    ];
  }
}

/// Judul bagian dengan tautan ke daftar lengkapnya.
class _Judul extends StatelessWidget {
  const _Judul(this.judul, {required this.saatSemua});

  final String judul;
  final VoidCallback saatSemua;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(judul, style: Theme.of(context).textTheme.titleLarge),
      TextButton(
        onPressed: saatSemua,
        // Rata dengan tepi kanan kartu di bawahnya.
        style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 12)),
        child: Text('Lihat Semua', semanticsLabel: 'Lihat semua $judul'),
      ),
    ],
  );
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
