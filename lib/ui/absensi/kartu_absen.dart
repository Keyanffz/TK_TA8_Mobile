import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/warna.dart';

/// Kartu utama beranda guru dan Kepala Sekolah: yang sudah tercatat hari ini dan satu tombol sesuai jamnya.
class KartuAbsen extends StatelessWidget {
  const KartuAbsen(this.hariIni, {required this.kepalaSekolah, super.key});

  final AbsensiHariIni hariIni;
  final bool kepalaSekolah;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final status = hariIni.masuk.absensi?.status;
    final langkah = hariIni.langkah(kepalaSekolah: kepalaSekolah);
    final tercatat = hariIni.tercatat.jam;

    void buka(ModeAbsen mode) => context.go(Rute.absen(mode));

    return KartuUtama(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                'Absensi hari ini',
                style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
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
      ),
    );
  }
}

/// Akses susulan yang belum dipakai, lalu riwayatnya. Di bawah [KartuAbsen].
class TautanAbsensi extends StatelessWidget {
  const TautanAbsensi(this.susulan, {super.key});

  final List<AksesSusulan> susulan;

  @override
  Widget build(BuildContext context) => Grup([
    for (final a in susulan)
      BarisTautan(
        judul:
            'Absen ${a.jenis.name} susulan, ${formatHari(a.tanggal)} ${formatTanggal(a.tanggal)}',
        keterangan:
            'Bisa dikirim sampai pukul ${formatJam(a.berlakuSampai)} hari ini. Catatan: ${a.catatan}',
        saatDiketuk: () => context.go(Rute.absen(ModeAbsen.susulan, a.id)),
      ),
    BarisTautan(
      judul: 'Riwayat Absensi',
      saatDiketuk: () => context.go(Rute.riwayatAbsensi),
    ),
  ]);
}
