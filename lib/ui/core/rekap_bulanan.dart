import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/format.dart';
import 'halaman.dart';
import 'kartu.dart';
import 'pemilih_bulan.dart';
import 'tema/warna.dart';

/// Jumlah tiap status absensi per orang dalam satu bulan.
class RekapBulanan<T> extends ConsumerStatefulWidget {
  const RekapBulanan(
    this.rekap, {
    required this.baris,
    this.keterangan,
    this.tombolKosong,
    super.key,
  });

  final FutureProvider<T> Function(DateTime bulan) rekap;

  /// Kosong kalau belum ada yang dicatat. `ringkasan` kosong untuk orang yang belum pernah dicatat di bulan itu.
  final List<({String nama, String ringkasan})> Function(T rekap) baris;

  /// Satu kalimat di atas daftarnya.
  final String Function(T rekap)? keterangan;

  /// Langkah berikutnya kalau bulan ini masih kosong. Bulan yang sudah lewat tidak menawarkannya.
  final Widget? tombolKosong;

  @override
  ConsumerState<RekapBulanan<T>> createState() => _RekapBulananState<T>();
}

class _RekapBulananState<T> extends ConsumerState<RekapBulanan<T>> {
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
    final rekap = widget.rekap(_bulan);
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
            lainnya: _isi,
          ),
        ),
      ],
    );
  }

  List<Widget> _isi(T rekap) {
    final huruf = Theme.of(context).textTheme;
    final baris = widget.baris(rekap);
    if (baris.every((b) => b.ringkasan.isEmpty)) {
      return [
        KotakKosong.sehalaman(
          'Belum ada absensi yang dicatat di bulan ini.',
          ikon: Icons.event_note_outlined,
          tombol: _bulan == _bulanIni ? widget.tombolKosong : null,
        ),
      ];
    }
    return [
      if (widget.keterangan case final keterangan?) ...[
        Text(
          keterangan(rekap),
          textAlign: TextAlign.center,
          style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
        ),
        const SizedBox(height: 12),
      ],
      Grup.menyatu([
        for (final b in baris)
          Padding(
            padding: const EdgeInsets.all(16),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.nama, style: huruf.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    b.ringkasan.isEmpty ? 'Belum dicatat' : b.ringkasan,
                    style: huruf.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
      ]),
    ];
  }
}
