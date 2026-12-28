import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi_guru.dart';
import '../../domain/models/absensi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/pemilih_bulan.dart';
import '../core/pil_bagian.dart';
import '../core/rekap_bulanan.dart';
import '../core/tema/ukuran.dart';
import '../sesi/sesi_view_model.dart';
import 'guru_view_model.dart';

/// Absensi semua guru untuk Kepala Sekolah: per tanggal, dan rekap bulanannya.
class GuruScreen extends StatelessWidget {
  const GuruScreen({required this.tanggal, required this.rekap, super.key});

  /// Null untuk hari ini, supaya app yang dibiarkan terbuka semalaman ikut berganti hari.
  final DateTime? tanggal;
  final bool rekap;

  @override
  Widget build(BuildContext context) => HalamanBagian(
    judul: 'Guru',
    bagian: {
      'Absensi': _Harian(tanggal ?? hariIniDiSekolah()),
      'Rekap': RekapBulanan(rekapGuruProvider.call, baris: (rekap) => rekap),
    },
    terbuka: rekap ? 1 : 0,
    saatPindah: (i) =>
        context.go(Rute.absensiGuru(tanggal: tanggal, rekap: i == 1)),
  );
}

class _Harian extends ConsumerWidget {
  const _Harian(this.tanggal);

  final DateTime tanggal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = absensiHarianProvider(tanggal);
    final idSendiri = ref.watch(idStafProvider);
    return LayoutBuilder(
      builder: (context, batas) {
        final sempit = batas.maxHeight < 360;
        final pemilih = PemilihTanggal(
          tanggal,
          hariIni: hariIniDiSekolah(),
          saatPilih: (t) => context.go(Rute.absensiGuru(tanggal: t)),
        );
        return Column(
          children: [
            if (!sempit) pemilih,
            Expanded(
              child: IsiDariBackend(
                nilai: ref.watch(provider),
                muatUlang: () => ref.refresh(provider.future),
                kepala: sempit
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: pemilih,
                      )
                    : null,
                jarakAtas: sempit ? 0 : 12,
                lainnya: (harian) => _isi(context, harian, idSendiri),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _isi(BuildContext context, AbsensiHarian harian, int? id) {
    final huruf = Theme.of(context).textTheme;
    final guru = harian.guru(id);
    final sendiri = harian.cari(id);
    final ringkasan = ringkasAbsensi(
      (s) => guru.where((p) => p.status == s).length,
    );
    return [
      if (harian.alasan case final alasan?)
        guru.isEmpty
            ? KotakKosong.sehalaman(alasan, ikon: Icons.event_busy_outlined)
            : KotakKosong(alasan)
      else if (guru.isEmpty)
        const KotakKosong.sehalaman(
          'Belum ada guru yang akunnya aktif.',
          ikon: Icons.badge_outlined,
        )
      else
        Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sebutBelumAbsen(guru), style: huruf.titleLarge),
              if (ringkasan.isNotEmpty) Text(ringkasan, style: huruf.bodyLarge),
            ],
          ),
        ),
      if (guru.isNotEmpty) ...[
        const SizedBox(height: Ukuran.keIsi),
        Grup([for (final p in guru) _BarisGuru(p)]),
      ],
      if (sendiri != null) ...[
        const SizedBox(height: Ukuran.antarBagian),
        const JudulBagian('Absensi Anda'),
        Grup([_BarisGuru(sendiri)]),
      ],
    ];
  }
}

class _BarisGuru extends StatelessWidget {
  const _BarisGuru(this.peserta);

  final PesertaAbsensi peserta;

  @override
  Widget build(BuildContext context) => BarisTautan.orang(
    judul: peserta.nama,
    keterangan: peserta.keterangan,
    lencana: LencanaStatus.absensi(peserta.status),
    saatDiketuk: () =>
        context.go(Rute.absensiSeorang(peserta.id, peserta.hari.tanggal)),
  );
}
