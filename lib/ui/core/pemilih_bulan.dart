import 'package:material_ui/material_ui.dart';

import '../../utils/format.dart';
import 'tema/warna.dart';

/// Bulan yang sedang dilihat, dengan tombol ke bulan sebelum dan sesudahnya. Nilainya tanggal 1 bulan itu.
class PemilihBulan extends StatelessWidget {
  const PemilihBulan(
    this.bulan, {
    required this.saatPilih,
    this.terakhir,
    super.key,
  });

  final DateTime bulan;
  final ValueChanged<DateTime> saatPilih;

  /// Bulan paling akhir yang bisa dipilih.
  final DateTime? terakhir;

  @override
  Widget build(BuildContext context) => _Geser(
    satuan: 'Bulan',
    saatGeser: (langkah) =>
        saatPilih(DateTime(bulan.year, bulan.month + langkah)),
    bisaMaju: bulan != terakhir,
    child: Text(
      formatBulan(bulan),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
    ),
  );
}

/// Tanggal yang sedang dilihat, sampai hari ini. Tanggalnya bisa diketuk untuk memilih yang jauh dari kalender.
class PemilihTanggal extends StatelessWidget {
  const PemilihTanggal(
    this.tanggal, {
    required this.hariIni,
    required this.saatPilih,
    super.key,
  });

  final DateTime tanggal;
  final DateTime hariIni;
  final ValueChanged<DateTime> saatPilih;

  Future<void> _bukaKalender(BuildContext context) async {
    final pilihan = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(hariIni.year - 1),
      lastDate: hariIni,
    );
    if (pilihan != null && pilihan != tanggal) saatPilih(pilihan);
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final hurufBesar = MediaQuery.textScalerOf(context).scale(10) > 13;
    return _Geser(
      satuan: 'Tanggal',
      saatGeser: (langkah) => saatPilih(
        DateTime(tanggal.year, tanggal.month, tanggal.day + langkah),
      ),
      bisaMaju: tanggal.isBefore(hariIni),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => _bukaKalender(context),
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tanggal == hariIni ? 'Hari ini' : formatHari(tanggal),
                  style: huruf.bodySmall?.copyWith(color: Warna.teksRedup),
                ),
                Text(
                  hurufBesar
                      ? '${tanggal.day} ${singkatBulan(tanggal)} ${tanggal.year}'
                      : formatTanggal(tanggal),
                  semanticsLabel: formatTanggal(tanggal),
                  textAlign: TextAlign.center,
                  style: huruf.titleLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Geser extends StatelessWidget {
  const _Geser({
    required this.satuan,
    required this.saatGeser,
    required this.bisaMaju,
    required this.child,
  });

  final String satuan;
  final ValueChanged<int> saatGeser;
  final bool bisaMaju;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => saatGeser(-1),
          tooltip: '$satuan sebelumnya',
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        // Tanpa container, pembaca layar menggabungkannya dengan seluruh halaman.
        Expanded(
          child: Semantics(container: true, liveRegion: true, child: child),
        ),
        IconButton(
          onPressed: bisaMaju ? () => saatGeser(1) : null,
          tooltip: '$satuan berikutnya',
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}
