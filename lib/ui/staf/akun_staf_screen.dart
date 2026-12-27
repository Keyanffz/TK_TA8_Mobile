import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../akun/baris_versi.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/tombol_keluar.dart';

class AkunStafScreen extends StatelessWidget {
  const AkunStafScreen(this.staf, {super.key});

  final Staf staf;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Halaman(
      judul: 'Akun',
      isi: GulirHalaman(
        utama: KartuUtama(
          child: MergeSemantics(
            child: Row(
              children: [
                Bulatan.inisial(staf.nama),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(staf.nama, style: huruf.titleLarge),
                      Text(
                        '${staf.jabatan}, ${staf.email}',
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
