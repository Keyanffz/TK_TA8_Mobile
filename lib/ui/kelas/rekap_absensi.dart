import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/format.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/pemilih_bulan.dart';
import '../core/tema/warna.dart';
import 'kelas_view_model.dart';

/// Jumlah hadir, izin, sakit, dan alpa tiap murid dalam satu bulan.
class RekapAbsensi extends ConsumerStatefulWidget {
  const RekapAbsensi(this.idKelas, {super.key});

  final int idKelas;

  @override
  ConsumerState<RekapAbsensi> createState() => _RekapAbsensiState();
}

class _RekapAbsensiState extends ConsumerState<RekapAbsensi> {
  late final DateTime _bulanIni;
  late DateTime _bulan;

  @override
  void initState() {
    super.initState();
    final kini = hariIniDiSekolah();
    _bulan = _bulanIni = DateTime(kini.year, kini.month);
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final rekap = rekapKelasProvider((kelas: widget.idKelas, bulan: _bulan));
    return Column(
      children: [
        PemilihBulan(
          _bulan,
          terakhir: _bulanIni,
          saatPilih: (b) => setState(() => _bulan = b),
        ),
        Expanded(
          child: IsiDariBackend(
            nilai: ref.watch(rekap),
            muatUlang: () => ref.refresh(rekap.future),
            jarakAtas: 12,
            lainnya: (isi) => isi.hariTercatat == 0
                ? const [
                    KotakKosong('Belum ada absensi yang dicatat di bulan ini.'),
                  ]
                : [
                    Text(
                      '${isi.hariTercatat} hari tercatat',
                      textAlign: TextAlign.center,
                      style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
                    ),
                    const SizedBox(height: 12),
                    Grup.menyatu([
                      for (final m in isi.murid)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.nama, style: huruf.labelLarge),
                                Text(
                                  m.ringkasan.isEmpty
                                      ? 'Belum dicatat'
                                      : m.ringkasan,
                                  style: huruf.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ]),
                  ],
          ),
        ),
      ],
    );
  }
}
