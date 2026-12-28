import 'package:material_ui/material_ui.dart';

import '../../domain/models/data_anak.dart';
import '../../utils/format.dart';
import '../core/baris.dart';
import '../core/kartu.dart';
import '../core/tema/tema.dart';

/// Data diri anak, untuk walinya dan gurunya.
class RincianAnak extends StatelessWidget {
  const RincianAnak(this.anak, {super.key});

  final DataAnak anak;

  @override
  Widget build(BuildContext context) {
    final a = anak;
    final lahir = formatTanggal(a.tanggalLahir);
    final tempat = a.tempatLahir;
    return Grup.menyatu([
      if (a.nis case final nis?)
        BarisRincian('NIS', nis, gaya: hurufKode)
      else
        const BarisRincian('NIS', 'Belum diisi sekolah'),
      BarisRincian('Jenis kelamin', a.jenisKelamin),
      BarisRincian('Lahir', tempat == null ? lahir : '$tempat, $lahir'),
      if (a.alamat case final alamat?) BarisRincian('Alamat', alamat),
      if (a.riwayatPenyakit case final penyakit?)
        BarisRincian('Riwayat penyakit', penyakit),
      if (a.catatanKhusus case final catatan?)
        BarisRincian('Catatan khusus', catatan),
    ]);
  }
}
