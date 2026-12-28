import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/gerak.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/warna.dart';

/// Kartu utama beranda guru dan Kepala Sekolah: yang sudah tercatat hari ini dan satu tombol sesuai jamnya.
class KartuAbsen extends StatefulWidget {
  const KartuAbsen(this.hariIni, {required this.kepalaSekolah, super.key});

  final AbsensiHariIni hariIni;
  final bool kepalaSekolah;

  @override
  State<KartuAbsen> createState() => _KartuAbsenState();
}

class _KartuAbsenState extends State<KartuAbsen> {
  late AbsensiHariIni _tampil = widget.hariIni;

  @override
  Widget build(BuildContext context) {
    final penutup =
        ModalRoute.of(context)?.secondaryAnimation ?? kAlwaysDismissedAnimation;
    return AnimatedBuilder(
      animation: penutup,
      builder: (context, _) {
        // Selama halaman absen masih di atasnya, perubahannya menunggu supaya terlihat.
        if (penutup.isDismissed) _tampil = widget.hariIni;
        return KartuUtama(
          diakhiriTombolTeks:
              _tampil.bolehBerhalangan || _tampil.bolehPulangAwal,
          child: GantiHalus(child: _isi(context, _tampil)),
        );
      },
    );
  }

  Widget _isi(BuildContext context, AbsensiHariIni hariIni) {
    final huruf = Theme.of(context).textTheme;
    final status = hariIni.masuk.absensi?.status;
    final langkah = hariIni.langkah(kepalaSekolah: widget.kepalaSekolah);
    final tercatat = hariIni.tercatat.jam;

    void buka(ModeAbsen mode) => context.go(Rute.absen(mode));

    return Column(
      key: ValueKey((status, tercatat, langkah.keterangan, langkah.jenis)),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(
              'Absensi hari ini',
              // Jadi judul kartunya selama belum ada jam yang tercatat.
              style: tercatat == null
                  ? huruf.titleLarge
                  : huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
            ),
            if (status != null) LencanaStatus.absensi(status),
          ],
        ),
        const SizedBox(height: 4),
        if (tercatat != null) Text(tercatat, style: huruf.titleLarge),
        Text(langkah.keterangan, style: huruf.bodyLarge),
        if (langkah.jenis case final jenis?) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => buka(
              jenis == JenisAbsen.masuk ? ModeAbsen.masuk : ModeAbsen.pulang,
            ),
            child: Text(
              jenis == JenisAbsen.masuk ? 'Absen Masuk' : 'Absen Pulang',
            ),
          ),
        ],
        if (hariIni.bolehBerhalangan) ...[
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => buka(ModeAbsen.berhalangan),
            child: Text(ModeAbsen.berhalangan.judul),
          ),
        ],
        if (hariIni.bolehPulangAwal) ...[
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => buka(ModeAbsen.pulangAwal),
            child: Text(ModeAbsen.pulangAwal.judul),
          ),
        ],
      ],
    );
  }
}

/// Akses susulan yang belum dipakai. Di bawah [KartuAbsen].
class TautanSusulan extends StatelessWidget {
  const TautanSusulan(this.susulan, {super.key});

  final List<AksesSusulan> susulan;

  @override
  Widget build(BuildContext context) => Grup([
    for (final a in susulan)
      BarisTautan(
        judul:
            'Absen ${a.jenis.name} susulan, ${formatHari(a.tanggal)} ${formatTanggal(a.tanggal)}',
        keterangan:
            'Dapat dikirim sampai pukul ${formatJam(a.berlakuSampai)} hari ini. Catatan: ${a.catatan}',
        saatDiketuk: () => context.go(Rute.absen(ModeAbsen.susulan, a.id)),
      ),
  ]);
}
