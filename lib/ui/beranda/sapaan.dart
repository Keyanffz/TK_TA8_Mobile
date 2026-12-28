import 'package:material_ui/material_ui.dart';

import '../core/tema/ukuran.dart';

/// Baris pertama Beranda semua peran. Di luar bar hijau, supaya nama yang panjang tidak mengubah tingginya.
class Sapaan extends StatelessWidget {
  const Sapaan(this.nama, {super.key});

  final String nama;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Ukuran.keIsi),
    child: Text.rich(
      TextSpan(
        text: 'Selamat datang, ',
        children: [
          TextSpan(
            text: nama,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}
