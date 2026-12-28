import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../akun/baris_versi.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../sesi/tombol_keluar.dart';

class AkunStafScreen extends StatelessWidget {
  const AkunStafScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Akun',
      isi: GulirHalaman(
        utama: KartuUtama(
          child: KepalaNama(
            staf.nama,
            keterangan: '${staf.jabatan}, ${staf.email}',
          ),
        ),
        lainnya: const [
          Grup.menyatu([
            BarisVersi(),
            TombolKeluar(padding: EdgeInsets.all(16)),
          ]),
        ],
      ),
    );
  }
}
