import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/pemilih_bulan.dart';
import '../core/petak_tanggal.dart';
import '../core/tema/warna.dart';
import 'absensi_view_model.dart';

class RiwayatAbsensiScreen extends ConsumerStatefulWidget {
  const RiwayatAbsensiScreen({super.key});

  @override
  ConsumerState<RiwayatAbsensiScreen> createState() =>
      _RiwayatAbsensiScreenState();
}

class _RiwayatAbsensiScreenState extends ConsumerState<RiwayatAbsensiScreen> {
  late final DateTime _bulanIni;
  late DateTime _bulan;

  @override
  void initState() {
    super.initState();
    final kini = sekarangDiSekolah();
    _bulan = _bulanIni = DateTime(kini.year, kini.month);
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Halaman(
      judul: 'Riwayat Absensi',
      bisaKembali: true,
      isi: Column(
        children: [
          PemilihBulan(
            _bulan,
            terakhir: _bulanIni,
            saatPilih: (b) => setState(() => _bulan = b),
          ),
          Expanded(
            child: IsiDariBackend(
              nilai: ref.watch(riwayatAbsensiProvider(_bulan)),
              muatUlang: () =>
                  ref.refresh(riwayatAbsensiProvider(_bulan).future),
              jarakAtas: 12,
              lainnya: (hari) => hari.isEmpty
                  ? [
                      Grup([
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Belum ada absensi di bulan ini.',
                            style: huruf.bodyLarge,
                          ),
                        ),
                      ]),
                    ]
                  : [
                      Text(
                        _jumlah(hari),
                        textAlign: TextAlign.center,
                        style: huruf.bodyLarge?.copyWith(
                          color: Warna.teksRedup,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Grup([for (final h in hari) _BarisHari(h)]),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  /// "18 hadir, 2 terlambat, 1 izin". Status yang tidak ada tidak disebut.
  static String _jumlah(List<HariAbsensi> hari) => [
    for (final s in StatusAbsensi.values)
      if (hari.where((h) => h.masuk?.status == s).length case final n
          when n > 0)
        '$n ${s.label.toLowerCase()}',
  ].join(', ');
}

class _BarisHari extends StatelessWidget {
  const _BarisHari(this.hari);

  final HariAbsensi hari;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final HariAbsensi(:tanggal, :masuk, :pulang, :jam) = hari;
    final status = masuk?.status;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            PetakTanggal(hari: tanggal.day, keterangan: singkatHari(tanggal)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: '${formatHari(tanggal)}, ${formatTanggal(tanggal)}',
                    child: status == null
                        ? null
                        : LencanaStatus.absensi(status),
                  ),
                  if (jam != null) Text(jam, style: huruf.labelLarge),
                  if (masuk?.susulan ?? false)
                    Text('Absen masuk susulan', style: huruf.bodyMedium),
                  if (pulang?.susulan ?? false)
                    Text('Absen pulang susulan', style: huruf.bodyMedium),
                  if (pulang?.pulangAwal ?? false)
                    Text(
                      'Pulang lebih awal: ${pulang?.keterangan}',
                      style: huruf.bodyMedium,
                    ),
                  if (masuk?.keterangan case final keterangan?)
                    Text(keterangan, style: huruf.bodyMedium),
                  for (final a in [masuk, pulang])
                    if (a?.catatanKoreksi case final catatan?)
                      Text(
                        'Catatan ${a?.pengoreksi ?? 'sekolah'}: $catatan',
                        style: huruf.bodyMedium?.copyWith(
                          color: Warna.teksRedup,
                        ),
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
